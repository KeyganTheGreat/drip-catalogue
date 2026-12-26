<div align="center">

# 🩸 BloodLFM

**A from-scratch, zero-`unsafe` inference engine for [LiquidAI/LFM3-1.7B](https://huggingface.co/LiquidAI/LFM3-1.7B) written entirely in [Blood](https://blood-lang.org/).**

*Everything you see and hear in the demo — the 24-layer tri-hybrid LLM engine, BPE tokenizer, HTTP server, interactive UI, haunted skull/blood PNGs, and all 12 horror WAV sound effects — is synthesized and executed from a single **2.8 MB** pure-Blood native binary.*

[![Language: Blood](https://img.shields.io/badge/language-Blood%200.0.22-DC1F3A?style=flat-square)](https://blood-lang.org/)
[![Model: LiquidAI LFM3-1.7B](https://img.shields.io/badge/model-LiquidAI%2FLFM3--1.7B-111111?style=flat-square)](https://huggingface.co/LiquidAI/LFM3-1.7B)
[![Safety: 0 unsafe](https://img.shields.io/badge/unsafe%20blocks-0-10B981?style=flat-square)](#formal-verification--tests)
[![GC Pauses: 0 ms](https://img.shields.io/badge/GC%20pauses-0%20ms-10B981?style=flat-square)](#apple-m4-benchmarks)
[![License: MIT](https://img.shields.io/badge/license-MIT-blue?style=flat-square)](LICENSE)

</div>

---

## Live Demo UI Screenshots

### Live LFM3-1.7B Inference (`Q8_0` on Apple M4)
Real-time token streaming with live **Tokens/Sec**, **Effective Memory Bandwidth**, **0 heap allocs/forward**, **Tri-Hybrid KV Cache savings**, auto-collapsing `<think>` toggle, **Top-5 Next-Token Confidence**, and **Deterministic Flight-Recorder Replay**.

![BloodLFM Live Inference UI](docs/assets/ui-live-inference.png)

### Landing View & Haunted Skeleton Backdrop
Includes the pure-Blood procedural bleeding skull & ribcage backdrop, gothic skeletal overlays, live dripping blood canvas, 5 stacked domain prompts, runtime memory proof panel, and an 8-pad synthesized horror soundboard.

![BloodLFM Landing UI](docs/assets/ui-landing.png)

---

## Everything Synthesized by Pure Safe Blood Code

BloodLFM ships with **zero external `.png` or `.wav` asset files** — every graphic and sound effect is generated procedurally in pure safe Blood at startup (~78 ms total) using `std.compress.deflate.deflate_zlib` and 44.1 kHz 16-bit mono PCM DSP synthesis:

| Pure-Blood Benchmark Proof Card (`/img/bench-card.png`) | Pure-Blood Haunted Skull Backdrop (`/img/chat-horror.png`) | Pure-Blood Response-Seeded Sigil (`/img/sigil.png`) |
| :---: | :---: | :---: |
| ![BloodLFM Benchmark Proof Card](docs/assets/bench-card.png) | ![BloodLFM Haunted Skull Backdrop](docs/assets/chat-horror.png) | ![BloodLFM Neural Sigil](docs/assets/neural-sigil.png) |

### 12 Pure-Blood Synthesized Horror WAVs (`/sfx/*.wav`)
Generated in [`src/media/audio_synth.blood`](src/media/audio_synth.blood) (44.1 kHz, 16-bit PCM):
- `type_bone.wav` — Dry skeletal bone keystroke clack with crypt echo (pitch-randomized on every keypress)
- `drop_fall.wav` — Crisp falling blood drop impact synchronized with animated background drops
- `heartbeat.wav` — Deep lub-dub heartbeat + subterranean rumble on prompt submit
- `ai_arrive.wav` — Demonic sub-bass boom + tritone swell when LFM3 begins generating
- `whisper.wav` — 3-formant SVF ghostly vocal whisper when reasoning (`Think: ON`) begins
- `tick.wav` — Hollow bone pulse during token streaming
- `ai_done.wav` — Haunted cathedral minor/tritone funeral bell + final crypt drip on completion
- `bones_rattle.wav` — 7 staggered hollow bone clacks on session reset
- `screech.wav` — Dissonant bowed-metal / waterphone cluster on deterministic replay verification
- `drone.wav` — Seamless 6-second Abyssal Blood Vault ambient loop with 0.5 Hz dread beating
- `splash.wav` & `drip.wav` — Viscous blood splatter and Doppler cavern drip effects

---

## Apple M4 Benchmarks

Measured locally on an **Apple MacBook (M4, 10-core CPU, 24 GB unified memory, macOS arm64)** — CPU-only, zero Python, zero `llama.cpp`, zero GPU offload:

| Metric | `LFM3-1.7B-Q8_0.gguf` | `LFM3-1.7B-QAD-Q4_0.gguf` |
| :--- | :---: | :---: |
| **Model File Size (zero-copy mmap)** | 1.76 GB | 1.00 GB |
| **Native Binary Size (`./bloodlfm`)** | **2.8 MB** | **2.8 MB** |
| **CLI Decode Speed** | **~33–36 tok/s** | **~26–27 tok/s** |
| **Effective Memory Bandwidth** | **~60 GB/s** | **~30 GB/s** |
| **Forward Pass Heap Allocations** | **0 allocs / token** | **0 allocs / token** |
| **GC Pause Time** | **0 ms (No GC)** | **0 ms (No GC)** |
| **SIMD Quantization Kernel** | ARM64 `std.simd.i8x16.sdot` | ARM64 `std.simd.u8x16.usdot` (`Q4_0` + `Q6_K`) |
| **Max Context Window** | **32,768 tokens** | **32,768 tokens** |
| **KV Cache Memory Savings (1K+ pos)** | **~69%+ saved** vs dense 24L | **~69%+ saved** vs dense 24L |
| **Cold Model Load + 12 WAV + 3 PNG Synth** | **~0.85 s** | **~0.55 s** |

---

## LiquidAI LFM3-1.7B Tri-Hybrid Architecture

BloodLFM natively implements the full **24-layer `lfm3` tri-hybrid architecture**:

- **13× `Lfm3ShortConv`** — Depthwise causal 1D convolution (`conv_L_cache = 7`) backed by an **O(1) fixed-size ring buffer** (zero KV cache growth regardless of sequence length).
- **5× `SlidingAttention`** — Grouped-Query Attention (16Q / 4KV, `head_dim = 128`, `rope_theta = 10,000`) with a **bounded 256-slot sliding-window ring buffer**.
- **6× `FullAttention`** — Global GQA (`rope_theta = 1,000,000`) with **zero-tail partial RoPE** (`partial_rotary_factor = 0.5`) loaded from `rope_freqs.weight` and lazy-growing cache up to 32K tokens.
- **Per-Layer Details** — QK-RMSNorm, per-head sigmoid output gating (`attn_gate`), sandwich RMSNorms (`post_attention_norm`, `post_ffw_norm`), SwiGLU FFN (`2048 -> 7680 -> 2048`), tied 128K embeddings, and native GPT-2 byte-level BPE tokenizer parsed directly from GGUF metadata.

---

## Project Structure

```text
BloodLFM/
├── package.blood                   # Blood package manifest & capability grants
├── package.lock                    # Pinned dependency lockfile
├── src/
│   ├── main.blood                  # CLI entrypoint (serve, run, chat, bench, inspect, ui)
│   ├── engine/
│   │   ├── model.blood             # Zero-copy GGUF v3 loader & LFM3 tri-hybrid config
│   │   ├── math_ops.blood          # ARM64 SDOT/USDOT Q8_0/Q4_0/Q6_K, RMSNorm, RoPE, SwiGLU
│   │   ├── cache.blood             # O(1) ShortConv & SWA ring buffers + lazy 32K global KV
│   │   ├── forward.blood           # 24-layer LFM3 forward pass (0 heap allocs/token)
│   │   ├── tokenizer.blood         # Pure-Blood GPT-2 byte-level BPE + ChatML/<think> formatting
│   │   ├── sampler.blood           # Deterministic seeded Top-K / Top-P / repeat-penalty sampler
│   │   ├── engine.blood            # Streaming generation loop + telemetry stats
│   │   └── bench_gemv.blood        # Microbenchmark for quantized GEMV kernels
│   ├── server/
│   │   ├── server.blood            # OpenAI-compatible HTTP API, streaming sessions & flight recorder
│   │   └── demo_ui.blood           # Embedded Blood × LiquidAI interactive Web Demo UI
│   ├── media/
│   │   ├── audio_synth.blood       # 12 pure-Blood 44.1 kHz 16-bit procedural horror WAV synths
│   │   └── procedural_img.blood    # Pure-Blood RGBA PNG encoder + skull, veins, sigil & proof card
│   └── ui/
│       └── ui_xray.blood           # Native GPU "Tri-Hybrid X-Ray" desktop window (`pkg/ui`)
├── tests/
│   ├── cache_verify_tests.blood    # `pkg/verify` differential proofs (ring buffers, SIMD, RoPE)
│   └── phase3_tests.blood          # Loopback HTTP, audio/PNG synthesis & headless UI tests
└── docs/
    └── assets/                     # Live UI screenshots and pure-Blood generated PNGs
```

---

## Quick Start

### 1. Install Blood (`v0.0.22+`)
Follow the official installation instructions at [blood-lang.org](https://blood-lang.org/), then ensure `blood` is in your `PATH`:

```bash
export PATH="$HOME/.blood/bin:$PATH"
blood --version
```

### 2. Download a `LiquidAI/LFM3-1.7B` GGUF Model
Download either the `Q8_0` (best quality & fastest SDOT speed) or `QAD-Q4_0` (smallest footprint) GGUF from Hugging Face:

```bash
mkdir -p models
# Recommended: Q8_0 (~1.76 GB)
curl -L "https://huggingface.co/LiquidAI/LFM3-1.7B-GGUF/resolve/main/LFM3-1.7B-Q8_0.gguf" \
  -o models/LFM3-1.7B-Q8_0.gguf
```

### 3. Build BloodLFM
```bash
git clone https://github.com/shanmukh05/BloodLFM.git
cd BloodLFM
blood build bloodlfm.main -o ./bloodlfm
```

### 4. Launch the Web Demo UI & OpenAI API
```bash
./bloodlfm serve models/LFM3-1.7B-Q8_0.gguf --port 8080
```
Open **[http://127.0.0.1:8080](http://127.0.0.1:8080)** in your browser (click anywhere or toggle **SFX: ON / Drone: ON** in the top bar to enable synthesized horror audio).

---

## CLI Commands

```bash
# Inspect GGUF metadata & 24-layer tri-hybrid layout
./bloodlfm inspect models/LFM3-1.7B-Q8_0.gguf

# Single-shot generation with live ASCII Tri-Hybrid X-Ray
./bloodlfm run models/LFM3-1.7B-Q8_0.gguf "Explain tri-hybrid attention." --max-tokens 256 --temp 0 --think --xray

# Multi-turn interactive CLI chat (preserves live tri-hybrid KV+Conv cache across turns)
./bloodlfm chat models/LFM3-1.7B-Q8_0.gguf --temp 0.1 --think

# Standardized prefill & decode benchmark
./bloodlfm bench models/LFM3-1.7B-Q8_0.gguf --tokens 100

# OpenAI-compatible HTTP server + Blood × LiquidAI Demo UI
./bloodlfm serve models/LFM3-1.7B-Q8_0.gguf --port 8080

# Native GPU Desktop UI ("Tri-Hybrid X-Ray")
./bloodlfm ui models/LFM3-1.7B-Q8_0.gguf
```

---

## HTTP & OpenAI-Compatible API

| Endpoint | Description |
| :--- | :--- |
| `GET /` | Built-in Blood × LiquidAI interactive Demo UI |
| `GET /health` | Model metadata, RSS footprint, CPU thread count, and tri-hybrid architecture info |
| `GET /v1/models` | OpenAI-compatible model listing |
| `POST /v1/chat/completions` | OpenAI-compatible chat completion + `bloodlfm_xray` telemetry + `run_id` |
| `POST /v1/session/start`, `/step`, `/reset` | Multi-turn token-by-token streaming session (up to 32K context) |
| `GET /v1/xray` | Latest forward-pass telemetry snapshot |
| `GET /v1/replay`, `POST /v1/replay/{id}` | Deterministic flight-recorder verification (`exact_match`) |
| `GET /sfx/{name}.wav` | 12 pure-Blood procedural 44.1 kHz 16-bit horror WAVs |
| `GET /img/{chat-horror,veins,sigil,bench-card}.png` | 4 pure-Blood procedural RGBA PNGs |

---

## Formal Verification & Tests

```bash
blood check --all-errors && blood test
```

All **12 tests** pass with `pkg/verify` differential proofs (`verify.compare`) verifying:
- O(1) `ConvLayerCache` ring buffer == naive full-history causal conv1d
- Bounded `KvLayerCache` sliding-window ring buffer == exact sliding window
- `Q8_0` (`i8x16.sdot`), `Q4_0` (`u8x16.usdot`), and `Q6_K` (`u8x16.usdot`) SIMD kernels == scalar dequantization
- LFM3 zero-tail partial RoPE norm preservation & unrotated tail dimensions
- Deterministic RNG sampling parity
- Loopback HTTP API routes (`http.call`, zero sockets)
- Pure-Blood WAV & PNG header/format synthesis tests
- Headless GPU UI frame render test (`ui.Scene.open` + `ui.dispatch`)

---

## License

MIT — see [LICENSE](LICENSE).
