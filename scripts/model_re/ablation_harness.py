#!/usr/bin/env python3
"""Tool 4: Live In-Memory Tensor Ablation & Zero-Shot Regression Harness.

Tests arbitrary raw tensor cuts directly in GPU memory in seconds before
committing to disk export, quantization, or distillation:
- Zeroing specific attention heads (L:H) or dead heads from causal_trace.py
- Bypassing entire transformer layers (identity pass-through)
- Masking LM-head logits to a candidate physical vocabulary budget
"""

import argparse
import json
import torch
from transformers import AutoModelForCausalLM, AutoTokenizer
from probes import ZERO_SHOT_PROBES, format_chatml


@torch.no_grad()
def evaluate_probes(model, tok, device, logit_mask_ids=None):
    results = []
    passed = 0
    for p in ZERO_SHOT_PROBES:
        # 1. Decision logit margin
        dec_text = format_chatml(p["prompt"], p["decision_prefix"])
        dec_in = tok(dec_text, return_tensors="pt").to(device)
        logits = model(**dec_in, use_cache=False).logits[0, -1].float()
        tgt_id = tok.encode(p["target_token"], add_special_tokens=False)[0]
        alt_id = tok.encode(p["alt_token"], add_special_tokens=False)[0]
        margin = float(logits[tgt_id] - logits[alt_id])

        # 2. Full greedy generation
        gen_text = format_chatml(p["prompt"])
        gen_in = tok(gen_text, return_tensors="pt").to(device)
        out = model.generate(
            **gen_in,
            max_new_tokens=96,
            do_sample=False,
            pad_token_id=tok.eos_token_id,
        )
        gen = tok.decode(out[0][gen_in["input_ids"].shape[1] :], skip_special_tokens=True).strip()

        ok_inc = all(s in gen for s in p["must_contain"])
        ok_exc = all(s not in gen for s in p["must_not_contain"])
        ok = ok_inc and ok_exc
        if ok:
            passed += 1
        results.append(
            {
                "name": p["name"],
                "pass": ok,
                "margin": margin,
                "gen": gen,
            }
        )
    return passed, len(ZERO_SHOT_PROBES), results


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--model", required=True)
    ap.add_argument("--zero-heads", default="", help="Comma-separated L:H pairs, e.g. 5:2,10:7")
    ap.add_argument("--zero-dead-from", default="", help="Path to causal_trace.json")
    ap.add_argument("--dead-thresh", type=float, default=0.05, help="Zero all heads with max|Δ| < thresh")
    ap.add_argument("--bypass-layers", default="", help="Comma-separated layer indices to bypass")
    args = ap.parse_args()

    device = "cuda:0" if torch.cuda.is_available() else "cpu"
    tok = AutoTokenizer.from_pretrained(args.model, trust_remote_code=True)
    model = AutoModelForCausalLM.from_pretrained(
        args.model, dtype=torch.bfloat16, trust_remote_code=True
    ).to(device)
    model.eval()

    hooks = []
    num_heads = model.config.num_attention_heads
    head_dim = model.config.hidden_size // num_heads

    # Optional head zeroing
    heads_to_zero = []
    if args.zero_heads:
        for item in args.zero_heads.split(","):
            l_s, h_s = item.strip().split(":")
            heads_to_zero.append((int(l_s), int(h_s)))
    if args.zero_dead_from:
        with open(args.zero_dead_from) as f:
            ct = json.load(f)
        for r in ct.get("head_zero_ablation", []):
            if r["max_abs_delta"] < args.dead_thresh:
                heads_to_zero.append((r["layer"], r["head"]))

    if heads_to_zero:
        by_layer = {}
        for l, h in set(heads_to_zero):
            by_layer.setdefault(l, []).append(h)
        print(f"[ABLATION] Zeroing {len(set(heads_to_zero))} attention heads across {len(by_layer)} layers")
        for l, hs in by_layer.items():
            def make_hook(_hs):
                def fn(_mod, inp):
                    x = inp[0].clone()
                    for _h in _hs:
                        x[:, :, _h * head_dim : (_h + 1) * head_dim] = 0.0
                    return (x,) + inp[1:]
                return fn
            hooks.append(model.model.layers[l].self_attn.o_proj.register_forward_pre_hook(make_hook(hs)))

    # Optional layer bypass
    if args.bypass_layers:
        bypass = [int(x.strip()) for x in args.bypass_layers.split(",") if x.strip()]
        print(f"[ABLATION] Bypassing layers: {bypass}")
        for l in bypass:
            def make_bypass():
                def fn(_mod, inp, out):
                    # Qwen2DecoderLayer returns tensor or (tensor, ...)
                    if isinstance(out, tuple):
                        return (inp[0],) + out[1:]
                    return inp[0]
                return fn
            hooks.append(model.model.layers[l].register_forward_hook(make_bypass()))

    passed, total, results = evaluate_probes(model, tok, device)
    for h in hooks:
        h.remove()

    print(f"\n=== ABLATION HARNESS RESULT: {passed}/{total} PASSED ===")
    for r in results:
        tag = "PASS" if r["pass"] else "FAIL"
        first_lines = " | ".join(r["gen"].splitlines()[:3])
        print(f"  [{tag}] {r['name']:<26} margin={r['margin']:+6.2f}  => {first_lines[:110]}")


if __name__ == "__main__":
    main()
