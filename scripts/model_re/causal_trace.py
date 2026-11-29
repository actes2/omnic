#!/usr/bin/env python3
"""Tool 2: Causal Tracing (Attention-Head & MLP Activation Patching + Zero-Ablation).

Maps the exact internal circuit of omni-coder by:
1. Paired Clean->Corrupted activation patching at every attention head (L, H) and MLP block
   to measure exact causal Δ logit on intrinsic routing (e.g. random vs input).
2. Per-head zero-ablation across all zero-shot probes to identify true dead heads
   (|Δ margin| ≈ 0 across all tasks) vs. load-bearing copy/routing heads.
"""

import argparse
import json
import torch
from transformers import AutoModelForCausalLM, AutoTokenizer
from probes import ZERO_SHOT_PROBES, format_chatml


@torch.no_grad()
def get_margin_and_caches(model, input_ids, tgt_id, alt_id):
    num_layers = model.config.num_hidden_layers
    num_heads = model.config.num_attention_heads
    head_dim = model.config.hidden_size // num_heads

    head_outs = {}
    mlp_outs = {}
    hooks = []

    for l in range(num_layers):
        layer = model.model.layers[l]

        def make_oproj_pre(li):
            def fn(_mod, inp):
                # inp[0]: [1, S, H*D] -> store last token [H, D]
                x = inp[0][0, -1].view(num_heads, head_dim).detach().clone()
                head_outs[li] = x
            return fn

        def make_mlp_hook(li):
            def fn(_mod, _inp, out):
                mlp_outs[li] = out[0, -1].detach().clone()
            return fn

        hooks.append(layer.self_attn.o_proj.register_forward_pre_hook(make_oproj_pre(l)))
        hooks.append(layer.mlp.register_forward_hook(make_mlp_hook(l)))

    logits = model(input_ids=input_ids, use_cache=False).logits[0, -1].float()
    for h in hooks:
        h.remove()

    margin = float(logits[tgt_id] - logits[alt_id])
    return margin, head_outs, mlp_outs


@torch.no_grad()
def run_paired_patching(model, tok, clean_probe, corr_probe, device):
    num_layers = model.config.num_hidden_layers
    num_heads = model.config.num_attention_heads
    head_dim = model.config.hidden_size // num_heads

    clean_ids = tok(
        format_chatml(clean_probe["prompt"], clean_probe["decision_prefix"]),
        return_tensors="pt",
    ).input_ids.to(device)
    corr_ids = tok(
        format_chatml(corr_probe["prompt"], corr_probe["decision_prefix"]),
        return_tensors="pt",
    ).input_ids.to(device)

    tgt_id = tok.encode(clean_probe["target_token"], add_special_tokens=False)[0]
    alt_id = tok.encode(corr_probe["target_token"], add_special_tokens=False)[0]

    clean_margin, clean_heads, clean_mlps = get_margin_and_caches(model, clean_ids, tgt_id, alt_id)
    corr_margin, _, _ = get_margin_and_caches(model, corr_ids, tgt_id, alt_id)
    denom = clean_margin - corr_margin
    if abs(denom) < 1e-4:
        denom = 1.0

    head_effects = []
    mlp_effects = []

    for l in range(num_layers):
        layer = model.model.layers[l]
        # Patch each head (l, h) at last token
        for h in range(num_heads):
            clean_vec = clean_heads[l][h]

            def pre_hook(_mod, inp, _h=h, _vec=clean_vec):
                x = inp[0].clone()
                x[0, -1, _h * head_dim : (_h + 1) * head_dim] = _vec
                return (x,) + inp[1:]

            hk = layer.self_attn.o_proj.register_forward_pre_hook(pre_hook)
            logits = model(input_ids=corr_ids, use_cache=False).logits[0, -1].float()
            hk.remove()
            dm = float(logits[tgt_id] - logits[alt_id]) - corr_margin
            head_effects.append(
                {"layer": l, "head": h, "delta_margin": dm, "recovery": dm / denom}
            )

        # Patch MLP block l at last token
        clean_mlp = clean_mlps[l]

        def mlp_hook(_mod, _inp, out, _vec=clean_mlp):
            y = out.clone()
            y[0, -1] = _vec
            return y

        hk = layer.mlp.register_forward_hook(mlp_hook)
        logits = model(input_ids=corr_ids, use_cache=False).logits[0, -1].float()
        hk.remove()
        dm = float(logits[tgt_id] - logits[alt_id]) - corr_margin
        mlp_effects.append({"layer": l, "delta_margin": dm, "recovery": dm / denom})

    return {
        "pair": f"{clean_probe['name']} -> {corr_probe['name']}",
        "clean_margin": clean_margin,
        "corr_margin": corr_margin,
        "head_effects": head_effects,
        "mlp_effects": mlp_effects,
    }


@torch.no_grad()
def run_head_zero_ablation(model, tok, probes, device):
    num_layers = model.config.num_hidden_layers
    num_heads = model.config.num_attention_heads
    head_dim = model.config.hidden_size // num_heads

    # Pre-tokenize probes and compute baseline margins
    prepared = []
    for p in probes:
        ids = tok(format_chatml(p["prompt"], p["decision_prefix"]), return_tensors="pt").input_ids.to(device)
        tgt_id = tok.encode(p["target_token"], add_special_tokens=False)[0]
        alt_id = tok.encode(p["alt_token"], add_special_tokens=False)[0]
        base_logits = model(input_ids=ids, use_cache=False).logits[0, -1].float()
        base_margin = float(base_logits[tgt_id] - base_logits[alt_id])
        prepared.append((p["name"], ids, tgt_id, alt_id, base_margin))

    ablation_scores = []
    for l in range(num_layers):
        layer = model.model.layers[l]
        for h in range(num_heads):
            def zero_hook(_mod, inp, _h=h):
                x = inp[0].clone()
                x[:, :, _h * head_dim : (_h + 1) * head_dim] = 0.0
                return (x,) + inp[1:]

            hk = layer.self_attn.o_proj.register_forward_pre_hook(zero_hook)
            deltas = []
            for _name, ids, tgt_id, alt_id, base_m in prepared:
                logits = model(input_ids=ids, use_cache=False).logits[0, -1].float()
                m = float(logits[tgt_id] - logits[alt_id])
                deltas.append(m - base_m)
            hk.remove()
            max_abs = max(abs(d) for d in deltas)
            mean_drop = sum(-d for d in deltas) / len(deltas)
            ablation_scores.append(
                {
                    "layer": l,
                    "head": h,
                    "max_abs_delta": max_abs,
                    "mean_margin_drop": mean_drop,
                    "per_probe_delta": deltas,
                }
            )
    return ablation_scores


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--model", required=True)
    ap.add_argument("--out", default="")
    args = ap.parse_args()

    device = "cuda:0" if torch.cuda.is_available() else "cpu"
    tok = AutoTokenizer.from_pretrained(args.model, trust_remote_code=True)
    model = AutoModelForCausalLM.from_pretrained(
        args.model, dtype=torch.bfloat16, trust_remote_code=True
    ).to(device)
    model.eval()

    p_rng = next(p for p in ZERO_SHOT_PROBES if p["name"] == "csharp_rng_range")
    p_inp = next(p for p in ZERO_SHOT_PROBES if p["name"] == "java_buffered_readline")

    print("[1/3] Running paired causal patching: csharp_rng_range -> java_buffered_readline...")
    pair_a = run_paired_patching(model, tok, p_rng, p_inp, device)
    print("[2/3] Running paired causal patching: java_buffered_readline -> csharp_rng_range...")
    pair_b = run_paired_patching(model, tok, p_inp, p_rng, device)

    for res in (pair_a, pair_b):
        print(f"\n=== CAUSAL PATCHING: {res['pair']} (clean={res['clean_margin']:+.2f}, corr={res['corr_margin']:+.2f}) ===")
        top_heads = sorted(res["head_effects"], key=lambda x: abs(x["delta_margin"]), reverse=True)[:10]
        print("  Top-10 Causal Attention Heads:")
        for r in top_heads:
            print(f"    L{r['layer']:02d}.H{r['head']:02d}  delta_margin={r['delta_margin']:+6.3f}  recovery={100*r['recovery']:+5.1f}%")
        top_mlps = sorted(res["mlp_effects"], key=lambda x: abs(x["delta_margin"]), reverse=True)[:8]
        print("  Top-8 Causal MLP Blocks:")
        for r in top_mlps:
            print(f"    L{r['layer']:02d}.MLP  delta_margin={r['delta_margin']:+6.3f}  recovery={100*r['recovery']:+5.1f}%")

    print("\n[3/3] Running full per-head zero-ablation across all 6 zero-shot probes...")
    abl = run_head_zero_ablation(model, tok, ZERO_SHOT_PROBES, device)
    abl_sorted = sorted(abl, key=lambda x: x["max_abs_delta"], reverse=True)
    print("\n=== TOP-12 MOST CRITICAL HEADS (Zero-Ablation) ===")
    for r in abl_sorted[:12]:
        print(f"  L{r['layer']:02d}.H{r['head']:02d}  max|Δ|={r['max_abs_delta']:6.3f}  mean_drop={r['mean_margin_drop']:+6.3f}")

    dead_005 = [r for r in abl if r["max_abs_delta"] < 0.05]
    dead_015 = [r for r in abl if r["max_abs_delta"] < 0.15]
    print(f"\n=== DEAD HEAD SUMMARY ({len(abl)} total heads) ===")
    print(f"  Heads with max|Δ| < 0.05: {len(dead_005)}/{len(abl)} ({100*len(dead_005)/len(abl):.1f}%)")
    print(f"  Heads with max|Δ| < 0.15: {len(dead_015)}/{len(abl)} ({100*len(dead_015)/len(abl):.1f}%)")

    if args.out:
        with open(args.out, "w") as f:
            json.dump({"pair_rng_to_inp": pair_a, "pair_inp_to_rng": pair_b, "head_zero_ablation": abl}, f, indent=2)
        print(f"\nSaved causal trace report -> {args.out}")


if __name__ == "__main__":
    main()
