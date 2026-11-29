#!/usr/bin/env python3
"""Tool 3: Raw Tensor Spectrum & Dead-Capacity Disassembler.

Inspects raw model weights at the matrix/singular-value level:
- Exact SVD effective rank (95%, 99%, 99.9% Frobenius energy) per attention/MLP tensor
- Parameter count & compression potential per layer/component
- Low-norm / dead FFN neuron and attention-head counts
"""

import argparse
import json
import torch
from transformers import AutoModelForCausalLM


def svd_energy_ranks(w: torch.Tensor):
    # w: [out, in] on GPU
    s = torch.linalg.svdvals(w.float())
    e = s * s
    cum = torch.cumsum(e, dim=0) / (e.sum() + 1e-12)
    r90 = int((cum < 0.90).sum().item()) + 1
    r95 = int((cum < 0.95).sum().item()) + 1
    r99 = int((cum < 0.99).sum().item()) + 1
    max_r = min(w.shape)
    return {
        "shape": list(w.shape),
        "max_rank": max_r,
        "r90": min(r90, max_r),
        "r95": min(r95, max_r),
        "r99": min(r99, max_r),
        "r95_ratio": min(r95, max_r) / max_r,
        "fro_norm": float(torch.linalg.norm(w.float()).item()),
    }


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--model", required=True)
    ap.add_argument("--out", default="")
    args = ap.parse_args()

    device = "cuda:0" if torch.cuda.is_available() else "cpu"
    model = AutoModelForCausalLM.from_pretrained(
        args.model, dtype=torch.bfloat16, trust_remote_code=True
    ).to(device)
    model.eval()

    cfg = model.config
    n_layers = cfg.num_hidden_layers
    n_heads = cfg.num_attention_heads
    head_dim = cfg.hidden_size // n_heads

    emb = model.model.embed_tokens.weight.data
    total_params = sum(p.numel() for p in model.parameters())
    emb_params = emb.numel()
    print(f"=== TENSOR DISASSEMBLY: {args.model} ===")
    print(f"Layers: {n_layers} | d_model: {cfg.hidden_size} | d_ff: {cfg.intermediate_size} | vocab: {cfg.vocab_size}")
    print(f"Total params: {total_params/1e6:.2f}M | embed_tokens: {emb_params/1e6:.2f}M ({100*emb_params/total_params:.1f}%)")

    emb_row_norms = torch.linalg.norm(emb.float(), dim=1)
    print(
        f"embed_tokens row L2 norms: min={emb_row_norms.min():.4f} "
        f"p10={torch.quantile(emb_row_norms, 0.10):.4f} "
        f"median={torch.median(emb_row_norms):.4f} "
        f"max={emb_row_norms.max():.4f}"
    )

    report = {
        "model": args.model,
        "total_params": total_params,
        "embed_params": emb_params,
        "layers": [],
    }

    print(f"\n{'Layer':<6} {'Q r95%':>8} {'K r95%':>8} {'V r95%':>8} {'O r95%':>8} {'Gate r95%':>10} {'Up r95%':>10} {'Down r95%':>10} {'MinHead||O||':>13}")
    for l in range(n_layers):
        layer = model.model.layers[l]
        attn = layer.self_attn
        mlp = layer.mlp

        q_s = svd_energy_ranks(attn.q_proj.weight.data)
        k_s = svd_energy_ranks(attn.k_proj.weight.data)
        v_s = svd_energy_ranks(attn.v_proj.weight.data)
        o_s = svd_energy_ranks(attn.o_proj.weight.data)
        g_s = svd_energy_ranks(mlp.gate_proj.weight.data)
        u_s = svd_energy_ranks(mlp.up_proj.weight.data)
        d_s = svd_energy_ranks(mlp.down_proj.weight.data)

        # Per-head Frobenius norm in o_proj ([d_model, n_heads * head_dim])
        o_w = attn.o_proj.weight.data.float().view(cfg.hidden_size, n_heads, head_dim)
        head_norms = [float(torch.linalg.norm(o_w[:, h, :]).item()) for h in range(n_heads)]
        min_hn = min(head_norms)
        min_h = head_norms.index(min_hn)

        print(
            f"L{l:02d}    "
            f"{100*q_s['r95_ratio']:7.1f}% "
            f"{100*k_s['r95_ratio']:7.1f}% "
            f"{100*v_s['r95_ratio']:7.1f}% "
            f"{100*o_s['r95_ratio']:7.1f}% "
            f"{100*g_s['r95_ratio']:9.1f}% "
            f"{100*u_s['r95_ratio']:9.1f}% "
            f"{100*d_s['r95_ratio']:9.1f}% "
            f"  H{min_h:02d}={min_hn:.3f}"
        )

        report["layers"].append(
            {
                "layer": l,
                "q": q_s,
                "k": k_s,
                "v": v_s,
                "o": o_s,
                "gate": g_s,
                "up": u_s,
                "down": d_s,
                "o_head_norms": head_norms,
            }
        )

    if args.out:
        with open(args.out, "w") as f:
            json.dump(report, f, indent=2)
        print(f"\nSaved tensor disassembly -> {args.out}")


if __name__ == "__main__":
    main()
