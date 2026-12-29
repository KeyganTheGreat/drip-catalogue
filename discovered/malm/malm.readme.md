<p align="center">
  <img src="assets/banner.png" alt="malm — Apple M2 Max Qwen4-35B-A3B Metal 3 LLM inference engine" width="100%" />
</p>

<p align="center">
  <a href="https://github.com/anomalyco/blood"><img src="assets/badge-blood.svg" alt="Blood 0.0.25" /></a>
  <a href="https://huggingface.co/Qwen"><img src="https://img.shields.io/badge/Qwen-4--35B--A3B-615CED?style=flat-square&labelColor=18181B&logo=qwen&logoColor=white" alt="Qwen4-35B-A3B" /></a>
  <a href="metal/kernels.metal"><img src="https://img.shields.io/badge/Metal-3.1%20%C2%B7%20165%20kernels-3F3F46?style=flat-square&labelColor=18181B&logo=apple&logoColor=white" alt="Metal 3.1 · 165 kernels" /></a>
  <a href="docs/benchmarks/2026-12-29-sprint-u.md"><img src="https://img.shields.io/badge/decode-204%20mean%20%C2%B7%20326%20peak%20tok%2Fs-16A34A?style=flat-square&labelColor=18181B" alt="Decode 204 mean · 326 peak tok/s" /></a>
  <a href="docs/benchmarks/2026-12-29-sprint-u.md"><img src="https://img.shields.io/badge/prefill-1%2C282%20tok%2Fs-0D9488?style=flat-square&labelColor=18181B" alt="Prefill 1,282 tok/s" /></a>
  <a href="docs/benchmarks/2026-12-29-sprint-u.md"><img src="https://img.shields.io/badge/context-64K%20QSA-0284C7?style=flat-square&labelColor=18181B" alt="Context 64K QSA" /></a>
  <a href="LICENSE"><img src="https://img.shields.io/badge/license-MIT-52525B?style=flat-square&labelColor=18181B" alt="MIT License" /></a>
</p>

Local Metal 3 LLM inference engine and native macOS app for **`Qwen/Qwen4-35B-A3B`** (`qwen4exp`, `UD-IQ4_XS` 2-shard GGUF), built for the unified memory, NVMe SSD, and 38-core GPU of an **Apple M2 Max (32 GB LPDDR5 @ 400 GB/s)**.

- **Stack:** [Blood](https://github.com/anomalyco/blood) host and concurrent OpenAI HTTP/SSE server, thin ObjC/C Metal bridge, **165 hand-written Metal 3.1 compute shaders** across 9 modules, and a native SwiftUI menubar & chat app (`Malm.app`).
- **Model support:** Full Qwen4-35B-A3B architecture — 40-layer 3:1 Gated DeltaNet + Qwen Sparse Attention (64K `Q8_0_v2` KV + Lightning Indexer), 256-expert MoE (8+1 active), 4-stream Hyper-Connections, NVMe-paged 20.5B Engram PLE table, hybrid `DFlash2` + branching `blk.40` MTP tree speculation, and Qwen3-VL ViT + 3D Interleaved M-RoPE vision.
- **Zero-flag defaults:** `malm serve` and `Malm.app` auto-detect `dflash2-q4_k.gguf` and `mmproj-F16.gguf`, start unpinned with 0 MiB wired GPU RAM, release `~20.6 GiB` back to macOS after `3 s` idle, and serve a 64K context over `http://127.0.0.1:7420`.

---

## Benchmarks (`Apple M2 Max · 32 GB`)

<p align="center">
  <img src="assets/benchmarks.png" alt="Malm vs llama.cpp 1.2.0 matched benchmark leaderboard on Apple M2 Max 32 GB (Qwen4-35B-A3B UD-IQ4_XS)" width="100%" />
</p>

### Head-to-Head on Identical Hardware and GGUF

Measured sequentially on an **Apple M2 Max (38-core GPU, 32 GB, macOS 15.6)** with the identical `UD-IQ4_XS` shards, `temperature=0`, thinking off, and one Metal process at a time (`v0.5.0` measured under the default `--ctx 65536` on stock `iogpu.wired_limit_mb=0`; earlier rows at `--ctx 24576`):

| Engine & Configuration | Gorilla-6 Mean | `prose` | `code` | `json` | `edit` | `math` | `sql` | **4K Prefill** | **18K Prefill** | **4K Decode** | **18K Decode** | Metal Alloc |
| --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| **Malm v0.5.0 (default: DFlash2 + Hybrid MTP Tree)** | **203.5 tok/s** *(4.44×)* | 103.5 | **200.8** | **213.2** | **241.1** | **240.1** | **222.4** | **1,203** | **1,240–1,282** *(2.70×)* | **117.4*** | **133.3–137.8*** | **20,342 MiB** |
| **Malm v0.5.0 (`--no-dflash`, `blk.40` MTP Tree)** | **176.9 tok/s** *(3.86×)* | **115.7** | 178.8 | 189.4 | 193.0 | 208.4 | 176.4 | — | — | — | — | **20,116 MiB** |
| Malm v0.4.0 (default: DFlash2 + Hybrid MTP) | 187.8 tok/s *(4.10×)* | 106.5 | 180.9 | 192.2 | 240.5 | 190.6 | 216.3 | 1,255 | 1,271 *(2.68×)* | 116.5* | 116.7* | 20,957 MiB |
| Malm v0.1.0 (`--dflash` Tree `B≤8`) | 127.4 tok/s *(2.78×)* | 79.9 | 122.3 | 130.5 | 148.5 | 142.5 | 140.4 | 690 *(878 iso)* | 762 *(1.61×)* | 74.4 | 83.9 | 20,957 MiB |
| `llama-server 1.2.0` (`--spec-type draft-mtp`) | 63.7 tok/s *(1.39×)* | 53.5 | 62.5 | 62.1 | 70.2 | 68.5 | 65.8 | 476 | 458 | 47.7 | 29.0 | — |
| `llama-server 1.2.0` (Spec OFF, `-fa on`) | 45.8 tok/s *(1.00×)* | 53.8 | 44.7 | 44.6 | 43.6 | 44.1 | 43.6 | 462 *(1.00×)* | 474 *(1.00×)* | 42.9 | 40.0 | — |

*\*`v0.5.0` hits `203.5 tok/s` clean 1-round (`204.3 tok/s` 2-round median, `326.1 tok/s` peak) inside `DFlash2`'s 2K window and switches to branching `blk.40` MTP trees (`MALM_MTP_TREE=1`) past `pos > 2048`, reaching `1,240–1,282 tok/s` cold prefill and `133.3–137.8 tok/s` decode at 18K (`1,228–1,272 tok/s` cold prefill at 36K) under `--ctx 65536`.*

### External M2 Max Reference Numbers

Published M2 Max results from other engines for context (RAM capacity, quantization, and macOS version vary across reports):

| Engine | Hardware / Quant | Decode tok/s | Cold Prefill tok/s |
| --- | --- | ---: | ---: |
| **Malm v0.5.0** | **M2 Max 38c · 32 GB · macOS 15.6 · `UD-IQ4_XS`** | **203–204 mean (326.1 peak) · 133–138 @ 18K** | **1,203–1,260 @ 4K · 1,240–1,282 @ 18K · 1,272 @ 36K** |
| Splash-M1 1.8.2 | M2 Max 64 GB · macOS 26.4+ · modified `UD-Q4_K_M` | 115 avg (21 turns) · 236 peak | 1,003 @ 18.6K |
| Splash-M1 | M2 Max 32 GB · MLX 4-bit | ~96–100 median · 177 peak | — |
| oMLX | M2 Max 30c · 32 GB · `oQ4h` / 38c · 64 GB · `oQ4e` | 63–82 *(32 GB)* / 85–99 *(64 GB)* | 1,210 @ 4K *(64 GB)* |
| Strata | M2 Max 38c · 96 GB · `UD-IQ4_XS` | 48.7–53.3 | 898 @ 4K |

### System Telemetry

| Metric | Measured | Notes |
| --- | ---: | --- |
| Warm weight load (`load=`) | **214–334 ms** | `RO MAP_SHARED` zero-copy mmap + 5× parallel `MTLResidencySet` |
| Cold NVMe weight load (`19.5 GiB`) | **3.95 s** | ~5.2 GB/s sustained NVMe throughput |
| `Malm.app` boot to `/health` | **1.1–1.3 s** | Unpinned boot (`resident: false`, `0 MiB` wired GPU RAM, `0` startup jetsam kills) |
| Idle unpin & warm wake | **~20.6 GiB freed / 232–280 ms wake** | `3 s` idle unpin (`endResidency` + queue drop + purgeable scratch); `0` WindowServer OOMs |
| Multi-turn / `<think>`-stripped TTFT | **183–279 ms** | 6-slot LRU RAM prefix cache (`13,500–14,900 tok/s` effective prefill) |
| Post-restart 18K follow-up TTFT | **473–742 ms** | `24×–39×` faster than cold prefill via NVMe `.mpfx` v2 snapshots |
| New 18K OpenCode session TTFT | **871 ms** | `46.5×` faster than cold start via `is_sys_anchor` |
| Cold prefill (`4K / 18K / 36K / 58K`) | **1,203 / 1,276–1,282 / 1,228–1,272 / 1,175 tok/s** | 4-bucket MoE worklist + WY-32 GDN + Splash prefill + GQA-8 MMA sparse prefill (`B=1024`) |
| Vision ViT (`mmproj-F16.gguf`, `768²`) | **314 ms GPU / 336 ms wall** | `0 MiB` idle GPU RAM, `0%` UBC page-cache churn, `cos_sim = 0.999999` |
| Active Metal RAM (`4K / 24K / 40K / 64K`) | **20,342 / 20,365 / 20,289 / 20,586 MiB** | `113 MiB` `MTLHeap` scratch aliasing + `4K↔64K` lazy KV + zero-copy `mode=2` verify (`-3.1 MiB`) |
| Post-verify GPU idle gap | **<0.03 ms (`0.04 ms` host stall)** | Async `pending_post_cb` avoids M2 Max's `0.5 ms` GPU DVFS droop cliff |
| `/v1/stats` & `/health` under load | **0.057 ms p50** (`<1 ms` active) | 32 HTTP workers, HTTP/1.1 Keep-Alive (16-conn cap) + lock-free progress snapshot |

Full methodology and logs: [v0.5.0 (Sprint U) Benchmarks](docs/benchmarks/2026-12-29-sprint-u.md) · [Sprint T (`v0.3.0`) Benchmarks](docs/benchmarks/2026-12-29-sprint-t-v0.3.0.md) · [Sprint S Long-Context](docs/benchmarks/2026-12-28-sprint-s-long-context.md) · [v0.1.0 Leaderboard](docs/benchmarks/2026-12-28-v0.1.0-leaderboard.md) · [M2 Max Hardware Research](docs/research/) · [All Benchmarks](docs/benchmarks/).

---

## Quickstart & Commands

### Install via Homebrew (macOS 15+, Apple Silicon)

```sh
brew install --cask helgesverre/tap/malm
```

Installs signed, Apple-notarized `Malm.app` to `/Applications` and links the `malm` CLI binary onto `PATH`.

### Build from Source

```sh
just fetch-model              # download Qwen4-35B-A3B (2 shards + MTP), mmproj-F16.gguf, and DFlash2 (auto-converts dflash2-q4_k.gguf)
just install                  # compile Metal 3.1 shaders + opt-3 Blood binary + release Malm.app -> ~/Applications/Malm.app
open ~/Applications/Malm.app  # launch menubar app + local API server on 127.0.0.1:7420
```

### `just` Recipes

| Command | Description |
| --- | --- |
| `just metal` | Compile Metal 3.1 shaders → `target/malm.metallib` (`-std=metal3.1 -O3`) |
| `just build` | Build dev Blood binary → `target/debug/malm` |
| `just release-build` | Build M2-native optimized binary (`BLOOD_CPU=native --opt 3 --lto thin`) → `target/malm` |
| `just app-build` / `just app-release-build` | Build and bundle `dist/Malm.app` (debug or release) |
| `just install` / `just reinstall` | Build and install release `Malm.app` to `~/Applications` |
| `just uninstall` | Remove `~/Applications/Malm.app` |
| `just serve [port]` | Run optimized `./target/malm serve` in the foreground (default port `7420`) |
| `just dev` | Build and launch debug `dist/Malm.app` |
| `just inspect <gguf...>` | Print GGUF metadata, quant breakdown, and M2 Max slab plan |
| `just fetch-model [quant]` | Download split GGUF shards, MTP, `mmproj-F16.gguf`, and `DFlash2` (converts `dflash2-q4_k.gguf`) |
| `just wired-limit [mb]` | Raise macOS `iogpu.wired_limit_mb` cap (default `26624` MiB) |
| `just check` / `just lint` | Run `blood check` and `blood lint` |
| `just test` | Run the Blood unit test suite (`23` tests, including `VERSION` sync, Keep-Alive, chunked, & `PromptTokenCache`) |
| `just test-qsa` | Run white-box Metal numerical parity and memory/residency tests without model weights |
| `just bench-qsa <baseline.metallib>` | Benchmark 108 `Q8_0_v2` attention workloads against a baseline metallib |
| `tools/bench-qsa.sh <base-dir> target` | Interleaved A/B benchmark and byte-exact output comparison between two builds |
| `just bump <version>` | Update `VERSION`, `package.blood`, and `server.blood` (`MALM_VERSION`) together |
| `just package` | Sign and archive `Malm.app` with Developer ID (no notarization) |
| `just release` | Sign, notarize, staple, and archive `Malm.app` |

### CLI Subcommands (`./target/malm`)

```sh
./target/malm                                  # Metal device info + compute self-check
./target/malm serve --port 7420                # OpenAI HTTP/SSE server (--ctx 65536, auto-DFlash2, auto-Vision; flags: --shard1/--shard2/--model-dir/--mmproj/--no-vision/--dflash/--no-dflash/--stub)
./target/malm generate <shard1> <shard2> <prompt> [max_tokens] [--dflash [path]] [--no-dflash]
./target/malm load-check <shard1>              # measure zero-copy mmap + residency load time
./target/malm inspect <gguf...>                # inspect GGUF headers & slab layout
./target/malm tokenize <shard1> <text>         # encode + decode round-trip check
```

### HTTP API (`http://127.0.0.1:7420`)

| Endpoint | Purpose |
| --- | --- |
| `GET /health`, `GET /v1/health` | Non-blocking readiness check (`<1 ms` during active inference) |
| `GET /v1/models` | OpenAI model listing (`qwen4-35b-a3b`) |
| `GET /v1/stats` | Non-blocking telemetry: residency, active stage/speed, queue depth, tok/s, TTFT, `tokens_per_step`, Engram hits, RAM/NVMe prefix usage, Metal MiB, vision readiness, and per-request history |
| `POST /v1/chat/completions` | OpenAI chat completions (SSE streaming & buffered, vision, tools, `reasoning_effort`) with FIFO multi-client queueing and instant disconnect cancellation |
| `POST /v1/cache/clear` | Clear live KV + RAM prefix cache slots (pass `?disk=true` or `{"disk":true}` to also purge NVMe `.mpfx` snapshots) |

### Environment Variables (22)

#### Model & Speculation

| Variable | Default | Purpose |
| --- | --- | --- |
| `MALM_MODEL_DIR` | `models/Qwen4-35B-A3B` | Directory for split GGUF shards and `mmproj-F16.gguf` |
| `MALM_SHARD1` / `MALM_SHARD2` | auto-discovered | Explicit shard 1 and shard 2 GGUF paths |
| `MALM_MMPROJ` | `models/Qwen4-35B-A3B/mmproj-F16.gguf` | Vision projector GGUF path |
| `MALM_NO_VISION` | unset (`0`) | Set `1` to disable vision encoder auto-attach |
| `MALM_VISION_MAX_PIXELS` | `589824` (`768²`) | Max resized image pixels (`smart_resize` multiples of 32) |
| `MALM_DFLASH_PATH` | `models/Qwen4-35B-A3B-DFlash2/dflash2-q4_k.gguf` | Converted `DFlash2` GGUF path |
| `MALM_NO_DFLASH` | unset (`0`) | Set `1` to disable `DFlash2` and use `blk.40` MTP only |
| `MALM_MTP_K` | `6` | Speculative draft horizon (`0` disables speculation) |
| `MALM_MTP_TREE` | `1` | Adaptive branching `blk.40` MTP tree (`0` forces linear MTP chain) |

#### Memory, Cache & Scheduling

| Variable | Default | Purpose |
| --- | --- | --- |
| `MALM_CACHE_MAX_MB` | `1024` | Max pageable CPU RAM (MiB) for the 6-slot LRU prefix cache |
| `MALM_DISK_CACHE_MB` | `4096` | NVMe persistent prefix cache budget in MiB (`0` disables) |
| `MALM_DISK_CACHE_DIR` | `~/Library/Caches/malm/prefix_cache` | Directory for `.mpfx` v2 prefix snapshots |
| `MALM_DISK_CACHE_THREADS` | `4` | Parallel `pread` worker threads for NVMe snapshot restore |
| `MALM_PSO_CACHE_DIR` | `~/Library/Caches/malm` | Directory for the `MTLBinaryArchive` PSO cache |
| `MALM_IDLE_UNPIN_SEC` | `3` | Idle seconds before unpinning Metal residency and dropping the command queue (`0` disables) |
| `MALM_PREFILL_CB_LAYERS` | `4` | Layers per pipelined prefill `MTLCommandBuffer` (`0` = single 40-layer CB) |
| `MALM_GPU_PRIORITY` | unset (normal `1`) | Opt-in Metal command queue priority (`0` high, `1` normal, `2` low) |

#### Diagnostics

| Variable | Default | Purpose |
| --- | --- | --- |
| `MALM_DEBUG` | unset (`0`) | Verbose engine and vision debug logging |
| `MALM_GPU_TIME` | unset (`0`) | Per-command-buffer GPU execution timings |
| `MALM_SPEC_PROFILE` | unset (`0`) | Per-round speculative draft/verify acceptance breakdown |
| `MALM_PREFIX_DEBUG` | unset (`0`) | RAM and NVMe prefix cache hits, misses, and evictions |

---

## Coding Agents & Clients

Verify `Malm.app` or `./target/malm serve` is running:

```sh
curl -s http://127.0.0.1:7420/health
# {"status":"ready","engine":"malm","version":"0.5.0","gpu":"Apple M2 Max"}
```

### `pi` (`~/.pi/agent/models.json`)

```json
{
  "providers": {
    "malm": {
      "api": "openai-completions",
      "apiKey": "malm",
      "baseUrl": "http://127.0.0.1:7420/v1",
      "models": [
        {
          "id": "qwen4-35b-a3b",
          "contextWindow": 65536,
          "maxTokens": 8192,
          "input": ["text", "image"],
          "reasoning": true
        }
      ]
    }
  }
}
```

Launch with `pi --provider malm --model qwen4-35b-a3b` or pick `malm / qwen4-35b-a3b` in `/model`.

### OpenCode (`~/.config/opencode/opencode.json`)

```json
{
  "provider": {
    "malm": {
      "npm": "@ai-sdk/openai-compatible",
      "name": "Malm (Local M2 Max)",
      "options": {
        "baseURL": "http://127.0.0.1:7420/v1",
        "apiKey": "malm-local"
      },
      "models": {
        "qwen4-35b-a3b": {
          "name": "Qwen4 35B-A3B (Malm)",
          "attachment": true,
          "reasoning": true,
          "modalities": {
            "input": ["text", "image"],
            "output": ["text"]
          },
          "limit": {
            "context": 65536,
            "output": 8192
          }
        }
      }
    }
  }
}
```

Malm's 64K default context matches OpenCode's `limit.context: 65536` (`limit.output: 8192`), leaving ample headroom past OpenCode's ~18K system+tools prompt before auto-compaction at ~49.5K tokens.

### `curl` & OpenAI SDKs

```sh
curl -N http://127.0.0.1:7420/v1/chat/completions \
  -H "Content-Type: application/json" \
  -d '{
    "model": "qwen4-35b-a3b",
    "reasoning_effort": "low",
    "temperature": 0.0,
    "stream": true,
    "messages": [{"role": "user", "content": "Write a Python ring buffer class."}]
  }'
```

Point any OpenAI-compatible client (Cursor, Continue, Aider, Python `openai` SDK) at `base_url="http://127.0.0.1:7420/v1"`, `model="qwen4-35b-a3b"`, and any non-empty API key.

---

## Features

- **Concurrent Multi-Client Server:** 32 HTTP workers (HTTP/1.1 `Keep-Alive` capped at 16 idle sockets, `Transfer-Encoding: chunked`, single-pass JSON parsing, and parallel prompt tokenization + `PromptTokenCache`) feed a single serialized Metal GPU lane with FIFO queueing, coalesced per-step SSE writes, `<1 ms` telemetry during heavy inference, and instant abort on client disconnect (`finish_reason: "cancelled"`).
- **Vision & Tool Calling:** Accepts OpenAI `image_url`, Responses `input_image`, and Anthropic `image.source` (`data:` URIs or `file://` paths) with dynamic resizing and cached image follow-ups; formats OpenAI `tools` into Qwen4 XML and streams `delta.tool_calls` with `finish_reason: "tool_calls"`.
- **Reasoning Controls:** Maps `reasoning_effort` (`off`, `minimal`, `low`, `medium`, `high`, `max`) and separates `<think>...</think>` into `reasoning_content`.
- **Multi-Session Prefix Cache:** Alternates cleanly across `pi`, `opencode`, and `Malm.app` via a 6-slot RAM LRU and persistent NVMe `.mpfx` cache without re-prefilling 18K system prompts.
- **Desktop Responsiveness on 32 GB Macs:** Unpinned startup, `3 s` idle residency release, `4K↔64K` lazy KV growth/shrink, yielding 4-layer prefill command buffers, stock GPU priority, and `QOS_CLASS_USER_INITIATED` Engram workers keep WindowServer at 120 Hz with zero Metal OOMs.
- **Native `Malm.app`:**
  - *Chat:* Free sticky-bottom scroll, jitter-free streaming markdown and syntax highlighting, up to `8,192`-token replies, image attach/drop/paste, and shortcuts (`⌘1` Monitor, `⌘2` Chat, `⌘N` New Chat, `⌘.` Stop, `⇧⌘C` Copy API URL).
  - *Monitor & MenuBar:* Icon-only menubar mark with animated busy equalizer dots (`0%` idle CPU, respects Reduce Motion), live external-client activity and queue depth, unpinned residency status, Engram hit rate, Prefix RAM/NVMe bars with one-click Clear popover, speculative `×/step` gain, Metal memory gauge, and per-request breakdowns.

---

## Techniques

| Area | Technique | Implementation | Impact |
| --- | --- | --- | --- |
| **Memory & Startup** | Zero-GPU unpinned boot (`queue=nil`, `resident=false`), `3 s` idle unpin (`endResidency` + queue drop + `MTLPurgeableStateEmpty`/`Volatile` scratch), and `RO MAP_SHARED` zero-copy `mmap` | `metal/bridge.m`, `metal/qwen4_engine.m`, `server.blood` | `1.1–1.3 s` boot (`0` startup jetsam kills); frees **`~20.6 GiB`** wired RAM + AGX spill pool idle (`232–280 ms` warm wake, `0` WindowServer OOMs) |
| **Memory & Startup** | `113 MiB` `MTLHeapTypePlacement` disjoint scratch aliasing, granular `4K↔64K` lazy KV + immediate shrink-back, proportional DFlash2 (`>8K`) / CertLM (`>24K`) shedding, and direct MoE/CertLM dispatches | `metal/qwen4_engine.m`, `metal/dflash2_driver.h` | Cuts `-363 MiB` scratch (`B=1024` intact), eliminates AGX indirect-compute pools (`0` `dispatchThreadgroupsWithIndirectBuffer`), and holds 4K–64K at `20,292–20,589 MiB` |
| **Memory & Startup** | Persistent `MTLBinaryArchive` PSO disk cache + parallel build + 512-slot `b_idx_k_raw_cache` ring | `metal/qwen4_engine.m`, `metal/kernels.metal` | Caches all 165 Metal PSOs in `~/Library/Caches/malm/` (`~9 ms` warm load, auto-recovers corrupt caches); frees `173.25 MiB` GPU RAM |
| **Scheduling & CPU** | Normal macOS GPU priority default, per-4-layer yielding prefill CBs, zero-copy `mode=2` async `pending_post_cb`, resident-only HTTP DVFS warm-up kick, `__unsafe_unretained` ARC elimination, `threadGroupSizeIsMultipleOfThreadExecutionWidth`, and ARM64 asm sampler | `metal/bridge.m`, `metal/qwen4_engine.m`, `server.blood` | Smooth 120 Hz WindowServer interleaving; `-3.10 MiB` wired RAM (no checkpoint copies); `<0.03 ms` post-verify GPU gap avoids M2 DVFS droop; `8.1×–29.7×` faster CPU sampling |
| **Dense & MoE Decode (`B=2..8`)** | Register-direct Strided K-Split Apple8 `sgmatrix` decode kernels with FP16 magic-bias nibble unpack + expert-deduplicated `B=4..8` MoE (`moe_dedup_b8`, `*_b8_c12`, `*_b8_sgmat`) | `metal/gemm_decode.metal`, `metal/qwen4_engine.m`, `metal/dflash2_driver.h` | Zero `smW`, 0 inner barriers, 0 indirect dispatches; `1.13×–1.39×` magic-bias dense/LM wins & `1.25×–1.50×` `B=8` MoE dedup → **`203.5–204.3 tok/s`** Gorilla-6 mean (`0 MiB` extra RAM) |
| **Dense Prefill** | Apple7/8 `sgmatrix::mma_acc` `BM=32, BN=64` zero-repack prefill GEMMs (`Q5_K`/`Q8_0`/`Q6_K`/`BF16`/`F32`) with coalesced `float4` epilogue, magic-bias `Q5_K`/`Q6_K`, `packed_char4` `Q8_0`, & `M<512` `swap_xy` | `metal/gemm_prefill.metal`, `metal/qwen4_engine.m` | Bit-exact FP32-acc (`-24.6 ms / 40L`, `+7.18%` dense Splash), 6 TGs/core, `0 MiB` repack RAM |
| **MoE Prefill** | 3-stage parallel order-preserving grouping + 4-bucket Dynamic Tile-Worklist MoE (`BN=64/32/16/8` `IQ4_XS` Gate+Up & `Q4_K` Down) | `metal/moe_prefill.metal`, `metal/qwen4_engine.m` | `44×` faster grouping (`-32 ms`) and eliminates Zipf stragglers (`-194 ms`/chunk, `56.1 KiB` scratch) → **`1,260–1,275 tok/s`** cold prefill |
| **GDN & HC Prefill** | Chunkwise WY-32 BF16 GDN recurrence (`gdn_wy32_prep_hk` + `gdn_recurrence_chunk_wy_bf16`), fused `Q6_K` `hc_up_collapse_q6_k_prefill_bm32`, and `gemm_q8_0_bm32_bn64_smallm` | `metal/gdn_prefill.metal`, `metal/qwen4_engine.m` | Reuses dead `b_hc_g` (`0 MiB` extra RAM); `2.18×` GDN prefill, `1.36×` bit-exact HC up+collapse, `2.73×` `ssm_beta_alpha` (`-43 ms`/chunk) |
| **Quantized `B=1` & Router** | FMA-rearranged `Q4_K`/`Q5_K`/`Q6_K`/`Q8_0`/`IQ4_XS` GEMV/MoE kernels + 64-TG cooperative single-dispatch MoE router + Top-8 softmax | `metal/kernels.metal`, `metal/qwen4_engine.m` | Shiftless `0xF0` nibbles, `uint2`/`uint4` loads, hoisted `-32·Σx`; removes 41 router dispatches and barriers per pass |
| **LM Head** | GPU-resident Certified Two-Stage Exact 248K LM Head | `metal/kernels.metal`, `metal/qwen4_engine.m` | Mid-riser `Q4_0` SoA sketch + Cauchy–Schwarz pruning + exact `Q6_K` (`1.62×–2.34×`, 0-mismatch greedy, shared by `blk.40` & `DFlash2`) |
| **GDN Mixer** | Unconditional BF16 GDN recurrent state + lazy deferred tape folding + TG-SRAM tree snapshots (`3×8 KiB`) | `metal/kernels.metal`, `metal/spec_verify.metal` | Cuts `b_gdn_S` `60 → 30 MiB`, `0 DRAM` branching-tree rollback, `0.00 ms` post on full accept |
| **Speculative Decode** | Auto-detected `DFlash2` `B≤8` branching tree drafter (`Q4_K`/`Q8_0`, `201 MiB`) + Split-K MMA attention + hybrid long-context `DFlash2 ↔ blk.40` MTP scheduler | `metal/dflash2_kernels.metal`, `metal/dflash2_driver.h`, `metal/hybrid_spec.h`, `metal/qwen4_engine.m` | 1-CB 7-token draft, `0 MiB` extra LM head RAM, `5.96×` DF2 attn at 2K ring (`1.13 → 0.19 ms`), automatic `pos > 2048` MTP handoff |
| **Speculative Decode** | Embedded `blk.40` adaptive wavefront branching MTP tree (`B≤8`, `B_wave=1..3`, calibrated cost/margin gate) + $O(1)$ `SAM-Decoding` suffix automaton + Bigram Token Recycling + 14-state `<tool_call>` XML jump-forward drafter | `metal/mtp_tree.h`, `metal/sam_draft.h`, `metal/qwen4_engine.m`, `server.blood` | Lossless greedy & without-replacement stochastic tree rejection (`temp > 0`), `133–138 tok/s` @ 18K & `+5.5%` @ 36K, `11.6 ns` suffix lookup, `49 ns` tool jumps |
| **Long Context (QSA)** | 128K GPU-resident adaptive-radix Top-512 (`qsa_indexer_topk512_v2`) + unconditional `Q8_0_v2` FP16-ALU KV + exact GQA-8 MMA sparse prefill + adaptive Split-K policy | `metal/qsa_attention.metal`, `metal/qsa_splitk.h`, `metal/qwen4_engine.m` | Eliminates 32K GPU→CPU cliff up to 128K (`0 B` extra scratch, bit-exact ties), saves `248–660 MiB` RAM, `2.58×–2.74×` faster sparse prefill attn |
| **Long Context Verify** | 2-way D-split MMA Shared-KV verify (`B=4..8` in 1 KV pass) + GQA-8 Split-K `Q8_0_v2` tree sparse attention + state compaction | `metal/spec_verify.metal`, `metal/qwen4_engine.m` | Exact per-row union (lossless, `0 B` extra RAM) cuts sparse verify KV DRAM reads `4×–8×` |
| **Engram Paging** | Async 8-thread `QOS_CLASS_USER_INITIATED` `F_NOCACHE` 64 KiB-coalesced NVMe pager (`B=1024`) + double-buffered chunk overlap + NEON `vqtbl1q_s8` | `metal/engram.c`, `metal/qwen4_engine.m` | Keeps UI QoS and 4 CPU cores free for macOS; `0 ms` Engram stall on prefill chunk 1+; `3.27×` NEON dequant; `85.4%` hot n-gram survival |
| **Prefix Cache** | 6-slot LRU pageable CPU cache + crash-safe NVMe persistent cache (`F_NOCACHE`, XXH64, format v2 `Q8_0_v2` + BF16, atomic rename, `is_sys_anchor`) | `metal/qwen4_engine.m`, `metal/prefix_disk_cache.h` | `6.6×–8.0×` faster turn saves; `473–742 ms` post-restart 18K TTFT (`24×–39×` faster, bit-exact output) |
| **Multimodal Vision** | Native Metal 3.1 Qwen3-VL ViT (Direct-RGBA8 + `uint4` loads + FP16 `64×64` MMA + `simdgroup_half8x8` FA2 + 4 KiB-aligned `F_NOCACHE` parallel `pread`) + 3D IMROPE | `metal/vision.m`, `metal/vision_kernels.metal` | `0 MiB` idle GPU RAM, `0%` UBC churn, `314 ms` GPU / `336 ms` wall ViT (`cos_sim = 0.999999`) |
| **Streaming & Server** | 32 HTTP workers (HTTP/1.1 `Keep-Alive` 16-conn cap, `Transfer-Encoding: chunked`, single-pass `std.json.Cursor` parser), parallel HTTP-worker pre-tokenization + `PromptTokenCache`, zero-copy ASCII BPE + `StreamUtf8Decoder`, coalesced per-step SSE writes, XML tool-call parser, socket-poll cancel, and `POST /v1/cache/clear` | `tokenizer.blood`, `server.blood`, `metal/qwen4_engine.m` | `2.16×` faster Keep-Alive `/v1/stats` (`0.057 ms` p50), `2.1×–2.2×` faster 155 KB JSON parsing, `1` TCP write/spec step (`47→31` reads/180t), zero split-emoji UTF-8 corruption, safe multi-harness concurrency |

---

## Layout

- `VERSION`, `package.blood`, `main.blood`, `server.blood`, `tokenizer.blood`, `gguf_loader.blood`, `weights.blood`, `engine.blood`, `metal.blood` — version source of truth (`just bump`), Blood engine host, GGUF loader & slab planner, BPE + streaming UTF-8 tokenizer, concurrent OpenAI HTTP/SSE server, telemetry, and XML tool-call parser
- `metal/` — **165** Metal 3.1 compute shaders across 9 modules:
  - `kernels.metal` — shader hub + core `B=1` quantized GEMV/GEMM, GDN, QSA, MoE, and Certified LM Head (90 kernels)
  - `gemm_prefill.metal` — Apple7/8 `sgmatrix` `BM=32, BN=64` prefill GEMMs (5 kernels)
  - `gemm_decode.metal` — register-direct K-Split `B=2..8` dense decode, magic-bias LM/HC/shexp/router, & expert-deduplicated `B=4..8` MoE kernels (15 kernels)
  - `gdn_prefill.metal` — chunkwise WY-32 BF16 GDN prefill, fused `Q6_K` HC collapse, & small-`M` `Q8_0` GEMM (4 kernels)
  - `moe_prefill.metal` — 3-stage parallel grouping + 4-bucket Dynamic Tile-Worklist `IQ4_XS` / `Q4_K` MoE prefill (11 kernels)
  - `qsa_attention.metal` — 128K GPU-resident Top-512 radix selector + `Q8_0_v2` GQA-8 FlashAttention-2 & MMA sparse prefill (6 kernels)
  - `spec_verify.metal` — tree-aware PLE/GDN/QSA verify, state compaction, & multi-row shared-KV MMA verify (12 kernels)
  - `dflash2_kernels.metal` — `DFlash2` parallel block drafter, Split-K MMA attention, & tree candidate extractor (11 kernels)
  - `vision_kernels.metal` — Qwen3-VL ViT + 3D IMROPE `Q8_0_v2` KV store & indexer pooling (11 kernels)
  - Host C/ObjC engine: `qwen4_engine.{h,m}`, `dflash2_driver.h`, `mtp_tree.h`, `hybrid_spec.h`, `prefix_disk_cache.h`, `sam_draft.h`, `qsa_splitk.h`, `vision.{h,m}`, `bridge.{h,m}`, `engram.{h,c}`
- `app/` — Native Swift macOS menubar monitor & multimodal chat app (`no.helgesverre.malm`)
- `packaging/` — Homebrew cask template (`packaging/malm.rb`)
- `docs/` — Architecture notes, research (`docs/research/`), ADRs (`docs/adr/`), and benchmarks (`docs/benchmarks/`)
- `tools/` — `convert_dflash2.py`, `bundle.sh`, `release.sh`, and `bench-qsa.{m,sh}`
- `probes/` — Gitignored scratch directory for isolated GPU/CPU microbenchmarks and tests

---

## License

MIT — see [LICENSE](LICENSE).
