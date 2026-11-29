#!/usr/bin/env python3
"""Tool 1: Logit Lens / Residual-Stream Single-Stepper.

Projects the residual stream h_l after every transformer block straight through
model.model.norm + lm_head to show the exact layer-by-layer token belief trajectory
when resolving unseen polyglot API calls into OmniScript SSA LLVM-IR intrinsics.
"""

import argparse
import json
import torch
import torch.nn.functional as F
from transformers import AutoModelForCausalLM, AutoTokenizer
from probes import ZERO_SHOT_PROBES, format_chatml


@torch.no_grad()
def trace_logit_lens(model, tok, probe, device):
    full_text = format_chatml(probe["prompt"], probe["decision_prefix"])
    inp = tok(full_text, return_tensors="pt").to(device)

    out = model(**inp, output_hidden_states=True, use_cache=False)
    # hidden_states: tuple of (L+1) tensors [1, seq, d_model] (embed + each layer)
    hidden_states = out.hidden_states

    tgt_ids = tok.encode(probe["target_token"], add_special_tokens=False)
    alt_ids = tok.encode(probe["alt_token"], add_special_tokens=False)
    tgt_id = tgt_ids[0]
    alt_id = alt_ids[0]

    rows = []
    norm = model.model.norm
    lm_head = model.lm_head

    for layer_idx, h in enumerate(hidden_states):
        last_h = h[:, -1:, :]  # [1, 1, d_model]
        normed = norm(last_h)
        logits = lm_head(normed)[0, 0].float()
        probs = F.softmax(logits, dim=-1)
        top5 = torch.topk(probs, k=5)
        top5_list = [
            (tok.decode([int(tid)]), float(p))
            for tid, p in zip(top5.indices.tolist(), top5.values.tolist())
        ]
        p_tgt = float(probs[tgt_id])
        p_alt = float(probs[alt_id])
        margin = float(logits[tgt_id] - logits[alt_id])
        label = "EMB" if layer_idx == 0 else f"L{layer_idx - 1:02d}"
        rows.append(
            {
                "layer": label,
                "p_target": p_tgt,
                "p_alt": p_alt,
                "logit_margin": margin,
                "top5": top5_list,
            }
        )
    return {
        "probe": probe["name"],
        "target_token": probe["target_token"],
        "alt_token": probe["alt_token"],
        "layers": rows,
    }


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--model", required=True, help="HF model directory")
    ap.add_argument("--probe", default="all", help="Probe name or 'all'")
    ap.add_argument("--out", default="", help="Optional JSON output path")
    args = ap.parse_args()

    device = "cuda:0" if torch.cuda.is_available() else "cpu"
    tok = AutoTokenizer.from_pretrained(args.model, trust_remote_code=True)
    model = AutoModelForCausalLM.from_pretrained(
        args.model, dtype=torch.bfloat16, trust_remote_code=True
    ).to(device)
    model.eval()

    selected = (
        ZERO_SHOT_PROBES
        if args.probe == "all"
        else [p for p in ZERO_SHOT_PROBES if p["name"] == args.probe]
    )
    results = []
    for probe in selected:
        res = trace_logit_lens(model, tok, probe, device)
        results.append(res)
        print(f"\n=== LOGIT LENS: {res['probe']} (target={res['target_token']!r} vs alt={res['alt_token']!r}) ===")
        print(f"{'Layer':<6} {'P(tgt)':>8} {'P(alt)':>8} {'Margin':>8}  Top-3 Predictions")
        for r in res["layers"]:
            top3 = "  ".join(f"{t!r}:{p:.2f}" for t, p in r["top5"][:3])
            print(f"{r['layer']:<6} {r['p_target']:8.4f} {r['p_alt']:8.4f} {r['logit_margin']:+8.2f}  {top3}")

    if args.out:
        with open(args.out, "w") as f:
            json.dump(results, f, indent=2)
        print(f"\nSaved logit lens report -> {args.out}")


if __name__ == "__main__":
    main()
