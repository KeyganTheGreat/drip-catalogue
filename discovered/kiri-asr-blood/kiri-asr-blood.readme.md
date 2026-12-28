# kiri-asr-blood

**Offline streaming speech recognition for Khmer and English.** Transcribe a voice note, stream microphone PCM, or turn a meeting into timestamped subtitles. The native Blood engine runs a 24M-parameter Zipformer transducer through ONNX Runtime, Apple Metal or NVIDIA TensorRT. Inference needs no Python runtime or network connection.

[Quick start](#quick-start) · [HTTP and Telegram](docs/SERVING.md) · [Web demo](docs/WEB_DEMO.md) · [OpenAI API](docs/OPENAI_COMPAT.md) · [Fine-tuning results](benchmarks/apache2_finetune_telegram_2026-12-27.md)

## Speed and accuracy

**19.39% content character error rate (CER)** on held-out Khmer–English workplace voice notes with the Apache-2.0 v3 fine-tune. The larger, non-commercial `kiri-asr-medium` scored 24.13% on the same clips.

| Hardware | Decoder and workload | Throughput |
| --- | --- | ---: |
| [M1 Max · Metal FP16](benchmarks/metal_m1_max_2026-12-25.md) | Greedy, batch 88, one process | **988.82× RT** |
| [M1 Max · Metal FP16](benchmarks/apache2_finetune_telegram_2026-12-27.md) | Parallel C beam search with hotwords, batch 32, 30 voice notes | **296× RT** |
| [RTX 4070 · TensorRT FP16 + CUDA Graphs](benchmarks/rtx4070_wsl_2026-12-25.md) | Greedy, batch 64, one process | **2,559× RT** |
| [RTX 4070 · TensorRT FP16 + CUDA Graphs](benchmarks/rtx4070_wsl_2026-12-25.md) | Greedy, batch 128, four processes | **3,359× RT** summed · **3,296× RT** by wall time |
| [M1 Max · 10-core CPU INT8](benchmarks/m1max_results.json) | Greedy, 10 workers, batch 4 | **Over 257× RT** · 295.77× measured |

Throughput is audio seconds processed per wall-clock second. Greedy runs use repeated benchmark clips. For four GPU processes, the sum counts each process at its own rate. The wall-time figure uses the slowest process to time the whole job.

**Interactive latency.** Persistent `serve-stdio` workers keep the model loaded. On M1 Max, a 0.5 s clip took **26–27 ms** for inference. For a 3.2 s clip, median Metal HTTP latency fell from 3,718 ms to 99.4 ms, a **37× speedup**. [Serving measurements](benchmarks/apache2_finetune_telegram_2026-12-27.md)

## Quick start

Install Blood **0.0.22** (pinned in [package.blood](package.blood)) and Clang 16+. Run these commands from the repository root on Linux x86-64, Linux ARM64 or Apple Silicon. Supply your own `input.wav`.

```bash
bash scripts/setup_ort.sh 1.32.0
bash scripts/download_model.sh models/kiri-asr-small all
export BLOOD_CC=clang  # or clang-19
blood check --all-errors
blood test
blood build main --opt 3 --lto thin -o kiri-asr

./kiri-asr transcribe input.wav --model models/kiri-asr-small --precision int8 --json
```

The download script verifies the pinned `kiritts/kiri-asr-small` checkpoint with SHA-256. It installs the base model. To use a fine-tune, point `--model` at its exported ONNX directory.

Add `--segments` to `transcribe --json` or `serve-stdio` for timed segments with confidence:

```json
{"start":0.00,"end":3.22,"text":"…","avg_logprob":-0.6037,"min_logprob":-1.3361,"tokens":14}
```

`avg_logprob` and `min_logprob` summarize the raw joiner log-softmax of the `tokens` emitted non-blank tokens, without blank penalty, LM or hotword scores. A higher `--blank-penalty` emits tokens earlier and lowers both values, so tune a threshold for each model and set of decoding options.

### Batch, stream and boost phrases

```bash
./kiri-asr transcribe *.wav --model models/kiri-asr-small --precision int8 --workers auto --batch 4

# Raw, signed 16-bit little-endian mono PCM on stdin
ffmpeg -loglevel error -i input.wav -ac 1 -ar 16000 -f s16le - | \
  ./kiri-asr stream --stdin --sample-rate 16000 --model models/kiri-asr-small --precision int8

# One UTF-8 phrase per line in hotwords.txt
./kiri-asr transcribe input.wav --model models/kiri-asr-small \
  --decoding-method modified_beam_search --beam-size 6 --blank-penalty 0.25 \
  --hotwords hotwords.txt --hotwords-score 1.5

# Long recording: decode in windows of at most 20 s that overlap by up to 1.5 s
./kiri-asr transcribe meeting.wav --model models/kiri-asr-small --precision int8 \
  --chunk-sec 20 --overlap-sec 1.5 --segments --json
```

`--chunk-sec` is off by default. Each window starts and ends at the quietest 100 ms near its limit, and text that two windows share is merged without splitting a Khmer cluster or a Latin word. Each new window starts without context, so short windows cost accuracy: use 10 s or more. `--overlap-sec` must be less than half of `--chunk-sec`.

The native SentencePiece tokenizer reads `bpe.model` directly. It matched Python SentencePiece **bit for bit on 10,873/10,873 phrases**. Parallel C `modified_beam_search` uses Aho–Corasick matching to boost domain phrases as it decodes. [Engine verification](benchmarks/apache2_finetune_telegram_2026-12-27.md)

### Serve locally

```bash
python3 scripts/serve_asr.py --model models/kiri-asr-small \
  --provider cpu --precision int8 --workers 2 --max-upload-mb 100 --postprocess
```

In a second terminal, upload a recording or start the browser client at <http://127.0.0.1:8788>.

```bash
curl --fail-with-body -F file=@input.wav http://127.0.0.1:8765/transcribe
python3 scripts/web_demo.py
```

## Serving and tools

The HTTP server, Telegram bot, web UI, compatibility proxy, exporter and text cleanup use **only the Python standard library**. Install FFmpeg for compressed audio. Training and model conversion have their own dependencies.

| Guide | What you can do |
| --- | --- |
| [HTTP and Telegram](docs/SERVING.md) | Run a warm worker pool with [serve_asr.py](scripts/serve_asr.py) or reply to voice notes with [telegram_bot.py](scripts/telegram_bot.py). Voice activity detection splits long recordings and runs chunks in one GPU/CPU batch: a 73.7-minute meeting finishes in **15.09 s** (293× RT greedy) or **15.85 s** (279× RT `beam=6, bp=0.75`) on M1 Max Metal (`21.72 s` on 8-worker CPU INT8). |
| [Python SDK](docs/PYTHON_SDK.md) | Zero-dependency `pip install -e python` package (`KiriASR` warm local pool + `KiriHTTPClient` + PCM16/batch helpers). |
| [C library](docs/C_API.md) | Run the engine inside a Swift, C, Rust, Go or Python app with `libkiri_asr.dylib` (macOS arm64). |
| [Live microphone dictation](docs/LIVE_MIC.md) | Cross-platform terminal streaming from mic or audio files with [live_mic.py](scripts/live_mic.py) (`--postprocess`, `--out`, `--copy`). |
| [Batch folder & FTS5 archive](docs/BATCH_ARCHIVE.md) | Resumable SHA-256 folder transcriber (`.txt`/`.srt`/`.md`) + sub-millisecond Khmer & English SQLite FTS5 search with [batch_transcribe.py](scripts/batch_transcribe.py). |
| [Local web demo](docs/WEB_DEMO.md) | Record from a microphone, drag and drop audio, seek to a segment or compare two models A/B with [web_demo.py](scripts/web_demo.py). |
| [OpenAI-compatible transcription and export](docs/OPENAI_COMPAT.md) | Send requests to `/v1/audio/transcriptions` through [openai_compat_proxy.py](scripts/openai_compat_proxy.py). Create SRT, WebVTT and Markdown with [export_transcript.py](scripts/export_transcript.py). |
| [Khmer and English cleanup](docs/POSTPROCESS.md) | Normalize Khmer Unicode, separate scripts and repair English spelling with [postprocess_km_en.py](scripts/postprocess_km_en.py). The HTTP flags `--postprocess --restore-case` turn `ខ្មែរapi` into `ខ្មែរ API`. |
| [Subword n-gram LM (`KLM1`)](docs/SUBWORD_LM.md) | Train compact Kneser-Ney 4-gram/5-gram BPE LMs with [subword_lm.py](scripts/subword_lm.py) and enable optional shallow fusion via `--lm` / `--lm-weight`. |

## Apache-2.0 fine-tuning

The engine, base checkpoint and v3/v4 fine-tunes are **100% Apache-2.0**. Both fine-tunes start from `kiri-asr-small`. The [benchmark](benchmarks/apache2_finetune_telegram_2026-12-27.md) compares 30 chronologically held-out voice notes with 5,873 reference characters. Content CER ignores case, spaces, punctuation and zero-width spaces. Lower is better.

| Model | Training audio | Greedy CER | Beam CER | Beam size / blank penalty |
| --- | ---: | ---: | ---: | --- |
| Small base | — | 37.46% | — | — |
| Medium reference (CC BY-NC 4.0) | — | 24.13% | — | — |
| **Small v3** | 2.88 h | 20.60% | **19.16%** (`19.39%` @ 0.25) | 6 / +0.80 |
| **Small v4** | 5.00 h | 20.45% | **19.60%** (INT8) | 6 / +0.60 |
| **Small v5 (`CC-BY-4.0` + gold)** | 18.41 h | **20.31%** (`20.28%` INT8) | **18.73%** (FP32 & INT8!) | 6 / +0.75 |
| **Model Soup (`0.5·v3 + 0.5·v5`)** | merged | 20.28% | **18.58%** (INT8 `26 MB`) | 6 / +0.75 |

**Choose Small v5** (`beam=6, blank_penalty=0.75`) as the all-around default: **`18.73%` CER** on workplace Khmer+English in both FP32 and `26 MB` INT8 (**−5.40 pts** ahead of non-commercial `kiri-asr-medium`) with **zero general-Khmer forgetting** (**`11.03%`** on 100 unseen FLEURS `km_kh` clips — matching base `11.03%`!). **Choose `soup(0.5·v3 + 0.5·v5)`** (`scripts/merge_model_soup.py`) for the lowest workplace CER (**`18.58%`** INT8, `13.33%` FLEURS) at zero extra latency.

1. [Condition noisy recordings](scripts/denoise_audio.py) with FFmpeg presets and [align long audio](scripts/align_long_audio.py).
2. [Fine-tune and export streaming ONNX](scripts/train_kiri_small_ft.py) with PyTorch, [merge model soups](scripts/merge_model_soup.py), and [quantize to INT8](scripts/quantize_onnx_int8.py).
3. [Sweep beam sizes and blank penalties](scripts/eval_decode_sweep.py) to compare throughput and Khmer, Latin and overall error rates.

## GPU setup and benchmarks

<details>
<summary>Apple Silicon · Metal MPSGraph</summary>

Build the Metal library, then export a single-stream FP16 graph. The offline graph tools require NumPy, ONNX, ONNX Runtime and onnxsim.

```bash
clang -O3 -shared -fPIC -fobjc-arc -framework Foundation -framework Metal \
  -framework MetalPerformanceShaders -framework MetalPerformanceShadersGraph \
  csrc/mps_encoder.m -o libkiri_mps.dylib
python3 scripts/optimize_model.py --model-dir models/kiri-asr-small --precision fp32
python3 scripts/export_mpsg.py models/kiri-asr-small/encoder.sim_n1.onnx models/kiri-asr-small/encoder.n1.mpsg
./kiri-asr transcribe input.wav --model models/kiri-asr-small --provider metal --precision fp32
```

Set `KIRI_MPS_CACHE_DIR=~/.cache/kiri-mps` to cache compiled Metal executables on disk (`serve-stdio` startup drops from `~4.1 s` to **`196 ms`** and `135 MB` RSS, with zero CPU ONNX Runtime encoder session loaded). Batched runs need matching static batch graphs. See the [M1 Max benchmark](benchmarks/metal_m1_max_2026-12-25.md) for configurations and parity checks.

</details>

<details>
<summary>NVIDIA · TensorRT and CUDA Graphs</summary>

Use the ONNX Runtime 1.32.0 GPU build with CUDA 12, cuDNN 9 and TensorRT 10. Set `KIRI_ORT_LIB` to the GPU shared library. Pass a directory of WAV files to the benchmark.

```bash
KIRI_TRT_CUDA_GRAPH=1 OPENBLAS_NUM_THREADS=1 OMP_NUM_THREADS=1 \
  ./kiri-asr benchmark ./audio --model models/kiri-asr-small \
  --precision fp32 --provider tensorrt --batch 64 --trials 3
```

See the [RTX 4070 benchmark](benchmarks/rtx4070_wsl_2026-12-25.md) for CUDA Graph capture, GPU I/O binding and process scaling.

</details>

<details>
<summary>Runtime configuration</summary>

| Variable | Purpose |
| --- | --- |
| `KIRI_ASR_MODEL_DIR` | Default model directory |
| `KIRI_ORT_LIB` / `KIRI_MPS_LIB` | Override the ONNX Runtime or Metal shared library |
| `KIRI_ENC_PATH` | Override the encoder ONNX graph |
| `KIRI_TRT_CUDA_GRAPH=1` | Enable fixed-bank TensorRT CUDA Graphs |
| `KIRI_TRT_CACHE_DIR` / `KIRI_TRT_OPT_LEVEL` | TensorRT cache location and builder optimization level |
| `OPENBLAS_NUM_THREADS=1` | Limit OpenBLAS threads during parallel decoding |

</details>

[Architecture](docs/architecture.md) · [CPU profiling and Python comparison](docs/performance.md) · [Compiler and FFI notes](docs/compiler-notes.md) · [Model comparison CLI](scripts/ab_compare.py)

## License

[Apache License 2.0](LICENSE) for this project. See [third-party notices](THIRD_PARTY_NOTICES.md) for dependency and model terms. The optional `kiri-asr-medium` comparison model is CC BY-NC 4.0 and excluded from the default download.
