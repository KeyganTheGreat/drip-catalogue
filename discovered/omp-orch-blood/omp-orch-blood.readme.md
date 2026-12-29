# omp-orch-blood

`omp-orch-blood` is a native [Blood](https://github.com/anomalyco/blood) rewrite of `omp-orch`, a CLI orchestrator for running headless Oh My Pi (`omp`) sub-agents across multiple LLM lanes. It replaces a 4,207-line Python script with a single 2.72 MiB compiled binary and preserves the CLI flags, parsed JSON response structure, and exit codes across the tested suite.

Cold start drops from 214.0 ms and 44.7 MiB peak RSS in Python to 1.8 ms and 3.0 MiB in Blood on `--help`. Listing configured lanes drops from 197.1 ms and 45.5 MiB to 2.0 ms and 3.5 MiB.

## Prerequisites and Blood status

Blood is early pre-alpha (`0.x`), with no backward compatibility guarantee before `1.0`, and its ownership checker has known gaps. This repo builds and tests against `blood 0.0.19`, and `package.lock` pins the first-party `.Blood` dependencies (`yaml`, `regex`, `walk`) to `v0.0.19` (`2d107f137191`).

| Requirement | Supported target or notes |
| :--- | :--- |
| Compiler | `blood 0.0.19` ([anomalyco/blood](https://github.com/anomalyco/blood)) |
| Linux x86-64 | glibc 2.27+, Clang 16+, x86-64-v3 CPU, or set `BLOOD_CPU=generic` on older CPUs. `--dev` builds on Blood 0.0.19 may need `ld.lld` on `PATH` (upstream issue `#59`). |
| Linux arm64 | glibc 2.27+, Clang 16+, Armv8.2+ dot-product CPU, or set `BLOOD_CPU=generic` on older CPUs. |
| macOS | macOS 15+ on Apple Silicon (`arm64`) with Xcode Command Line Tools. Set `MACOSX_DEPLOYMENT_TARGET=14.0` when targeting macOS 14. |
| Windows | Not supported. Process-group teardown requires POSIX `setsid` and `killpg(2)`. |
| Runtime tools | `omp` on `PATH` for live runs, `git` for `git-worktree` isolation and tests, `diff` for patch capture, `python3` for `validate-plugin` AST checks and test helpers, plus `/bin/sh` and `/bin/chmod` during `blood test`. |

`blood test` runs offline from vendored fixtures under `tests/fixtures/` without API keys or a live `omp` install, using local `git`, `python3`, `/bin/sh`, and `/bin/chmod`.

**Cryptography and manifest transparency.** Blood's `std.crypto` module is pre-alpha and unaudited. `omp-orch-blood` calls `std.crypto.sha256` only for non-cryptographic local file-change snapshots (`orig_hashes` in `disjoint-files` workspace isolation), never for authentication, signing, encryption, or TLS. In `package.blood`, the root package imports one POSIX libc symbol (`killpg`) with zero C source files for process-group teardown. The `walk` dependency requests `caps: [.Env, .Fs]` and `allow_ffi: true` for Darwin's `getattrlistbulk(2)` with zero C sources, while `yaml` and `regex` request zero capabilities and zero FFI. In Blood manifests, `allow_ffi: true` runs trusted native code and is not a sandbox.

## Build, test, and install

```sh
git clone https://github.com/WyrmKeep/omp-orch-blood
cd omp-orch-blood

blood check
BLOOD_NO_VERDICT_CACHE=1 blood test
blood lint src/ tests/
blood build --release -o omp-orch-blood
```

Install the binary or symlink it on `PATH` as `omp-orch`:

```sh
install -m 755 omp-orch-blood ~/.local/bin/omp-orch
# or symlink directly from the repo checkout:
ln -sf "$PWD/omp-orch-blood" ~/.local/bin/omp-orch

omp-orch --version
```

## Commands and usage

A lane maps a logical name to one provider, model, and thinking level (the embedded registry defaults to Stencil, OpenCode Go, and OpenAI Codex lanes). A pool groups multiple lanes under a load-balancing strategy like `weighted-rr`.

| Subcommand | Purpose |
| :--- | :--- |
| `doctor` | Probe core DeepSeek and Astra lanes for health, latency, optional `--check-schema`, and `--check-tools` |
| `lanes` | Print configured lanes, pools, weights, resolved model selectors, and cached latencies |
| `run` | Run a single headless `omp` sub-agent with routing, retries, schema enforcement, and cost or wall-time caps |
| `fanout` | Run a bounded parallel batch from a JSON or JSONL task file with workspace isolation and `--resume` |
| `pipeline` | Run a multi-stage workflow with Stage 1 fan-out, context packing, Stage 2 synthesis, and optional Stage 3 verify and escalation |
| `validate-plugin` | Validate an Antigravity plugin directory locally, with `--strict` flagging Marketplace-only keys as errors |

Check live lane health and structured output compliance:

```sh
omp-orch doctor --check-schema --json
omp-orch lanes
```

Run a single read-only agent with a cost cap, or enforce an inline JSON Schema:

```sh
omp-orch run \
  --lane deepseek-fast \
  --tools readonly \
  --max-cost 0.15 \
  --json \
  "Summarize the error paths in src/router.blood"

omp-orch run \
  --lane deepseek-fast \
  --tools none \
  --schema '{"type":"object","properties":{"answer":{"type":"integer"}},"required":["answer"],"additionalProperties":false}' \
  --max-cost 0.15 \
  --json \
  "Return 42 as JSON."
```

Each line of a `tasks.jsonl` file is a JSON object with `id`, `prompt`, and optional fields like `owned_files` for `disjoint-files` isolation:

```json
{"id": "router_audit", "prompt": "List all circuit-breaker transitions in src/router.blood."}
{"id": "mod_a", "prompt": "Implement parser helpers in mod_a.py.", "owned_files": ["mod_a.py"]}
```

Run a resumable parallel fan-out batch balanced 2:1 across Stencil and OpenCode Go:

```sh
omp-orch fanout \
  --tasks tasks.jsonl \
  --lane deepseek-fast-high \
  --tools readonly \
  --concurrency 6 \
  --per-lane-concurrency 3 \
  --batch-max-cost 0.50 \
  --out results.jsonl \
  --resume \
  --json
```

Run a three-stage coding pipeline with disjoint file ownership, context packing, and test verification:

```sh
omp-orch pipeline \
  --fanout-tasks subtasks.jsonl \
  --fanout-lane deepseek-fast-high \
  --fanout-isolation disjoint-files \
  --fanout-tools code \
  --pack contracts-and-files \
  --synth-lane astra-medium \
  --synth-tools code \
  --synth-prompt-file integrate.md \
  --verify-cmd "python3 -m unittest discover -s tests" \
  --escalate-lane astra-high \
  --max-cost 1.50 \
  --json
```

Validate a local plugin directory:

```sh
omp-orch validate-plugin --strict --json /path/to/plugin
```

### Configuration and environment variables

The binary embeds default lane definitions (`lanes.default.json`) and the headless `omp-overlay.yml` config. Lane lookup checks these locations in order:

1. `--config-file <path>`
2. `OMP_ORCH_CONFIG`
3. `~/.config/omp-agents/lanes.json`
4. `../resources/lanes.default.json` relative to the resolved binary directory, then `~/.gemini/config/plugins/omp-agents/skills/omp-agents/resources/lanes.default.json`
5. Embedded defaults inside the binary

`doctor` writes health probe results atomically to `~/.cache/omp-agents/health.json` with a 900-second TTL. When no bundled `omp-overlay.yml` file exists on disk, the binary writes its embedded overlay into that cache directory as a fallback. Set `OMP_ORCH_CACHE_DIR` to move both files. Pass `--omp-config <path>` to override the overlay or `--no-overlay` to omit it.

### Exit codes

`run` propagates specific failure exit codes (`3`, `4`, `124`). `fanout` and `pipeline` return `0` when all tasks succeed and `1` when any task fails or gets skipped, recording per-task exit codes inside the JSON summary and JSONL stream.

| Exit code | Meaning |
| ---: | :--- |
| `0` | Success, or `doctor` status `healthy` |
| `1` | Runtime error, task failure, `doctor` status `critical`, local Draft-07 schema failure under `prompt-first`, `validate-plugin` failure, or any failed or skipped task in `fanout` or `pipeline` |
| `2` | CLI usage error, or `doctor` status `degraded` |
| `3` | `run` cost cap reached via `--max-cost` (`fanout --batch-max-cost` records `exit_code: 3` on skipped tasks and exits `1`) |
| `4` | `run` strict schema validation failure returned by `omp` (`--output-schema`) |
| `124` | `run` subprocess wall-time timeout (`fanout` and `pipeline` record `exit_code: 124` on the timed-out task and exit `1`) |

## How it works

**Lane pools and routing.** Pools balance traffic across providers using `weighted-rr` (smooth weighted round-robin, defaulting to 2:1 Stencil to OpenCode Go), `round-robin`, or `fastest-first` (latency EWMA plus in-flight penalties). You can also run `hedged` dual-launch races that cancel the slower leg, or sequential `failover`. A per-lane circuit breaker trips temporarily on repeated transient failures. It trips permanently on `invalid_model` or `auth_error`, so retries switch to a working fallback.

**Structured output and Draft-07 validation.** A native Draft-07 JSON Schema validator resolves `$ref` and JSON Pointers without external Python libraries. With `--schema-strategy auto`, the orchestrator treats any object schema without `additionalProperties: false`, or with `patternProperties`, as open. It routes open-object schemas to `prompt-first` JSON extraction instead of passing `--output-schema` to `omp`, keeping dynamic keys intact on providers that flatten open maps. Closed schemas on `stencil` DeepSeek lanes also start with `prompt-first` and fall back to `yield` on validation failure, while closed schemas on OpenCode Go and Astra lanes start on `yield`. The trace parser sums usage, cached tokens, and USD cost across every `agent_end` event in a multi-turn run.

**Workspace isolation.** Fan-out supports `shared-readonly`, `subdir`, `copy`, `git-worktree`, `disjoint-files`, and `inplace` isolation. Under `disjoint-files`, each worker runs in an isolated copy with a pre-run SHA-256 snapshot and merges only its declared `owned_files` back into the target directory. The merge ignores generated files like `.pyc` and fails closed with `ownership_violation` if the worker edits files outside its claim or tries to escape via symlinks.

**Process teardown and secret redaction.** Every `omp` worker spawns via `std.sys.spawn_io` with `own_group: true` and `detached: true`, placing the worker in its own POSIX process group. On timeout or hedge cancellation, the orchestrator sends `SIGTERM` to that process group via `killpg(2)`, waits up to 2 seconds via `wait_within`, and sends `SIGKILL` before reaping if processes remain. Timeout tests and live benchmark runs left zero surviving `omp` workers or grandchildren. In trace logs and error strings, `redact_secrets` masks matching `Bearer` tokens, `sk-` keys, and `api_key`, `token`, `secret`, or `password` assignments. It does not redact PEM private key blocks or every credential format, so review trace files before sharing them. Separately, `validate-plugin` scans plugin files for `sk-` keys and PEM private key headers.

**Context-packed pipelines and overflow routing.** A pipeline runs Stage 1 parallel fan-out workers and packs their results into a bounded digest using `contracts-and-files`, `structured-json`, `markdown-digest`, or `diff-bundle`. It attaches that digest to a Stage 2 synthesis agent and can run a Stage 3 verification command with bounded escalation to a higher-tier lane if checks fail. For a single non-pool lane with a configured `ctx_overflow_lane`, prompts and attachments estimated above `codex_ctx_overflow_tokens` (180,000 by default) route to that overflow lane. With the default lane registry, `astra-medium` and `astra-high` (272K) switch to `astra-stencil-medium` and `astra-stencil-high` (1.05M). Pool targets do not use this rule.

## Benchmarks and parity

All measurements compare `./omp-orch-blood`, a 2.72 MiB release build, against the 4,207-line Python `omp_orch.py` script on the same Linux workstation. Peak RSS comes from `/usr/bin/time -v` (`ru_maxrss` in KiB, converted to MiB by dividing by 1,024). Speedup and RSS ratios use the unrounded medians.

### Orchestrator CLI overhead (10 iterations, median)

| Command | Python wall | Blood wall | Speedup | Python RSS | Blood RSS | RSS reduction |
| :--- | ---: | ---: | ---: | ---: | ---: | ---: |
| `--help` | 214.0 ms | 1.8 ms | 118.2x | 44.7 MiB | 3.0 MiB | 15.0x |
| `lanes` | 197.1 ms | 2.0 ms | 96.6x | 45.5 MiB | 3.5 MiB | 13.0x |
| `lanes --json` | 198.4 ms | 2.0 ms | 100.2x | 45.2 MiB | 3.6 MiB | 12.6x |
| `validate-plugin --json` | 231.1 ms | 45.2 ms | 5.1x | 58.5 MiB | 29.5 MiB | 2.0x |

`validate-plugin` invokes `python3` with `ast.parse` to syntax-check plugin `.py` files, which adds about 43 ms and 26 MiB of subprocess overhead.

### Offline parity and teardown verification

The Blood binary passes 147/147 uncached Blood unit tests, 13/13 captured trace replays, 26/26 Python reference CLI scenarios, and 4 extended CLI suites with matching exit codes and parsed JSON envelopes, allowing compact JSON formatting in `output_text` and float tolerance within `1e-6`. Dedicated timeout tests verified zero surviving `omp` or grandchild processes after `killpg` teardown, finishing in 1,016 ms on a two-level child tree and 1,552 ms on a live `omp` worker. Scanning 101 benchmark, parity, and audit artifacts found zero secret leaks.

### Live LLM runs

On live provider runs, `/usr/bin/time -v` reports the largest process in the child tree, which is the headless `omp` worker itself at 296 to 321 MiB, not the 3.5 to 3.6 MiB Blood orchestrator. Provider response times dominated these live runs.

| Live run | Python `omp-orch` | Blood `omp-orch-blood` | Notes |
| :--- | :--- | :--- | :--- |
| `doctor --check-schema --json` | 4/4 healthy, 9.12 s | 4/4 healthy, 6.95 s | Exit 0, same 6 top-level JSON keys (live latencies and timestamps vary) |
| DS1 8-task `deepseek-fast` fan-out | 8/8 schema-valid, 7/8 pass, 0.9583 mean, 5.03 s, $0.00739 | 8/8 schema-valid, 7/8 pass, 0.9977 mean, 6.63 s, $0.00828 | Exact 5 Stencil / 3 OpenCode Go split, open-object `ds1_01` preserved via `prompt_first` |
| Failover from `invalid_model` to `deepseek-stencil` | Exit 0, 2 attempts, 2.01 s | Exit 0, 2 attempts, 2.43 s | Instant permanent circuit trip, 0 wasted same-lane retries |
| DS4 3-stage `disjoint-files` pipeline | 12/12 hidden tests pass, 46.27 s, $0.1734 | 12/12 hidden tests pass, 109.82 s, $0.1802 | 6/6 workers merged, 0 stray files, see stall note below |

In the DS4 pipeline run, all four Stencil workers finished faster under Blood (3.65 to 6.98 s, p95 6.88 s) than under Python (4.13 to 8.64 s, p95 8.39 s). One OpenCode Go worker stalled upstream for 66.6 s before completing and merging with zero ownership violations, which accounts for the longer total wall time on that run.

## Limits

- **POSIX only.** Linux and macOS are supported. Windows isn't, because zero-orphan process teardown depends on POSIX `setsid` and `killpg(2)`.
- **Pre-alpha toolchain.** Blood `0.0.19` is early `0.x` software with no stability guarantee before `1.0`, so future compiler releases may require source updates.
- **Isolation is not an OS sandbox.** `disjoint-files` catches edits made inside each copied workspace and blocks symlink escapes at merge time, but the underlying `omp` process runs with your normal user permissions unless wrapped in an external sandbox.
- **Local trust model.** Blood's `std.Map` uses an unseeded hash function. `omp-orch-blood` runs as a local CLI operating on local configs and task files, not as an internet-facing service.

## Project layout

| Path | Purpose |
| :--- | :--- |
| `package.blood`, `package.lock` | Package manifest, pinned Blood `v0.0.19` dependencies, and `killpg` FFI import |
| `blood-lint.json` | Enables Blood lexicon lint checks |
| `src/types.blood` | Shared structs, enums, JSON helpers, and exit code constants |
| `src/json_schema.blood` | JSONC stripping, YAML frontmatter parsing, open-object detection, and Draft-07 validation |
| `src/lanes.blood` | Lane resolution, embedded configs, tool profiles, compact prompts, health cache I/O, and `omp` command assembly |
| `src/trace.blood` | `omp --mode json` JSONL parser, multi-turn token and cost summation, error classification, and secret redaction |
| `src/router.blood` | Smooth weighted round-robin, `fastest-first`, `round-robin`, circuit breakers, and retry backoff |
| `src/exec_isolation.blood` | `std.sys.spawn_io` (`own_group`/`detached`) + `killpg` execution and `shared-readonly`, `subdir`, `copy`, `git-worktree`, `disjoint-files`, and `inplace` workspaces |
| `src/orchestrator.blood` | `doctor`, `run`, `fanout`, `pipeline`, context packing, and `validate-plugin` |
| `src/cli.blood`, `src/main.blood` | CLI argument parsing, human and JSON formatters, and effect wiring |
| `tests/`, `tests/fixtures/` | Unit tests and offline vendored trace and schema replay suites |

## License

MIT. Copyright (c) 2026 WyrmKeep. See [LICENSE](LICENSE).
