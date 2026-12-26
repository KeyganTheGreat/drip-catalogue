# blood-diff

A line-based file diff written in [Blood](https://github.com/anomalyco/blood). It prints unified
diffs that `patch` and `git apply` accept, plus statistics, JSON hunks and a standalone HTML page.

```console
$ blood-diff config-old.toml config-new.toml
--- config-old.toml
+++ config-new.toml
@@ -1,6 +1,7 @@
 name = "blood-diff"
-version = "0.1.0"
+version = "0.2.0"
 ...
```

Status: **MVP, pre-alpha** (like Blood itself). Built and tested with Blood 0.0.22 on macOS arm64.

## Build

Needs Blood 0.0.22 (`toolchain` is pinned in `package.blood`) and Clang 16+.

```sh
blood test                                 # unit tests (Blood)
blood build bdiff.main -o blood-diff       # release binary
python3 tests/test_cli.py ./blood-diff     # black-box tests (needs `patch`)
```

## Usage

```text
blood-diff OLD NEW [--stats | --json | --html | -q] [-U N] [--max-d N]
```

| Flag | Output |
|---|---|
| *(none)* | unified diff with 3 lines of context (`-U N` to change) |
| `--stats` | line counts: old, new, deleted, inserted, unchanged, change blocks, hunks |
| `--json` | `{"old", "new", "deleted", "inserted", "hunks": [{"old_start", ..., "lines": [["-", "text"], ...]}]}` |
| `--html` | one self-contained HTML page (no external assets), escaped |
| `-q` | nothing; only the exit status |

Exit status follows `diff`: `0` same, `1` different, `2` trouble (missing file, bad flag).
Bytes are compared exactly: CRLF, invalid UTF-8 and NUL bytes pass through; a last line without a
newline is reported with `\ No newline at end of file`. JSON text is decoded lossily (U+FFFD).

`examples/run-examples.sh` runs every format on a small pair.

## How it works

1. Both files are split into lines and every line is interned to a 32-bit id (wyhash + open
   addressing, with a full byte comparison on hash match), so the diff compares integers.
2. Common prefix and suffix are trimmed.
3. A gap of at most `2 × max-d` lines (default `max-d` = 1024) is solved exactly with Myers'
   O(ND) algorithm, which gives a minimal edit script.
4. A larger gap is split at lines that occur exactly once on each side, using the longest
   increasing run of them (patience anchoring, as in `git diff --patience`), and each piece is
   solved the same way. A large gap with no unique lines gets a Myers search bounded by `max-d`;
   past the bound it is reported as one replaced block.

So the output is always a correct patch, and it is minimal for small inputs. On large inputs it's
patience-style, which is usually what people want to read but not always the shortest script.

## Tests

* `src/*_tests.blood` (14 tests): random sequences rebuild the target and match a
  longest-common-subsequence oracle; patience path; bounded fallback; unified format against
  `diff -u` output; missing final newline; HTML escaping; argument parsing.
* `tests/test_cli.py` is independent of the Blood code. It runs the binary on 300 random small
  pairs and checks that the output, applied with the system `patch`, rebuilds the new file byte
  for byte. It also checks that the number of changed lines equals the minimum from a Python LCS
  table. Then it covers 6 large files (3k–60k lines), a repetitive file with no unique lines,
  CRLF, binary bytes, empty files, newline-only changes, exit codes, and that `--json` and
  `--stats` agree.

These tests found one real bug during development: a change to only the final newline was
missed. It's fixed and covered.

## Benchmark

`benchmarks/run` makes seeded file pairs of 1, 10 and 100 MB (≈18k–1.8M lines) with 1%, 10% and
50% of lines changed. Each tool writes a unified diff (3 context lines) to a file. Every output is
applied with `patch` and must rebuild the new file; one that doesn't counts as a failure. 10
interleaved runs after a warm-up, with the median reported. The tools are Apple `diff -u`, `git
diff --no-index` (default Myers and `--patience`) and Python 3.9 `difflib.unified_diff`. difflib
runs only up to 10 MB.

Results from 2026-12-25 on an Apple M5 (10 cores, 32 GB), macOS 27, git 2.54. **The machine
was shared with other jobs (load average ≈ 10–12)**, so absolute times are noisy. All runs
passed the `patch` check. Full tables, with min/max, CPU time and peak RSS, are in
[`benchmarks/results/latest.md`](benchmarks/results/latest.md).

| case | blood-diff | Apple diff | git (myers) | git --patience | Python difflib |
|---|---:|---:|---:|---:|---:|
| 1 MB, 1% | **8.1 ms** | 12.9 ms | 25.3 ms | 24.9 ms | 76.5 ms |
| 1 MB, 50% | **9.6 ms** | 121 ms | 35.1 ms | 37.8 ms | 153 ms |
| 10 MB, 10% | **34.9 ms** | 303 ms | 110 ms | 102 ms | 1.01 s |
| 10 MB, 50% | **46.1 ms** | 886 ms | 142 ms | 134 ms | 1.10 s |
| 100 MB, 1% | **367 ms** | 1.16 s | 710 ms | 872 ms | – |
| 100 MB, 50% | **439 ms** | 11.6 s | 1.10 s | 1.17 s | – |

What this shows and doesn't show:

* blood-diff was the fastest tool in all 9 cases on this machine. Against difflib it was 9.4–16×
  faster at 1 MB (Python start-up is part of that) and 21–29× faster at 10 MB. Against git
  (either algorithm) it was 1.9–4.0× faster, and against Apple diff 1.6–26×.
* Peak memory is **not** lower than the others. At 100 MB it used 429–501 MB, about the same as
  git (457–513 MB) and more than Apple diff at 1% changes (364 MB). Both files are held in memory
  with 16 bytes of offsets per line.
* blood-diff printed exactly as many changed lines as git in every case. Apple diff printed
  slightly more.
* The inputs are synthetic text with mostly unique lines, which suits patience anchoring. Files
  with many repeated lines (minified code, logs, CSV with repeated rows) weren't benchmarked and
  could be slower.

## Limits

* Whole files are read into memory, so it's not a streaming diff.
* There's no directory diff, no word or character diff, and no rename detection.
* `--html` shows a unified view, not side-by-side.

## License

MIT. See [LICENSE](LICENSE).
