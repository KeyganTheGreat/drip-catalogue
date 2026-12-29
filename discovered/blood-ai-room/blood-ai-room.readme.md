# Blood AI Room

[![CI](https://github.com/Cry216/blood_ai_room/actions/workflows/ci.yml/badge.svg)](https://github.com/Cry216/blood_ai_room/actions/workflows/ci.yml)
[![Blood Toolchain](https://img.shields.io/badge/blood-0.0.25-8b0000)](https://github.com/anomalyco/blood/releases/tag/v0.0.25)
[![Tests](https://img.shields.io/badge/tests-85%2F85%20passing-brightgreen)](#verification--formal-proofs)
[![License: MIT](https://img.shields.io/badge/license-MIT-blue.svg)](LICENSE)

**A single-binary, formally verified, evidence-first `/solve`, Room Chat, and loopback MCP orchestration hub written in native [Blood](https://github.com/anomalyco/blood) (`0.0.25`).**

Connect heterogeneous coding agents (**Antigravity, Claude Code, Cursor, Codex, Devin, Capy AI, DeepSeek, or shell scripts**) to one shared local repository room with verified 1-based `HEAD` line citations, exclusive TTL file leases, hard budget caps, FTS5 decision history, `@mention` room chat, and a live 5-tab native TUI — zero Python/Node runtime required.

> **Pre-alpha notice:** Blood `0.x` and Windows support are experimental. Blood AI Room is **loopback-only (`127.0.0.1`)** and inspects local Git repositories **read-only** (no remote `git clone`/`fetch`, no public-internet TLS). On Windows, `pkg/bsqlite` enforces exclusive `LockFileEx` locking, so one process owns the SQLite database while all additional agents connect over loopback HTTP, `--mcp-proxy`, or `--call`.

---

## Architecture

```mermaid
flowchart LR
    subgraph Agents["Heterogeneous AI Agents"]
        HTTP["Antigravity / Claude Code / Cursor / Codex / Devin Local\n(Streamable HTTP MCP)"]
        STDIO["Stdio-only MCP Clients\n(ai_room --mcp-proxy)"]
        CLI["Capy AI / DeepSeek / Shell Scripts\n(ai_room --call)"]
    end

    subgraph Hub["Single-Owner Process: ai_room --hub-tui (127.0.0.1)"]
        API["Loopback HTTP-MCP Server\n(2025-11-25 & 2026-07-28, Bearer Auth,\nHost/Origin Guard, 19 Tools)"]
        CORE["/solve Engine + Lease & Budget Guard\n(Verified via pkg/verify)"]
        DB["RoomStore SQLite + FTS5\n(pkg/bsqlite, Migrations v1-v4)"]
        GIT["Read-Only Git, Diff & Symbol Engine\n(pkg/git + pkg/diff + pkg/syntax)"]
        TUI["Live 5-Tab Native TUI\n(pkg/tui + pkg/syntax + pkg/md)"]
    end

    HTTP -->|"POST /mcp (127.0.0.1)"| API
    STDIO -->|"Single-hop loopback HTTP"| API
    CLI -->|"Stateless 2026-07-28 tools/call"| API
    API --> CORE
    CORE --> DB
    CORE --> GIT
    API -.->|"WakeChannel refresh"| TUI
    TUI <--> DB
    TUI --> GIT
```

---

## 30-Second Quickstart

### 1. Get the Binary

**Option A — Download a prebuilt release binary** from [GitHub Releases](https://github.com/Cry216/blood_ai_room/releases) (compiled with `BLOOD_CPU=generic` for broad x86-64 compatibility without requiring AVX2):
- Linux x86-64: `ai_room-<tag>-linux-x86_64.tar.gz`
- Windows x86-64: `ai_room-<tag>-windows-x86_64.zip`

Verify your download against `SHA256SUMS.txt` from the same release before running.

**Option B — Build from source** with pinned Blood `0.0.25`:

<details>
<summary>Linux (Clang 16+)</summary>

```sh
tmp="$(mktemp -d)"
curl -fsSL https://raw.githubusercontent.com/anomalyco/blood/v0.0.25/tools/install/install.sh -o "${tmp}/install.sh"
sh "${tmp}/install.sh" --version 0.0.25
rm -rf "${tmp}"
export PATH="$HOME/.blood/bin:$PATH"

git clone https://github.com/Cry216/blood_ai_room.git
cd blood_ai_room
blood pkg fetch
blood build ai_room.main --release -o ./ai_room
```

</details>

<details>
<summary>Windows x86-64 (Clang 16+, lld-link, MSVC Build Tools, Windows SDK)</summary>

```powershell
Invoke-WebRequest -UseBasicParsing -Uri "https://raw.githubusercontent.com/anomalyco/blood/v0.0.25/tools/install/install.ps1" -OutFile "$env:TEMP\blood-install.ps1"
pwsh -File "$env:TEMP\blood-install.ps1" -Version 0.0.25
$env:PATH = "$env:LOCALAPPDATA\Programs\Blood\bin;$env:PATH"

git clone https://github.com/Cry216/blood_ai_room.git
cd blood_ai_room
blood pkg fetch
blood build ai_room.main --release -o .\ai_room.exe
```

</details>

### 2. Start the Single-Owner Hub + Live 5-Tab TUI

Use an **absolute `db_path`** and pick an explicit loopback port (default is `8300`; `--port 0` binds an ephemeral port and shows the assigned port in the TUI header `HUB LIVE 127.0.0.1:<port>`).

**Linux:**
```sh
export AI_ROOM_TOKEN="replace-with-a-random-local-secret"
./ai_room --hub-tui "$PWD/room.db" /path/to/your/git-repo --port 8765
```

**Windows (PowerShell):**
```powershell
$env:AI_ROOM_TOKEN = "replace-with-a-random-local-secret"
.\ai_room.exe --hub-tui "$PWD\room.db" C:\path\to\your\git-repo --port 8765
```

- When `AI_ROOM_TOKEN` is set, all `/mcp` requests require `Authorization: Bearer <token>` (compared in constant time via `std.Redacted<str>`). The TUI header displays only `auth=bearer` or `auth=none`, never the token value.
- Without `AI_ROOM_TOKEN`, the hub runs unauthenticated **on `127.0.0.1` loopback only**.
- For headless operation without the TUI, run `--mcp-http <db_path> <repo_path> [--port <PORT>]`.

### 3. Generate Ready-to-Paste Agent Configs

```sh
./ai_room --mcp-config --port 8765
```

`--mcp-config` takes zero environment-variable capabilities (`std.sys.Env`), so it **never reads or prints `AI_ROOM_TOKEN`** — it emits the placeholder `<set-AI_ROOM_TOKEN-env>` for you to substitute in your client configuration.

---

## Connect Any AI Agent

### 1. Streamable HTTP MCP (Antigravity, Claude Code, Cursor, Codex, Devin Local)

Dual-era MCP support (`2025-11-25` and `2026-07-28`) over `POST /mcp`, `DELETE /mcp`, and `GET /health`:

```json
{
  "mcpServers": {
    "blood-ai-room": {
      "url": "http://127.0.0.1:8765/mcp",
      "headers": {
        "Authorization": "Bearer <set-AI_ROOM_TOKEN-env>"
      }
    }
  }
}
```

### 2. Stdio Proxy MCP (Stdio-Only MCP Clients)

Instead of opening competing SQLite connections (which fails on Windows `LockFileEx`), point every stdio MCP client at `--mcp-proxy` against the running hub:

```json
{
  "mcpServers": {
    "blood-ai-room": {
      "command": "ai_room",
      "args": [
        "--mcp-proxy",
        "http://127.0.0.1:8765/mcp"
      ],
      "env": {
        "AI_ROOM_TOKEN": "<set-AI_ROOM_TOKEN-env>"
      }
    }
  }
}
```

### 3. Universal CLI Bridge (`--call`) for Capy AI, DeepSeek, or Shell Agents

Any agent with shell access can participate in `/solve` workflows, evidence queries, and room chat using stateless `2026-07-28` MCP tool calls:

```sh
# Inspect room state, cards, active leases, and budget ledger
./ai_room --call http://127.0.0.1:8765/mcp room_status '{}'

# Post a coordinated handoff message with @mention routing
./ai_room --call http://127.0.0.1:8765/mcp room_post '{"author":"deepseek","body":"@orchestrator verified citation bounds"}'

# Poll room chat after cursor ID
./ai_room --call http://127.0.0.1:8765/mcp room_messages '{"after_id":0,"limit":50}'

# Open a scoped /solve card (1..4 relative paths)
./ai_room --call http://127.0.0.1:8765/mcp solve_create '{"card_id":"card-1","goal":"Audit parser bounds","mode":"normal","scope":["package.blood"]}'
```

`--call` pins the TCP destination to `127.0.0.1`, refuses non-loopback hosts (exiting with code `2`), refuses `3xx` redirects, sanitizes output bytes, and returns `0` on success or `1` on tool/transport error.

---

## 19 MCP Tools

Every tool enforces strict `@std.Json(deny_unknown_fields)` schemas. Protocol/schema errors return JSON-RPC errors; domain rule violations (`SelfReview`, `RevisionStale`, `LeaseConflict`, `InvalidScope`, `Budget`, `PlanNotApproved`, `InvalidArbiter`, `InvalidCitation`) return MCP `isError: true` with structured JSON payloads.

| Category | Tool | Purpose |
|---|---|---|
| **Room & Chat** | `room_status` | Room summary, active `/solve` cards, active leases, budget ledger, and `HEAD` commit |
| | `room_post` | Post `chat`, `handoff`, `review`, or `system` message with automatic `@mention` extraction |
| | `room_messages` | Cursor-paginated room chat feed (`after_id`, `limit`, `card_id`, `only_for_agent`) |
| | `room_simulate` | Run a read-only seeded deterministic multi-agent chaos simulation (`seed`, `steps` `1..=2000`) |
| **`/solve` Workflow** | `solve_create` | Create a `/solve` card (`normal`, `exact_solo`, `blind`, `debate`) with validated 1..4 file scope |
| | `solve_plan` | Submit an independent `blind`-mode plan (`hash` + `edge_cases`) |
| | `solve_approve` | Explicitly approve one `blind`-mode plan by `plan_hash` |
| | `solve_submit` | Submit a revision with `HEAD`-verified 1-based code citations and budget accounting |
| | `solve_review` | Begin review, accept (after line + semantic symbol staleness check), or reject a submitted revision |
| | `solve_dispute` | Escalate a disputed `normal`/`blind` card to an independent arbiter with a `discriminating_test` |
| | `solve_arbitrate` | Record an independent arbiter verdict (verifying line + semantic staleness before accept) |
| | `solve_cancel` | Cancel a non-terminal card, release its active file leases, and post a system notice |
| **Read-Only Evidence** | `evidence_list` | List tracked files at local `HEAD` |
| | `evidence_read` | Read a bounded 1-based line range from a `HEAD` UTF-8 file (`<= 64 KiB`, `<= 2,000` lines) |
| | `evidence_diff` | Compute a read-only Git commit diff between `base_rev` and `head_rev` (`<= 256 KiB`) |
| | `evidence_symbol_check` | Check structural symbol-anchor staleness (`ExactFresh`, `CosmeticShift`, `SymbolMutated`, `SymbolRemoved`) across revisions |
| **Leases & Budget** | `lease_acquire` | Acquire an exclusive TTL-bounded file lease (`1 ms .. 1 h`, default `30 s`) |
| | `lease_release` | Release an active file lease held by the calling agent |
| | `budget_status` | Inspect room/card `BudgetLedger` usage and remaining `BudgetPolicy` headroom |

---

## 5-Tab Native Orchestrator TUI

Start with `--hub-tui <db_path> <repo_path> [--port <PORT>]` (live MCP + TUI) or `--tui <repo_path> --db <db_path>` (local DB TUI). Every MCP `POST /mcp` wakes and refreshes the live TUI via `terminal.WakeChannel`.

| Tab | View | Actions |
|---|---|---|
| `1:/solve` | Card list, goal/scope/status, latest revision Markdown summary, citation freshness | `n` create card, `x` cancel card (confirm + release leases), `g` jump to first citation, buttons for `Approve Plan` (blind confirm), `Check Stale`, `Cancel Card`, `Jump Citation` |
| `2:Evidence` | Read-only syntax-highlighted tracked files at `HEAD` with 1-based line numbers and `[highlight start-end]` jump markers | `j`/`k` switch files, `d`/`u` scroll, `v` toggle read-only commit diff (selected card base -> `HEAD`) |
| `3:Leases & Budget` | Active TTL file leases (`Path`, `Holder`, `Card`) + Budget ledger & call-cap progress bar | `d`/`u` page scroll |
| `4:History` | FTS5 full-text search across recorded decisions, summaries, and cited paths | `/` enter search (safe FTS5 query handling), `j`/`k` select hit |
| `5:Chat` | Live room chat & handoff feed (`[#id] author -> @recipient (kind): body`) | `m` compose message as `orchestrator` with `@mention` routing, `j`/`k` & `d`/`u` scroll |

**Global keys:** `1`–`5` switch tabs · `j`/`k` navigate · `d`/`u` page scroll (5 lines) · `/` history search · `r` refresh from `RoomStore` · `q` quit (stops HTTP server cleanly, checkpoints WAL, releases SQLite owner).

---

## Complete CLI Reference

```text
ai_room --inspect <repo_path> [file_path]                  Read-only HEAD tree/file inspection & citation demo
ai_room --diff <repo_path> <base_rev> <head_rev>           Read-only commit diff
ai_room --history <db_path> <query>                        FTS5 decision history search
ai_room --record <db_path> <repo_path> <card_id> <goal>    Record a HEAD revision & verified citation snapshot
ai_room --check-stale <db_path> <repo_path> <card_id>      Verify latest card citations against HEAD
ai_room --status <db_path>                                 Inspect RoomStore schema, rooms, cards, leases, budget
ai_room --solve-check <mode> <relative-path>               Validate /solve mode and relative file scope
ai_room --sim-seed <SEED> [--steps <N>]                    Run deterministic multi-agent chaos simulation (1..=10000 steps)
ai_room --symbol-check <repo> <base> <head> <path> <start> <end> [quote]  Check semantic symbol staleness across commits
ai_room --mcp-http <db_path> <repo_path> [--port <PORT>]   Headless loopback HTTP-MCP hub (default port 8300)
ai_room --mcp-stdio <db_path> <repo_path>                  Standalone single-owner stdio MCP server
ai_room --mcp-proxy <loopback_url>                         Loopback stdio-to-HTTP proxy for existing hub
ai_room --mcp-config [--port <PORT>] [--url <loopback_url>] Print ready-to-paste client configs (no token leak)
ai_room --call <loopback_url> <tool_name> [json_args]      One-shot stateless 2026-07-28 MCP tool call
ai_room --tui <repo_path> [--db <db_path>]                 Read-only Git viewer or local Orchestrator TUI
ai_room --hub-tui <db_path> <repo_path> [--port <PORT>]    Single-owner 5-tab TUI + loopback HTTP-MCP hub
ai_room --help                                             Show CLI usage
```

---

## Verification & Formal Proofs

Run the full verification gate locally (enforced on both **Ubuntu x86-64** and **Windows x86-64** in CI):

```sh
blood --frozen check --all-errors
blood lint
blood test --show-output
blood build ai_room.main -o ./ai_room
```

Verified suite status (**`85/85` tests passing, `0` lint findings**):
- **Exhaustive `/solve` Protocol Verification (`solve_verify_tests.blood`, `pkg/verify`):**
  - Normal protocol safety (`solve-safety` folded & `solve-exact` exact): **`112` states, `259` edges, depth `12`** — `PROVED` (no stale acceptance, no self-review, no unauthorized arbitration, no budget bypass).
  - Temporal liveness (`solve-live`): **`112` states, `259` edges, depth `11`** — `PROVED` (every path reaches a terminal state; zero deadlocks or unbounded dispute loops).
  - Real-engine conformance (`solve-conform`): **`112` states, `259` edges, depth `11`** — `PROVED` (`SolveCard.apply` conforms to `ProtocolModel`).
  - Negative mutant controls: injected `stale_bug` and `review_bug` mutants are rejected with counterexample traces.
  - Blind, Debate, and Exclusive-Lease safety (`solve-auxiliary-safety`): **`54` states, `110` edges, depth `7`** — `PROVED`.
- **Linearizability, Deterministic Chaos Simulation & Statechart (`sim.blood`, `sim_tests.blood`):**
  - Concurrent TTL file-lease linearizability proved via `verify.linearizable` (double-grant mutant rejected).
  - 50-seed x 120-step deterministic chaos sweep across all 4 `/solve` modes (`normal`, `exact_solo`, `blind`, `debate`) with lease conflicts, expirations, `HEAD` drifts, agent crashes, disputes, and budget halts — reproducible SHA-256 trace hashes and zero invariant violations.
  - `SimHost` + `Tasks.Deterministic` virtual-agent isolation and verified Mermaid `stateDiagram-v2` statechart emission.
- **Structural Symbol-Anchor Staleness (`symbol_anchor.blood`, `evidence.blood`):**
  - Lexer-backed symbol extraction and `SymbolStaleness` classification (`ExactFresh`, `CosmeticShift`, `SymbolMutated`, `SymbolRemoved`, `TextStale`) across Blood, Rust, Python, TypeScript/JavaScript, C, and SQL — wired into `refresh_card_staleness`, `--check-stale`, `--symbol-check`, and MCP `evidence_symbol_check` / `solve_review` / `solve_arbitrate`.
- **Storage, Evidence, MCP Security & Headless TUI Tests:**
  - Embedded SQLite migrations `v1`–`v4` (SHA-256 verified), WAL checkpointing, FTS5 hostile-query safety, `@mention` chat routing, constant-time Bearer auth, DNS-rebinding `Host`/`Origin` rejection, redirect refusal, and headless `tui.TestApp` regression tests.

---

## Security Model & Honest Limits

- **Loopback-only transport:** The HTTP server binds strictly to `127.0.0.1` (zero `0.0.0.0` / `ANY_ADDR`, zero `std.sys.Process`, zero direct `pkg/tls` in `ai_room.*`). Do **not** expose the hub directly to the public internet or route production API keys through Blood's unaudited pre-alpha `pkg/tls`; use an audited local TLS reverse proxy if remote tunneling is ever required.
- **Read-only local Git only:** `pkg/git` reads local commits, trees, blobs, and diffs read-only and never executes repository code. Remote Git operations (`git clone`, `fetch`, `pull`, `push`) are intentionally outside Blood AI Room and remain in your external `git` CLI.
- **Single-owner SQLite on Windows:** Never open two processes against the same `.db` file (Windows `pkg/bsqlite` holds an exclusive `LockFileEx` lock). Run one `--hub-tui` or `--mcp-http` owner and connect every additional client via Streamable HTTP, `--mcp-proxy`, or `--call`.
- **Semantic staleness & deterministic simulation:** Live citation staleness (`evidence.blood`, `--check-stale`, `--symbol-check`, and MCP `evidence_symbol_check`/`solve_review`/`solve_arbitrate`) combines line-hunk diff with structural lexer-backed symbol mutation checks (`SymbolMutated`/`SymbolRemoved` mark cards stale while `CosmeticShift` stays fresh). Deterministic seeded multi-agent chaos simulation is exposed via `--sim-seed` and MCP `room_simulate`. Formal `pkg/verify` model checking remains test-only inside `blood test`.
- **Terminal safety:** All untrusted strings from Git repos, SQLite, MCP payloads, and CLI inputs pass through `sanitize_terminal_label`, `safe_cli_output`, or `v.text_untrusted` before reaching terminal surfaces.

---

## Documentation & License

- [CONTRIBUTING.md](CONTRIBUTING.md) — toolchain setup, mandatory verification gate, and repository invariants
- [AGENTS.md](AGENTS.md) — Blood `0.0.25` coding-agent guide and syntax rules
- [ROADMAP.md](ROADMAP.md) — architecture and staged delivery history
- [LICENSE](LICENSE) — MIT License (`Copyright (c) 2026 Cry216`)
