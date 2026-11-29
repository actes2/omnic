# OmniScript Compiler Inference Models (`models/`)

This directory houses the local distilled language models utilized by OmniScript's in-process neural compiler engine ([`crates/omni_engine`](../crates/omni_engine)).

---

## 1. Model Overview: `omni-coder.gguf`

- **Filename**: `omni-coder.gguf`
- **Format**: GGUF v3 (Quantized weights optimized for in-process pure-Rust AVX2/NEON inference in [`gguf_native.rs`](../crates/omni_engine/src/gguf_native.rs)).
- **Footprint**: ~292 MiB (`305,761,664` bytes — **69.0% smaller** than the original 941 MiB 1.5B baseline).
- **SHA-256**: `cb718241f0755d247d665612b8d35c6fc8004278477e9d5c8f8fe276cbb76727`
- **Base Architecture**: `490.8M` parameter surgically pruned & KD-distilled Qwen2.5-Coder derivative (`20` layers, `d_model=1536`, `d_ff=3584`, `vocab=32,768` BPE-closed).
- **Quantization Level**: Imatrix-calibrated `Q4_K_M` (`4.97 BPW` mixed `Q4_K` + `Q6_K` on `ffn_down`/`attn_v`).
- **Research & Benchmarks**: See [`RESEARCH_NOTES.md`](./RESEARCH_NOTES.md) and [`scripts/model_re/`](../scripts/model_re/).

---

## 2. Compiler Function & Execution Flow

OmniScript uses a **dual-tier lowering pipeline**:
1. **Deterministic SSA Lowering**: All clear-syntax AST constructs (Rust structs, enums, Go walrus declarations, channel operations, control flow, devirtualized methods) are compiled directly to LLVM IR deterministically without AI involvement.
2. **Interpretive Neural Lowering (The In-Process Student Engine)**:
   - When encountering ambiguous polyglot idioms (e.g., dynamic duck-typing, complex polyglot operator combinations, un-annotated closures across foreign ABI boundaries), the compiler encapsulates the AST subgraph and live symbol table into an **SSA Context Envelope** (`<omni_ir_task>`).
   - The envelope is passed in-memory to `omni-coder.gguf` via Candle.
   - The model generates candidate LLVM IR basic blocks adhering to target ABI constraints.
   - The synthesized IR is immediately validated against an in-memory Clang/LLVM verification harness (`omni_verify`). If Clang detects diagnostic errors, the compiler triggers an automated self-repair loop feeding compiler error messages back to the model.

```mermaid
flowchart TD
    AST["Polyglot AST (Ambiguous Idiom)"] --> ENV["SSA Context Envelope (<omni_ir_task>)"]
    ENV --> MODEL["omni-coder.gguf (In-Process Candle Engine)"]
    MODEL --> IR["Synthesized LLVM IR Block"]
    IR --> CLANG{"Clang / LLVM Verifier (omni_verify)"}
    CLANG -- "Valid Bitcode" --> MERGE["Merge into LLVM Translation Unit"]
    CLANG -- "Syntax/SSA Error" --> REPAIR["Clang Diagnostic Feedback Loop (Attempt 1)"]
    REPAIR --> MODEL
```

---

## 3. Placement & Download

### Direct Download from Release v0.5.0
To download the compiled model weights into the `models/` directory:
```bash
mkdir -p models
curl -L -o models/omni-coder.gguf https://github.com/actes2/omnic/releases/download/v0.5.0/omni-coder.gguf
```

You can customize the model directory path via the environment variable:
```bash
export OMNI_MODEL_DIR="/path/to/custom/models"
```

To upload model weights over the local network to a headless build server, use the included helper script:
```bash
python3 scripts/upload_server.py
# In another terminal:
curl -T omni-coder.gguf http://<HOST_IP>:8080/upload
```

