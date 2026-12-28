# blood-classifier

Run [Perplexity’s pplx-decider-flash-v1.3](https://huggingface.co/perplexity-ai/pplx-decider-flash-v1.3) locally on Apple Silicon. Send text, structured JSON, or images to an OpenAPI 3.1 HTTP server and ask one or more questions. Each question gets a single forward pass. The model scores the available answers directly, so `usage.output_tokens` is always `0`.

| Question type | What you supply | What you get |
| --- | --- | --- |
| `noul` | A yes/no question | Probability of true |
| `choice` | A map of names to descriptions | Winning name, probabilities and confidence |
| `score` | An ordered list of levels | Expected zero-based index, probabilities, legend and confidence |

The server and CLI use Blood 0.0.24 and Apple Metal 4. The executable links only Apple system frameworks and libraries. Python and external ML frameworks stay out of the serving path.

## Quickstart

Use an Apple Silicon Mac with a Metal 4 capable GPU, macOS and Xcode Command Line Tools with Metal 4 support, and [Blood](https://github.com/anomalyco/blood/releases/tag/v0.0.24). The preparation scripts use [uv](https://docs.astral.sh/uv/) and Python 3.12 or later. Run these commands from the repository root.

```sh
blood toolchain install 0.0.24
blood build --release

uv run scripts/download_checkpoint.py
uv run scripts/convert_to_gguf.py --quant q8_0

dir="$HOME/models/pplx-decider-flash-v1.3"
./classifier serve --host 127.0.0.1 --port 8450 \
  --model "$dir/pplx-decider-flash-v1.3-q8_0.gguf" \
  --tokenizer "$dir/tokenizer.json"
```

The downloader verifies the pinned checkpoint under `$dir/hf`. Keep room for both the original weights (about 8.5 GiB) and the converted file (4.8 GiB). Once prepared, the server reads just the GGUF and tokenizer. See the [scripts guide](scripts/README.md) for F16 conversion, parity checks and benchmarks.

## Try the API

In another terminal, run these examples from the repository root. The server has no built-in authentication and ignores the `Authorization` header. Keep it on loopback unless you provide separate access controls.

```sh
base=http://127.0.0.1:8450
curl -fsS "$base/health"
curl -fsS "$base/v1/models"
curl -fsS "$base/openapi.json"
```

Both `POST /v1/systemone` and `POST /v1/decisions` accept the same JSON. For a single yes/no decision, read `answers.reply.noul` from the response.

```sh
curl -fsS "$base/v1/systemone" -H 'Content-Type: application/json' -d '{
  "state": "Can you confirm the delivery time?",
  "questions": {
    "reply": {"type": "noul", "instructions": "Is a reply requested?"}
  }
}'
```

To route a report and estimate urgency independently, put both questions in one request. Here the urgency scale runs from 0 to 2.

```sh
curl -fsS "$base/v1/decisions" -H 'Content-Type: application/json' -d '{
  "state": {"event": "All backups failed overnight", "reason": "Disk full"},
  "questions": {
    "team": {"type": "choice", "instructions": "Who should investigate?",
             "criteria": {"ops": "Infrastructure", "sales": "Sales enquiries"}},
    "urgency": {"type": "score", "instructions": "When should we act?",
                "criteria": ["Next week", "Today", "Immediately"]}
  }
}'
```

For an image, send a base64 data URI. This example uses a bundled synthetic fixture.

```sh
png=$(base64 < testdata/images/shapes.png | tr -d '\n')
curl -fsS "$base/v1/systemone" -H 'Content-Type: application/json' --data-binary @- <<JSON
{
  "state": "Inspect the shapes.",
  "images": ["data:image/png;base64,$png"],
  "questions": {
    "left": {"type": "choice", "instructions": "Which shape is on the left?",
             "criteria": {"circle": "Red circle", "square": "Blue square"}}
  }
}
JSON
```

HTTP accepts inline PNG, JPEG and WebP via `images` or named `assets`. It rejects remote URLs and file paths. The request body limit is 32 MiB. Each question can use up to 16,384 tokens including the shared state, images, instructions and options. Usage counts the shared context once per question. Set `include_logits` to `true` for raw scores.

## How inference works

- The Qwen3.5 text backbone alternates groups of three causal Gated DeltaNet layers with one non-causal grouped-query attention (GQA) layer, for 24 recurrent and 8 full-attention layers. A 24-layer vision transformer encodes each image once per request.
- Below 256 shared prefix tokens, wide Q8_0 projections use fused MSL 4.0 Metal Performance Primitives (MPP) tiles. At 256 or more, the engine expands weights for Metal Performance Shaders (MPS) matrix multiplication.
- MPSGraph scaled dot-product attention (SDPA) starts at 256 tokens per Q8_0 sequence or 2,048 patches per image. The engine flushes the command buffer before a 33rd graph encode would exceed Metal’s 32 residency sets.
- Independent questions share projections in batches of up to 4,096 rows. Each keeps separate positions, attention and recurrent state. Longer questions run alone, and the engine releases large row-dependent Metal scratch buffers after the request.

See the [model specification](SPEC.md) for tensor layouts, prompt formatting and scoring.

## Performance snapshot

Measured on an Apple M6 Mac mini with 16 GiB unified memory and Q8_0 weights. These are approximate warmed, single-question text results. Throughput varies with input length and image processing.

| Input tokens | Latency | Requests per second |
| ---: | ---: | ---: |
| 100 | 0.10 s | ~10 |
| ~512 | 0.34 s | ~3 |
| 16,384 | 12.2 s | ~0.08 |

Peak prefill reached **1,844 tokens/s**. The 4.8 GiB GGUF is memory-mapped. Idle resident memory measured about 166 MiB after file-backed pages were reclaimed. RSS varies with page residency and excludes some GPU allocations. SDPA scratch space grows linearly with sequence length, while full-attention computation remains quadratic. The [benchmark report](testdata/stage2d-perf.json) covers separate text and image workloads.

## Running under launchd

Copy [the LaunchAgent template](deploy/blood-classifier.plist.example) to `~/Library/LaunchAgents/org.example.blood-classifier.plist`. Replace every `/path/to/…` with an absolute path and create the log directory. Stop any foreground instance using the same port before loading the agent.

```sh
plist="$HOME/Library/LaunchAgents/org.example.blood-classifier.plist"
plutil -lint "$plist" && launchctl bootstrap "gui/$(id -u)" "$plist"
```

## License

Copyright 2026 Shashank Pachava. The code is licensed under [Apache-2.0](LICENSE). The separately downloaded [Perplexity model](https://huggingface.co/perplexity-ai/pplx-decider-flash-v1.3) derives from Qwen3.5-4B and is also licensed under Apache-2.0. See its [license](https://huggingface.co/perplexity-ai/pplx-decider-flash-v1.3/blob/main/LICENSE) and [notice](https://huggingface.co/perplexity-ai/pplx-decider-flash-v1.3/blob/main/NOTICE).
