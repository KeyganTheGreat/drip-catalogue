<p align="center">
  <img src="./assets/logo.svg" width="96" height="96" alt="sift logo">
</p>

<h1 align="center">sift</h1>

<p align="center">
  A zero-GC fuzzy finder written in <a href="https://blood-lang.org">Blood</a>, inspired by <code>fzf</code>.
</p>

<p align="center">
  <img src="./assets/demo.gif" width="760" alt="sift terminal demo showing live fuzzy filtering, extended search, and match highlighting">
</p>

> **Early pre-alpha notice:** Blood itself is early pre-alpha (`v0.0.25`) with breaking changes before 1.0.

## Features

- **fzf-style fuzzy scoring:** consecutive match bonuses, path/delimiter/camelCase boundary bonuses, gap penalties, and backward window compaction.
- **Extended search syntax:** multi-term AND (`src .tsx`), exact substring (`'spec`), prefix (`^src`), suffix (`.tsx$`), and negation (`!test`).
- **Smart-case matching** by default, plus `-i` (ignore case) and `-s` (case sensitive).
- **Flexible inputs & outputs:** reads `stdin`, `--file`, or recursively walks `--dir` (skipping `.git`, `node_modules`, `target`, `dist`, `out`, `.next`); emits plain text, `--color` ANSI highlights, `--with-score`, or `--json`.
- **Minimal Blood capabilities:** declares `caps: [.Env, .Fs, .Stdio]` only (zero network, zero subprocesses, zero database access).

## Commands & Flags

### CLI Options

| Flag | Default | Description |
| --- | --- | --- |
| `<TERMS>...` | *(all lines)* | Positional query terms (e.g. `sift td`, `sift ^src .tsx$ !Icon`) |
| `-f, --filter <QUERY>` | `""` | Non-interactive filter query (`fzf --filter` compatibility) |
| `-q, --query <QUERY>` | `""` | Alias for query |
| `-d, --dir <PATH>` | `""` | Walk a directory for candidate paths instead of reading `stdin` |
| `--file <PATH>` | `""` | Read candidate lines from a file instead of `stdin` |
| `-e, --exact` | `false` | Enable exact-match mode by default |
| `-i, --ignore-case` | `false` | Force case-insensitive matching |
| `-s, --case-sensitive` | `false` | Force case-sensitive matching |
| `-n, --limit <N>` | `0` | Maximum number of matches to output (`0` = all) |
| `-1, --first` | `false` | Output only the single top match |
| `-r, --reverse` | `false` | Reverse the ranked output order |
| `--with-score` | `false` | Prefix each match with its numeric score |
| `-c, --color` | `false` | Highlight matched characters with ANSI bold green |
| `--json` | `false` | Emit matches as JSON |
| `-h, --help` | | Show help message |
| `-V, --version` | | Show version (`0.1.0`) |

### Query Syntax

| Pattern | Meaning |
| --- | --- |
| `td` | Fuzzy match (`t` followed later by `d`) |
| `'spec` | Exact substring match |
| `^src` | Must start with `src` |
| `.tsx$` | Must end with `.tsx` |
| `!Icon` | Exclude lines matching `Icon` |

### Exit Codes

- `0` — at least one match found
- `1` — no matches found
- `2` — usage, I/O, or UTF-8 error

### Development Commands

```sh
blood check                # type, ownership, and capability check
blood lint                 # style and trap checks
blood test --engine vm     # run unit & pipeline tests in the VM
blood build -o sift.exe    # build native Windows binary (omit .exe on POSIX)
```

## Benchmark (Measured Locally)

Tested on Windows x86-64 (`blood 0.0.25`, Clang/LLD 22.1.3), native `sift.exe` (**788.5 KB**):

| Workload | Result |
| --- | --- |
| `sift --file paths-100k.txt td -n 5` (100,000 lines, 3.84 MB) | **127.2 ms** median (109 ms best, 5 runs, incl. process startup) |
| `sift -d . td --with-score -n 5` (small web repo) | **35.1 ms** (incl. directory walk + process startup) |

## Usage

```sh
# Just type your query (reads stdin)
sift td < files.txt

# Search a folder directly
sift -d . td

# Extended search (prefix, suffix, negation)
sift -d . ^src .tsx$ !Icon

# Highlight matches or emit JSON
sift -d . -c td
sift -d . --json -n 5 test
```
