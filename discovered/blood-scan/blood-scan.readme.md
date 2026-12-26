# blood-scan

A disk-usage scanner for developer machines, written in [Blood](https://github.com/anomalyco/blood).
It walks one or more folders in parallel, totals their size like `du`, and finds the build and
dependency folders that are usually safe to delete: `node_modules`, Cargo `target`, `.next`,
virtualenvs, `__pycache__`, `DerivedData` and 16 more.

```console
$ blood-scan ~/code --top 5
Development storage in /Users/me/code

target (Cargo)            4.8 MiB   1 folder
node_modules              2.9 MiB   1 folder
.next                     1.1 MiB   1 folder
.venv / venv            781.5 KiB   1 folder
__pycache__              39.2 KiB   1 folder

Reclaimable total         9.6 MiB
Scanned                   9.6 MiB   8 files, 14 folders, 0 ms

Largest folders:
    4.8 MiB  /Users/me/code/api/target
    ...
```

Status: **MVP, pre-alpha** (like Blood itself). Built and tested with Blood 0.0.22 on macOS arm64.
It only reads; it never deletes anything.

## Build

```sh
blood test                                    # unit tests (Blood)
blood build bscan.main -o blood-scan          # release binary
python3 tests/test_tree.py                    # black-box tests against du and a Python walk
```

## Usage

```text
blood-scan [PATH...] [--top N] [--apparent] [--json] [--du]
```

| Flag | Meaning |
|---|---|
| *(none)* | text report: categories, reclaimable total, scanned total, largest folders (`--top`, default 10) |
| `--apparent` | file lengths instead of allocated blocks (like `du -A`) |
| `--json` | the same report as one JSON object |
| `--du` | only the total in KiB, rounded up, like `du -sk` |

`PATH` defaults to `.`. Exit status: `0` ok, `2` a root couldn't be opened (the others are still
scanned). Entries that can't be read are counted and reported, not fatal. `BLOOD_THREADS=N` sets
the number of worker threads (default: all cores).

Folder rules: `target` counts only next to a `Cargo.toml`, `venv`/`.venv` only with a
`pyvenv.cfg` inside, `.build` only next to a `Package.swift`. A folder inside another build folder
counts once, for the outer one.

`examples/run-examples.sh` builds a small demo tree in a temporary folder and runs all three
output modes; its output is in `examples/output.txt`.

## How it works

* Folders are read with `openat` + `fdopendir`/`readdir` + `fstatat(AT_SYMLINK_NOFOLLOW)`
  relative to the parent's descriptor, so there's no path re-resolution and symlinks are never
  followed.
* A short breadth-first phase splits the tree into about 8 × cores jobs (down to depth 4), and
  `std.tasks.par_map_dynamic` runs them on a thread pool. Each job keeps its own totals, which
  are merged at the end. There's no shared state while scanning.
* Sizes are `st_blocks × 512`, as in `du`. Files with more than one hard link are counted once
  per (device, inode). The copy with the smallest path owns the bytes, so the categories don't
  depend on thread count or timing.

## Tests

* `src/scan_tests.blood` (4 tests): size formatting, argument parsing, a real temporary tree
  with build folders and marker-file rules (`venv`/`.venv` with and without `pyvenv.cfg`), and a
  missing root.
* `tests/test_tree.py` is independent of the Blood code. It builds trees with hard links, an
  unreadable folder, symlinks to files and folders, a sparse file, Unicode names, nested build
  folders and marker-file rules. It checks the `--du` total against `du -sk`, and the totals and
  categories against a separate Python `lstat` walk with the same hard-link rule, at 1, 3 and 10
  threads, for allocated and apparent sizes, with two roots and with a missing root.

These tests found one real bug during development: with hard links, the category that got the
bytes depended on which thread saw the file first. It's fixed with the smallest-path rule.

A review found a second bug that the tests had missed, because the Python oracle copied it:
`.venv` was counted as a virtualenv without checking for `pyvenv.cfg`, which this README requires.
Both the scanner and the oracle now check, and a test covers `.venv` with and without the file.
The benchmark trees have no `.venv` folders, so the benchmark results don't change.

## Benchmark

`benchmarks/generate-data` makes seeded synthetic trees of 100,000 files (9,180 folders, 1.1 GiB)
and 1,000,000 files (92,486 folders, 11.1 GiB) that look like developer folders, including build
folders. `benchmarks/run` times each tool 10 times, interleaved, after a warm-up, and checks every
total against `du -sk`. The Python scripts compute the same categories as blood-scan, and their
category totals must match. Competitors: Apple `du -sk`, Python 3.9 `os.walk` + `lstat`, and
Python `os.scandir`.

Results from 2026-12-25 on an Apple M5 (10 cores, 32 GB), macOS 27, APFS, **warm page cache
only**. **The machine was shared with other jobs (load average ≈ 7–9)**, so absolute times are
noisy. Every run passed the check. Full tables are in
[`benchmarks/results/latest.md`](benchmarks/results/latest.md).

| tool | 100k files | 1M files | CPU time (1M) | peak RSS (1M) |
|---|---:|---:|---:|---:|
| blood-scan `--du`, all cores | 175 ms | **3.44 s** | 19.4 s | 6.1 MB |
| blood-scan full report, all cores | **165 ms** | 4.15 s | 21.5 s | 6.2 MB |
| blood-scan `--du`, 1 thread | 339 ms | 13.9 s | 7.4 s | 4.6 MB |
| Apple `du -sk` | 348 ms | 15.8 s | 8.5 s | 2.0 MB |
| Python `os.walk` | 575 ms | 17.8 s | 10.4 s | 8.9 MB |
| Python `os.scandir` | 509 ms | 11.5 s | 8.0 s | 8.7 MB |

What this shows and doesn't show:

* With all cores, blood-scan was 2.0× faster than `du -sk` at 100k files and 4.6× faster at 1M
  files. On one thread it was about as fast as `du` (1.0–1.1×).
* The parallel speed-up costs CPU. At 1M files it used 2.6× the CPU time of the single-thread
  run for a 4× shorter wall time; the kernel's file-system locks are part of the cost.
* At 1M files the single-thread run's wall time (13.9 s) is far above its CPU time (7.4 s), and
  so is `du`'s. Not all metadata stayed in memory, so this case is partly I/O-bound.
* **Cold cache wasn't measured.** Flushing it needs `sudo purge`, which this run didn't have.
  Network drives and spinning disks weren't tested either.
* `dust`, `ncdu`, `dua` and `gdu` aren't installed on the test machine and weren't compared.

## Limits

* Read-only report, with no delete or interactive mode.
* The category list is fixed in `src/scan.blood`.
* Paths that aren't valid UTF-8 are shown lossily. APFS doesn't allow them, so that case is
  untested.
* Tested on macOS only.

## License

MIT. See [LICENSE](LICENSE).
