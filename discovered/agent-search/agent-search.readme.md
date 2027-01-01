<img src="assets/icon.svg" width="64" height="64" alt="">

# agent-search (`ags`)

A fast, native, offline retrieval CLI for coding agents.
Search code, find files, and read exact ranges in compact output sized for LLM context, with no server, upload, or network call.

> **Pre-alpha toolchain notice:** `agent-search` is compiled with Blood `0.0.25`, a pre-alpha compiler; verify builds against the pinned hashes in `blood.lock`. The `find` command is **provisional** (ranking heuristics and flags may evolve).

## Hi, I'm Effizienzal

I'm 16, and I've been using coding agents for a long time. I kept noticing the same problem: agents burn most of their context window on huge, noisy search and read output, then have to re-read files over and over to find the one line that matters. Generic `grep`/`cat` output is built for humans in a terminal, not for an agent with a limited token budget.

So I built `agent-search` to fix that: one fast, native, offline binary (`ags grep`, `ags glob`, `ags read`, `ags find`) that respects the usual ignore files by default, reads exact ranges and symbols in batches, and renders results in a compact `grammar` format sized for LLM context instead of terminal screens.

## Benchmarks (brief)

The numbers in `benchmarks/` are pilot results, recorded 2026-12-28, and directional only (5-task suites, no significance claims yet):

- **Output size (E1, 6 queries):** `grammar` used 8,405 bytes (about 2,104 tokens) vs `textual` 8,697 bytes and `terminal` 9,312 bytes. That is why `--render` is locked to `grammar` (see [DECISIONS.md](DECISIONS.md)).
- **Live tasks (T1-T5, DeepSeek V4.1 Flash, low):** the `grammar` arm passed 1.00 of tasks in 25 calls.
- **Hard zero-shot tasks (H1-H5):** `grammar` passed 1.00 vs `textual` at 0.80.
- **Warm latency (30 runs, median):** `ags grep --loc` about 8.6 ms returning 537 bytes vs `rg` at about 5.8 ms returning 1,122 bytes; `ags glob` and exact `ags read` land in the low single-digit ms range.

Full methodology, raw results, and what is still pending live in [`benchmarks/README.md`](benchmarks/README.md).

## Install

Checksum-verified prebuilt binaries from GitHub Releases (zero Node/`npx` required):

**macOS (arm64) / Linux (x86_64, arm64):**

```sh
curl -fsSL https://raw.githubusercontent.com/Effizienzal/agent-search/main/install.sh | sh
```

**Windows (x86_64, experimental in Blood `0.x`):**

```powershell
irm https://raw.githubusercontent.com/Effizienzal/agent-search/main/install.ps1 | iex
```

Ensure `~/.local/bin` (macOS/Linux) or `%LOCALAPPDATA%\Programs\agent-search\bin` (Windows) is on your `PATH`. Intel macOS is cross-compile only in Blood `0.0.25`, and Windows arm64 is not published yet.

Both installers copy the bundled `skills/ags/SKILL.md` into detected harness skill directories by default (real directories, no symlinks; disable with `--no-install-skill` / `-NoInstallSkill`). On interactive terminals they also prompt `[Y/n]` before adding a compact, idempotent `ags` guidance block to `AGENTS.md` (non-interactive shells skip it unless `--update-agents-md` / `-UpdateAgentsMd` is passed; `--no-agents-md` / `-NoAgentsMd` suppresses prompting). See [INSTRUCTIONS.md](INSTRUCTIONS.md) and [docs/harnesses.md](docs/harnesses.md).

## Quick start

```sh
# Exact or regex search (respects .gitignore/.ignore/.agent-searchignore/.gitattributes,
# VCS internals, vendor/build/lockfiles, generated, and sensitive-file skips by default)
ags grep "validateSession"
ags grep -E "fn\s+parse" --type rust --snippet
ags grep -E "function\s+validate" --type ts --snippet
ags grep -e "fn parse_args" -e "fn walk_tree" src/ --type rust --snippet

# Fast file discovery
ags glob "**/*.ts" --depth ..3
ags glob --tree-summary --tokens

# Context-aware source reading (with line ranges, symbols, or batching)
# Note: --complete-unit and --around require a path:LINE anchor and are mutually exclusive.
ags read src/main.ts:10-40
ags read src/main.ts:15 --complete-unit
ags read src/main.ts:15 --around 2
ags read src/main.ts --outline
ags read --stdin < paths.txt
ags read --stdin --trace < paths.txt

# Adaptive discovery [provisional] (natural-language words + predicates)
ags find session expiry --type ts
ags find --content "TODO" --changed

# Local content-hash cache
ags cache status
ags cache prune --max-age-days 30
ags cache clear

# [optional] Structural CodeGraph navigation (Part II)
ags graph index
ags graph symbol parse_args
ags graph callers validateSession
ags graph impact src/auth.ts

# [optional] Stdio MCP server wrapper over core commands (Part II.8)
# Prefer the native CLI when shell or Code Mode is available.
ags mcp
```

Tier-1 support covers TypeScript/JavaScript (including TSX/JSX), Python, Go, and Rust. Other file extensions are searched lexically only.

### v3 workflow notes

- **Bare intent routing:** `ags <query>` infers the best command for plain-language queries; use `--explain-route` to see the chosen route and `--no-infer` to force explicit subcommands.
- **Auto-expansion:** when `grep` finds 1–5 hits, `ags` expands the matching lines inline and sets `read_needed=false`.
- **Zero-hit probe hints:** on 0 hits, `stderr` may include a `probe:` hint suggesting the next query.
- **Glob summaries:** `glob` prints a `# dirs:` histogram, and `--sort size` ranks results by size.
- **Line windows:** `ags read PATH --lines A-B` selects an explicit line window (same as `PATH:A-B`).
- **Full help:** `ags help --all` (or `agent-search help --all`) lists every command and flag.

## Output formats

- `--format text` (default on TTY): compact `grammar` rendering (`@path:line`, `=snippet`, `#done ...`). `--render` is locked to `grammar`. When `--metadata` is passed, `;meta=...` is appended to records.
- `--format tsv` (default when piped): tab-separated rows with `# meta: {...}` on `stderr`, followed by `# cliffs: ...` on `stderr` when non-null (never suppressed by `--quiet`).
- `--format jsonl`: deterministic JSON lines (`v:1`); `schema:"1.0.3"` appears on the trailing `{"v":1,"type":"meta",...}` record.
- `skipped_counts` reports `minified`, `non_utf8`, and `parse_error` skip reasons alongside the existing counters; truncated runs may report `spill_path` and `spill_bytes` when spill is enabled (`--spill auto|off`, default `auto`).

Run `ags --help` for the full flag list.

## Exit codes

- `0`: results returned or command succeeded.
- `1`: exhaustive zero-result search, missing exact symbol, or zero-verified graph stop.
- `2`: error (invalid args, path escape, missing file) or resource-cap zero-result stop (timeout, byte/AST budget).

## What `ags` skips by default & non-goals

**Skipped by default** (override selectively with `--hidden` / `--no-ignore`):

- VCS internals (`.git`, etc.) and hidden dotfiles.
- Paths matched by `.gitignore`, `.ignore`, `.agent-searchignore`, and `.gitattributes` (`linguist-generated` / `linguist-vendored`).
- Common vendor/build directories (`node_modules`, `vendor`, `dist`, `build`, `target`, `.venv`, `__pycache__`, `coverage`).
- Lockfiles and generated assets (`*.lock`, `*.min.js`, `*.min.css`, `*.map`).
- Binary files, oversized files, and sensitive paths (e.g., `.env`, private keys).

**Explicit non-goals:**

- Not an LLM or semantic embeddings database (no cloud indexing, no vector store, no hidden ranking).
- Not a full compiler/LSP replacement. Structural CodeGraph is best-effort and `[optional]`, and it reports unresolved edges (`# cliffs:`).
- Not an auto-editor. `ags` is read-only over your repository (except optional cache/graph index files outside the repo and spill files written outside the repo on truncated runs with `--spill auto|off`).

## Security and privacy

- `ags` runs offline by default with no network calls and no telemetry.
- `ags` skips secret-like paths (e.g., `.env`, private keys) by default and reports `skip` counts explicitly.
- `grep`, `read`, and `find` fence repository text with `UNTRUSTED REPOSITORY CONTENT BEGIN <nonce>` / `END <nonce>` markers (`BEGIN-ESCAPED` when content itself contains the marker) so agents can treat file contents as data rather than instructions.

## Build from source

Requires Blood `0.0.25` (see `blood.lock` for the pinned commit and probe hashes):

```sh
blood pkg fetch
blood build agent_search.main -o ./agent-search
ln -sf agent-search ags
mkdir -p ~/.local/bin
ln -sf "$(pwd)/agent-search" ~/.local/bin/agent-search
ln -sf "$(pwd)/ags" ~/.local/bin/ags
```

- `src/`: Blood source (`namespace agent_search`; core in `src/`, commands in `src/cmd/`, optional CodeGraph in `src/graph/`, optional MCP wrapper in `src/mcp/`)
- `tests/`: Blood test suites (`*_tests.blood`); `probes/`: compiler conformance probe; `tools/`: verification and utilities; `benchmarks/`: reproducible benchmark scripts and recorded results

```sh
blood pkg fetch
blood check
blood test
blood lint
sh tools/verify.sh
sh tools/compat_smoke.sh
```

`blood.lock` pins the exact Blood `0.0.25` compiler commit hash (`427981f4d5a53da52eaa1f70b75170bd23c2de46`), dependency commits/blake3 hashes (matching `package.lock`), probe harness SHA-256 (`probes/core_probe.sh`), and passing probe output SHA-256 (`probes/core_probe.out`).

## License & Telemetry FAQ

1. **Does `ags` make any network calls?** No. `ags` runs 100% offline by default with no remote index, update check, or API calls.
2. **Does `ags` collect telemetry or analytics?** No. No telemetry, no network calls, and no account required.
3. **Will the local CLI stay free?** Yes. The local `ags` CLI is MIT-licensed ([LICENSE](LICENSE)) and stays free forever.
4. **Are there any AI-lab restrictions or copyleft requirements?** No. MIT permits commercial, internal, and open-source use without AGPLv3-style copyleft obligations or AI-lab restrictions.

This project is AI-assisted; see [AUTHORSHIP.md](AUTHORSHIP.md) for the human-authorship record.
