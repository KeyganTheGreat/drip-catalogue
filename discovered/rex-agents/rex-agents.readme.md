# rex-agents

A standalone CLI companion for [Rex](https://www.superlogical.com/rex) that makes it safe and scriptable to inspect, message, launch, hand off, attribute, and recover AI coding agents (`claude`, `codex`, `agy`) running inside Rex terminal panes.

Written in [Blood](https://blood-lang.org) (`v0.0.25`) as a single ~1.4 MB `libc.so.6`-only native binary.

I built `rex-agents` so my ChatGPT Dot could reliably find, steer, and hand off the persistent Rex coding-agent threads on my workstation while I talk to it from my phone.

> **Not a new multiplexer or orchestrator.** `rex-agents` depends on the upstream `rex` CLI and never touches the Rex server or its socket directly. It is a thin, safety-gated control plane over Rex panes and local agent transcripts.

## Why this exists on top of upstream Rex

Upstream `rex` excels at terminal multiplexing, remote hosts, Lua scripting (`rex do`), VT capture, and OSC 7501 `program_status` reporting, while intentionally remaining agnostic to what runs inside each pane. Once you run a dozen interactive coding-agent tabs at once, raw `rex send` + `rex send-key enter` has real footguns:

- **Accidental approvals & clobbered drafts:** Sending text blindly into a pane can approve a permission prompt, corrupt a human's half-typed draft, or split newlines when bracketed paste is off. `rex-agents send` enforces a **6-step safety interlock** (live process + OSC 7501 status check, `bracketed_paste` mode check, VT ANSI SGR screen parsing that separates dim ghost placeholder suggestions from real typed drafts, exclusive per-pane file lock, pre-paste SHA-256 idempotency record, and transcript/screen delivery proof).
- **Verified vs inferred provenance:** `status` combines a single-RPC `rex do` Lua survey with Linux `/proc` inspection (process tree, controlling TTY, open presence locks, Claude session files, and last-flag-wins `--model` detection), labeling every `conversation_id`, `model`, and `cwd` as `verified`, `inferred`, or `unknown`.
- **Safe handoffs & exact model dispatch:** `handoff` writes a private (`0600`) provenance brief with explicit non-transfer-of-approvals rules and waits for `HANDOFF-ACK` before optionally closing an idle source pane. `route` and `launch` dispatch explicit CLI model/effort flags (`-m` / `--model`, `-c model_reasoning_effort=` / `--effort`) with zero silent substitution and optional reset-horizon-normalized quota pacing.
- **Session/swarm burn attribution & recovery:** `usage` normalizes local transcript token counts (uncached input vs cache write vs cache read vs output) across live Rex sessions/swarms without printing prompt text, and `snapshot` / `recover` diffs live tabs against a saved snapshot to produce portable resume commands.

## Commands

Every command supports `--json` (single-line `rex-agents/v1` JSON, including errors with `error.code` and `error.hint`), `-s/--session`, `-S/--server`, and `--config FILE`.

```bash
# Discovery & search (read-only; never prints raw transcripts)
rex-agents status [QUERY] [--state STATE] [--harness agy|claude|codex]
rex-agents list [--state STATE] [--harness HARNESS]
rex-agents find billing invoice reconciliation

# Safety-gated, verified prompt delivery
rex-agents send TARGET "Run the unit tests and report failures." --dry-run
rex-agents send TARGET --prompt-file task.md --when-busy queue --key job-42 --json

# Configurable routing, exact model/effort launch, and provenance handoff
rex-agents route [--prefer PROVIDER_OR_MODEL] [--effort LEVEL] [--json]
rex-agents launch --name "Audit" --prefer gpt-6.3-astra --effort high --cwd ./repo --dry-run
rex-agents handoff SOURCE --name "Audit Followup" --brief-file scope.md --stop-source --dry-run

# Token burn attribution & portable tab recovery
rex-agents usage [--window 1h|5h|24h|7d|all] [--harness HARNESS] [--top N]
rex-agents snapshot [--out snapshot.json]
rex-agents recover [--snapshot snapshot.json] [--revive] [--dry-run]
```

### Exit codes

| Exit | Meaning |
| --- | --- |
| `0` | Success (or successful `--dry-run`) |
| `1` | Rex CLI or host OS failure |
| `2` | Invalid command line, unknown model/shortcut, or invalid `--effort` |
| `3` | Safety refusal (`error.code` + `error.hint`; pane untouched) |
| `4` | Input was sent, but delivery or acknowledgment was not confirmed |

## Example workflow

```text
$ rex-agents status
running   agy     emo101  dev/api-audit     gemini-4-neon-high?  00000065-...  ~/src/demo
idle      codex   emo102  dev/billing-fix   gpt-6.3-astra?       00000066-...? ~/src/demo
approval  claude  emo103  dev/deploy-check  claude-sonnet-5-6?   00000067-...  ~/src/demo  waiting for: permission

$ rex-agents send billing-fix "Run the unit tests and report failures." --dry-run
dry_run: block:demo102 billing-fix

$ rex-agents send deploy-check "yes"
awaiting_user: the agent is waiting for user input (permission prompt)
  next: notify the user about the prompt; do not answer it automatically
# exits with code 3; pane is untouched
```

Values ending in `?` are `inferred` (for example from process flags); values without `?` are `verified` (for example from a live presence lock or Claude session file).

## Configuration

`rex-agents` works out of the box with neutral defaults (`claude`, `codex`, `agy`). To define custom shell aliases, model shortcuts, extra Claude config directories, or a pluggable quota provider command, copy [examples/config.example.json](examples/config.example.json) to `~/.config/rex-agents/config.json` (or pass `--config FILE` / `REX_AGENTS_CONFIG`).

When `quota_command` (or `--quota-bin`) is configured to emit JSON with `{"services": {"agy": ..., "codex": ..., "claude": ...}}` (windows containing `window`, `used_pct`, `remaining_pct`, `resets_in_seconds`, `expired`, and `freshness`), `route`, `launch`, and `handoff` compute uniform-distribution pacing (`pace_delta_pct`, `sustainable_rate`, rolling 48h burn velocity) and attach a concise `quota.receipt` without ever refusing launches on usage alone.

## Install & Build

### Prerequisites

- **Linux** (uses `/proc` for local process-tree, TTY, cwd, and presence-lock discovery)
- **[Rex](https://www.superlogical.com/rex)** CLI installed and on `PATH`
- **[Blood](https://blood-lang.org) `v0.0.25`** (`~/.blood/bin/blood`) and **Clang 16+** (`BLOOD_CC`)
- Python 3.12+ with `pytest` (optional, for the black-box CLI integration test suite)

### Build, test, and install

```bash
git clone https://github.com/EvanOman/rex-agents.git
cd rex-agents

make check       # Blood type/ownership/effect check
make lint        # Blood static lints
make test        # Deterministic in-memory Blood tests (MemFs + scripted CmdExec)
make build       # Builds standalone ./rex-agents (blood build --opt 3)
make test-cli    # Black-box pytest suite against synthetic fake_rex.py
make install     # Installs to ~/.local/bin/rex-agents (override PREFIX=...)
```

## Why Blood — and how it compares to C++23

The original internal prototype was a single-file C++23 script compiled on demand with `ftlc`. Rewriting the public release in Blood was both an experiment and a practical fit for a systems CLI:

- **Typed effects (`needs` / `provide`):** External commands (`CmdExec`), filesystem (`std.sys.Fs`), clocks, and bounded concurrency (`std.tasks.Tasks`) are declared in signatures, allowing pure deterministic tests under `MemFs` with zero OS subprocesses.
- **Linear resource handles:** Exclusive per-pane locks (`std.sys.Fs.Lock`) and stdin-piped children (`std.sys.PipeChild`) are statically required to be released/closed on every path.
- **Zero-dependency native binary:** `blood build --opt 3` produces a 1.4 MB ELF linking only `libc.so.6`.

### Measured comparison on identical synthetic fixtures

Paired median over 9 runs (2 warmups) via `tests/bench_vs_cpp.py` on Ubuntu Linux x86-64, comparing Blood `0.0.25` (`--opt 3`, `1.4 MB` ELF) against the original C++23 implementation (`ftlc -O3`, `1.1 MB` ELF) on a 20-pane synthetic Rex world with 2,000 JSONL token rows:

| Workload | Blood `0.0.25` | C++23 (`ftlc -O3`) | Peak RSS (Blood / C++) | Output Parity |
| --- | ---: | ---: | ---: | --- |
| `--help` startup | 0.98 ms | 0.37 ms | 2.3 MB / 0.4 MB | — |
| `route --json` (cached quota hook) | 26.65 ms | 23.29 ms | 11.1 MB / 11.1 MB | Exact match |
| `status --json` (20 panes, 10 active VT captures) | 111.15 ms | 131.99 ms | 12.8 MB / 12.7 MB | Exact match (20/20) |
| `usage --window 5h --json` (20 panes, 2,000 rows) | 133.78 ms | 116.14 ms | 12.8 MB / 12.7 MB | Exact match (600k out / 2.4M in) |

Both implementations are well under 150 ms end-to-end on 20 synthetic panes; real-world latency is dominated by the `rex` CLI and subprocess IPC rather than language overhead.

## Limitations & Caveats

- **Blood `v0.0.25` is pre-alpha:** Upstream Blood explicitly notes no pre-1.0 backward compatibility and warns that its ownership checker and `std.crypto` have not undergone a security audit. Here, SHA-256 is used only for local delivery idempotency keys and handoff IDs (never authentication or secrets).
- **Linux `/proc` dependency:** Discovery relies on `/proc/<pid>/{cmdline,environ,stat,cwd,fd,task}`. macOS support would require a `libproc` / `lsof` backend.
- **Unattributed agent panes:** Processes that restrict `/proc` dumpability (e.g., some Codex invocations launched without an explicit session ID) cannot be mapped to a transcript file; `usage` flags them honestly as `unattributed` rather than guessing.
- **Estimated quota weights:** `usage` separates **measured** local transcript token counts from **estimated** relative weights (`output*5 + cache_write*1.25 + uncached_input*1 + cache_read*0.1`) because providers do not publish exact subscription quota formulas and off-Rex/subagent sessions share the same account quota.
- **Screen-layout coupling:** VT composer and queue detection track current terminal UI layouts for Claude Code, Codex, and Antigravity; upstream TUI changes typically cause safe refusals (`no_input_box` / `draft_unverified`) until updated.

## Dependencies, Attribution & License

- **License:** [MIT](LICENSE).
- **Upstream Rex** (Superlogical) is a separate proprietary product and is **not** bundled, linked, or redistributed here; `rex-agents` invokes the user's installed `rex` CLI over standard process I/O.
- **Blood** (`anomalyco/blood`, MIT) compiles this binary against its MIT-licensed standard library and system `libc.so.6`.
- **Coding agents** (`claude`, `codex`, `agy`) are external third-party CLIs; `rex-agents` reads only local process metadata and local JSONL history files.
