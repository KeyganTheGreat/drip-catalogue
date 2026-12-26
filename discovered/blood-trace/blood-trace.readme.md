# blood-trace

A summary of Chrome performance traces, written in [Blood](https://github.com/anomalyco/blood).
It reads Trace Event Format JSON, the format of DevTools Performance recordings,
`chrome://tracing` and Perfetto's JSON export. For a trace of any size it reports:
* the slowest events;
* long tasks, with their total blocking time;
* each thread's busy time;
* total and mean time per event name;
* optionally, a standalone HTML page.

The file is read in 4 MiB pieces, and memory stays flat however big the file is (see Memory below).

```console
$ blood-trace page-load.json --slowest 5
page-load.json: 407 events, 270 with a duration
phases     M 5, X 258, B 12, E 12, i 120
time span  1.972 s
threads    5

Slowest 5 events
    200.132 ms  RunTask                                   disabled-by-default-dev…  Renderer / CrRendererMain (20/5)
    192.156 ms  RunTask                                   disabled-by-default-dev…  Renderer / CrRendererMain (20/5)
...
Long tasks (category toplevel, at least 50.000 ms): 4 of 138 tasks, 682.629 ms in total, blocking time 482.629 ms
    200.132 ms  at 158.364 ms  RunTask  Renderer / CrRendererMain (20/5)
...
Threads                                                       events     busy (tasks)
  Browser / CrBrowserMain (10/1)                                    18       40.933 ms
  Renderer / CrRendererMain (20/5)                                 240         1.434 s
...
$ blood-trace trace.json --long-tasks 50ms --output report.html
```

Status: **MVP, pre-alpha** (like Blood itself). Built and tested with Blood 0.0.22 on macOS arm64.

## Build

```sh
blood test                                 # unit tests (Blood)
blood build btrace.main -o blood-trace     # release binary
python3 tests/test_cli.py ./blood-trace    # black-box tests (Python standard library only)
```

## Usage

```
blood-trace FILE [--slowest N] [--long-tasks T] [--task-cat CAT] [--json] [-o|--output OUT] [--busy-window N]
  --slowest N     how many slowest events and long tasks to list (default 20)
  --long-tasks T  long-task threshold: 50ms (default), 1s, 500us
  --task-cat CAT  the category that marks a task (default toplevel; * for every event)
  --json          JSON instead of text
  -o, --output OUT  write to OUT; OUT.html gives a standalone HTML report, OUT.json JSON
  --busy-window N busy segments kept per thread before a second pass is needed (default 4096;
                  0 keeps every task, using memory for each)
```

Output files are created with mode 0600, the standard library's default.

[examples/](examples/) has a small generated page-load trace, the commands in `run-examples.sh`,
their output in `output.txt`, and the HTML report it makes (`report.html`).

### What is counted

* **Events.** Both the JSON Array Format (`[...]`) and the JSON Object Format
  (`{"traceEvents": [...], ...}`) are read; other top-level keys are skipped.
  * Duration events are `X` events (with `ts` and `dur`) and `B`/`E` pairs, matched per thread
    as a stack. An `E` takes its `B`'s name and category, or its own if the `B` had none.
  * `M` events name threads and processes (`thread_name`, `process_name`).
  * Other phases (instant, counter, async, flow, ...) are counted by phase and otherwise
    skipped.
* **Threads** are keyed by `pid` and `tid` as written, so `1` and `"1"` are the same thread.
* **Long tasks.** A task is a duration event whose category list (`cat`, comma-separated)
  contains `--task-cat`, by default `toplevel`, the category of Chrome's `RunTask` events.
  * A task is long when its duration is at least the threshold.
  * The blocking time is the sum of each long task's time past the threshold, as in
    Lighthouse's Total Blocking Time. It is computed over the whole trace, not between FCP and
    TTI.
* **Busy time** is the union of a thread's task intervals, so nested or overlapping tasks count
  once. A task that ends before it starts (an `E` before its `B`, a negative `dur`) is still
  counted as a task but adds no busy time.
* **The slowest list** is ordered by duration, with ties in file order.
* **Cut-off traces.** Chrome allows a trace that was cut off while recording: an array without
  its closing `]`. blood-trace reads what is there, drops an event cut in half at the end, and
  reports the trace as truncated.
* **Bad elements don't stop the run.** These are counted and reported:
  * elements that aren't valid JSON objects or valid UTF-8;
  * `X`/`B`/`E` events without a numeric `ts`/`dur`;
  * an `E` with no open `B`, and `B` events left open at the end.

  A file that isn't JSON at all, or a top-level object without its closing `}`, fails with exit
  code 2.

### Memory

blood-trace keeps per-name and per-thread totals, the top N lists and the open `B` stacks. For
busy time it keeps a window of each thread's most recent busy segments (4,096 by default), and
adds the segments that leave the window to a running total, in the same order a full sort would
add them. So the result is exact, to the last bit.

Memory then depends on the number of distinct names and threads, not on the size of the file:
in the benchmark below it stayed at 8–9 MB for 100 MB, 1 GB and 10 GB traces.

A task far out of order can start before a segment that has already left the window. When that
happens, the thread is marked, and once the pass ends the file is read a second time. That pass
keeps every task interval for the marked threads only. The text report says when this happens.
`--busy-window N` changes the window; 0 keeps every task interval in one pass, the simple method,
whose memory grows by 16 bytes per task.

## Tests

* `src/trace_tests.blood` (10 tests) covers:
  * duration parsing;
  * number formatting;
  * the element scanner with escaped quotes and brackets inside strings;
  * comma-separated task categories;
  * busy time with overlaps;
  * top-N ties;
  * B/E pairing per thread with thread and process names;
  * bad events counted rather than fatal;
  * files that aren't traces: empty, not JSON, an object without its closing brace, a stray
    `}` in the array;
  * the busy window against sorting every interval, on 400 pseudo-random sequences with window
    sizes 1–5. The two must give the same bits; both the in-window and the second-pass paths
    are exercised.
* `tests/test_cli.py` (347 checks) is independent of the Blood code.
  * `tests/reference.py` is a separate aggregator written in plain Python. It computes the
    expected report from 300 random event lists: array and object formats, any whitespace,
    ASCII or UTF-8 escapes, decoy `traceEvents` keys nested in other values, non-object
    elements, 21 kinds of malformed objects, and missing or mistyped fields. Each is written
    whole or cut off three ways, with random options including `--busy-window` 0–3 (which
    forces the second pass).
  * `--json` output must equal the reference exactly, floats included.
  * Two big files cross the 4 MiB read pieces, one with a single event of 9.6 MB, with the
    default window and with a window of 1.
  * Further checks cover options, text and HTML output (including HTML escaping of names), `-o`
    and `--output`, malformed files and exit codes.
* The tests found five real bugs during development, all fixed:
  * a stray `}` in the event array made the reader loop forever;
  * `--slowest 0` crashed with an integer underflow;
  * a number at the very end of a cut-off array was dropped;
  * a top-level object cut off before its closing `}` was accepted silently;
  * the first busy window disagreed with the full sort on tasks that end before they start.
    Such tasks now add no busy time, in both methods.
* Mutation check: 15 bugs were planted one at a time. Each one failed some checks:

  | planted bug | failed checks |
  |---|---:|
  | `ts` read as `dur` | 241 |
  | strings not unescaped | 136 |
  | `E` events taking their own name | 56 |
  | escapes ignored when finding an element's end | 45 |
  | wrong tie order | 43 |
  | strict long-task threshold | 37 |
  | the `*` wildcard removed | 31 |
  | any byte accepted between members | 31 |
  | tasks that end before they start counted | 26 |
  | no colon check | 19 |
  | the second pass's result ignored | 10 |
  | broken interval union (full sort) | 5 |
  | window: no check for tasks reaching back | 4 |
  | window: wrong end recorded for segments that left | 2 |
  | no UTF-8 check in the fast path | 1 (the invalid UTF-8 test) |

  The first version of the tests missed the separator and colon bugs. They were caught after 3
  more malformed objects were added: a bad separator followed by a valid token.

## Benchmark

`benchmarks/generate-data` writes synthetic traces shaped like DevTools Performance recordings:
* 3 processes and 8 threads;
* `toplevel` RunTask events with nested work and DevTools-like `args` (URLs, frames);
* B/E pairs, instant, counter and async events;
* about 0.4% of tasks long (50–400 ms).

There's a ~100 MB chunk (481,643 events), that chunk 10 times (~1 GB), and 100 times (~10 GB),
with timestamps shifted each time.

`benchmarks/run` gives every tool the same job: the full JSON report (slowest 20 events, long
tasks with blocking time, per-thread busy time, per-name totals). Every report was parsed and
compared with blood-trace's: all equal.

The contenders:

* `python json.load`: the usual analysis script. It loads the file, then aggregates with
  `tests/reference.py`.
* `python streaming`: the same aggregation, fed one event at a time by
  `json.JSONDecoder.raw_decode` over 4 MiB pieces. This is the low-memory way to do it with the
  standard library.
* `node` and `bun`: `readFileSync` + `JSON.parse` and the same aggregation in JavaScript
  (`competitors/trace.mjs`).
* Perfetto Trace Processor isn't installed and wasn't measured.

Results from one run on 2026-12-25 (Apple M5, 10 cores, 32 GB RAM, macOS; warm page
cache; median of 10 runs at 100 MB, 3 at 1 GB, 1 at 10 GB; peak RSS as reported by `wait4`):

| trace | blood-trace | Python `json.load` | Python streaming | Node 26 | Bun 1.4 |
|---|---:|---:|---:|---:|---:|
| 105 MB | **142 ms**, 8.2 MB | 2.63 s, 748 MB | 2.46 s, 49 MB | 465 ms, 446 MB | 220 ms, 388 MB |
| 1.05 GB | **1.21 s**, 8.2 MB | 24.7 s, 7.0 GB | 23.2 s, 203 MB | failed¹ | 1.97 s, 3.4 GB |
| 10.6 GB | **12.1 s**, 8.2 MB | not run² | 244 s, 1.7 GB | not run¹ | failed³ |

¹ `Cannot create a string longer than 0x1fffffe8 characters`: Node can't hold a file over about
512 MB as one string, so it wasn't run at 10 GB either.
² Its peak memory at 1 GB (7.0 GB) suggests about 70 GB at 10 GB, more than this machine has.
³ `ENOMEM: not enough memory` while reading the file, after reaching 8.6 GB of memory.

* blood-trace was the fastest at every size: 1.5–1.6× faster than Bun, 3.3× faster than Node (at
  100 MB), and 17–20× faster than Python. It used one thread. Bun's CPU time was higher than its wall time
  (3.1 s CPU for 1.97 s), so it used more than one core.
* Its memory stayed at 8.2 MB from 100 MB to 10 GB. The other tools grew with the file, even
  the streaming Python script (49 MB → 1.7 GB), because it keeps every task interval for busy
  time.
* An earlier version kept every task interval too. On the same files it used 47 MB at 1 GB and
  313 MB at 10 GB (15.4 s). That measurement led to the busy window described above. Its output
  was the same.
* The machine is shared and was busy (load average 5–7). During the 100 MB case I was also
  building another project, which adds noise there. blood-trace's 100 MB time agreed with the
  earlier run (139 ms). Every sample and the environment are in
  [benchmarks/results/](benchmarks/results/). Re-run on your machine with:

```sh
benchmarks/run --data /tmp/trace-data           # 1.2 GB of generated traces; about 8 minutes
benchmarks/run --data /tmp/trace-data --huge    # adds the 10.6 GB trace; about 10 minutes more
```

## Limits

* JSON traces only: no Perfetto protobuf (`.perfetto-trace`, `.pftrace`) and no gzip input.
* Async (`b`/`e`, `S`/`F`), flow and counter events are counted but not analysed. There's no
  critical-path or frame (`DrawFrame`) analysis, no stack samples (`P` events, `stackFrames`),
  and no per-function CPU profile.
* Long tasks are found by category, not by Chrome's own long-task events, and there's no
  FCP/TTI window, so blocking time covers the whole trace.
* The top-level object's keys after `traceEvents` are skipped without being checked in detail.
* One thread: the B/E stacks need the events in order, so the file isn't split across cores.

## License

MIT. See [LICENSE](LICENSE).
