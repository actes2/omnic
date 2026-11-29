//! Zero-Candle Native GGUF v3 Reader, AVX2/FMA Q4_K / Q6_K / Q8_0 / F16 / F32 Kernels,
//! Batched Prefill, Native GPT-2/Qwen2 BPE Tokenizer, and Qwen2.5 Transformer Inference Engine.
//!
//! Designed for:
//! - ~30 ms zero-copy `mmap` startup (vs ~1.3 s in Candle)
//! - Batched prefill (reads 941 MB weights ONCE across all prompt tokens)
//! - Runtime-dispatched AVX2+FMA SIMD kernels + `rayon` persistent thread pool
//! - Zero external ML runtime dependencies, ready for direct OmniScript / LLVM IR self-hosting.

use std::collections::HashMap;
use std::fs::File;
use std::path::Path;

use memmap2::Mmap;
use rayon::prelude::*;

use crate::EngineError;

// ---------------------------------------------------------------------------
// 1. IEEE-754 Half-Precision (f16 -> f32) Conversion
// ---------------------------------------------------------------------------

#[inline(always)]
pub fn f16_to_f32(h: u16) -> f32 {
    let sign = ((h >> 15) as u32) << 31;
    let exp = ((h >> 10) & 0x1F) as u32;
    let mant = (h & 0x03FF) as u32;
    if exp == 0 {
        if mant == 0 {
            return f32::from_bits(sign);
        }
        let mut m = mant;
        let mut e: i32 = -14;
        while (m & 0x0400) == 0 {
            m <<= 1;
            e -= 1;
        }
        m &= 0x03FF;
        let bits = sign | (((e + 127) as u32) << 23) | (m << 13);
        f32::from_bits(bits)
    } else if exp == 31 {
        let bits = sign | (0xFF << 23) | (mant << 13);
        f32::from_bits(bits)
    } else {
        let bits = sign | ((exp + 112) << 23) | (mant << 13);
        f32::from_bits(bits)
    }
}

// ---------------------------------------------------------------------------
// 2. GGUF v3 Binary Reader (Zero-Copy Backing: Mmap or Embedded &'static [u8])
// ---------------------------------------------------------------------------

pub enum GgufBacking {
    Mapped(Mmap),
    Static(&'static [u8]),
}

impl GgufBacking {
    #[inline(always)]
    pub fn as_bytes(&self) -> &[u8] {
        match self {
            GgufBacking::Mapped(m) => m.as_ref(),
            GgufBacking::Static(s) => s,
        }
    }
}

#[derive(Debug, Clone, Copy, PartialEq, Eq)]
#[repr(u32)]
pub enum GgmlType {
    F32 = 0,
    F16 = 1,
    Q5_0 = 6,
    Q8_0 = 8,
    Q4K = 12,
    Q6K = 14,
}

impl GgmlType {
    fn from_u32(v: u32) -> Result<Self, EngineError> {
        match v {
            0 => Ok(GgmlType::F32),
            1 => Ok(GgmlType::F16),
            6 => Ok(GgmlType::Q5_0),
            8 => Ok(GgmlType::Q8_0),
            12 => Ok(GgmlType::Q4K),
            14 => Ok(GgmlType::Q6K),
            other => Err(EngineError::InferenceFailed(format!(
                "Unsupported GGML quantization type {}",
                other
            ))),
        }
    }

    #[inline(always)]
    pub fn block_elems(self) -> usize {
        match self {
            GgmlType::F32 | GgmlType::F16 => 1,
            GgmlType::Q5_0 | GgmlType::Q8_0 => 32,
            GgmlType::Q4K | GgmlType::Q6K => 256,
        }
    }

    #[inline(always)]
    pub fn block_bytes(self) -> usize {
        match self {
            GgmlType::F32 => 4,
            GgmlType::F16 => 2,
            GgmlType::Q5_0 => 22,
            GgmlType::Q8_0 => 34,
            GgmlType::Q4K => 144,
            GgmlType::Q6K => 210,
        }
    }
}

#[derive(Debug, Clone)]
pub struct TensorInfo {
    pub dims: Vec<usize>,
    pub qtype: GgmlType,
    pub data_offset: usize,
}

#[derive(Debug, Clone)]
pub struct Qwen2Config {
    pub n_layers: usize,
    pub d_model: usize,
    pub d_ff: usize,
    pub n_heads: usize,
    pub n_kv_heads: usize,
    pub head_dim: usize,
    pub vocab_size: usize,
    pub rope_theta: f32,
    pub rms_eps: f32,
    pub eos_token_id: u32,
}

struct Cursor<'a> {
    buf: &'a [u8],
    pos: usize,
}

impl<'a> Cursor<'a> {
    fn new(buf: &'a [u8]) -> Self {
        Self { buf, pos: 0 }
    }
    fn read_u32(&mut self) -> Result<u32, EngineError> {
        if self.pos + 4 > self.buf.len() {
            return Err(EngineError::InferenceFailed("Unexpected EOF in GGUF".into()));
        }
        let v = u32::from_le_bytes(self.buf[self.pos..self.pos + 4].try_into().unwrap());
        self.pos += 4;
        Ok(v)
    }
    fn read_u64(&mut self) -> Result<u64, EngineError> {
        if self.pos + 8 > self.buf.len() {
            return Err(EngineError::InferenceFailed("Unexpected EOF in GGUF".into()));
        }
        let v = u64::from_le_bytes(self.buf[self.pos..self.pos + 8].try_into().unwrap());
        self.pos += 8;
        Ok(v)
    }
    fn read_f32(&mut self) -> Result<f32, EngineError> {
        Ok(f32::from_bits(self.read_u32()?))
    }
    fn read_string(&mut self) -> Result<String, EngineError> {
        let len = self.read_u64()? as usize;
        if self.pos + len > self.buf.len() {
            return Err(EngineError::InferenceFailed("GGUF string out of bounds".into()));
        }
        let s = String::from_utf8_lossy(&self.buf[self.pos..self.pos + len]).into_owned();
        self.pos += len;
        Ok(s)
    }
    fn skip(&mut self, n: usize) -> Result<(), EngineError> {
        if self.pos + n > self.buf.len() {
            return Err(EngineError::InferenceFailed("GGUF skip out of bounds".into()));
        }
        self.pos += n;
        Ok(())
    }
    fn skip_value(&mut self, vtype: u32) -> Result<(), EngineError> {
        match vtype {
            0 | 1 | 7 => self.skip(1),
            2 | 3 => self.skip(2),
            4 | 5 | 6 => self.skip(4),
            8 => {
                let len = self.read_u64()? as usize;
                self.skip(len)
            }
            9 => {
                let et = self.read_u32()?;
                let cnt = self.read_u64()? as usize;
                if et == 8 {
                    for _ in 0..cnt {
                        let len = self.read_u64()? as usize;
                        self.skip(len)?;
                    }
                    Ok(())
                } else {
                    let esz = match et {
                        0 | 1 | 7 => 1,
                        2 | 3 => 2,
                        4 | 5 | 6 => 4,
                        10 | 11 | 12 => 8,
                        _ => return Err(EngineError::InferenceFailed(format!("Unknown GGUF array elem type {}", et))),
                    };
                    self.skip(cnt * esz)
                }
            }
            10 | 11 | 12 => self.skip(8),
            other => Err(EngineError::InferenceFailed(format!("Unknown GGUF value type {}", other))),
        }
    }
}

// ---------------------------------------------------------------------------
// 3. Native GPT-2 / Qwen2 Byte-Level BPE Tokenizer (Loaded Straight From GGUF)
// ---------------------------------------------------------------------------

pub struct NativeBpeTokenizer {
    vocab: Vec<String>,
    token_to_id: HashMap<String, u32>,
    merges: HashMap<(String, String), usize>,
    byte_to_char: [char; 256],
    char_to_byte: HashMap<char, u8>,
    special_tokens: Vec<(String, u32)>,
}

impl NativeBpeTokenizer {
    pub fn new(vocab: Vec<String>, merge_lines: Vec<String>) -> Self {
        // Build GPT-2 reversible byte <-> unicode char bijection
        let mut bs: Vec<u8> = Vec::with_capacity(256);
        for b in b'!'..=b'~' {
            bs.push(b);
        }
        for b in 0xA1u8..=0xACu8 {
            bs.push(b);
        }
        for b in 0xAEu8..=0xFFu8 {
            bs.push(b);
        }
        let mut cs: Vec<u32> = bs.iter().map(|&b| b as u32).collect();
        let mut n = 0u32;
        for b in 0u8..=255u8 {
            if !bs.contains(&b) {
                bs.push(b);
                cs.push(256 + n);
                n += 1;
            }
        }
        let mut byte_to_char = ['\0'; 256];
        let mut char_to_byte = HashMap::with_capacity(256);
        for (&b, &c) in bs.iter().zip(cs.iter()) {
            let ch = char::from_u32(c).unwrap();
            byte_to_char[b as usize] = ch;
            char_to_byte.insert(ch, b);
        }

        let mut token_to_id = HashMap::with_capacity(vocab.len());
        let mut special_tokens = Vec::new();
        for (idx, tok) in vocab.iter().enumerate() {
            token_to_id.insert(tok.clone(), idx as u32);
            if tok.starts_with("<|") && tok.ends_with("|>") {
                special_tokens.push((tok.clone(), idx as u32));
            }
        }
        // Match longest special tokens first
        special_tokens.sort_by(|a, b| b.0.len().cmp(&a.0.len()));

        let mut merges = HashMap::with_capacity(merge_lines.len());
        for (rank, line) in merge_lines.into_iter().enumerate() {
            if let Some((a, b)) = line.split_once(' ') {
                merges.insert((a.to_string(), b.to_string()), rank);
            }
        }

        Self {
            vocab,
            token_to_id,
            merges,
            byte_to_char,
            char_to_byte,
            special_tokens,
        }
    }

    fn bpe_encode_piece(&self, piece: &str, out: &mut Vec<u32>) {
        if piece.is_empty() {
            return;
        }
        let mut word: Vec<String> = piece
            .as_bytes()
            .iter()
            .map(|&b| self.byte_to_char[b as usize].to_string())
            .collect();

        while word.len() > 1 {
            let mut best_rank = usize::MAX;
            let mut best_idx = None;
            for i in 0..word.len() - 1 {
                if let Some(&rank) = self.merges.get(&(word[i].clone(), word[i + 1].clone())) {
                    if rank < best_rank {
                        best_rank = rank;
                        best_idx = Some(i);
                    }
                }
            }
            match best_idx {
                Some(idx) => {
                    let merged = format!("{}{}", word[idx], word[idx + 1]);
                    word[idx] = merged;
                    word.remove(idx + 1);
                }
                None => break,
            }
        }

        for tok in word {
            if let Some(&id) = self.token_to_id.get(&tok) {
                out.push(id);
            }
        }
    }

    /// Split a non-special text segment into Qwen2/GPT-2-style pre-tokens (matching Qwen2 regex closely).
    fn pretokenize_and_encode(&self, text: &str, out: &mut Vec<u32>) {
        let bytes = text.as_bytes();
        let mut i = 0usize;
        while i < bytes.len() {
            // Newlines (with optional leading spaces grouped with newline like `\s*[\r\n]+`)
            if bytes[i] == b'\n' || bytes[i] == b'\r' {
                let start = i;
                while i < bytes.len() && (bytes[i] == b'\n' || bytes[i] == b'\r') {
                    i += 1;
                }
                self.bpe_encode_piece(&text[start..i], out);
                continue;
            }
            // Whitespace runs: if followed by non-space word/punct, attach the LAST space to that token
            if bytes[i] == b' ' || bytes[i] == b'\t' {
                let start = i;
                while i < bytes.len() && (bytes[i] == b' ' || bytes[i] == b'\t') {
                    i += 1;
                }
                if i < bytes.len() && bytes[i] != b'\n' && bytes[i] != b'\r' {
                    if i - start > 1 {
                        // Emit `start .. i-1` as whitespace run, leave 1 space for the next token
                        self.bpe_encode_piece(&text[start..i - 1], out);
                        i -= 1;
                    } else {
                        i = start;
                    }
                } else {
                    self.bpe_encode_piece(&text[start..i], out);
                    continue;
                }
            }
            let start = i;
            if bytes[i] == b' ' || bytes[i] == b'\t' {
                i += 1;
            }
            if i < bytes.len() && (bytes[i].is_ascii_alphabetic() || bytes[i] == b'_') {
                while i < bytes.len() && (bytes[i].is_ascii_alphabetic() || bytes[i] == b'_') {
                    i += 1;
                }
            } else if i < bytes.len() && bytes[i].is_ascii_digit() {
                i += 1;
            } else if i < bytes.len() && bytes[i] >= 0x80 {
                let ch_len = text[i..].chars().next().map(|c| c.len_utf8()).unwrap_or(1);
                i += ch_len;
            } else if i < bytes.len() {
                while i < bytes.len()
                    && !bytes[i].is_ascii_alphanumeric()
                    && bytes[i] != b'_'
                    && bytes[i] != b' '
                    && bytes[i] != b'\t'
                    && bytes[i] != b'\n'
                    && bytes[i] != b'\r'
                    && bytes[i] < 0x80
                {
                    i += 1;
                }
            }
            self.bpe_encode_piece(&text[start..i], out);
        }
    }

    pub fn encode(&self, text: &str) -> Vec<u32> {
        let mut out = Vec::new();
        let mut pos = 0usize;
        while pos < text.len() {
            let mut matched_special = None;
            for (st, id) in &self.special_tokens {
                if text[pos..].starts_with(st.as_str()) {
                    matched_special = Some((st.len(), *id));
                    break;
                }
            }
            if let Some((len, id)) = matched_special {
                out.push(id);
                pos += len;
                continue;
            }
            // Find next potential `<|` special token
            let next_sp = text[pos..]
                .find("<|")
                .map(|rel| pos + rel)
                .filter(|&p| p > pos)
                .unwrap_or(text.len());
            self.pretokenize_and_encode(&text[pos..next_sp], &mut out);
            pos = next_sp;
        }
        out
    }

    pub fn token_id(&self, tok: &str) -> Option<u32> {
        self.token_to_id.get(tok).copied()
    }

    pub fn decode(&self, ids: &[u32]) -> String {
        let mut raw_bytes = Vec::new();
        for &id in ids {
            if let Some(tok) = self.vocab.get(id as usize) {
                if tok.starts_with("<|") && tok.ends_with("|>") {
                    continue;
                }
                for ch in tok.chars() {
                    if let Some(&b) = self.char_to_byte.get(&ch) {
                        raw_bytes.push(b);
                    } else {
                        let mut tmp = [0u8; 4];
                        raw_bytes.extend_from_slice(ch.encode_utf8(&mut tmp).as_bytes());
                    }
                }
            }
        }
        String::from_utf8_lossy(&raw_bytes).into_owned()
    }
}

// ---------------------------------------------------------------------------
// 4. Fused Quantized & AVX2/FMA SIMD Kernels (Q4_K, Q6_K, Q8_0, F16, F32)
// ---------------------------------------------------------------------------

#[inline(always)]
fn get_scale_min_k4(j: usize, q: &[u8]) -> (u8, u8) {
    if j < 4 {
        (q[j] & 63, q[j + 4] & 63)
    } else {
        let d = (q[j + 4] & 0x0F) | ((q[j - 4] >> 6) << 4);
        let m = (q[j + 4] >> 4) | ((q[j] >> 6) << 4);
        (d, m)
    }
}

#[cfg(target_arch = "x86_64")]
#[target_feature(enable = "avx2,fma")]
unsafe fn hsum256_ps(v: std::arch::x86_64::__m256) -> f32 {
    use std::arch::x86_64::*;
    let hi = _mm256_extractf128_ps(v, 1);
    let lo = _mm256_castps256_ps128(v);
    let s1 = _mm_add_ps(lo, hi);
    let shuf = _mm_movehdup_ps(s1);
    let s2 = _mm_add_ps(s1, shuf);
    let shuf2 = _mm_movehl_ps(shuf, s2);
    let s3 = _mm_add_ss(s2, shuf2);
    _mm_cvtss_f32(s3)
}

#[cfg(target_arch = "x86_64")]
#[target_feature(enable = "avx2,fma")]
unsafe fn dot_f32_avx2(a: &[f32], b: &[f32]) -> f32 {
    use std::arch::x86_64::*;
    let n = a.len();
    let ap = a.as_ptr();
    let bp = b.as_ptr();
    let mut acc0 = _mm256_setzero_ps();
    let mut acc1 = _mm256_setzero_ps();
    let mut acc2 = _mm256_setzero_ps();
    let mut acc3 = _mm256_setzero_ps();
    let mut i = 0usize;
    while i + 32 <= n {
        acc0 = _mm256_fmadd_ps(_mm256_loadu_ps(ap.add(i)), _mm256_loadu_ps(bp.add(i)), acc0);
        acc1 = _mm256_fmadd_ps(_mm256_loadu_ps(ap.add(i + 8)), _mm256_loadu_ps(bp.add(i + 8)), acc1);
        acc2 = _mm256_fmadd_ps(_mm256_loadu_ps(ap.add(i + 16)), _mm256_loadu_ps(bp.add(i + 16)), acc2);
        acc3 = _mm256_fmadd_ps(_mm256_loadu_ps(ap.add(i + 24)), _mm256_loadu_ps(bp.add(i + 24)), acc3);
        i += 32;
    }
    let mut sum = hsum256_ps(_mm256_add_ps(_mm256_add_ps(acc0, acc1), _mm256_add_ps(acc2, acc3)));
    while i < n {
        sum += *ap.add(i) * *bp.add(i);
        i += 1;
    }
    sum
}

#[inline(always)]
fn dot_f32_slices(a: &[f32], b: &[f32], use_avx2: bool) -> f32 {
    #[cfg(target_arch = "x86_64")]
    if use_avx2 {
        return unsafe { dot_f32_avx2(a, b) };
    }
    let mut s = 0.0f32;
    for i in 0..a.len() {
        s += a[i] * b[i];
    }
    s
}

#[cfg(target_arch = "x86_64")]
#[target_feature(enable = "avx2,fma")]
#[allow(dead_code)]
unsafe fn dot4_f32_avx2(w: &[f32], x0: &[f32], x1: &[f32], x2: &[f32], x3: &[f32]) -> (f32, f32, f32, f32) {
    use std::arch::x86_64::*;
    let n = w.len();
    let wp = w.as_ptr();
    let p0 = x0.as_ptr();
    let p1 = x1.as_ptr();
    let p2 = x2.as_ptr();
    let p3 = x3.as_ptr();
    let mut a0 = _mm256_setzero_ps();
    let mut a1 = _mm256_setzero_ps();
    let mut a2 = _mm256_setzero_ps();
    let mut a3 = _mm256_setzero_ps();
    let mut b0 = _mm256_setzero_ps();
    let mut b1 = _mm256_setzero_ps();
    let mut b2 = _mm256_setzero_ps();
    let mut b3 = _mm256_setzero_ps();
    let mut i = 0usize;
    while i + 16 <= n {
        let vw0 = _mm256_loadu_ps(wp.add(i));
        let vw1 = _mm256_loadu_ps(wp.add(i + 8));
        a0 = _mm256_fmadd_ps(vw0, _mm256_loadu_ps(p0.add(i)), a0);
        b0 = _mm256_fmadd_ps(vw1, _mm256_loadu_ps(p0.add(i + 8)), b0);
        a1 = _mm256_fmadd_ps(vw0, _mm256_loadu_ps(p1.add(i)), a1);
        b1 = _mm256_fmadd_ps(vw1, _mm256_loadu_ps(p1.add(i + 8)), b1);
        a2 = _mm256_fmadd_ps(vw0, _mm256_loadu_ps(p2.add(i)), a2);
        b2 = _mm256_fmadd_ps(vw1, _mm256_loadu_ps(p2.add(i + 8)), b2);
        a3 = _mm256_fmadd_ps(vw0, _mm256_loadu_ps(p3.add(i)), a3);
        b3 = _mm256_fmadd_ps(vw1, _mm256_loadu_ps(p3.add(i + 8)), b3);
        i += 16;
    }
    let mut s0 = hsum256_ps(_mm256_add_ps(a0, b0));
    let mut s1 = hsum256_ps(_mm256_add_ps(a1, b1));
    let mut s2 = hsum256_ps(_mm256_add_ps(a2, b2));
    let mut s3 = hsum256_ps(_mm256_add_ps(a3, b3));
    while i < n {
        let wv = *wp.add(i);
        s0 += wv * *p0.add(i);
        s1 += wv * *p1.add(i);
        s2 += wv * *p2.add(i);
        s3 += wv * *p3.add(i);
        i += 1;
    }
    (s0, s1, s2, s3)
}

#[cfg(target_arch = "x86_64")]
#[target_feature(enable = "avx2,fma")]
unsafe fn dot_q4_k_avx2(row_bytes: &[u8], x: &[f32]) -> f32 {
    use std::arch::x86_64::*;
    let nb = x.len() / 256;
    let mask_lo = _mm256_set1_epi32(0x0F);
    let mut total_vec = _mm256_setzero_ps();
    let xp = x.as_ptr();
    let rp = row_bytes.as_ptr();

    for b in 0..nb {
        let blk = rp.add(b * 144);
        let d = f16_to_f32(u16::from_le_bytes([*blk, *blk.add(1)]));
        let dmin = f16_to_f32(u16::from_le_bytes([*blk.add(2), *blk.add(3)]));
        let scales = std::slice::from_raw_parts(blk.add(4), 12);
        let qs = blk.add(16);
        let xb = xp.add(b * 256);

        let mut is = 0usize;
        for chunk in 0..4 {
            let (sc1, m1) = get_scale_min_k4(is, scales);
            let (sc2, m2) = get_scale_min_k4(is + 1, scales);
            is += 2;

            let vd1 = _mm256_set1_ps(d * (sc1 as f32));
            let vmin1 = _mm256_set1_ps(-dmin * (m1 as f32));
            let vd2 = _mm256_set1_ps(d * (sc2 as f32));
            let vmin2 = _mm256_set1_ps(-dmin * (m2 as f32));

            let q_ptr = qs.add(chunk * 32);
            let x1_ptr = xb.add(chunk * 64);
            let x2_ptr = xb.add(chunk * 64 + 32);

            let mut acc_q1 = _mm256_setzero_ps();
            let mut acc_x1 = _mm256_setzero_ps();
            let mut acc_q2 = _mm256_setzero_ps();
            let mut acc_x2 = _mm256_setzero_ps();

            for k in 0..4 {
                let q8 = _mm_loadl_epi64(q_ptr.add(k * 8) as *const __m128i);
                let q32 = _mm256_cvtepu8_epi32(q8);
                let lo_f = _mm256_cvtepi32_ps(_mm256_and_si256(q32, mask_lo));
                let hi_f = _mm256_cvtepi32_ps(_mm256_srli_epi32(q32, 4));

                let vx1 = _mm256_loadu_ps(x1_ptr.add(k * 8));
                let vx2 = _mm256_loadu_ps(x2_ptr.add(k * 8));

                acc_q1 = _mm256_fmadd_ps(lo_f, vx1, acc_q1);
                acc_x1 = _mm256_add_ps(acc_x1, vx1);
                acc_q2 = _mm256_fmadd_ps(hi_f, vx2, acc_q2);
                acc_x2 = _mm256_add_ps(acc_x2, vx2);
            }

            // Accumulate in vector space — ZERO horizontal shuffles inside the loop!
            total_vec = _mm256_fmadd_ps(vd1, acc_q1, total_vec);
            total_vec = _mm256_fmadd_ps(vmin1, acc_x1, total_vec);
            total_vec = _mm256_fmadd_ps(vd2, acc_q2, total_vec);
            total_vec = _mm256_fmadd_ps(vmin2, acc_x2, total_vec);
        }
    }
    hsum256_ps(total_vec)
}

#[inline(always)]
fn dot_q4_k(row_bytes: &[u8], x: &[f32], use_avx2: bool) -> f32 {
    #[cfg(target_arch = "x86_64")]
    if use_avx2 {
        return unsafe { dot_q4_k_avx2(row_bytes, x) };
    }
    let nb = x.len() / 256;
    let mut total = 0.0f32;
    for b in 0..nb {
        let blk = &row_bytes[b * 144..(b + 1) * 144];
        let d = f16_to_f32(u16::from_le_bytes([blk[0], blk[1]]));
        let dmin = f16_to_f32(u16::from_le_bytes([blk[2], blk[3]]));
        let scales = &blk[4..16];
        let qs = &blk[16..144];
        let xb = &x[b * 256..(b + 1) * 256];

        let mut is = 0usize;
        for chunk in 0..4 {
            let (sc1, m1) = get_scale_min_k4(is, scales);
            let (sc2, m2) = get_scale_min_k4(is + 1, scales);
            is += 2;
            let d1 = d * (sc1 as f32);
            let min1 = dmin * (m1 as f32);
            let d2 = d * (sc2 as f32);
            let min2 = dmin * (m2 as f32);
            let q_off = chunk * 32;
            let x_off = chunk * 64;

            let mut sum_q1 = 0.0f32;
            let mut sum_x1 = 0.0f32;
            let mut sum_q2 = 0.0f32;
            let mut sum_x2 = 0.0f32;
            for l in 0..32 {
                let qv = qs[q_off + l];
                let x1 = xb[x_off + l];
                let x2 = xb[x_off + 32 + l];
                sum_q1 += ((qv & 0x0F) as f32) * x1;
                sum_x1 += x1;
                sum_q2 += ((qv >> 4) as f32) * x2;
                sum_x2 += x2;
            }
            total += d1 * sum_q1 - min1 * sum_x1 + d2 * sum_q2 - min2 * sum_x2;
        }
    }
    total
}

#[cfg(target_arch = "x86_64")]
#[target_feature(enable = "avx2,fma")]
unsafe fn dot_q6_k_avx2(row_bytes: &[u8], x: &[f32]) -> f32 {
    use std::arch::x86_64::*;
    let nb = x.len() / 256;
    let mask_lo4 = _mm256_set1_epi32(0x0F);
    let mask_2b = _mm256_set1_epi32(0x03);
    let bias32 = _mm256_set1_epi32(32);
    let mut total = 0.0f32;
    let xp = x.as_ptr();
    let rp = row_bytes.as_ptr();

    for b in 0..nb {
        let blk = rp.add(b * 210);
        let ql = blk;
        let qh = blk.add(128);
        let sc = std::slice::from_raw_parts(blk.add(192), 16);
        let d = f16_to_f32(u16::from_le_bytes([*blk.add(208), *blk.add(209)]));
        let xb = xp.add(b * 256);

        let mut blk_sum = 0.0f32;
        for n in 0..2 {
            let ql_n = ql.add(n * 64);
            let qh_n = qh.add(n * 32);
            let sc_n = &sc[n * 8..(n + 1) * 8];
            let x_n = xb.add(n * 128);

            // Process 2 sub-groups of 16 (is = 0, 1), each in 2 vectors of 8
            for is in 0..2 {
                let s0 = _mm256_set1_ps((sc_n[is] as i8) as f32);
                let s2 = _mm256_set1_ps((sc_n[is + 2] as i8) as f32);
                let s4 = _mm256_set1_ps((sc_n[is + 4] as i8) as f32);
                let s6 = _mm256_set1_ps((sc_n[is + 6] as i8) as f32);

                let mut acc = _mm256_setzero_ps();
                for half8 in 0..2 {
                    let l = is * 16 + half8 * 8;
                    let vql_a = _mm256_cvtepu8_epi32(_mm_loadl_epi64(ql_n.add(l) as *const __m128i));
                    let vql_b = _mm256_cvtepu8_epi32(_mm_loadl_epi64(ql_n.add(l + 32) as *const __m128i));
                    let vqh = _mm256_cvtepu8_epi32(_mm_loadl_epi64(qh_n.add(l) as *const __m128i));

                    let q1 = _mm256_cvtepi32_ps(_mm256_sub_epi32(
                        _mm256_or_si256(_mm256_and_si256(vql_a, mask_lo4), _mm256_slli_epi32(_mm256_and_si256(vqh, mask_2b), 4)),
                        bias32,
                    ));
                    let q2 = _mm256_cvtepi32_ps(_mm256_sub_epi32(
                        _mm256_or_si256(_mm256_and_si256(vql_b, mask_lo4), _mm256_slli_epi32(_mm256_and_si256(_mm256_srli_epi32(vqh, 2), mask_2b), 4)),
                        bias32,
                    ));
                    let q3 = _mm256_cvtepi32_ps(_mm256_sub_epi32(
                        _mm256_or_si256(_mm256_srli_epi32(vql_a, 4), _mm256_slli_epi32(_mm256_and_si256(_mm256_srli_epi32(vqh, 4), mask_2b), 4)),
                        bias32,
                    ));
                    let q4 = _mm256_cvtepi32_ps(_mm256_sub_epi32(
                        _mm256_or_si256(_mm256_srli_epi32(vql_b, 4), _mm256_slli_epi32(_mm256_and_si256(_mm256_srli_epi32(vqh, 6), mask_2b), 4)),
                        bias32,
                    ));

                    acc = _mm256_fmadd_ps(_mm256_mul_ps(s0, q1), _mm256_loadu_ps(x_n.add(l)), acc);
                    acc = _mm256_fmadd_ps(_mm256_mul_ps(s2, q2), _mm256_loadu_ps(x_n.add(l + 32)), acc);
                    acc = _mm256_fmadd_ps(_mm256_mul_ps(s4, q3), _mm256_loadu_ps(x_n.add(l + 64)), acc);
                    acc = _mm256_fmadd_ps(_mm256_mul_ps(s6, q4), _mm256_loadu_ps(x_n.add(l + 96)), acc);
                }
                blk_sum += hsum256_ps(acc);
            }
        }
        total += d * blk_sum;
    }
    total
}

#[inline(always)]
fn dot_q6_k(row_bytes: &[u8], x: &[f32], use_avx2: bool) -> f32 {
    #[cfg(target_arch = "x86_64")]
    if use_avx2 {
        return unsafe { dot_q6_k_avx2(row_bytes, x) };
    }
    let nb = x.len() / 256;
    let mut total = 0.0f32;
    for b in 0..nb {
        let blk = &row_bytes[b * 210..(b + 1) * 210];
        let ql = &blk[0..128];
        let qh = &blk[128..192];
        let sc = &blk[192..208];
        let d = f16_to_f32(u16::from_le_bytes([blk[208], blk[209]]));
        let xb = &x[b * 256..(b + 1) * 256];

        let mut blk_sum = 0.0f32;
        for n in 0..2 {
            let ql_n = &ql[n * 64..(n + 1) * 64];
            let qh_n = &qh[n * 32..(n + 1) * 32];
            let sc_n = &sc[n * 8..(n + 1) * 8];
            let x_n = &xb[n * 128..(n + 1) * 128];
            for l in 0..32 {
                let is = l / 16;
                let qh_b = qh_n[l];
                let q1 = (((ql_n[l] & 0x0F) | ((qh_b & 0x03) << 4)) as i32) - 32;
                let q2 = (((ql_n[l + 32] & 0x0F) | (((qh_b >> 2) & 0x03) << 4)) as i32) - 32;
                let q3 = (((ql_n[l] >> 4) | (((qh_b >> 4) & 0x03) << 4)) as i32) - 32;
                let q4 = (((ql_n[l + 32] >> 4) | (((qh_b >> 6) & 0x03) << 4)) as i32) - 32;
                blk_sum += ((sc_n[is] as i8) as f32) * (q1 as f32) * x_n[l]
                    + ((sc_n[is + 2] as i8) as f32) * (q2 as f32) * x_n[l + 32]
                    + ((sc_n[is + 4] as i8) as f32) * (q3 as f32) * x_n[l + 64]
                    + ((sc_n[is + 6] as i8) as f32) * (q4 as f32) * x_n[l + 96];
            }
        }
        total += d * blk_sum;
    }
    total
}

fn dequant_row_q6_k(row_bytes: &[u8], out: &mut [f32]) {
    let nb = out.len() / 256;
    for b in 0..nb {
        let blk = &row_bytes[b * 210..(b + 1) * 210];
        let ql = &blk[0..128];
        let qh = &blk[128..192];
        let sc = &blk[192..208];
        let d = f16_to_f32(u16::from_le_bytes([blk[208], blk[209]]));
        let ob = &mut out[b * 256..(b + 1) * 256];
        for n in 0..2 {
            let ql_n = &ql[n * 64..(n + 1) * 64];
            let qh_n = &qh[n * 32..(n + 1) * 32];
            let sc_n = &sc[n * 8..(n + 1) * 8];
            let o_n = &mut ob[n * 128..(n + 1) * 128];
            for l in 0..32 {
                let is = l / 16;
                let qh_b = qh_n[l];
                let q1 = (((ql_n[l] & 0x0F) | ((qh_b & 0x03) << 4)) as i32) - 32;
                let q2 = (((ql_n[l + 32] & 0x0F) | (((qh_b >> 2) & 0x03) << 4)) as i32) - 32;
                let q3 = (((ql_n[l] >> 4) | (((qh_b >> 4) & 0x03) << 4)) as i32) - 32;
                let q4 = (((ql_n[l + 32] >> 4) | (((qh_b >> 6) & 0x03) << 4)) as i32) - 32;
                o_n[l] = d * ((sc_n[is] as i8) as f32) * (q1 as f32);
                o_n[l + 32] = d * ((sc_n[is + 2] as i8) as f32) * (q2 as f32);
                o_n[l + 64] = d * ((sc_n[is + 4] as i8) as f32) * (q3 as f32);
                o_n[l + 96] = d * ((sc_n[is + 6] as i8) as f32) * (q4 as f32);
            }
        }
    }
}

fn dequant_row_q4_k(row_bytes: &[u8], out: &mut [f32]) {
    let nb = out.len() / 256;
    for b in 0..nb {
        let blk = &row_bytes[b * 144..(b + 1) * 144];
        let d = f16_to_f32(u16::from_le_bytes([blk[0], blk[1]]));
        let dmin = f16_to_f32(u16::from_le_bytes([blk[2], blk[3]]));
        let scales = &blk[4..16];
        let qs = &blk[16..144];
        let ob = &mut out[b * 256..(b + 1) * 256];
        let mut is = 0usize;
        for chunk in 0..4 {
            let (sc1, m1) = get_scale_min_k4(is, scales);
            let (sc2, m2) = get_scale_min_k4(is + 1, scales);
            is += 2;
            let d1 = d * (sc1 as f32);
            let min1 = dmin * (m1 as f32);
            let d2 = d * (sc2 as f32);
            let min2 = dmin * (m2 as f32);
            let q_off = chunk * 32;
            let o_off = chunk * 64;
            for l in 0..32 {
                let qv = qs[q_off + l];
                ob[o_off + l] = d1 * ((qv & 0x0F) as f32) - min1;
                ob[o_off + 32 + l] = d2 * ((qv >> 4) as f32) - min2;
            }
        }
    }
}

fn dequant_row_q5_0(row_bytes: &[u8], out: &mut [f32]) {
    let nb = out.len() / 32;
    for b in 0..nb {
        let blk = &row_bytes[b * 22..(b + 1) * 22];
        let d = f16_to_f32(u16::from_le_bytes([blk[0], blk[1]]));
        let qh = u32::from_le_bytes([blk[2], blk[3], blk[4], blk[5]]);
        let qs = &blk[6..22];
        let ob = &mut out[b * 32..(b + 1) * 32];
        for j in 0..16 {
            let xh0 = (((qh >> j) & 1) << 4) as i32;
            let xh1 = (((qh >> (j + 16)) & 1) << 4) as i32;
            let x0 = ((qs[j] & 0x0F) as i32 | xh0) - 16;
            let x1 = ((qs[j] >> 4) as i32 | xh1) - 16;
            ob[j] = (x0 as f32) * d;
            ob[j + 16] = (x1 as f32) * d;
        }
    }
}

fn dequant_row_any(row_bytes: &[u8], qtype: GgmlType, out: &mut [f32]) {
    match qtype {
        GgmlType::Q4K => dequant_row_q4_k(row_bytes, out),
        GgmlType::Q6K => dequant_row_q6_k(row_bytes, out),
        GgmlType::Q5_0 => dequant_row_q5_0(row_bytes, out),
        GgmlType::F32 => {
            for (i, dst) in out.iter_mut().enumerate() {
                *dst = f32::from_le_bytes(row_bytes[i * 4..i * 4 + 4].try_into().unwrap());
            }
        }
        GgmlType::F16 => {
            for (i, dst) in out.iter_mut().enumerate() {
                *dst = f16_to_f32(u16::from_le_bytes([row_bytes[i * 2], row_bytes[i * 2 + 1]]));
            }
        }
        GgmlType::Q8_0 => {
            for b in 0..(out.len() / 32) {
                let blk = &row_bytes[b * 34..(b + 1) * 34];
                let sc = f16_to_f32(u16::from_le_bytes([blk[0], blk[1]]));
                for l in 0..32 {
                    out[b * 32 + l] = sc * ((blk[2 + l] as i8) as f32);
                }
            }
        }
    }
}

#[cfg(target_arch = "x86_64")]
#[target_feature(enable = "avx2,fma")]
unsafe fn dot_q5_0_avx2(row_bytes: &[u8], x: &[f32]) -> f32 {
    use std::arch::x86_64::*;
    let nb = x.len() / 32;
    let rp = row_bytes.as_ptr();
    let xp = x.as_ptr();
    let mask_lo = _mm256_set1_epi32(0x0F);
    let sub16 = _mm256_set1_epi32(16);
    let shifts = _mm256_setr_epi32(0, 1, 2, 3, 4, 5, 6, 7);
    let ones = _mm256_set1_epi32(1);
    let mut total_vec = _mm256_setzero_ps();

    for b in 0..nb {
        let blk = rp.add(b * 22);
        let d = f16_to_f32(u16::from_le_bytes([*blk, *blk.add(1)]));
        let qh = u32::from_le_bytes([*blk.add(2), *blk.add(3), *blk.add(4), *blk.add(5)]);
        let qs = blk.add(6);
        let xb = xp.add(b * 32);
        let vd = _mm256_set1_ps(d);
        let mut blk_acc = _mm256_setzero_ps();

        for half in 0..2 {
            let q8 = _mm_loadl_epi64(qs.add(half * 8) as *const __m128i);
            let q32 = _mm256_cvtepu8_epi32(q8);
            let lo4 = _mm256_and_si256(q32, mask_lo);
            let hi4 = _mm256_srli_epi32(q32, 4);

            let qh_lo_bits = _mm256_slli_epi32(
                _mm256_and_si256(_mm256_srlv_epi32(_mm256_set1_epi32((qh >> (half * 8)) as i32), shifts), ones),
                4,
            );
            let qh_hi_bits = _mm256_slli_epi32(
                _mm256_and_si256(_mm256_srlv_epi32(_mm256_set1_epi32((qh >> (16 + half * 8)) as i32), shifts), ones),
                4,
            );

            let w0 = _mm256_cvtepi32_ps(_mm256_sub_epi32(_mm256_or_si256(lo4, qh_lo_bits), sub16));
            let w1 = _mm256_cvtepi32_ps(_mm256_sub_epi32(_mm256_or_si256(hi4, qh_hi_bits), sub16));

            let vx0 = _mm256_loadu_ps(xb.add(half * 8));
            let vx1 = _mm256_loadu_ps(xb.add(16 + half * 8));

            blk_acc = _mm256_fmadd_ps(w0, vx0, blk_acc);
            blk_acc = _mm256_fmadd_ps(w1, vx1, blk_acc);
        }
        total_vec = _mm256_fmadd_ps(vd, blk_acc, total_vec);
    }
    hsum256_ps(total_vec)
}

#[inline(always)]
fn dot_q5_0(row_bytes: &[u8], x: &[f32], use_avx2: bool) -> f32 {
    #[cfg(target_arch = "x86_64")]
    if use_avx2 {
        return unsafe { dot_q5_0_avx2(row_bytes, x) };
    }
    let nb = x.len() / 32;
    let mut total = 0.0f32;
    for b in 0..nb {
        let blk = &row_bytes[b * 22..(b + 1) * 22];
        let d = f16_to_f32(u16::from_le_bytes([blk[0], blk[1]]));
        let qh = u32::from_le_bytes([blk[2], blk[3], blk[4], blk[5]]);
        let qs = &blk[6..22];
        let xb = &x[b * 32..(b + 1) * 32];
        let mut s = 0.0f32;
        for j in 0..16 {
            let xh0 = (((qh >> j) & 1) << 4) as i32;
            let xh1 = (((qh >> (j + 16)) & 1) << 4) as i32;
            let x0 = ((qs[j] & 0x0F) as i32 | xh0) - 16;
            let x1 = ((qs[j] >> 4) as i32 | xh1) - 16;
            s += (x0 as f32) * xb[j] + (x1 as f32) * xb[j + 16];
        }
        total += d * s;
    }
    total
}

#[cfg(target_arch = "x86_64")]
#[target_feature(enable = "avx2,fma")]
unsafe fn dot_q8_0_avx2(row_bytes: &[u8], x: &[f32]) -> f32 {
    use std::arch::x86_64::*;
    let nb = x.len() / 32;
    let rp = row_bytes.as_ptr();
    let xp = x.as_ptr();
    let mut total_vec = _mm256_setzero_ps();
    for b in 0..nb {
        let blk = rp.add(b * 34);
        let d = f16_to_f32(u16::from_le_bytes([*blk, *blk.add(1)]));
        let qs = blk.add(2);
        let xb = xp.add(b * 32);
        let mut acc = _mm256_setzero_ps();
        for k in 0..4 {
            let q8 = _mm_loadl_epi64(qs.add(k * 8) as *const __m128i);
            let wf = _mm256_cvtepi32_ps(_mm256_cvtepi8_epi32(q8));
            let vx = _mm256_loadu_ps(xb.add(k * 8));
            acc = _mm256_fmadd_ps(wf, vx, acc);
        }
        total_vec = _mm256_fmadd_ps(_mm256_set1_ps(d), acc, total_vec);
    }
    hsum256_ps(total_vec)
}

#[inline(always)]
fn dot_q8_0(row_bytes: &[u8], x: &[f32], use_avx2: bool) -> f32 {
    #[cfg(target_arch = "x86_64")]
    if use_avx2 {
        return unsafe { dot_q8_0_avx2(row_bytes, x) };
    }
    let nb = x.len() / 32;
    let mut total = 0.0f32;
    for b in 0..nb {
        let blk = &row_bytes[b * 34..(b + 1) * 34];
        let d = f16_to_f32(u16::from_le_bytes([blk[0], blk[1]]));
        let xb = &x[b * 32..(b + 1) * 32];
        let mut s = 0.0f32;
        for l in 0..32 {
            s += ((blk[2 + l] as i8) as f32) * xb[l];
        }
        total += d * s;
    }
    total
}

#[inline(always)]
fn dot_f32_bytes(row_bytes: &[u8], x: &[f32]) -> f32 {
    let mut sum = 0.0f32;
    for (i, &xv) in x.iter().enumerate() {
        let off = i * 4;
        let w = f32::from_le_bytes([
            row_bytes[off],
            row_bytes[off + 1],
            row_bytes[off + 2],
            row_bytes[off + 3],
        ]);
        sum += w * xv;
    }
    sum
}

#[inline(always)]
fn dot_f16_bytes(row_bytes: &[u8], x: &[f32]) -> f32 {
    let mut sum = 0.0f32;
    for (i, &xv) in x.iter().enumerate() {
        let off = i * 2;
        let w = f16_to_f32(u16::from_le_bytes([row_bytes[off], row_bytes[off + 1]]));
        sum += w * xv;
    }
    sum
}

/// 256-element signed 8-bit activation block (ggml `block_q8_K` layout) for fast AVX2 integer SIMD.
#[repr(C, align(32))]
#[derive(Clone, Copy)]
struct Q8KBlock {
    d: f32,
    qs: [i8; 256],
    bsums: [i16; 16],
}

impl Default for Q8KBlock {
    fn default() -> Self {
        Self {
            d: 0.0,
            qs: [0i8; 256],
            bsums: [0i16; 16],
        }
    }
}

/// Quantize an `f32` activation vector (`len % 256 == 0`) into `Q8KBlock`s once per norm.
#[inline]
fn quantize_row_q8_k(x: &[f32], out: &mut [Q8KBlock]) {
    if out.is_empty() || x.len() % 256 != 0 {
        return;
    }
    let nb = x.len() / 256;
    for b in 0..nb {
        let xb = &x[b * 256..(b + 1) * 256];
        let mut max_abs = 0.0f32;
        for &v in xb {
            let a = v.abs();
            if a > max_abs {
                max_abs = a;
            }
        }
        let blk = &mut out[b];
        if max_abs == 0.0 {
            blk.d = 0.0;
            blk.qs.fill(0);
            blk.bsums.fill(0);
            continue;
        }
        let iscale = 127.0f32 / max_abs;
        blk.d = max_abs / 127.0f32;
        for j in 0..16 {
            let mut s = 0i32;
            let base = j * 16;
            for k in 0..16 {
                let q = (xb[base + k] * iscale).round().clamp(-127.0, 127.0) as i8;
                blk.qs[base + k] = q;
                s += q as i32;
            }
            blk.bsums[j] = s as i16;
        }
    }
}

#[cfg(target_arch = "x86_64")]
#[target_feature(enable = "avx2")]
#[inline]
unsafe fn hsum256_epi32(v: std::arch::x86_64::__m256i) -> i32 {
    use std::arch::x86_64::*;
    let lo = _mm256_castsi256_si128(v);
    let hi = _mm256_extracti128_si256(v, 1);
    let s128 = _mm_add_epi32(lo, hi);
    let shuf = _mm_shuffle_epi32(s128, 0x4E);
    let s64 = _mm_add_epi32(s128, shuf);
    let shuf2 = _mm_shuffle_epi32(s64, 0xB1);
    _mm_cvtsi128_si32(_mm_add_epi32(s64, shuf2))
}

/// AVX2 integer SIMD `Q4_K × Q8_K` dot product (32 int4×int8 MACs per `_mm256_maddubs_epi16`).
#[cfg(target_arch = "x86_64")]
#[target_feature(enable = "avx2,fma")]
unsafe fn dot_q4_k_q8_k_avx2(row_bytes: &[u8], y: &[Q8KBlock]) -> f32 {
    use std::arch::x86_64::*;
    let nb = y.len();
    let mask_0f = _mm256_set1_epi8(0x0F);
    let ones_16 = _mm256_set1_epi16(1);
    let rp = row_bytes.as_ptr();
    let mut total = 0.0f32;

    for b in 0..nb {
        let blk = rp.add(b * 144);
        let yb = y.get_unchecked(b);
        let d_y = yb.d;
        if d_y == 0.0 {
            continue;
        }
        let d = f16_to_f32(u16::from_le_bytes([*blk, *blk.add(1)])) * d_y;
        let dmin = f16_to_f32(u16::from_le_bytes([*blk.add(2), *blk.add(3)])) * d_y;
        let scales = std::slice::from_raw_parts(blk.add(4), 12);
        let qs = blk.add(16);
        let yp = yb.qs.as_ptr() as *const __m256i;

        let mut acc_q = _mm256_setzero_si256();
        let mut sum_m = 0i32;

        for chunk in 0..4 {
            let (sc1, m1) = get_scale_min_k4(chunk * 2, scales);
            let (sc2, m2) = get_scale_min_k4(chunk * 2 + 1, scales);

            let bs_base = chunk * 4;
            sum_m += (m1 as i32) * (yb.bsums[bs_base] as i32 + yb.bsums[bs_base + 1] as i32);
            sum_m += (m2 as i32) * (yb.bsums[bs_base + 2] as i32 + yb.bsums[bs_base + 3] as i32);

            let q_raw = _mm256_loadu_si256(qs.add(chunk * 32) as *const __m256i);
            let q_lo = _mm256_and_si256(q_raw, mask_0f);
            let q_hi = _mm256_and_si256(_mm256_srli_epi16(q_raw, 4), mask_0f);

            let y_lo = _mm256_load_si256(yp.add(chunk * 2));
            let y_hi = _mm256_load_si256(yp.add(chunk * 2 + 1));

            let p_lo = _mm256_madd_epi16(_mm256_maddubs_epi16(q_lo, y_lo), ones_16);
            let p_hi = _mm256_madd_epi16(_mm256_maddubs_epi16(q_hi, y_hi), ones_16);

            let vsc1 = _mm256_set1_epi32(sc1 as i32);
            let vsc2 = _mm256_set1_epi32(sc2 as i32);
            acc_q = _mm256_add_epi32(acc_q, _mm256_mullo_epi32(p_lo, vsc1));
            acc_q = _mm256_add_epi32(acc_q, _mm256_mullo_epi32(p_hi, vsc2));
        }

        let sum_q = hsum256_epi32(acc_q);
        total += d * (sum_q as f32) - dmin * (sum_m as f32);
    }
    total
}

/// AVX2 integer SIMD `Q6_K × Q8_K` dot product (32 u6×int8 MACs per `_mm256_maddubs_epi16`).
#[cfg(target_arch = "x86_64")]
#[target_feature(enable = "avx2,fma")]
unsafe fn dot_q6_k_q8_k_avx2(row_bytes: &[u8], y: &[Q8KBlock]) -> f32 {
    use std::arch::x86_64::*;
    let nb = y.len();
    let mask_0f = _mm256_set1_epi8(0x0F);
    let mask_03 = _mm256_set1_epi8(0x03);
    let ones_16 = _mm256_set1_epi16(1);
    let rp = row_bytes.as_ptr();
    let mut total = 0.0f32;

    for b in 0..nb {
        let blk = rp.add(b * 210);
        let yb = y.get_unchecked(b);
        let d_y = yb.d;
        if d_y == 0.0 {
            continue;
        }
        let d = f16_to_f32(u16::from_le_bytes([*blk.add(208), *blk.add(209)])) * d_y;
        let ql = blk;
        let qh = blk.add(128);
        let sc = blk.add(192) as *const i8;
        let yp = yb.qs.as_ptr() as *const __m256i;

        let mut acc_q = _mm256_setzero_si256();
        let mut sum_bsum = 0i32;

        for half in 0..2 {
            let ql_h = ql.add(half * 64);
            let qh_h = qh.add(half * 32);
            let sc_h = sc.add(half * 8);
            let y_h = yp.add(half * 4);
            let bs_h = half * 8;

            let ql_0 = _mm256_loadu_si256(ql_h as *const __m256i);
            let ql_1 = _mm256_loadu_si256(ql_h.add(32) as *const __m256i);
            let qh_v = _mm256_loadu_si256(qh_h as *const __m256i);

            let q1 = _mm256_or_si256(
                _mm256_and_si256(ql_0, mask_0f),
                _mm256_slli_epi16(_mm256_and_si256(qh_v, mask_03), 4),
            );
            let q2 = _mm256_or_si256(
                _mm256_and_si256(ql_1, mask_0f),
                _mm256_slli_epi16(_mm256_and_si256(_mm256_srli_epi16(qh_v, 2), mask_03), 4),
            );
            let q3 = _mm256_or_si256(
                _mm256_and_si256(_mm256_srli_epi16(ql_0, 4), mask_0f),
                _mm256_slli_epi16(_mm256_and_si256(_mm256_srli_epi16(qh_v, 4), mask_03), 4),
            );
            let q4 = _mm256_or_si256(
                _mm256_and_si256(_mm256_srli_epi16(ql_1, 4), mask_0f),
                _mm256_slli_epi16(_mm256_and_si256(_mm256_srli_epi16(qh_v, 6), mask_03), 4),
            );

            let qs_arr = [q1, q2, q3, q4];
            for g in 0..4 {
                let s_a = *sc_h.add(g * 2) as i32;
                let s_b = *sc_h.add(g * 2 + 1) as i32;
                sum_bsum += s_a * (yb.bsums[bs_h + g * 2] as i32)
                    + s_b * (yb.bsums[bs_h + g * 2 + 1] as i32);
                let yv = _mm256_load_si256(y_h.add(g));
                let prod32 = _mm256_madd_epi16(_mm256_maddubs_epi16(qs_arr[g], yv), ones_16);
                let vsc = _mm256_set_epi32(s_b, s_b, s_b, s_b, s_a, s_a, s_a, s_a);
                acc_q = _mm256_add_epi32(acc_q, _mm256_mullo_epi32(prod32, vsc));
            }
        }

        let sum_q = hsum256_epi32(acc_q) - 32 * sum_bsum;
        total += d * (sum_q as f32);
    }
    total
}

#[inline(always)]
fn dot_quant_q8k(
    row_bytes: &[u8],
    qtype: GgmlType,
    x_f32: &[f32],
    x_q8k: &[Q8KBlock],
    use_avx2: bool,
) -> f32 {
    #[cfg(target_arch = "x86_64")]
    if use_avx2 && !x_q8k.is_empty() {
        return match qtype {
            GgmlType::Q4K => unsafe { dot_q4_k_q8_k_avx2(row_bytes, x_q8k) },
            GgmlType::Q6K => unsafe { dot_q6_k_q8_k_avx2(row_bytes, x_q8k) },
            GgmlType::Q5_0 => dot_q5_0(row_bytes, x_f32, use_avx2),
            GgmlType::Q8_0 => dot_q8_0(row_bytes, x_f32, use_avx2),
            GgmlType::F32 => dot_f32_bytes(row_bytes, x_f32),
            GgmlType::F16 => dot_f16_bytes(row_bytes, x_f32),
        };
    }
    match qtype {
        GgmlType::Q4K => dot_q4_k(row_bytes, x_f32, use_avx2),
        GgmlType::Q6K => dot_q6_k(row_bytes, x_f32, use_avx2),
        GgmlType::Q5_0 => dot_q5_0(row_bytes, x_f32, use_avx2),
        GgmlType::Q8_0 => dot_q8_0(row_bytes, x_f32, use_avx2),
        GgmlType::F32 => dot_f32_bytes(row_bytes, x_f32),
        GgmlType::F16 => dot_f16_bytes(row_bytes, x_f32),
    }
}

/// Rayon-parallel single-token quantized matrix-vector multiply using pre-quantized `Q8_K` activations.
fn matvec_quant_q8k(
    out: &mut [f32],
    w_bytes: &[u8],
    qtype: GgmlType,
    x_f32: &[f32],
    x_q8k: &[Q8KBlock],
    bias: Option<&[f32]>,
    use_avx2: bool,
) {
    let cols = x_f32.len();
    let row_bytes_len = (cols / qtype.block_elems()) * qtype.block_bytes();
    out.par_chunks_mut(32).enumerate().for_each(|(c_idx, chunk)| {
        let base_r = c_idx * 32;
        for (i, dst) in chunk.iter_mut().enumerate() {
            let r = base_r + i;
            let rb = &w_bytes[r * row_bytes_len..(r + 1) * row_bytes_len];
            let v = dot_quant_q8k(rb, qtype, x_f32, x_q8k, use_avx2);
            *dst = v + bias.map(|b| b[r]).unwrap_or(0.0);
        }
    });
}

/// Fused Rayon-parallel `Gate + Up + SwiGLU` pass (`1` barrier instead of `2`, zero `up` buffer traffic).
fn matvec_gate_up_swiglu_q8k(
    out_gate: &mut [f32],
    w_gate_bytes: &[u8],
    qtype_gate: GgmlType,
    w_up_bytes: &[u8],
    qtype_up: GgmlType,
    x_f32: &[f32],
    x_q8k: &[Q8KBlock],
    use_avx2: bool,
) {
    let cols = x_f32.len();
    let gate_row_len = (cols / qtype_gate.block_elems()) * qtype_gate.block_bytes();
    let up_row_len = (cols / qtype_up.block_elems()) * qtype_up.block_bytes();
    out_gate.par_chunks_mut(32).enumerate().for_each(|(c_idx, chunk)| {
        let base_r = c_idx * 32;
        for (i, dst) in chunk.iter_mut().enumerate() {
            let r = base_r + i;
            let g = dot_quant_q8k(
                &w_gate_bytes[r * gate_row_len..(r + 1) * gate_row_len],
                qtype_gate,
                x_f32,
                x_q8k,
                use_avx2,
            );
            let u = dot_quant_q8k(
                &w_up_bytes[r * up_row_len..(r + 1) * up_row_len],
                qtype_up,
                x_f32,
                x_q8k,
                use_avx2,
            );
            *dst = silu(g) * u;
        }
    });
}

/// Sparse LM-head matvec: scores only `allowed_ids` (e.g. ASCII/IR + EOS tokens) and sets all other logits to `-inf`.
fn matvec_quant_subset_q8k(
    out_logits: &mut [f32],
    allowed_ids: &[u32],
    w_bytes: &[u8],
    qtype: GgmlType,
    x_f32: &[f32],
    x_q8k: &[Q8KBlock],
    use_avx2: bool,
) {
    let cols = x_f32.len();
    let row_bytes_len = (cols / qtype.block_elems()) * qtype.block_bytes();
    out_logits.fill(f32::NEG_INFINITY);
    let scores: Vec<f32> = allowed_ids
        .par_iter()
        .map(|&tid| {
            let r = tid as usize;
            let rb = &w_bytes[r * row_bytes_len..(r + 1) * row_bytes_len];
            dot_quant_q8k(rb, qtype, x_f32, x_q8k, use_avx2)
        })
        .collect();
    for (&tid, val) in allowed_ids.iter().zip(scores.into_iter()) {
        out_logits[tid as usize] = val;
    }
}

/// Unpack ONE `Q4_K` weight row into L1-friendly `[u8; cols]` (`0..15`) + 16-elem-subblock `(d*sc, dmin*m)` tables.
/// Done ONCE per row across all `S` prefill tokens (eliminating `S-1` redundant bit-unpacks!).
#[inline]
fn unpack_row_q4_k(row_bytes: &[u8], w_q: &mut [u8], w_dsc: &mut [f32], w_dm: &mut [f32]) {
    let nb = w_q.len() / 256;
    for b in 0..nb {
        let blk = &row_bytes[b * 144..(b + 1) * 144];
        let d = f16_to_f32(u16::from_le_bytes([blk[0], blk[1]]));
        let dmin = f16_to_f32(u16::from_le_bytes([blk[2], blk[3]]));
        let scales = &blk[4..16];
        let qs = &blk[16..144];
        let q_out = &mut w_q[b * 256..(b + 1) * 256];
        let dsc_out = &mut w_dsc[b * 16..(b + 1) * 16];
        let dm_out = &mut w_dm[b * 16..(b + 1) * 16];
        for chunk in 0..4 {
            let (sc1, m1) = get_scale_min_k4(chunk * 2, scales);
            let (sc2, m2) = get_scale_min_k4(chunk * 2 + 1, scales);
            let d1 = d * (sc1 as f32);
            let dm1 = dmin * (m1 as f32);
            let d2 = d * (sc2 as f32);
            let dm2 = dmin * (m2 as f32);
            dsc_out[chunk * 4] = d1;
            dsc_out[chunk * 4 + 1] = d1;
            dm_out[chunk * 4] = dm1;
            dm_out[chunk * 4 + 1] = dm1;
            dsc_out[chunk * 4 + 2] = d2;
            dsc_out[chunk * 4 + 3] = d2;
            dm_out[chunk * 4 + 2] = dm2;
            dm_out[chunk * 4 + 3] = dm2;
            let q_in = &qs[chunk * 32..(chunk + 1) * 32];
            let dst1 = &mut q_out[chunk * 64..chunk * 64 + 32];
            for k in 0..32 {
                dst1[k] = q_in[k] & 0x0F;
            }
            let dst2 = &mut q_out[chunk * 64 + 32..chunk * 64 + 64];
            for k in 0..32 {
                dst2[k] = q_in[k] >> 4;
            }
        }
    }
}

/// Unpack ONE `Q6_K` weight row into `[u8; cols]` (`0..63`) + 16-elem-subblock `(d*sc, 32*d*sc)` tables.
#[inline]
fn unpack_row_q6_k(row_bytes: &[u8], w_q: &mut [u8], w_dsc: &mut [f32], w_dm: &mut [f32]) {
    let nb = w_q.len() / 256;
    for b in 0..nb {
        let blk = &row_bytes[b * 210..(b + 1) * 210];
        let ql = &blk[0..128];
        let qh = &blk[128..192];
        let sc = &blk[192..208];
        let d = f16_to_f32(u16::from_le_bytes([blk[208], blk[209]]));
        let q_out = &mut w_q[b * 256..(b + 1) * 256];
        let dsc_out = &mut w_dsc[b * 16..(b + 1) * 16];
        let dm_out = &mut w_dm[b * 16..(b + 1) * 16];
        for j in 0..16 {
            let v = d * (sc[j] as i8 as f32);
            dsc_out[j] = v;
            dm_out[j] = 32.0 * v;
        }
        for half in 0..2 {
            let ql_h = &ql[half * 64..(half + 1) * 64];
            let qh_h = &qh[half * 32..(half + 1) * 32];
            let out_h = &mut q_out[half * 128..(half + 1) * 128];
            for l in 0..32 {
                let h = qh_h[l];
                out_h[l] = (ql_h[l] & 0x0F) | ((h & 0x03) << 4);
                out_h[l + 32] = (ql_h[l + 32] & 0x0F) | (((h >> 2) & 0x03) << 4);
                out_h[l + 64] = (ql_h[l] >> 4) | (((h >> 4) & 0x03) << 4);
                out_h[l + 96] = (ql_h[l + 32] >> 4) | (((h >> 6) & 0x03) << 4);
            }
        }
    }
}

/// 4-token-at-a-time AVX2 integer SIMD dot product against ONE pre-unpacked `Q4_K`/`Q6_K` row.
/// Zero bit-unpacking and zero horizontal reductions inside the inner loop!
#[cfg(target_arch = "x86_64")]
#[target_feature(enable = "avx2,fma")]
unsafe fn dot4_unpacked_q8k_avx2(
    w_q: &[u8],
    w_dsc: &[f32],
    w_dm: &[f32],
    y0: &[Q8KBlock],
    y1: &[Q8KBlock],
    y2: &[Q8KBlock],
    y3: &[Q8KBlock],
) -> (f32, f32, f32, f32) {
    use std::arch::x86_64::*;
    let nb = y0.len();
    let ones_16 = _mm256_set1_epi16(1);
    let wqp = w_q.as_ptr();
    let mut acc0 = _mm256_setzero_ps();
    let mut acc1 = _mm256_setzero_ps();
    let mut acc2 = _mm256_setzero_ps();
    let mut acc3 = _mm256_setzero_ps();
    let mut m0 = 0.0f32;
    let mut m1 = 0.0f32;
    let mut m2 = 0.0f32;
    let mut m3 = 0.0f32;

    for b in 0..nb {
        let yb0 = y0.get_unchecked(b);
        let yb1 = y1.get_unchecked(b);
        let yb2 = y2.get_unchecked(b);
        let yb3 = y3.get_unchecked(b);
        let d0 = yb0.d;
        let d1 = yb1.d;
        let d2 = yb2.d;
        let d3 = yb3.d;

        let w_blk = wqp.add(b * 256) as *const __m256i;
        let y0p = yb0.qs.as_ptr() as *const __m256i;
        let y1p = yb1.qs.as_ptr() as *const __m256i;
        let y2p = yb2.qs.as_ptr() as *const __m256i;
        let y3p = yb3.qs.as_ptr() as *const __m256i;
        let dsc_b = w_dsc.as_ptr().add(b * 16);
        let dm_b = w_dm.as_ptr().add(b * 16);

        let mut b0_acc = _mm256_setzero_ps();
        let mut b1_acc = _mm256_setzero_ps();
        let mut b2_acc = _mm256_setzero_ps();
        let mut b3_acc = _mm256_setzero_ps();
        let mut bm0 = 0.0f32;
        let mut bm1 = 0.0f32;
        let mut bm2 = 0.0f32;
        let mut bm3 = 0.0f32;

        for g in 0..8 {
            let s_a = *dsc_b.add(g * 2);
            let s_b = *dsc_b.add(g * 2 + 1);
            let dm_a = *dm_b.add(g * 2);
            let dm_b_v = *dm_b.add(g * 2 + 1);
            let vsc = _mm256_set_ps(s_b, s_b, s_b, s_b, s_a, s_a, s_a, s_a);

            bm0 += dm_a * (yb0.bsums[g * 2] as f32) + dm_b_v * (yb0.bsums[g * 2 + 1] as f32);
            bm1 += dm_a * (yb1.bsums[g * 2] as f32) + dm_b_v * (yb1.bsums[g * 2 + 1] as f32);
            bm2 += dm_a * (yb2.bsums[g * 2] as f32) + dm_b_v * (yb2.bsums[g * 2 + 1] as f32);
            bm3 += dm_a * (yb3.bsums[g * 2] as f32) + dm_b_v * (yb3.bsums[g * 2 + 1] as f32);

            let wv = _mm256_loadu_si256(w_blk.add(g));
            let p0 = _mm256_cvtepi32_ps(_mm256_madd_epi16(_mm256_maddubs_epi16(wv, _mm256_load_si256(y0p.add(g))), ones_16));
            let p1 = _mm256_cvtepi32_ps(_mm256_madd_epi16(_mm256_maddubs_epi16(wv, _mm256_load_si256(y1p.add(g))), ones_16));
            let p2 = _mm256_cvtepi32_ps(_mm256_madd_epi16(_mm256_maddubs_epi16(wv, _mm256_load_si256(y2p.add(g))), ones_16));
            let p3 = _mm256_cvtepi32_ps(_mm256_madd_epi16(_mm256_maddubs_epi16(wv, _mm256_load_si256(y3p.add(g))), ones_16));

            b0_acc = _mm256_fmadd_ps(vsc, p0, b0_acc);
            b1_acc = _mm256_fmadd_ps(vsc, p1, b1_acc);
            b2_acc = _mm256_fmadd_ps(vsc, p2, b2_acc);
            b3_acc = _mm256_fmadd_ps(vsc, p3, b3_acc);
        }

        acc0 = _mm256_fmadd_ps(_mm256_set1_ps(d0), b0_acc, acc0);
        acc1 = _mm256_fmadd_ps(_mm256_set1_ps(d1), b1_acc, acc1);
        acc2 = _mm256_fmadd_ps(_mm256_set1_ps(d2), b2_acc, acc2);
        acc3 = _mm256_fmadd_ps(_mm256_set1_ps(d3), b3_acc, acc3);
        m0 += d0 * bm0;
        m1 += d1 * bm1;
        m2 += d2 * bm2;
        m3 += d3 * bm3;
    }

    (
        hsum256_ps(acc0) - m0,
        hsum256_ps(acc1) - m1,
        hsum256_ps(acc2) - m2,
        hsum256_ps(acc3) - m3,
    )
}

/// Rayon-parallel batched `Q8_K` quantized matmul for prompt prefill (`S` tokens at once!).
/// Pre-unpacks each weight row ONCE into L1 and dots 4 `Q8_K` tokens at a time via AVX2 integer SIMD!
fn matmul_batch_q8k(
    out: &mut [f32],
    row_major: &mut [f32],
    rows: usize,
    w_bytes: &[u8],
    qtype: GgmlType,
    x_batch_f32: &[f32],
    x_batch_q8k: &[Q8KBlock],
    cols: usize,
    bias: Option<&[f32]>,
    use_avx2: bool,
) {
    let seq_len = x_batch_f32.len() / cols;
    let nb = if cols % 256 == 0 { cols / 256 } else { 0 };
    let row_bytes_len = (cols / qtype.block_elems()) * qtype.block_bytes();
    let rm = &mut row_major[..rows * seq_len];

    let can_unpack_q8k = use_avx2 && nb > 0 && !x_batch_q8k.is_empty() && matches!(qtype, GgmlType::Q4K | GgmlType::Q6K);
    let block_rows = 16usize;
    rm.par_chunks_mut(block_rows * seq_len)
        .enumerate()
        .for_each_init(
            || (vec![0u8; cols], vec![0.0f32; nb * 16], vec![0.0f32; nb * 16], vec![0.0f32; cols]),
            |(w_q, w_dsc, w_dm, w_f32), (b_idx, dst_block)| {
                let r_start = b_idx * block_rows;
                let r_count = dst_block.len() / seq_len;
                for ri in 0..r_count {
                    let r = r_start + ri;
                    let rb = &w_bytes[r * row_bytes_len..(r + 1) * row_bytes_len];
                    let b_val = bias.map(|b| b[r]).unwrap_or(0.0);
                    let dst_seq = &mut dst_block[ri * seq_len..(ri + 1) * seq_len];
                    let mut t = 0usize;
                    #[cfg(target_arch = "x86_64")]
                    if can_unpack_q8k && seq_len >= 4 {
                        match qtype {
                            GgmlType::Q4K => unpack_row_q4_k(rb, w_q, w_dsc, w_dm),
                            GgmlType::Q6K => unpack_row_q6_k(rb, w_q, w_dsc, w_dm),
                            _ => {}
                        }
                        while t + 4 <= seq_len {
                            let (s0, s1, s2, s3) = unsafe {
                                dot4_unpacked_q8k_avx2(
                                    w_q,
                                    w_dsc,
                                    w_dm,
                                    &x_batch_q8k[t * nb..(t + 1) * nb],
                                    &x_batch_q8k[(t + 1) * nb..(t + 2) * nb],
                                    &x_batch_q8k[(t + 2) * nb..(t + 3) * nb],
                                    &x_batch_q8k[(t + 3) * nb..(t + 4) * nb],
                                )
                            };
                            dst_seq[t] = s0 + b_val;
                            dst_seq[t + 1] = s1 + b_val;
                            dst_seq[t + 2] = s2 + b_val;
                            dst_seq[t + 3] = s3 + b_val;
                            t += 4;
                        }
                    } else if use_avx2 && seq_len >= 4 {
                        dequant_row_any(rb, qtype, w_f32);
                        while t + 4 <= seq_len {
                            let (s0, s1, s2, s3) = unsafe {
                                dot4_f32_avx2(
                                    w_f32,
                                    &x_batch_f32[t * cols..(t + 1) * cols],
                                    &x_batch_f32[(t + 1) * cols..(t + 2) * cols],
                                    &x_batch_f32[(t + 2) * cols..(t + 3) * cols],
                                    &x_batch_f32[(t + 3) * cols..(t + 4) * cols],
                                )
                            };
                            dst_seq[t] = s0 + b_val;
                            dst_seq[t + 1] = s1 + b_val;
                            dst_seq[t + 2] = s2 + b_val;
                            dst_seq[t + 3] = s3 + b_val;
                            t += 4;
                        }
                    }
                    while t < seq_len {
                        let q8_slice: &[Q8KBlock] = if nb > 0 && !x_batch_q8k.is_empty() {
                            &x_batch_q8k[t * nb..(t + 1) * nb]
                        } else {
                            &[]
                        };
                        let v = dot_quant_q8k(
                            rb,
                            qtype,
                            &x_batch_f32[t * cols..(t + 1) * cols],
                            q8_slice,
                            use_avx2,
                        );
                        dst_seq[t] = v + b_val;
                        t += 1;
                    }
                }
            },
        );

    for t in 0..seq_len {
        let base = t * rows;
        for r in 0..rows {
            out[base + r] = rm[r * seq_len + t];
        }
    }
}

/// Rayon-parallel single-token quantized matrix-vector multiply (`batch = 1` decode).
/// Chunks rows by 16 to amortize rayon task overhead and keep `x` hot in L1 cache.
#[allow(dead_code)]
fn matvec_quant(
    out: &mut [f32],
    w_bytes: &[u8],
    qtype: GgmlType,
    x: &[f32],
    bias: Option<&[f32]>,
    use_avx2: bool,
) {
    let cols = x.len();
    let row_bytes_len = (cols / qtype.block_elems()) * qtype.block_bytes();
    out.par_chunks_mut(16).enumerate().for_each(|(c_idx, chunk)| {
        let base_r = c_idx * 16;
        for (i, dst) in chunk.iter_mut().enumerate() {
            let r = base_r + i;
            let rb = &w_bytes[r * row_bytes_len..(r + 1) * row_bytes_len];
            let v = match qtype {
                GgmlType::Q4K => dot_q4_k(rb, x, use_avx2),
                GgmlType::Q6K => dot_q6_k(rb, x, use_avx2),
                GgmlType::Q5_0 => dot_q5_0(rb, x, use_avx2),
                GgmlType::Q8_0 => dot_q8_0(rb, x, use_avx2),
                GgmlType::F32 => dot_f32_bytes(rb, x),
                GgmlType::F16 => dot_f16_bytes(rb, x),
            };
            *dst = v + bias.map(|b| b[r]).unwrap_or(0.0);
        }
    });
}

/// Rayon-parallel batched quantized matmul for prompt prefill (`S` tokens at once!).
/// Dequantizes each weight row ONCE into L1 cache and dots it against 4 tokens at a time via AVX2/FMA!
#[allow(dead_code)]
fn matmul_batch_quant(
    out: &mut [f32],
    rows: usize,
    w_bytes: &[u8],
    qtype: GgmlType,
    x_batch: &[f32], // [S, cols]
    cols: usize,
    bias: Option<&[f32]>,
    use_avx2: bool,
) {
    let seq_len = x_batch.len() / cols;
    let row_bytes_len = (cols / qtype.block_elems()) * qtype.block_bytes();

    let mut row_major = vec![0.0f32; rows * seq_len];
    let block_rows = 8usize;
    row_major
        .par_chunks_mut(block_rows * seq_len)
        .enumerate()
        .for_each_init(
            || vec![0.0f32; cols],
            |w_row, (b_idx, dst_block)| {
                let r_start = b_idx * block_rows;
                let r_count = dst_block.len() / seq_len;
                for ri in 0..r_count {
                    let r = r_start + ri;
                    let rb = &w_bytes[r * row_bytes_len..(r + 1) * row_bytes_len];
                    dequant_row_any(rb, qtype, w_row);
                    let b_val = bias.map(|b| b[r]).unwrap_or(0.0);
                    let dst_seq = &mut dst_block[ri * seq_len..(ri + 1) * seq_len];

                    let mut t = 0usize;
                    #[cfg(target_arch = "x86_64")]
                    if use_avx2 {
                        while t + 4 <= seq_len {
                            let (s0, s1, s2, s3) = unsafe {
                                dot4_f32_avx2(
                                    w_row,
                                    &x_batch[t * cols..(t + 1) * cols],
                                    &x_batch[(t + 1) * cols..(t + 2) * cols],
                                    &x_batch[(t + 2) * cols..(t + 3) * cols],
                                    &x_batch[(t + 3) * cols..(t + 4) * cols],
                                )
                            };
                            dst_seq[t] = s0 + b_val;
                            dst_seq[t + 1] = s1 + b_val;
                            dst_seq[t + 2] = s2 + b_val;
                            dst_seq[t + 3] = s3 + b_val;
                            t += 4;
                        }
                    }
                    while t < seq_len {
                        let xt = &x_batch[t * cols..(t + 1) * cols];
                        dst_seq[t] = dot_f32_slices(w_row, xt, use_avx2) + b_val;
                        t += 1;
                    }
                }
            },
        );

    for t in 0..seq_len {
        let base = t * rows;
        for r in 0..rows {
            out[base + r] = row_major[r * seq_len + t];
        }
    }
}

// ---------------------------------------------------------------------------
// 5. Qwen2.5 Transformer Primitives (RMSNorm, NeoX RoPE, GQA, SwiGLU)
// ---------------------------------------------------------------------------

#[inline(always)]
fn rmsnorm(out: &mut [f32], x: &[f32], weight: &[f32], eps: f32) {
    let mut ss = 0.0f32;
    for &v in x {
        ss += v * v;
    }
    let inv = 1.0f32 / (ss / (x.len() as f32) + eps).sqrt();
    for i in 0..x.len() {
        out[i] = x[i] * inv * weight[i];
    }
}

#[inline(always)]
fn apply_rope_neox(vec: &mut [f32], pos: usize, n_heads: usize, head_dim: usize, theta: f32) {
    let half = head_dim / 2;
    let pos_f = pos as f32;
    for h in 0..n_heads {
        let base = h * head_dim;
        for i in 0..half {
            let freq = 1.0f32 / theta.powf((2 * i) as f32 / (head_dim as f32));
            let angle = pos_f * freq;
            let (sin_a, cos_a) = angle.sin_cos();
            let x0 = vec[base + i];
            let x1 = vec[base + i + half];
            vec[base + i] = x0 * cos_a - x1 * sin_a;
            vec[base + i + half] = x0 * sin_a + x1 * cos_a;
        }
    }
}

#[inline(always)]
fn silu(x: f32) -> f32 {
    x / (1.0f32 + (-x).exp())
}

// ---------------------------------------------------------------------------
// 6. Native GGUF Qwen2 Model + KV-Cache Forward Pass (Single & Batched Prefill)
// ---------------------------------------------------------------------------

struct LayerTensors {
    attn_norm: Vec<f32>,
    wq: TensorInfo,
    bq: Vec<f32>,
    wk: TensorInfo,
    bk: Vec<f32>,
    wv: TensorInfo,
    bv: Vec<f32>,
    wo: TensorInfo,
    ffn_norm: Vec<f32>,
    w_gate: TensorInfo,
    w_up: TensorInfo,
    w_down: TensorInfo,
}

pub struct NativeGgufModel {
    backing: GgufBacking,
    pub config: Qwen2Config,
    token_embd: TensorInfo,
    output_weight: TensorInfo,
    output_norm: Vec<f32>,
    layers: Vec<LayerTensors>,
    pub tokenizer: NativeBpeTokenizer,
    /// Pre-filtered ASCII/LLVM-IR + special stop token IDs for sparse LM-head scoring.
    pub ir_vocab_ids: Vec<u32>,
    use_avx2: bool,
}

/// Persistent reusable decode scratchpad — eliminates all per-token `Vec` allocations.
pub struct DecodeScratch {
    x: Vec<f32>,
    xb: Vec<f32>,
    q8_d: Vec<Q8KBlock>,
    q8_ff: Vec<Q8KBlock>,
    qkv: Vec<f32>,
    attn_out: Vec<f32>,
    proj: Vec<f32>,
    gate: Vec<f32>,
    scores: Vec<f32>,
    pub logits: Vec<f32>,
}

impl DecodeScratch {
    pub fn new(cfg: &Qwen2Config, max_seq: usize) -> Self {
        let d = cfg.d_model;
        let kv_dim = cfg.n_kv_heads * cfg.head_dim;
        Self {
            x: vec![0.0f32; d],
            xb: vec![0.0f32; d],
            q8_d: vec![Q8KBlock::default(); if d % 256 == 0 { d / 256 } else { 0 }],
            q8_ff: vec![Q8KBlock::default(); if cfg.d_ff % 256 == 0 { cfg.d_ff / 256 } else { 0 }],
            qkv: vec![0.0f32; d + 2 * kv_dim],
            attn_out: vec![0.0f32; d],
            proj: vec![0.0f32; d],
            gate: vec![0.0f32; cfg.d_ff],
            scores: vec![0.0f32; max_seq],
            logits: vec![0.0f32; cfg.vocab_size],
        }
    }
}

pub struct NativeKvCache {
    pub max_seq: usize,
    pub kv_dim: usize,
    pub k: Vec<Vec<f32>>,
    pub v: Vec<Vec<f32>>,
}

impl NativeKvCache {
    pub fn new(cfg: &Qwen2Config, max_seq: usize) -> Self {
        let kv_dim = cfg.n_kv_heads * cfg.head_dim;
        Self {
            max_seq,
            kv_dim,
            k: vec![vec![0.0f32; max_seq * kv_dim]; cfg.n_layers],
            v: vec![vec![0.0f32; max_seq * kv_dim]; cfg.n_layers],
        }
    }

    /// Clone a pre-computed prompt prefix KV cache into a larger cache for fast suffix prefill + decode.
    pub fn from_prefix(prefix: &NativeKvCache, prefix_len: usize, new_max_seq: usize) -> Self {
        let kv_dim = prefix.kv_dim;
        let copy_elems = prefix_len * kv_dim;
        let mut k = Vec::with_capacity(prefix.k.len());
        let mut v = Vec::with_capacity(prefix.v.len());
        for l in 0..prefix.k.len() {
            let mut kl = vec![0.0f32; new_max_seq * kv_dim];
            let mut vl = vec![0.0f32; new_max_seq * kv_dim];
            kl[..copy_elems].copy_from_slice(&prefix.k[l][..copy_elems]);
            vl[..copy_elems].copy_from_slice(&prefix.v[l][..copy_elems]);
            k.push(kl);
            v.push(vl);
        }
        Self {
            max_seq: new_max_seq,
            kv_dim,
            k,
            v,
        }
    }
}

impl NativeGgufModel {
    pub fn from_file(path: &Path) -> Result<Self, EngineError> {
        let file = File::open(path).map_err(|_| EngineError::ModelNotFound(path.to_path_buf()))?;
        let mmap = unsafe {
            Mmap::map(&file).map_err(|e| EngineError::InferenceFailed(format!("mmap failed: {}", e)))?
        };
        Self::from_backing(GgufBacking::Mapped(mmap))
    }

    pub fn from_static_bytes(bytes: &'static [u8]) -> Result<Self, EngineError> {
        Self::from_backing(GgufBacking::Static(bytes))
    }

    fn read_f32_vec(buf: &[u8], ti: &TensorInfo) -> Vec<f32> {
        let n: usize = ti.dims.iter().product();
        let mut out = vec![0.0f32; n];
        let slice = &buf[ti.data_offset..ti.data_offset + n * 4];
        for i in 0..n {
            out[i] = f32::from_le_bytes([
                slice[i * 4],
                slice[i * 4 + 1],
                slice[i * 4 + 2],
                slice[i * 4 + 3],
            ]);
        }
        out
    }

    fn from_backing(backing: GgufBacking) -> Result<Self, EngineError> {
        let (config, tensors, vocab, merges) = {
            let buf = backing.as_bytes();
            if buf.len() < 24 || &buf[0..4] != b"GGUF" {
                return Err(EngineError::InferenceFailed("Invalid GGUF magic".into()));
            }
            let mut cur = Cursor::new(buf);
            cur.skip(4)?;
            let _version = cur.read_u32()?;
            let n_tensors = cur.read_u64()? as usize;
            let n_kv = cur.read_u64()? as usize;

            let mut n_layers = 28usize;
            let mut d_model = 1536usize;
            let mut d_ff = 8960usize;
            let mut n_heads = 12usize;
            let mut n_kv_heads = 2usize;
            let mut rope_theta = 1_000_000.0f32;
            let mut rms_eps = 1e-6f32;
            let mut eos_token_id = 151643u32;
            let mut alignment = 32usize;
            let mut vocab: Vec<String> = Vec::new();
            let mut merges: Vec<String> = Vec::new();

            for _ in 0..n_kv {
                let key = cur.read_string()?;
                let vtype = cur.read_u32()?;
                match key.as_str() {
                    "general.alignment" if vtype == 4 => alignment = cur.read_u32()? as usize,
                    "qwen2.block_count" if vtype == 4 => n_layers = cur.read_u32()? as usize,
                    "qwen2.embedding_length" if vtype == 4 => d_model = cur.read_u32()? as usize,
                    "qwen2.feed_forward_length" if vtype == 4 => d_ff = cur.read_u32()? as usize,
                    "qwen2.attention.head_count" if vtype == 4 => n_heads = cur.read_u32()? as usize,
                    "qwen2.attention.head_count_kv" if vtype == 4 => n_kv_heads = cur.read_u32()? as usize,
                    "qwen2.rope.freq_base" if vtype == 6 => rope_theta = cur.read_f32()?,
                    "qwen2.attention.layer_norm_rms_epsilon" if vtype == 6 => rms_eps = cur.read_f32()?,
                    "tokenizer.ggml.eos_token_id" if vtype == 4 => eos_token_id = cur.read_u32()?,
                    "tokenizer.ggml.tokens" if vtype == 9 => {
                        let et = cur.read_u32()?;
                        let cnt = cur.read_u64()? as usize;
                        if et == 8 {
                            vocab.reserve(cnt);
                            for _ in 0..cnt {
                                vocab.push(cur.read_string()?);
                            }
                        } else {
                            return Err(EngineError::InferenceFailed("Non-string GGUF vocab".into()));
                        }
                    }
                    "tokenizer.ggml.merges" if vtype == 9 => {
                        let et = cur.read_u32()?;
                        let cnt = cur.read_u64()? as usize;
                        if et == 8 {
                            merges.reserve(cnt);
                            for _ in 0..cnt {
                                merges.push(cur.read_string()?);
                            }
                        } else {
                            return Err(EngineError::InferenceFailed("Non-string GGUF merges".into()));
                        }
                    }
                    _ => cur.skip_value(vtype)?,
                }
            }

            let mut raw_tensors: Vec<(String, Vec<usize>, GgmlType, usize)> = Vec::with_capacity(n_tensors);
            for _ in 0..n_tensors {
                let name = cur.read_string()?;
                let ndims = cur.read_u32()? as usize;
                let mut dims = Vec::with_capacity(ndims);
                for _ in 0..ndims {
                    dims.push(cur.read_u64()? as usize);
                }
                let qtype = GgmlType::from_u32(cur.read_u32()?)?;
                let rel_off = cur.read_u64()? as usize;
                raw_tensors.push((name, dims, qtype, rel_off));
            }

            let data_start = (cur.pos + alignment - 1) & !(alignment - 1);
            let mut tensors = HashMap::with_capacity(n_tensors);
            for (name, dims, qtype, rel_off) in raw_tensors {
                tensors.insert(
                    name,
                    TensorInfo {
                        dims,
                        qtype,
                        data_offset: data_start + rel_off,
                    },
                );
            }

            let vocab_size = if !vocab.is_empty() {
                vocab.len()
            } else {
                tensors
                    .get("token_embd.weight")
                    .and_then(|t| t.dims.get(1).copied())
                    .unwrap_or(151936)
            };

            let config = Qwen2Config {
                n_layers,
                d_model,
                d_ff,
                n_heads,
                n_kv_heads,
                head_dim: d_model / n_heads,
                vocab_size,
                rope_theta,
                rms_eps,
                eos_token_id,
            };
            (config, tensors, vocab, merges)
        };

        let buf = backing.as_bytes();
        let req = |name: &str| -> Result<TensorInfo, EngineError> {
            tensors
                .get(name)
                .cloned()
                .ok_or_else(|| EngineError::InferenceFailed(format!("Missing GGUF tensor '{}'", name)))
        };

        let token_embd = req("token_embd.weight")?;
        let output_weight = tensors
            .get("output.weight")
            .cloned()
            .unwrap_or_else(|| token_embd.clone());
        let output_norm = Self::read_f32_vec(buf, &req("output_norm.weight")?);

        let mut layers = Vec::with_capacity(config.n_layers);
        for l in 0..config.n_layers {
            layers.push(LayerTensors {
                attn_norm: Self::read_f32_vec(buf, &req(&format!("blk.{}.attn_norm.weight", l))?),
                wq: req(&format!("blk.{}.attn_q.weight", l))?,
                bq: Self::read_f32_vec(buf, &req(&format!("blk.{}.attn_q.bias", l))?),
                wk: req(&format!("blk.{}.attn_k.weight", l))?,
                bk: Self::read_f32_vec(buf, &req(&format!("blk.{}.attn_k.bias", l))?),
                wv: req(&format!("blk.{}.attn_v.weight", l))?,
                bv: Self::read_f32_vec(buf, &req(&format!("blk.{}.attn_v.bias", l))?),
                wo: req(&format!("blk.{}.attn_output.weight", l))?,
                ffn_norm: Self::read_f32_vec(buf, &req(&format!("blk.{}.ffn_norm.weight", l))?),
                w_gate: req(&format!("blk.{}.ffn_gate.weight", l))?,
                w_up: req(&format!("blk.{}.ffn_up.weight", l))?,
                w_down: req(&format!("blk.{}.ffn_down.weight", l))?,
            });
        }

        #[cfg(target_arch = "x86_64")]
        let use_avx2 = std::is_x86_feature_detected!("avx2") && std::is_x86_feature_detected!("fma");
        #[cfg(not(target_arch = "x86_64"))]
        let use_avx2 = false;

        let tokenizer = NativeBpeTokenizer::new(vocab, merges);

        let im_end_id = tokenizer.token_id("<|im_end|>");
        let endoftext_id = tokenizer.token_id("<|endoftext|>");

        // Build compact ASCII/LLVM-IR + ChatML/EOS vocabulary index once at load time
        // so IR synthesis never wastes RAM bandwidth scoring non-ASCII CJK/emoji rows.
        let mut ir_vocab_ids = Vec::with_capacity(config.vocab_size);
        for tid in 0..config.vocab_size as u32 {
            if tid == config.eos_token_id || Some(tid) == endoftext_id || Some(tid) == im_end_id {
                ir_vocab_ids.push(tid);
                continue;
            }
            let piece = tokenizer.decode(&[tid]);
            if !piece.is_empty()
                && piece
                    .bytes()
                    .all(|b| (0x20..=0x7E).contains(&b) || b == b'\n' || b == b'\r' || b == b'\t')
            {
                ir_vocab_ids.push(tid);
            }
        }

        Ok(Self {
            backing,
            config,
            token_embd,
            output_weight,
            output_norm,
            layers,
            tokenizer,
            ir_vocab_ids,
            use_avx2,
        })
    }

    /// Batched prompt prefill: processes all `prompt_ids` in ONE pass over the 941 MB weights,
    /// populates `kv`, and computes logits for the final prompt token.
    pub fn forward_prefill_batch(
        &self,
        prompt_ids: &[u32],
        start_pos: usize,
        kv: &mut NativeKvCache,
    ) -> Vec<f32> {
        self.forward_prefill_batch_opt(prompt_ids, start_pos, kv, true, false)
    }

    /// Batched prompt prefill for LLVM IR synthesis (scores only ASCII/IR + stop tokens in the LM head).
    pub fn forward_prefill_batch_ir(
        &self,
        prompt_ids: &[u32],
        start_pos: usize,
        kv: &mut NativeKvCache,
    ) -> Vec<f32> {
        self.forward_prefill_batch_opt(prompt_ids, start_pos, kv, true, true)
    }

    /// Prefill a shared prompt prefix into `kv` without computing the LM head.
    pub fn forward_prefill_prefix(&self, prefix_ids: &[u32], kv: &mut NativeKvCache) {
        let _ = self.forward_prefill_batch_opt(prefix_ids, 0, kv, false, false);
    }

    fn forward_prefill_batch_opt(
        &self,
        prompt_ids: &[u32],
        start_pos: usize,
        kv: &mut NativeKvCache,
        compute_logits: bool,
        ir_vocab_only: bool,
    ) -> Vec<f32> {
        let s = prompt_ids.len();
        if s == 0 {
            return Vec::new();
        }
        if s == 1 {
            let mut scratch = DecodeScratch::new(&self.config, start_pos + 2);
            self.forward_token_with_scratch(prompt_ids[0], start_pos, kv, &mut scratch, compute_logits, ir_vocab_only);
            return if compute_logits { scratch.logits } else { Vec::new() };
        }

        let cfg = &self.config;
        let buf = self.backing.as_bytes();
        let d = cfg.d_model;
        let kv_dim = cfg.n_kv_heads * cfg.head_dim;
        let kv_mul = cfg.n_heads / cfg.n_kv_heads;
        let inv_sqrt_hd = 1.0f32 / (cfg.head_dim as f32).sqrt();
        let nb_d = if d % 256 == 0 { d / 256 } else { 0 };
        let nb_ff = if cfg.d_ff % 256 == 0 { cfg.d_ff / 256 } else { 0 };

        // 1. Embed all `s` tokens
        let mut x = vec![0.0f32; s * d];
        let emb_row_bytes = (d / self.token_embd.qtype.block_elems()) * self.token_embd.qtype.block_bytes();
        for (t, &tid) in prompt_ids.iter().enumerate() {
            let emb_off = self.token_embd.data_offset + (tid as usize) * emb_row_bytes;
            dequant_row_any(&buf[emb_off..emb_off + emb_row_bytes], self.token_embd.qtype, &mut x[t * d..(t + 1) * d]);
        }

        let mut xb = vec![0.0f32; s * d];
        let mut xb_q8 = vec![Q8KBlock::default(); s * nb_d];
        let mut q = vec![0.0f32; s * d];
        let mut k = vec![0.0f32; s * kv_dim];
        let mut v = vec![0.0f32; s * kv_dim];
        let mut attn_out = vec![0.0f32; s * d];
        let mut proj = vec![0.0f32; s * d];
        let mut gate = vec![0.0f32; s * cfg.d_ff];
        let mut gate_q8 = vec![Q8KBlock::default(); s * nb_ff];
        let mut up = vec![0.0f32; s * cfg.d_ff];
        // Single reusable transpose scratch buffer across all 28 layers × 7 projections!
        let mut row_major = vec![0.0f32; cfg.d_ff.max(d) * s];

        for (l_idx, layer) in self.layers.iter().enumerate() {
            if crate::is_inference_cancelled() {
                return vec![0.0f32; cfg.vocab_size];
            }
            for t in 0..s {
                rmsnorm(&mut xb[t * d..(t + 1) * d], &x[t * d..(t + 1) * d], &layer.attn_norm, cfg.rms_eps);
                quantize_row_q8_k(&xb[t * d..(t + 1) * d], &mut xb_q8[t * nb_d..(t + 1) * nb_d]);
            }

            matmul_batch_q8k(&mut q, &mut row_major, d, &buf[layer.wq.data_offset..], layer.wq.qtype, &xb, &xb_q8, d, Some(&layer.bq), self.use_avx2);
            matmul_batch_q8k(&mut k, &mut row_major, kv_dim, &buf[layer.wk.data_offset..], layer.wk.qtype, &xb, &xb_q8, d, Some(&layer.bk), self.use_avx2);
            matmul_batch_q8k(&mut v, &mut row_major, kv_dim, &buf[layer.wv.data_offset..], layer.wv.qtype, &xb, &xb_q8, d, Some(&layer.bv), self.use_avx2);

            for t in 0..s {
                let pos = start_pos + t;
                apply_rope_neox(&mut q[t * d..(t + 1) * d], pos, cfg.n_heads, cfg.head_dim, cfg.rope_theta);
                apply_rope_neox(&mut k[t * kv_dim..(t + 1) * kv_dim], pos, cfg.n_kv_heads, cfg.head_dim, cfg.rope_theta);
                let cache_off = pos * kv_dim;
                kv.k[l_idx][cache_off..cache_off + kv_dim].copy_from_slice(&k[t * kv_dim..(t + 1) * kv_dim]);
                kv.v[l_idx][cache_off..cache_off + kv_dim].copy_from_slice(&v[t * kv_dim..(t + 1) * kv_dim]);
            }

            // Causal GQA across all `s` tokens in parallel
            let k_cache = &kv.k[l_idx];
            let v_cache = &kv.v[l_idx];
            let use_avx2 = self.use_avx2;
            attn_out.par_chunks_mut(d).enumerate().for_each(|(t, out_t)| {
                let pos = start_pos + t;
                let qt_all = &q[t * d..(t + 1) * d];
                let mut scores = vec![0.0f32; pos + 1];
                for h in 0..cfg.n_heads {
                    let qh = &qt_all[h * cfg.head_dim..(h + 1) * cfg.head_dim];
                    let kv_head_off = (h / kv_mul) * cfg.head_dim;
                    let mut max_s = f32::NEG_INFINITY;
                    for prev in 0..=pos {
                        let kt = &k_cache[prev * kv_dim + kv_head_off..prev * kv_dim + kv_head_off + cfg.head_dim];
                        let sc = dot_f32_slices(qh, kt, use_avx2) * inv_sqrt_hd;
                        scores[prev] = sc;
                        if sc > max_s {
                            max_s = sc;
                        }
                    }
                    let mut sum_exp = 0.0f32;
                    for prev in 0..=pos {
                        let e = (scores[prev] - max_s).exp();
                        scores[prev] = e;
                        sum_exp += e;
                    }
                    let inv_sum = 1.0f32 / sum_exp;
                    let oh = &mut out_t[h * cfg.head_dim..(h + 1) * cfg.head_dim];
                    oh.fill(0.0);
                    for prev in 0..=pos {
                        let w = scores[prev] * inv_sum;
                        let vt = &v_cache[prev * kv_dim + kv_head_off..prev * kv_dim + kv_head_off + cfg.head_dim];
                        for i in 0..cfg.head_dim {
                            oh[i] += w * vt[i];
                        }
                    }
                }
            });

            for t in 0..s {
                quantize_row_q8_k(&attn_out[t * d..(t + 1) * d], &mut xb_q8[t * nb_d..(t + 1) * nb_d]);
            }
            matmul_batch_q8k(&mut proj, &mut row_major, d, &buf[layer.wo.data_offset..], layer.wo.qtype, &attn_out, &xb_q8, d, None, self.use_avx2);
            for i in 0..s * d {
                x[i] += proj[i];
            }

            for t in 0..s {
                rmsnorm(&mut xb[t * d..(t + 1) * d], &x[t * d..(t + 1) * d], &layer.ffn_norm, cfg.rms_eps);
                quantize_row_q8_k(&xb[t * d..(t + 1) * d], &mut xb_q8[t * nb_d..(t + 1) * nb_d]);
            }
            matmul_batch_q8k(&mut gate, &mut row_major, cfg.d_ff, &buf[layer.w_gate.data_offset..], layer.w_gate.qtype, &xb, &xb_q8, d, None, self.use_avx2);
            matmul_batch_q8k(&mut up, &mut row_major, cfg.d_ff, &buf[layer.w_up.data_offset..], layer.w_up.qtype, &xb, &xb_q8, d, None, self.use_avx2);
            for i in 0..s * cfg.d_ff {
                gate[i] = silu(gate[i]) * up[i];
            }
            for t in 0..s {
                quantize_row_q8_k(&gate[t * cfg.d_ff..(t + 1) * cfg.d_ff], &mut gate_q8[t * nb_ff..(t + 1) * nb_ff]);
            }
            matmul_batch_q8k(&mut proj, &mut row_major, d, &buf[layer.w_down.data_offset..], layer.w_down.qtype, &gate, &gate_q8, cfg.d_ff, None, self.use_avx2);
            for i in 0..s * d {
                x[i] += proj[i];
            }
        }

        if !compute_logits {
            return Vec::new();
        }

        // Compute logits only for the LAST prompt token!
        let mut last_norm = vec![0.0f32; d];
        let mut last_q8 = vec![Q8KBlock::default(); nb_d];
        rmsnorm(&mut last_norm, &x[(s - 1) * d..s * d], &self.output_norm, cfg.rms_eps);
        quantize_row_q8_k(&last_norm, &mut last_q8);
        let mut logits = vec![0.0f32; cfg.vocab_size];
        if ir_vocab_only && !self.ir_vocab_ids.is_empty() {
            matvec_quant_subset_q8k(
                &mut logits,
                &self.ir_vocab_ids,
                &buf[self.output_weight.data_offset..],
                self.output_weight.qtype,
                &last_norm,
                &last_q8,
                self.use_avx2,
            );
        } else {
            matvec_quant_q8k(
                &mut logits,
                &buf[self.output_weight.data_offset..],
                self.output_weight.qtype,
                &last_norm,
                &last_q8,
                None,
                self.use_avx2,
            );
        }
        logits
    }

    /// Zero-allocation single-token autoregressive decode step (`batch = 1`) using `DecodeScratch`,
    /// AVX2 `Q4_K/Q6_K × Q8_K` integer SIMD, fused QKV + fused Gate/Up/SwiGLU, and optional ASCII/IR LM head.
    pub fn forward_token_with_scratch(
        &self,
        token_id: u32,
        pos: usize,
        kv: &mut NativeKvCache,
        sc: &mut DecodeScratch,
        compute_logits: bool,
        ir_vocab_only: bool,
    ) {
        let cfg = &self.config;
        let buf = self.backing.as_bytes();
        let d = cfg.d_model;
        let kv_dim = cfg.n_kv_heads * cfg.head_dim;

        let emb_row_bytes = (d / self.token_embd.qtype.block_elems()) * self.token_embd.qtype.block_bytes();
        let emb_off = self.token_embd.data_offset + (token_id as usize) * emb_row_bytes;
        dequant_row_any(&buf[emb_off..emb_off + emb_row_bytes], self.token_embd.qtype, &mut sc.x);

        if sc.scores.len() <= pos {
            sc.scores.resize(pos + 64, 0.0);
        }

        let kv_mul = cfg.n_heads / cfg.n_kv_heads;
        let inv_sqrt_hd = 1.0f32 / (cfg.head_dim as f32).sqrt();
        let use_avx2 = self.use_avx2;

        for (l_idx, layer) in self.layers.iter().enumerate() {
            if crate::is_inference_cancelled() {
                return;
            }
            rmsnorm(&mut sc.xb, &sc.x, &layer.attn_norm, cfg.rms_eps);
            quantize_row_q8_k(&sc.xb, &mut sc.q8_d);

            // Fused Q + K + V projection in ONE Rayon parallel dispatch (1 barrier instead of 3!)
            let wq_bytes = &buf[layer.wq.data_offset..];
            let wk_bytes = &buf[layer.wk.data_offset..];
            let wv_bytes = &buf[layer.wv.data_offset..];
            let wq_row = (d / layer.wq.qtype.block_elems()) * layer.wq.qtype.block_bytes();
            let wk_row = (d / layer.wk.qtype.block_elems()) * layer.wk.qtype.block_bytes();
            let wv_row = (d / layer.wv.qtype.block_elems()) * layer.wv.qtype.block_bytes();
            let xb_ref = &sc.xb;
            let q8_ref = &sc.q8_d;
            sc.qkv.par_chunks_mut(32).enumerate().for_each(|(c_idx, chunk)| {
                let base_r = c_idx * 32;
                for (i, dst) in chunk.iter_mut().enumerate() {
                    let r = base_r + i;
                    if r < d {
                        let rb = &wq_bytes[r * wq_row..(r + 1) * wq_row];
                        *dst = dot_quant_q8k(rb, layer.wq.qtype, xb_ref, q8_ref, use_avx2) + layer.bq[r];
                    } else if r < d + kv_dim {
                        let kr = r - d;
                        let rb = &wk_bytes[kr * wk_row..(kr + 1) * wk_row];
                        *dst = dot_quant_q8k(rb, layer.wk.qtype, xb_ref, q8_ref, use_avx2) + layer.bk[kr];
                    } else {
                        let vr = r - d - kv_dim;
                        let rb = &wv_bytes[vr * wv_row..(vr + 1) * wv_row];
                        *dst = dot_quant_q8k(rb, layer.wv.qtype, xb_ref, q8_ref, use_avx2) + layer.bv[vr];
                    }
                }
            });

            let (q_slice, kv_rest) = sc.qkv.split_at_mut(d);
            let (k_slice, v_slice) = kv_rest.split_at_mut(kv_dim);

            apply_rope_neox(q_slice, pos, cfg.n_heads, cfg.head_dim, cfg.rope_theta);
            apply_rope_neox(k_slice, pos, cfg.n_kv_heads, cfg.head_dim, cfg.rope_theta);

            let cache_off = pos * kv_dim;
            kv.k[l_idx][cache_off..cache_off + kv_dim].copy_from_slice(k_slice);
            kv.v[l_idx][cache_off..cache_off + kv_dim].copy_from_slice(v_slice);

            let k_cache = &kv.k[l_idx];
            let v_cache = &kv.v[l_idx];
            for h in 0..cfg.n_heads {
                let qh = &q_slice[h * cfg.head_dim..(h + 1) * cfg.head_dim];
                let kv_head_off = (h / kv_mul) * cfg.head_dim;
                let mut max_s = f32::NEG_INFINITY;
                for t in 0..=pos {
                    let kt = &k_cache[t * kv_dim + kv_head_off..t * kv_dim + kv_head_off + cfg.head_dim];
                    let s = dot_f32_slices(qh, kt, use_avx2) * inv_sqrt_hd;
                    sc.scores[t] = s;
                    if s > max_s {
                        max_s = s;
                    }
                }
                let mut sum_exp = 0.0f32;
                for t in 0..=pos {
                    let e = (sc.scores[t] - max_s).exp();
                    sc.scores[t] = e;
                    sum_exp += e;
                }
                let inv_sum = 1.0f32 / sum_exp;
                let oh = &mut sc.attn_out[h * cfg.head_dim..(h + 1) * cfg.head_dim];
                oh.fill(0.0);
                for t in 0..=pos {
                    let w = sc.scores[t] * inv_sum;
                    let vt = &v_cache[t * kv_dim + kv_head_off..t * kv_dim + kv_head_off + cfg.head_dim];
                    for i in 0..cfg.head_dim {
                        oh[i] += w * vt[i];
                    }
                }
            }

            quantize_row_q8_k(&sc.attn_out, &mut sc.q8_d);
            matvec_quant_q8k(&mut sc.proj, &buf[layer.wo.data_offset..], layer.wo.qtype, &sc.attn_out, &sc.q8_d, None, use_avx2);
            for i in 0..d {
                sc.x[i] += sc.proj[i];
            }

            rmsnorm(&mut sc.xb, &sc.x, &layer.ffn_norm, cfg.rms_eps);
            quantize_row_q8_k(&sc.xb, &mut sc.q8_d);
            // Fused Gate + Up + SwiGLU in ONE Rayon dispatch (1 barrier instead of 2!)
            matvec_gate_up_swiglu_q8k(
                &mut sc.gate,
                &buf[layer.w_gate.data_offset..],
                layer.w_gate.qtype,
                &buf[layer.w_up.data_offset..],
                layer.w_up.qtype,
                &sc.xb,
                &sc.q8_d,
                use_avx2,
            );
            quantize_row_q8_k(&sc.gate, &mut sc.q8_ff);
            matvec_quant_q8k(&mut sc.proj, &buf[layer.w_down.data_offset..], layer.w_down.qtype, &sc.gate, &sc.q8_ff, None, use_avx2);
            for i in 0..d {
                sc.x[i] += sc.proj[i];
            }
        }

        if !compute_logits {
            return;
        }

        rmsnorm(&mut sc.xb, &sc.x, &self.output_norm, cfg.rms_eps);
        quantize_row_q8_k(&sc.xb, &mut sc.q8_d);
        if ir_vocab_only && !self.ir_vocab_ids.is_empty() {
            matvec_quant_subset_q8k(
                &mut sc.logits,
                &self.ir_vocab_ids,
                &buf[self.output_weight.data_offset..],
                self.output_weight.qtype,
                &sc.xb,
                &sc.q8_d,
                use_avx2,
            );
        } else {
            matvec_quant_q8k(
                &mut sc.logits,
                &buf[self.output_weight.data_offset..],
                self.output_weight.qtype,
                &sc.xb,
                &sc.q8_d,
                None,
                use_avx2,
            );
        }
    }

    /// Single-token autoregressive decode step (`batch = 1`).
    pub fn forward_token(
        &self,
        token_id: u32,
        pos: usize,
        kv: &mut NativeKvCache,
        compute_logits: bool,
    ) -> Vec<f32> {
        let mut sc = DecodeScratch::new(&self.config, pos + 2);
        self.forward_token_with_scratch(token_id, pos, kv, &mut sc, compute_logits, false);
        if compute_logits { sc.logits } else { Vec::new() }
    }

    pub fn is_stop_token(&self, tid: u32) -> bool {
        tid == self.config.eos_token_id
            || self.tokenizer.token_id("<|im_end|>") == Some(tid)
            || self.tokenizer.token_id("<|endoftext|>") == Some(tid)
    }

    pub fn argmax(logits: &[f32]) -> u32 {
        let mut best_i = 0usize;
        let mut best_v = f32::NEG_INFINITY;
        for (i, &v) in logits.iter().enumerate() {
            if v > best_v {
                best_v = v;
                best_i = i;
            }
        }
        best_i as u32
    }

    /// Deterministic temperature sampler (greedy `argmax` when `temp <= 0.05`, softmax sampling otherwise).
    pub fn sample_token(logits: &[f32], temp: f32, rng_state: &mut u64) -> u32 {
        if temp <= 0.05 || logits.is_empty() {
            return Self::argmax(logits);
        }
        let mut max_v = f32::NEG_INFINITY;
        for &v in logits {
            if v > max_v {
                max_v = v;
            }
        }
        let inv_t = 1.0f32 / temp;
        let mut sum = 0.0f64;
        let mut probs = Vec::with_capacity(logits.len());
        for &v in logits {
            let p = (((v - max_v) * inv_t).exp()) as f64;
            sum += p;
            probs.push(p);
        }
        // xorshift64* PRNG
        let mut x = *rng_state;
        x ^= x >> 12;
        x ^= x << 25;
        x ^= x >> 27;
        *rng_state = x;
        let r = ((x.wrapping_mul(0x2545_F491_4F6C_DD1D) >> 11) as f64)
            * (1.0 / ((1u64 << 53) as f64))
            * sum;

        let mut acc = 0.0f64;
        for (i, p) in probs.into_iter().enumerate() {
            acc += p;
            if acc >= r {
                return i as u32;
            }
        }
        Self::argmax(logits)
    }
}

#[cfg(test)]
mod tests {
    use super::*;
    use std::path::PathBuf;
    use std::time::Instant;

    #[test]
    fn test_native_gguf_q4k_q6k_qwen2_live_parity() {
        let model_path = PathBuf::from(env!("CARGO_MANIFEST_DIR"))
            .join("../../models/omni-coder.gguf");
        if !model_path.exists() {
            eprintln!("Skipping native GGUF live test: {:?} not present", model_path);
            return;
        }

        let env = crate::SsaContextEnvelope {
            target_abi: "x86_64-pc-linux-gnu".to_string(),
            enclosing_fn: "main".to_string(),
            return_type: "i32".to_string(),
            next_ssa_idx: 5,
            active_symbols: vec![crate::SsaVariable {
                name: "line".to_string(),
                llvm_name: "%var_line_1".to_string(),
                type_hint: "i8*".to_string(),
            }],
            struct_definitions: vec![],
            raw_intent: "line = Console.ReadLine()".to_string(),
            idiom_hint: Some("ForeignModuleAssignment".to_string()),
            ecosystem_context: Some("csharp (module: System)".to_string()),
            import_chain: vec![],
            physical_source: Some("line = Console.ReadLine()".to_string()),
            anchor_id: None,
            concurrency_mode: None,
            yield_expectation: None,
            action_directive: None,
            lifetime_context: None,
        };
        let prompt = format!(
            "<|im_start|>system\n{}<|im_end|>\n<|im_start|>user\n{}<|im_end|>\n<|im_start|>assistant\n",
            crate::dataset_generator::DEFAULT_IR_SYSTEM_PROMPT,
            env.to_prompt_micro_tags()
        );

        let t0 = Instant::now();
        let model = NativeGgufModel::from_file(&model_path).expect("Native GGUF load");
        let native_load_ms = t0.elapsed().as_secs_f64() * 1000.0;

        let prompt_ids = model.tokenizer.encode(&prompt);
        let mut kv = NativeKvCache::new(&model.config, prompt_ids.len() + 96);
        let mut scratch = DecodeScratch::new(&model.config, prompt_ids.len() + 96);

        let t_prefill = Instant::now();
        let logits = model.forward_prefill_batch_ir(&prompt_ids, 0, &mut kv);
        let native_prefill_ms = t_prefill.elapsed().as_secs_f64() * 1000.0;

        let t_gen = Instant::now();
        let mut gen_ids = Vec::new();
        let mut next_tok = NativeGgufModel::argmax(&logits);
        for step in 0..80 {
            if model.is_stop_token(next_tok) {
                break;
            }
            gen_ids.push(next_tok);
            let pos = prompt_ids.len() + step;
            model.forward_token_with_scratch(next_tok, pos, &mut kv, &mut scratch, true, true);
            next_tok = NativeGgufModel::argmax(&scratch.logits);
        }
        let native_gen_ms = t_gen.elapsed().as_secs_f64() * 1000.0;
        let native_tok_s = (gen_ids.len() as f64) / (native_gen_ms / 1000.0).max(1e-6);
        let native_decoded = model.tokenizer.decode(&gen_ids);

        eprintln!(
            "[NATIVE ZERO-CANDLE GGUF] load={:.1}ms | prefill({}t)={:.1}ms | decode({}t)={:.1} tok/s | avx2={}\nOutput:\n{}",
            native_load_ms, prompt_ids.len(), native_prefill_ms, gen_ids.len(), native_tok_s, model.use_avx2, native_decoded
        );
        assert!(
            native_decoded.contains("@__omni_input"),
            "Native GGUF Qwen2.5 engine must synthesize @__omni_input! Got:\n{}",
            native_decoded
        );
    }

    #[test]
    fn test_q4k_q6k_q8k_avx2_accuracy() {
        let mut x = vec![0.0f32; 512];
        for (i, v) in x.iter_mut().enumerate() {
            *v = ((i as f32 * 0.37).sin() * 2.5) + ((i as f32 * 0.13).cos() * 0.7);
        }
        let mut q8 = vec![Q8KBlock::default(); 2];
        quantize_row_q8_k(&x, &mut q8);

        // Synthetic Q4_K blocks (2 × 144 bytes)
        let mut q4_bytes = vec![0u8; 2 * 144];
        for b in 0..2 {
            let off = b * 144;
            // d = 0.25 (f16 0x3400), dmin = 0.125 (f16 0x3000)
            q4_bytes[off..off + 2].copy_from_slice(&0x3400u16.to_le_bytes());
            q4_bytes[off + 2..off + 4].copy_from_slice(&0x3000u16.to_le_bytes());
            for j in 0..12 {
                q4_bytes[off + 4 + j] = ((j * 7 + b * 3 + 5) & 0x3F) as u8;
            }
            for j in 0..128 {
                q4_bytes[off + 16 + j] = ((j * 13 + b * 11 + 3) & 0xFF) as u8;
            }
        }
        let ref_q4 = dot_q4_k(&q4_bytes, &x, false);
        let fast_q4 = dot_quant_q8k(&q4_bytes, GgmlType::Q4K, &x, &q8, true);
        let rel_q4 = (ref_q4 - fast_q4).abs() / ref_q4.abs().max(1e-3);
        assert!(
            rel_q4 < 0.02,
            "Q4_K×Q8_K mismatch: ref={} fast={} rel={}",
            ref_q4, fast_q4, rel_q4
        );

        // Synthetic Q6_K blocks (2 × 210 bytes)
        let mut q6_bytes = vec![0u8; 2 * 210];
        for b in 0..2 {
            let off = b * 210;
            for j in 0..128 {
                q6_bytes[off + j] = ((j * 17 + b * 5 + 1) & 0xFF) as u8;
            }
            for j in 0..64 {
                q6_bytes[off + 128 + j] = ((j * 23 + b * 7 + 2) & 0xFF) as u8;
            }
            for j in 0..16 {
                q6_bytes[off + 192 + j] = ((j as i8) * 3 - 20) as u8;
            }
            // d = 0.25 (f16 0x3400)
            q6_bytes[off + 208..off + 210].copy_from_slice(&0x3400u16.to_le_bytes());
        }
        let ref_q6 = dot_q6_k(&q6_bytes, &x, false);
        let fast_q6 = dot_quant_q8k(&q6_bytes, GgmlType::Q6K, &x, &q8, true);
        let rel_q6 = (ref_q6 - fast_q6).abs() / ref_q6.abs().max(1e-3);
        assert!(
            rel_q6 < 0.02,
            "Q6_K×Q8_K mismatch: ref={} fast={} rel={}",
            ref_q6, fast_q6, rel_q6
        );

        #[cfg(target_arch = "x86_64")]
        if std::is_x86_feature_detected!("avx2") && std::is_x86_feature_detected!("fma") {
            let mut w_q = vec![0u8; 512];
            let mut w_dsc = vec![0.0f32; 32];
            let mut w_dm = vec![0.0f32; 32];
            unpack_row_q4_k(&q4_bytes, &mut w_q, &mut w_dsc, &mut w_dm);
            let (u0, _, _, _) = unsafe { dot4_unpacked_q8k_avx2(&w_q, &w_dsc, &w_dm, &q8, &q8, &q8, &q8) };
            assert!((u0 - fast_q4).abs() / fast_q4.abs().max(1.0) < 1e-4, "unpacked Q4_K mismatch: {} vs {}", u0, fast_q4);

            unpack_row_q6_k(&q6_bytes, &mut w_q, &mut w_dsc, &mut w_dm);
            let (u6, _, _, _) = unsafe { dot4_unpacked_q8k_avx2(&w_q, &w_dsc, &w_dm, &q8, &q8, &q8, &q8) };
            assert!((u6 - fast_q6).abs() / fast_q6.abs().max(1.0) < 1e-4, "unpacked Q6_K mismatch: {} vs {}", u6, fast_q6);
        }
    }
}
