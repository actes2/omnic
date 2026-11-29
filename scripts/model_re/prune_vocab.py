#!/usr/bin/env python3
"""BPE-Closed Physical Vocabulary Slicer for Qwen2 / OmniScript models.

Constructs a strictly BPE-merge-closed vocabulary of size `target_vocab` (256-aligned):
1. All 256 single-byte BPE fallback tokens (100% lossless UTF-8 round-trip).
2. All tokens observed in the OmniScript dataset + their BPE merge ancestors.
3. Highest-frequency pure-ASCII BPE tokens (lowest BPE rank) closed under merge ancestors.
4. All special / added ChatML control tokens with remapped IDs in config + tokenizer.json.
"""

import argparse
import json
import os
import shutil
import torch
from tokenizers import Tokenizer
from transformers import AutoModelForCausalLM


def bytes_to_unicode():
    bs = (
        list(range(ord("!"), ord("~") + 1))
        + list(range(ord("¡"), ord("¬") + 1))
        + list(range(ord("®"), ord("ÿ") + 1))
    )
    cs = bs[:]
    n = 0
    for b in range(2**8):
        if b not in bs:
            bs.append(b)
            cs.append(2**8 + n)
            n += 1
    return dict(zip(bs, [chr(c) for c in cs]))


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--src", required=True, help="Source HF model dir")
    ap.add_argument("--dst", required=True, help="Output HF model dir")
    ap.add_argument("--dataset", required=True, help="synthetic_training_dataset.jsonl")
    ap.add_argument("--target-vocab", type=int, default=32768)
    args = ap.parse_args()

    if os.path.exists(args.dst):
        shutil.rmtree(args.dst)
    os.makedirs(args.dst, exist_ok=True)

    with open(os.path.join(args.src, "tokenizer.json")) as f:
        tj = json.load(f)

    vocab = tj["model"]["vocab"]
    id_to_tok = {tid: tok for tok, tid in vocab.items()}
    merges = tj["model"]["merges"]
    added = tj.get("added_tokens", [])

    parents = {}
    for m in merges:
        a, b = m if isinstance(m, list) else m.split(" ")
        parents[a + b] = (a, b)

    u2b = {v: k for k, v in bytes_to_unicode().items()}

    def is_pure_ascii(tok):
        try:
            return all(u2b[c] < 128 for c in tok)
        except KeyError:
            return False

    def close_ancestors(tok_set):
        stack = list(tok_set)
        closed = set(tok_set)
        while stack:
            t = stack.pop()
            if t in parents:
                a, b = parents[t]
                if a not in closed:
                    closed.add(a)
                    stack.append(a)
                if b not in closed:
                    closed.add(b)
                    stack.append(b)
        return closed

    orig_tok = Tokenizer.from_file(os.path.join(args.src, "tokenizer.json"))
    ds_ids = set()
    with open(args.dataset) as f:
        for line in f:
            line = line.strip()
            if not line:
                continue
            r = json.loads(line)
            for txt in (r.get("prompt", ""), r.get("completion", "")):
                ds_ids.update(orig_tok.encode(txt).ids)

    ascii_by_rank = [
        id_to_tok[tid] for tid in sorted(id_to_tok.keys()) if is_pure_ascii(id_to_tok[tid])
    ]
    byte_toks = {id_to_tok[tid] for tid in range(256)}
    ds_toks = {id_to_tok[tid] for tid in ds_ids if tid in id_to_tok}

    keep = close_ancestors(byte_toks | ds_toks)
    budget = args.target_vocab - len(added)
    for t in ascii_by_rank:
        if len(keep) >= budget:
            break
        if t not in keep:
            anc = close_ancestors({t}) - keep
            if len(keep) + len(anc) <= budget:
                keep |= anc

    kept_bpe_old_ids = sorted(vocab[t] for t in keep)
    old_to_new = {}
    new_vocab = {}
    old_ids_ordered = []
    for new_id, old_id in enumerate(kept_bpe_old_ids):
        tok_str = id_to_tok[old_id]
        old_to_new[old_id] = new_id
        new_vocab[tok_str] = new_id
        old_ids_ordered.append(old_id)

    new_added = []
    for a in added:
        new_id = len(old_ids_ordered)
        old_to_new[a["id"]] = new_id
        a_copy = dict(a)
        a_copy["id"] = new_id
        new_added.append(a_copy)
        old_ids_ordered.append(a["id"])

    new_merges = []
    for m in merges:
        a, b = m if isinstance(m, list) else m.split(" ")
        if a in new_vocab and b in new_vocab and (a + b) in new_vocab:
            new_merges.append(m)

    # Save updated tokenizer.json
    new_tj = json.loads(json.dumps(tj))
    new_tj["model"]["vocab"] = new_vocab
    new_tj["model"]["merges"] = new_merges
    new_tj["added_tokens"] = new_added
    with open(os.path.join(args.dst, "tokenizer.json"), "w") as f:
        json.dump(new_tj, f)

    # Also write vocab.json and merges.txt for full llama.cpp convert_hf_to_gguf.py compatibility
    with open(os.path.join(args.dst, "vocab.json"), "w") as f:
        json.dump(new_vocab, f, ensure_ascii=False)
    with open(os.path.join(args.dst, "merges.txt"), "w") as f:
        f.write("#version: 0.2\n")
        for m in new_merges:
            if isinstance(m, list):
                f.write(f"{m[0]} {m[1]}\n")
            else:
                f.write(f"{m}\n")

    # Update tokenizer_config.json added_tokens_decoder IDs if present
    tc_path = os.path.join(args.src, "tokenizer_config.json")
    with open(tc_path) as f:
        tc = json.load(f)
    if "added_tokens_decoder" in tc and isinstance(tc["added_tokens_decoder"], dict):
        new_dec = {}
        for k, v in tc["added_tokens_decoder"].items():
            old_i = int(k)
            if old_i in old_to_new:
                new_dec[str(old_to_new[old_i])] = v
        tc["added_tokens_decoder"] = new_dec
    with open(os.path.join(args.dst, "tokenizer_config.json"), "w") as f:
        json.dump(tc, f, indent=2)

    chat_tpl = os.path.join(args.src, "chat_template.jinja")
    if os.path.exists(chat_tpl):
        shutil.copy(chat_tpl, args.dst)

    # Slice model embeddings & lm_head
    model = AutoModelForCausalLM.from_pretrained(args.src, dtype=torch.bfloat16, trust_remote_code=True)
    orig_params = sum(p.numel() for p in model.parameters())
    idx_t = torch.tensor(old_ids_ordered, dtype=torch.long)

    emb_w = model.model.embed_tokens.weight.data[idx_t].clone()
    new_emb = torch.nn.Embedding(len(old_ids_ordered), emb_w.shape[1], dtype=torch.bfloat16)
    new_emb.weight.data.copy_(emb_w)
    model.model.embed_tokens = new_emb

    if model.config.tie_word_embeddings:
        new_lm = torch.nn.Linear(emb_w.shape[1], len(old_ids_ordered), bias=False, dtype=torch.bfloat16)
        new_lm.weight = new_emb.weight
        model.lm_head = new_lm
    else:
        lm_w = model.lm_head.weight.data[idx_t].clone()
        new_lm = torch.nn.Linear(lm_w.shape[1], len(old_ids_ordered), bias=False, dtype=torch.bfloat16)
        new_lm.weight.data.copy_(lm_w)
        model.lm_head = new_lm

    new_v = len(old_ids_ordered)
    model.config.vocab_size = new_v
    if getattr(model.config, "bos_token_id", None) in old_to_new:
        model.config.bos_token_id = old_to_new[model.config.bos_token_id]
    if getattr(model.config, "eos_token_id", None) in old_to_new:
        model.config.eos_token_id = old_to_new[model.config.eos_token_id]
    if hasattr(model, "generation_config") and model.generation_config is not None:
        if getattr(model.generation_config, "bos_token_id", None) in old_to_new:
            model.generation_config.bos_token_id = old_to_new[model.generation_config.bos_token_id]
        eos_gc = getattr(model.generation_config, "eos_token_id", None)
        if isinstance(eos_gc, int) and eos_gc in old_to_new:
            model.generation_config.eos_token_id = old_to_new[eos_gc]
        elif isinstance(eos_gc, list):
            model.generation_config.eos_token_id = [old_to_new[x] for x in eos_gc if x in old_to_new]

    model.save_pretrained(args.dst, safe_serialization=True)
    new_params = sum(p.numel() for p in model.parameters())
    im_start = new_vocab.get("<|im_start|>") or next(a["id"] for a in new_added if a["content"] == "<|im_start|>")
    im_end = new_vocab.get("<|im_end|>") or next(a["id"] for a in new_added if a["content"] == "<|im_end|>")
    eot = new_vocab.get("<|endoftext|>") or next(a["id"] for a in new_added if a["content"] == "<|endoftext|>")
    print(f"[VOCAB PRUNE] {orig_params/1e6:.2f}M -> {new_params/1e6:.2f}M | vocab={new_v} | merges={len(new_merges)}")
    print(f"[SPECIAL IDS] <|endoftext|>={eot}, <|im_start|>={im_start}, <|im_end|>={im_end}")


if __name__ == "__main__":
    main()
