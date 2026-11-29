# OmniScript Neural Mid-Layer (`omni-coder.gguf`) — Compression & Distillation Research Notes

The following research synopsis is provided by my agent in us tackling the paradigm of speed, model size and end-to-end testing. 

Starting off with: `Qwen2.5-Coder-1.5B` we've managed to 


_____
> **Target**: In-process Layer-4 SSA LLVM-IR synthesis model (`crates/omni_engine/src/gguf_native.rs`) running on CPU AVX2 (`Q4_K_M` / `Q6_K`) without external inference servers.
> **Hard Gate**: Must pass **102 / 102** workspace tests (`test_hardening_matrix` including `polyglot_lombok_sdl2_nexus.omni`, `test_polyglot_matrix` 10/10, `test_in_the_wild_matrix` 4/4, `test_self_hosting_bootstrap`, `omni_engine --lib`, `omni_verify --lib`) **and** zero-shot unseen foreign calls (`BufferedReader.readLine()`, `Console.ReadLine()` on `--platform pico2w`).

---

## 1. Anatomical Activation Profile of `Qwen2.5-Coder-1.5B` (`omni_qwen_1.5b/merged`)

Profiled on RTX 3090 across **134,168 OmniScript IR tokens** (synthetic `<omni_ir_task>` prompts + completions) vs. **9,152 English prose tokens** (`neuron_profile_1.5b.pt` on `jupiter`):

- **Base geometry**: `28` layers, `d_model = 1536`, `d_ff = 8960`, `vocab = 151,936` (`1543.71M` params; `941 MiB` as `Q4_K_M`).
- **Four Distinct Functional Zones**:
  1. **Embedding & Vocabulary (`151,936 × 1536 = 233.4M` params, tied LM head)**:
     - Across all 6,000 OmniScript IR traces, only **`1,053 / 151,936` (`0.69%`)** unique tokens appear in prompts+completions, and only **`531 / 151,936` (`0.35%`)** appear in completions.
     - Vast majority of rows are CJK, Cyrillic, Arabic, emoji, and rare multilingual subwords never emitted in LLVM IR.
  2. **Early Natural-Language & Identifier Parsing (`L00–L05`)**:
     - `L00` has the highest Block Importance (`BI_code = 0.9618`) — must never be dropped.
     - `L01–L05` exhibit heavy English/prose specialization (`L05`: `2,180 / 8,960` prose-only neurons).
     - **Critical Emergent Role**: These layers parse unseen English API identifiers (e.g., `RandomNumberGenerator.GetInt32`, `BufferedReader.readLine`, `Serial.readString`) into semantic concepts before routing them to `<platform_abi>` intrinsics. Over-pruning `L01–L05` with a code-only score destroys zero-shot polyglot generalization.
  3. **Middle Identity Highway (`L09–L16`)**:
     - Lowest Block Importance (`BI_code = 0.0629 – 0.0815`), acting largely as residual pass-through.
     - Four lowest-importance layers: **`L15 (0.0629)`**, **`L13 (0.0686)`**, **`L12 (0.0700)`**, **`L16 (0.0706)`**.
  4. **Late Code Synthesis Circuit (`L17–L27`)**:
     - `BI_code / BI_prose` spikes monotonically: `2.02x (L20) → 3.09x (L25) → 3.59x (L26)`.
     - `L27` contains `3,260 / 8,960` code-only neurons. Keep `L17–L27` depth-intact.

---

## 2. Approaches Tested & Rejected (Do Not Repeat)

| Experiment | Geometry / Change | Result | Root Cause |
| :--- | :--- | :--- | :--- |
| **`Qwen2.5-Coder-0.5B` SFT + ORPO** | `24L, d_model=896, d_ff=4864` (`380 MiB`, `4.6s`) | **FAILED** (`RandomNumberGenerator.GetInt32(5, 6)` hallucinated `@__omni_fn_bump`) | Below Pareto reasoning floor for complex multi-import polyglot synthesis. |
| **Static `<platform_abi>` moved to System Prompt** | Cached intrinsics in `DEFAULT_IR_SYSTEM_PROMPT` (`1.5B v2`) | **FAILED** (`polyglot_lombok_sdl2_nexus.omni` emitted `@__omni_random_int(7, 8)`) | Long 9-import prompts lose local attention to 2-arg `@__omni_random_range(i64, i64)` unless `<platform_abi>` sits directly above `<intent>`. |
| **Pass-1 Pruned `931.8M` + LoRA `r=32` SFT/ORPO** | `24L, d_ff=5120`, uniform `0.85/0.15` score, LoRA `r=32` (`2.38%` trainable) | **FAILED** (`RandomNumberGenerator` → `@__omni_os_tcp_connect`; `BufferedReader` dropped `(i8* null)`) | (1) Uniform `0.85/0.15` over-pruned `L01–L05` NL semantic bridges; (2) LoRA `r=32` couldn't re-calibrate full-rank residual/FFN scaling after simultaneous 4-layer + 43% FFN shock; (3) hard-label CE lacked teacher dark knowledge. |

---

## 3. Winning Architecture: Zone-Aware Surgical Prune + Full-Parameter Logit KD (`931.8M`, `588 MiB`)

### Structural Surgery
- **Source**: `omni_qwen_1.5b/merged` (`1543.71M`, `bf16`).
- **Depth pruning**: Drop `{12, 13, 15, 16}` → **`24` layers** (`config.num_hidden_layers = 24`, slice `config.layer_types` to match `kept_indices`).
- **FFN width pruning**: `8960 → 5120` (**256-aligned** so every projection stays native `Q4_K` / `Q6_K` with zero `Q5_0`/`Q8_0` fallback in `gguf_native.rs`).
- **Zone-Aware Blended Neuron Score**:
  - `L00–L05`: `0.50 * norm(S_code) + 0.50 * norm(S_prose)` (protects emergent NL → API concept links).
  - `L06–L27` (kept): `0.85 * norm(S_code) + 0.15 * norm(S_prose)` (retains code/SSA-IR circuits).
- **Resulting size**: `931.85M` params (**60.4%** of 1.5B).

### Full-Parameter Top-64 Teacher Logit Distillation (`kd_heal_pruned.py`)
- **Teacher**: Frozen `omni_qwen_1.5b/merged` (`bf16`, `3.09 GB`, already ORPO-aligned).
- **Student**: Full-parameter `931.85M` (`fp32` master weights + `autocast(bf16)` + `gradient_checkpointing_enable()`, `AdamW(lr=4e-5, betas=(0.9, 0.95), wd=0.01, fused=True)`), single RTX 3090 (`23.0 GB / 24.5 GB` VRAM, `3.42 s/step`).
- **Loss (`T = 2.0`, Top-64 sparse teacher logits)**:
  $$\mathcal{L} = 0.30 \cdot \text{KL}_{\text{all}} + 0.50 \cdot \text{KL}_{\text{comp}} + 0.20 \cdot \text{CE}_{\text{comp}}$$
  - `KL_all` across **both prompt and completion tokens** locks `<platform_abi>`, `<drilled_context>`, and English API identifier internal representations to the 1.5B teacher.
  - `KL_comp` transfers teacher dark knowledge & ORPO preferences on `<omni_ir>` synthesis tokens.
- **Convergence (2 epochs, 750 steps, eff_batch=16)**:
  - `loss`: `4.9161 → 0.0619`
  - `kl_all`: `7.6574 → 0.1177`
  - `kl_comp`: `4.5078 → 0.0261`
  - `ce_comp`: `1.8248 → 0.0677`
- **Quantization**: `convert_hf_to_gguf.py (f16)` → `llama-imatrix` (`imatrix_calib.txt`, 64 chunks) → `llama-quantize Q4_K_M` → **`588 MiB` (`5.24 BPW`)**.

---

## 4. Measured Benchmarks (Intel i7-1255U CPU, Pure-Rust AVX2 `gguf_native.rs`)

| Metric | Original `1.5B` | AVX2 Overhaul `1.5B` | **AVX2 + KD-Pruned `931.8M`** | Total Speedup |
| :--- | :---: | :---: | :---: | :---: |
| **GGUF Size (`Q4_K_M`)** | `941 MiB` | `941 MiB` | **`588 MiB`** | **-37.5%** |
| **Prefill Throughput** | ~30 tok/s | ~55 tok/s | **`91.1 – 93.5 tok/s`** | **~3.1x** |
| **Decode Throughput** | ~10 tok/s | ~18 tok/s | **`30.1 – 36.1 tok/s`** | **~3.3x** |
| **Single Synth (`BufferedReader.readLine()`)** | `25.96s` | `17.12s` | **`8.10s`** (`8.82s` full build) | **3.2x** |
| **Bare-Metal RP2350 (`Console.ReadLine()`)** | — | — | **`11.09s`** (`11.70s` `.uf2`) | 0 retries |
| **`test_hardening_matrix` (3/3)** | >130s | ~115s | **`66.76s`** | **~2.0x** |
| **Workspace Suite (`--workspace`)** | `102 / 102` | `102 / 102` | **`102 / 102` PASS** | **0 regressions** |

*(Fallback backup of the full 1.5B model is retained locally at `models/omni-coder-1.5b.gguf.bak`.)*

---

## 5. Next Optimization Phase: Physical Vocabulary Pruning (`151,936 → ~16K–24K`)

### Motivation
In the current `931.8M` model, **`token_embd.weight` (`151,936 × 1536`) accounts for `233.4M` parameters — 25.0% of the entire model!**
While `gguf_native.rs` already applies a runtime ASCII/IR row mask (`94,601 / 151,936` active rows during LM-head matmul), the dead rows still consume:
- ~150 MiB of disk / RAM / mmap footprint,
- ~60% of the LM-head matmul compute during every decode step (`94,601` rows vs. `~16,384` rows).

### Planned Design
1. **Token Retention Set (`V_keep`, target `16,384` or `24,576`, 256-aligned)**:
   - All **256 single-byte BPE fallback tokens** (guarantees 100% lossless round-trip encoding of any UTF-8 string literal, even arbitrary Unicode!).
   - All **special ChatML / Qwen2 control tokens** (`<|endoftext|>`, `<|im_start|>`, `<|im_end|>`, etc., remapped cleanly in `tokenizer.json` + `tokenizer_config.json` + GGUF metadata).
   - **100% of tokens** appearing in `synthetic_training_dataset.jsonl` (`1,053` tokens) and OmniScript repo/examples.
   - **Top-N pure-ASCII / code / English subword tokens** (prioritizing programming keywords, camelCase/snake_case identifier stems, LLVM IR syntax, and common English words so unseen polyglot API names remain single-token or 2-token without fragmentation).
2. **BPE Merge Table Pruning & Remapping**:
   - Filter `merges` in `tokenizer.json` to only merges where `(left, right, merged)` all reside in `V_keep`, preserving original merge priority order.
   - Slice `embed_tokens.weight` (and `lm_head.weight` if untied) to `V_keep`, update `config.vocab_size = len(V_keep)`, `bos_token_id`, `eos_token_id`.
3. **Verification**:
   - **Zero retraining required** if BPE merges remain consistent (optional 0.5-epoch KD polish if any tokenization boundary shifts on rare unseen identifiers).
   - Expected footprint: **`588 MiB → ~435–460 MiB`**, decode speed **`35 → 45+ tok/s`**, single-synth latency **`~6–7s`** on CPU AVX2.
   - Hard gate: must re-pass **102 / 102** workspace tests + unseen zero-shot foreign calls.

---

## 6. Mechanistic Disassembly & `V = 32,768` Experimental Results (`scripts/model_re/`)

Built a 5-tool non-abstracted model reverse-engineering & ablation lab under [`scripts/model_re/`](../scripts/model_re/) (`logit_lens.py`, `causal_trace.py`, `tensor_disasm.py`, `ablation_harness.py`, `prune_vocab.py`).

### Key Circuit Findings on `omni_qwen_1.5b_pruned_kd` (`24L, d_ff=5120`)
- **Logit Lens (`logit_lens.py`)**:
  - `BufferedReader.readLine()` resolves through `L17–L18` (`_builtin`) → `L19` (`GetString` / `.ReadString`) → `L20` (`stdin`) → `L22` (`input`).
  - `RandomNumberGenerator.GetInt32(5, 6)` resolves through `L16` (`andom`) → `L17–L18` (`Random` / `randint`) → `L22` (`random`).
- **Causal Head & MLP Patching (`causal_trace.py`, all 288 heads)**:
  - **Intent-Reader Cluster (`L16`)**: `L16.H11 (+19.8%)`, `L16.H09 (+14.8%)`, `L16.H05 (+12.8%)`.
  - **Intrinsic-Copy Cluster (`L18–L20`)**: `L19.H04 (+14.3%)`, `L20.H04 (+10.6%)`, `L18.H03 (+9.4%)`, `L18.H07 (+7.9%)`.
  - **Negative Mover / Suppression Head**: `L18.H05 (-7.9% / -4.1%)`.
  - **Final Semantic-to-IR MLPs (`L17–L23`)**: `L23.MLP (+26.1%)`, `L17.MLP (+21.0%)`, `L20.MLP (+17.2%)`, `L18.MLP (+16.5%)`, `L19.MLP (+10.9%)`, `L22.MLP (+8.6%)`.
  - **Dead-Head Audit**: `0 / 288` heads at `max|Δ| < 0.05` (`12 / 288` at `< 0.15`) — GQA 6:1 attention heads are densely utilized; head pruning is not a worthwhile lever.
- **Raw Tensor SVD Spectrum (`tensor_disasm.py`)**:
  - `FFN (Gate/Up/Down)`: `78–83%` 95%-energy rank (tightly packed).
  - `Attn Q / O`: `37–48%` 95%-energy rank.
  - `embed_tokens`: `233.37M` params (`25.0%` of total model).

### Physical Vocabulary Cut (`V = 94,508` Pure-ASCII, Zero Retraining — **LOCKED PASS**)
- **Exported**: `omni-coder-pruned-kd-v94k.gguf` (`843.64M` params, **`516 MiB`** `Q4_K_M`, **`-45.2%`** vs. original `941 MiB`, zero non-ASCII CJK/emoji rows).
- **Result**: **100% PASS** on `test_hardening_matrix` (3/3 in **`66.31s`**, including `magnum_opus_chimera.omni`, `polyglot_lombok_sdl2_nexus.omni`, `pratt_types_llm_expr.omni`), proving the `V=32,768` miss was strictly due to zero-retrain subword-boundary splitting and NOT a vocab-slicer or engine bug.

### Physical Vocabulary Cut (`V = 32,768`, Zero Retraining — Needs ~10-Min Polish)
- **Exported**: `omni-coder-pruned-kd-v32k.gguf` (`748.8M` params, **`440 MiB`** `Q4_K_M`, `-53.2%` vs. original `941 MiB`).
- **Speed**: `BufferedReader.readLine()` dropped to **`7.43s`** synth (`8.11s` full build, **`101.8 tok/s`** prefill, **`37.2 tok/s`** decode, `LM-head: 32,592/32,768`); `Console.ReadLine()` (`--platform pico2w`) passed cleanly (`38.4 KB` `.uf2`).
- **Hard-Gate Finding**: Failed 1 test (`examples/hardening/magnum_opus_chimera.omni`: `RandomNumberGenerator.GetInt32(7, 8)` emitted `@__omni_random_int(i64 7, i64 8)` instead of `@__omni_random_range(i64 7, i64 8)`) strictly because zero-retrain BPE pruning split rare identifier subwords (`GetInt32`, `Cryptography`, shifting system prompt from `57 → 62` tokens).
- **Next Optimization Lever**: 1-epoch (~10 min) KD/SFT polish on `omni_qwen_1.5b_pruned_kd_v32k` to adapt to the `V=32,768` subword boundaries and lock in **`440 MiB` + `7.43s`** at **102 / 102**.
- Active `models/omni-coder.gguf` is now the **verified `516 MiB` (`V = 94,508`)** build (`models/omni-coder-pruned-kd-v94k.gguf`).

---

## 7. Complete Pareto Compression Ladder & Empirical Zero-Shot Cliff

Iterative causal-bypass pruning + full-parameter Top-64 Teacher Logit KD mapped the exact compression frontier down to the megabyte:

| Rung | Geometry (`L, d_ff, V`) | Params | `Q4_K_M` Size | `test_hardening_matrix` | Single Synth (`i7-1255U`) | Decode | Unseen 0-Occ APIs | Status |
| :--- | :--- | :---: | :---: | :---: | :---: | :---: | :---: | :--- |
| **Baseline** | `28L, 8960, 152K` | `1543.7M` | `941 MiB` | `3/3` (>130s) | `25.96s` | ~10 tok/s | `PASS` | Original baseline |
| **AVX2 Only** | `28L, 8960, 152K` | `1543.7M` | `941 MiB` | `3/3` (~115s) | `17.12s` | ~18 tok/s | `PASS` | Kernel baseline |
| **Rung 0 (KD)** | `24L, 5120, 152K` | `931.8M` | `588 MiB` | `3/3` (`66.76s`) | `8.10s` | `36.1 tok/s` | `PASS` | `102/102 PASS` |
| **Rung 0b (ASCII)** | `24L, 5120, 94.5K` | `843.6M` | `516 MiB` | `3/3` (`66.31s`) | `~8.0s` | `~36 tok/s` | `PASS` | Zero-retrain `PASS` |
| **Rung 1 (V32K)** | `24L, 5120, 32.8K` | `748.8M` | `440 MiB` | `3/3` (`54.56s`) | `7.46s` | `40.2 tok/s` | `PASS` | `102/102 PASS` |
| **Rung 2 (Optimal)** | **`20L, 3584, 32.8K`** | **`490.8M`** | **`292 MiB`** | **`3/3` (`25.82s`)** | **`4.91s`** | **`53.4 tok/s`** | **`PASS` (All)** | **ACTIVE (`102/102 PASS`)** |
| **Rung 3 (Cliff)** | `16L, 2560, 32.8K` | `327.2M` | `198 MiB` | `3/3` (`18.92s`) | `3.37–3.53s` | `70.2 tok/s` | `3/4` (`Scanner.nextLine` → `@__omni_util_1`) | **Empirical zero-shot cliff** |

### Conclusion
- **Optimal Production Model (`models/omni-coder.gguf`)**: **Rung 2 (`omni-coder-490m-v32k-q4km.gguf`, `292 MiB`, `490.8M` params, `20L, d_model=1536, d_ff=3584, V=32,768`)**:
  - **-69.0% smaller** than original `941 MiB` (`90 MiB` smaller than `Qwen2.5-Coder-0.5B` while passing every complex polyglot test where `0.5B` failed).
  - **5.3x faster** single synthesis (`25.96s → 4.91s`, `158.5 tok/s` prefill, `53.4 tok/s` decode on laptop CPU).
  - **>5x faster** `test_hardening_matrix` (`>130s → 25.82s`), **102 / 102** workspace tests passing, **100%** zero-shot unseen APIs (`BufferedReader.readLine()`, `Scanner.nextLine()`, `--platform pico2w` `Console.ReadLine()`).
- **Rung 3 (`198 MiB`, `327.2M`)** empirically confirmed our predicted `~200 MiB / ~300M` emergent-semantics knee: it still passed `test_hardening_matrix` (`18.92s`), `BufferedReader.readLine()` (`3.53s`), `SecureRandom.nextInt(10)` (`3.37s`), and RP2350 `Console.ReadLine()` (`4.97s`), but began losing unseen zero-shot generalization on `Scanner.nextLine()`.


