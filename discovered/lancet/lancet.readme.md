<div align="center">

<img src="docs/assets/social-preview.png" alt="Lancet — Blazing-fast incremental mutation testing for Blood" width="100%">

<br><br>

[![CI](https://github.com/JRH89/lancet/actions/workflows/ci.yml/badge.svg)](https://github.com/JRH89/lancet/actions/workflows/ci.yml)
[![Release](https://img.shields.io/badge/version-v1.0.0-e11d48)](https://github.com/JRH89/lancet/releases/tag/v1.0.0)
[![Blood](https://img.shields.io/badge/Blood-v0.0.25%2B-be123c)](https://github.com/anomalyco/blood)
[![Dependencies](https://img.shields.io/badge/deps-0%20(pure%20std)-10b981)](#architecture)
[![License: MIT](https://img.shields.io/badge/license-MIT-3f3f46)](LICENSE)

**Blazing-fast incremental mutation testing, interactive TUI explorer, and MCP server for [Blood](https://github.com/anomalyco/blood) — written in pure, dependency-free Blood.**

*A lancet makes tiny, surgical incisions to test blood. `lancet` makes tiny, surgical mutations to your `.blood` code to prove whether your test suite actually catches real bugs.*

[Demo](#demo) · [Install](#install) · [Quick Start](#quick-start) · [Mutations](#mutations) · [TUI](#interactive-tui-lancet-ui) · [MCP Server](#mcp-server-lancet-mcp) · [CLI Reference](#cli-reference)

</div>

---

## Demo

<div align="center">
  <img src="docs/assets/lancet-preview.gif" alt="Lancet launch demo animation" width="840">
  <br>
  <sub>Full 1080p launch video with audio: <a href="docs/assets/lancet-demo.mp4"><code>docs/assets/lancet-demo.mp4</code></a></sub>
</div>

---

## Why Lancet?

Passing tests only prove your code ran — they don't prove your assertions would notice if a boundary flipped from `>=` to `>` or a condition collapsed to `true`. In most languages, mutation testing is too slow for daily use because every mutant forces a full rebuild and test run.

**Blood changes the physics, and Lancet is built specifically for Blood's superpowers:**

| Superpower | How Lancet uses it | Measured result (dogfooding `lancet` on `types.blood`) |
|---|---|---|
| **Symbol-level reachability** | Maps every function via `blood map --sig --json` and runs `blood test --fail-fast <pkg.fn>` | Unrelated tests in the same file are skipped automatically |
| **Cone-hash incremental cache** | Keys verdicts under `~/.cache/lancet/` by Blood's exact reaching-test dependency `cone` hashes | **22.7× speedup** (`117.8s` cold → `5.2s` warm, `75/75` cached) |
| **Parallel shadow workers (`-j`)** | Runs lock-free `std.tasks.PoolTasks` + `Atomic` work-stealing across isolated `TempDir` shadow workspaces with warmed `--db` stores | Linear multi-core scaling; your working tree is **never modified** |
| **Blood-aware lexer & scanner** | Skips `test` blocks, `<T>` generics, unary `-`, struct rest `..`, `needs`/`fails`, `assert`, `dbg()`, strings & comments | **0 / 75 unviable** compile errors across all 10 mutation kinds |
| **Interactive TUI + MCP server** | Pure-Blood raw-mode `/dev/tty` explorer (`lancet ui`) + JSON-RPC 2.0 stdio server (`lancet mcp`) | Built for both humans in the terminal and autonomous coding agents |

---

## Install

Requires [Blood](https://github.com/anomalyco/blood) `v0.0.25+` on your `PATH`.

### Prebuilt binary (Linux x86-64 & macOS Apple Silicon)

```sh
curl -fsSL https://raw.githubusercontent.com/JRH89/lancet/main/install.sh | sh
```

### Or build from source

```sh
git clone https://github.com/JRH89/lancet.git
cd lancet
blood build -o lancet
install -m 0755 lancet "$HOME/.local/bin/lancet"
```

Verify the install:

```sh
lancet --version
```

---

## Quick Start

```sh
# 1. Dry-run: inspect all candidate mutations without running tests
lancet list /path/to/blood-project

# 2. Run incremental mutation testing across all CPU cores
lancet run /path/to/blood-project -j auto

# 3. Run and open the interactive full-screen TUI explorer
lancet ui /path/to/blood-project -j auto

# 4. Mutate only git-modified files and gate CI at >= 80% score
lancet run . --only-diff --min-score 80

# 5. Export Markdown (for PR comments) or JSON (for scripts / CI)
lancet run . --markdown
lancet run . --json
```

### Sample terminal output

```text
lancet v1.0.0 — Blood Incremental Mutation Report
Target: /home/user/Projects/lancet

  Mutation Score: [####################] 100.0% (75/75 caught)
  Killed: 75  Timeout: 0  Survived: 0  Unviable: 0  Uncovered: 0
  Time: 5192ms total (baseline 3503ms, jobs=1, cached=75)

Per-file summary:
  types.blood  score=100.0%  killed=75  survived=0  unviable=0  uncovered=0

All 75 viable mutants were caught!
```

When a mutant survives, Lancet prints the exact file, line, column, function, mutation kind, and inline diff:

```diff
  #54 types.blood:167:8 in parse_outcome [cond] `s == "survived"` -> `true`
    -     if s == "survived" { return .Some(.Survived) }
    +     if true { return .Some(.Survived) }
```

---

## Mutations

Lancet supports **10 Blood-aware mutation categories** (select subsets with `--kind`):

| Kind (`--kind`) | Mutations |
|---|---|
| `boundary` | `<` ↔ `<=`, `>` ↔ `>=` |
| `negate` | `==` ↔ `!=`, `<` → `>=`, `<=` → `>`, `>` → `<=`, `>=` → `<` |
| `range` | `for i in 0..n` → `0..=n`, `..=` → `..` |
| `logic` | `&&` ↔ `\|\|` |
| `bool` | `true` ↔ `false` |
| `arith` | `+` ↔ `-`, `*` ↔ `/`, `%` → `*`, `+=` ↔ `-=` |
| `not` | `!expr` → `expr` |
| `cond` | `if cond {` → `if true {` and `if false {` *(skips `if x is ...` pattern bindings)* |
| `pattern` | Non-binding `is .None` ↔ `is .Some(_)`, `is .Ok` ↔ `is .Err(_)` |
| `bitwise` | `<<` ↔ `>>`, `&` ↔ `\|`, `^` → `&` |

**What Lancet intentionally never mutates:**
- `test "..." { ... }` blocks and `*_tests.blood` / `tests.blood` / `*_spec.blood` files
- Comments (`//`, `///`), strings (`"..."`, `"""..."""`, `r"..."`, `r#"..."#`), and char literals
- Generic type argument brackets (`Vec<T>`, `Map<K, Option<V>>`) and type annotations
- Unary negation (`-1`, `return -x`), struct update rest (`..old`), and slice ranges (`s[a..b]`)
- `needs { ... }`, `fails { ... }`, `assert`, `requires`, `ensures`, `dbg(...)`, and `@derive(...)` attributes

---

## Inline Suppressions (`// lancet:ignore`)

Silence genuinely equivalent mutants right in source code:

```blood
// Suppress an entire function
// lancet:ignore-fn
pub fn debug_helper(n: u64) -> u64 { n + 1 }

pub fn example(a: u64, b: u64) -> u64 {
    let cap = a + b // lancet:ignore (trailing comment suppresses this line)
    // lancet:ignore[arith] (standalone comment suppresses listed kinds on next line)
    let x = a + 1
    if x < cap { x } else { cap }
}
```

---

## Project Configuration (`lancet.json`)

Place a `lancet.json` in your project root (or pass `--config PATH`). Explicit CLI flags always override config defaults.

```json
{
  "exclude_files": ["generated.blood"],
  "exclude_fns": ["debug_dump"],
  "kinds": ["boundary", "negate", "range", "logic", "arith", "cond"],
  "jobs": 4,
  "timeout_sec": 15,
  "min_score": 80,
  "max_per_fn": 0,
  "cache": true,
  "symbol_targeting": true,
  "fail_on_survivor": false
}
```

---

## Interactive TUI (`lancet ui`)

Launch the full-screen terminal explorer directly on `/dev/tty` (zero external TUI dependencies):

```sh
lancet ui . -j auto
```

| Key | Action |
|---|---|
| `j` / `k` or `↓` / `↑` | Move selection |
| `g` / `G` | Jump to top / bottom |
| `s` | Filter: **Survived** only |
| `c` | Filter: **Caught** (killed + timeout) |
| `a` | Filter: **All** |
| `u` | Filter: **Other** (unviable + uncovered) |
| `r` | **Re-run selected mutant live** and refresh score immediately |
| `q` / `Esc` / `Ctrl-C` | Quit and cleanly restore terminal state |

---

## MCP Server (`lancet mcp`)

Give any MCP-compatible coding agent (Claude Code, Codex, Antigravity, Cursor) direct mutation-testing superpowers so it can find weak tests and close them automatically:

```json
{
  "mcpServers": {
    "lancet": {
      "command": "/path/to/lancet",
      "args": ["mcp"]
    }
  }
}
```

### Exposed MCP tools
- **`lancet_list`** — Dry-run scan returning candidate mutations (`path`, `file`, `fn_filter`, `kinds`, `limit`, `only_diff`).
- **`lancet_run`** — Executes incremental mutation testing in isolated shadow workspaces (`path`, `file`, `fn_filter`, `kinds`, `limit`, `max_per_fn`, `timeout_sec`, `jobs`, `use_cache`, `only_diff`) and returns JSON with mutation score, cache hits, and every surviving mutant's diff.

---

## CLI Reference

```text
USAGE:
  lancet [run] [PATH] [OPTIONS]   Run mutation tests in isolated shadow workspaces
  lancet ui    [PATH] [OPTIONS]   Run mutation tests and open the interactive TUI explorer
  lancet list  [PATH] [OPTIONS]   List candidate mutations without running tests
  lancet mcp                      Start the MCP stdio server for coding agents
```

| Flag | Description |
|---|---|
| `-j, --jobs <N\|auto>` | Parallel shadow workers (default: `1`; `auto` uses CPU count) |
| `--config <PATH>` | Path to `lancet.json` (default: `<PATH>/lancet.json`) |
| `--file <SUBSTR>` | Only mutate source files matching `SUBSTR` |
| `--fn <SUBSTR>` | Only mutate functions matching `SUBSTR` |
| `--kind <LIST>` | Comma-separated kinds (`boundary,negate,range,logic,bool,arith,not,cond,pattern,bitwise`) |
| `--limit <N>` | Stop after planning/running at most `N` mutants |
| `--max-per-fn <N>` | Cap candidate mutants per function |
| `--timeout <SEC>` | Per-mutant timeout in seconds (default: `15`) |
| `--engine <vm\|native>` | Test engine passed to `blood test --engine` |
| `--only-diff` | Only mutate files modified in the git working tree |
| `--diff-lines` | Only mutate exact git-changed lines (`git diff -U0 HEAD`) |
| `--no-symbol-targeting` | Target whole files instead of qualified function symbols |
| `--no-cache` | Disable cone-hash incremental verdict caching |
| `--clear-cache` | Ignore existing cache entries and overwrite on completion |
| `--include-uncovered` | Run mutants even in targets with `0` statically discovered tests |
| `--json` / `--markdown` | Machine-readable JSON or Markdown output |
| `--show-killed` | Include caught mutants and killing test names in report |
| `--fail-on-survivor` | Exit `1` if any mutant survives |
| `--min-score <PCT>` | Exit `1` if mutation score is below `PCT` (`0`–`100`) |
| `--no-color` | Disable ANSI colors (also honors `NO_COLOR`) |
| `-q, --quiet` | Suppress live progress lines on stderr |

**Exit codes:** `0` passed threshold · `1` surviving mutants or score below `--min-score` · `2` CLI usage or baseline test failure.

---

## GitHub Actions CI

```yaml
- name: Mutation test changed Blood files
  run: |
    lancet run . --only-diff -j auto --min-score 80 --markdown >> "$GITHUB_STEP_SUMMARY"
```

---

## Architecture

100% pure `std` Blood (`0` third-party dependencies):

| File | Responsibility |
|---|---|
| [`types.blood`](types.blood) | Tokens, mutation kinds, outcomes, configs, and score math |
| [`lexer.blood`](lexer.blood) | Exact-span Blood tokenizer (comments, raw/multiline strings, shifts, operators) |
| [`mutator.blood`](mutator.blood) | Structural scope scanner, generic/unary-minus/rest guards, `// lancet:ignore`, 10 mutators |
| [`config.blood`](config.blood) | `lancet.json` loader and CLI override merger |
| [`cache.blood`](cache.blood) | `xxh64` cone-hash verdict cache under `~/.cache/lancet/` |
| [`discovery.blood`](discovery.blood) | Project walker, `--only-diff`, `blood map --json`, `blood test --list --json` cone reader |
| [`runner.blood`](runner.blood) | Isolated `TempDir` shadow workspaces, warmed `--db` stores, `PoolTasks` parallel work-stealing |
| [`tui.blood`](tui.blood) | Pure-Blood `/dev/tty` raw-mode interactive split-pane explorer & live re-runner |
| [`report.blood`](report.blood) | ANSI terminal diff reports, JSON, and Markdown generators |
| [`mcp.blood`](mcp.blood) | Newline-delimited JSON-RPC 2.0 MCP stdio server (`lancet_list`, `lancet_run`) |
| [`main.blood`](main.blood) | CLI parser and entrypoint |
| [`lancet_tests.blood`](lancet_tests.blood) | Unit tests + live parallel/symbol/cache end-to-end mutation test |

---

## Development

```sh
blood test
blood check
blood lint
blood build -o lancet
```

## Blood DevTools Suite

Pure, zero-dependency developer tools written in Blood (`v0.0.25+`):

| Tool | Purpose | Site | Repo | blood.so |
|---|---|---|---|---|
| **lancet** | Incremental mutation testing, TUI & MCP server | [jrh89.github.io/lancet](https://jrh89.github.io/lancet/) | [JRH89/lancet](https://github.com/JRH89/lancet) | [blood.so](https://blood.so/project/jrh89--lancet/) |
| **vein** | Semantic Git diff & typed effect/capability drift auditor | [jrh89.github.io/vein](https://jrh89.github.io/vein/) | [JRH89/vein](https://github.com/JRH89/vein) | [blood.so](https://blood.so/project/jrh89--vein/) |
| **serum** | Effect-aware static HTML API docs & `llms.txt` exporter | [jrh89.github.io/serum](https://jrh89.github.io/serum/) | [JRH89/serum](https://github.com/JRH89/serum) | [blood.so](https://blood.so/project/jrh89--serum/) |
| **bloodbank** | Zero-recipe CLI tool installer & manager (`cargo install` for Blood) | [jrh89.github.io/bloodbank](https://jrh89.github.io/bloodbank/) | [JRH89/bloodbank](https://github.com/JRH89/bloodbank) | — |

## License

[MIT](LICENSE) © 2026 Jared Hooker
