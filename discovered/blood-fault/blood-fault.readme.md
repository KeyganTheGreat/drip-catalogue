# blood-fault

Fault injection for file system code in [Blood](https://github.com/anomalyco/blood) tests.
`bfault.FaultFs` is a layer for `std.sys.Fs` that sits on top of any file system (the real
disk, `std.sys.MemFs`, `std.sys.SimFs`). It logs every call and fails the calls you choose: the
3rd write, every rename under `cfg/`, everything after the 10th call, or every write once the
disk is "full". A sweep runs an operation once per possible failure point and checks an
invariant after each run, so a save routine that can lose data shows where.

Because Blood code reaches the file system only through the `std.sys.Fs` service, the program
under test needs no changes: the test provides the layer.

```blood
// a sketch: save_settings, OLD and NEW are your code; src/example_tests.blood has a runnable copy
test "the settings file survives a failed rename" {
    provide { std.sys.MemFs, bfault.FaultPlan, bfault.FaultFs } {
        save_settings("app/settings.json", OLD)?
        bfault.Faults.add(bfault.fail_nth(bfault.Op.Rename, 1, std.os.EIO))
        assert (try save_settings("app/settings.json", NEW)).is_err()
        bfault.Faults.reset()
        assert std.sys.Fs.read_text("app/settings.json")? == OLD
    }
}
```

The demo sweeps two ways of saving a settings file. Overwriting in place loses the file if a
write fails or the disk fills up; `std.sys.Fs.write_atomic` (temporary file, then rename)
survives every point:

```console
$ blood-fault-demo sweep
== save_in_place: truncate, write, close ==
any fails (errno 5): 3 injection points, baseline ok
  BROKEN at 2: write-fd demo/settings.json (operation reported the error)
  invariant held at 2 of 3 points; 0 faults were not reported by the operation
...
disk full after N bytes: 16 injection points, baseline ok
  BROKEN at 0: write (operation reported the error)
...
  invariant held at 0 of 16 points; 0 faults were not reported by the operation

== save_atomic: std.sys.Fs.write_atomic ==
any fails (errno 5): 4 injection points, baseline ok
  invariant held at 4 of 4 points; 0 faults were not reported by the operation
...
```

The full output is in [examples/output.txt](examples/output.txt).

Status: **MVP, pre-alpha** (like Blood itself). Built and tested with Blood 0.0.22 on macOS arm64.

## Build

```sh
blood test                                        # unit tests (Blood)
blood build bfault.main -o blood-fault-demo       # the demo binary
python3 tests/test_demo.py ./blood-fault-demo     # black-box tests (Python standard library only)
```

To use it in a project, add it as a test dependency from this repository (`--rev` takes a full
commit hash):

```sh
blood pkg add https://github.com/ibraschwan/blood-fault --rev <commit> --test --name bfault --caps Fs --allow-ffi
```

* The package is called `bfault`, because Blood dependency names can't contain hyphens.
* `--caps Fs` grants it the file system it wraps.
* `--allow-ffi` is needed because the package also builds the demo binary, which uses the real
  disk.

Then use `provide { std.sys.MemFs, bfault.FaultPlan, bfault.FaultFs } { ... }` in your tests.
This was tried with a test in a separate package, and the test passed. Copying `src/fault.blood` and `src/sweep.blood` into a project works too.

## API

All names are in the `bfault` namespace.

| | |
|---|---|
| `FaultPlan`, `FaultFs` | provide both, after the file system they wrap: `provide { std.sys.MemFs, bfault.FaultPlan, bfault.FaultFs } { ... }` |
| `Faults.add(rule)` | add a rule. `fail_nth(op, n, errno)`: the nth call of kind `op` fails, once. `fail_path(op, path, errno)`: every call on `path` or below it. `fail_from(op, n, errno)`: every call from the nth on. A `Rule { op, path, nth, times, errno, seen: 0 }` gives any range. |
| `Faults.set_space(bytes)` | a full disk: writes beyond `bytes` in total fail with `ENOSPC`. A descriptor write lands the part that fits first, like a real short write; a whole-file write lands nothing. |
| `Faults.events()`, `count(op)`, `injected()` | the call log (kind, path, bytes, errno), calls of a kind, faults fired |
| `Faults.pause(on)`, `reset()` | let calls through without rules (they are still logged), or drop rules, space and log |
| `sweep_calls(op, errno)` | run the scenario once to count calls of kind `op` (`Op.Any`: all), then once per call with that call failing |
| `sweep_space(steps)` | run with the disk filling up at `steps` points between 0 and the bytes the scenario writes |
| `report(sweep)` | the table above: broken points, and faults the operation didn't report (a swallowed error) |

`Op` is one of `Read Write List Stat Remove Rename MakeDir Open ReadFd WriteFd Sync Truncate
Close Copy Any`. A sweep needs the program as a `bfault.Scenario` layer with `setup()`, `run()`
and `check(failed) -> bool`; see `InPlaceSave` and `AtomicSave` in [src/demo.blood](src/demo.blood).

### Relation to `std.sim`

Blood's standard library already has a deterministic simulated disk. `std.sys.SimFs` with
`std.sim.SimFsFaults` injects:
* EIO at the nth write, read or metadata call;
* EINTR and short writes;
* a space limit;
* torn sectors and dropped dirty pages after a failed sync;
* crashes, which keep only what was synced.

`std.sim.SimClock`, `std.sys.Clock.Fixed`, `std.sim.SimNet` and `std.sys.Stdio.Capture` cover
clocks, the network and terminal I/O. blood-fault doesn't replace any of that. It adds what
SimFs doesn't do:
* it wraps any file system, including the real disk and `MemFs`, so a test can check what the
  code leaves in an actual folder;
* rules by call kind, path prefix and call range, with any errno (EACCES, ENOENT, ...);
* a call log to assert on;
* sweep and report helpers that run a scenario once per failure point.

For crash and power-loss testing (what is on disk if the process dies mid-call), use std's
simulated disk.

## Tests

* `src/fault_tests.blood` (8 tests) covers:
  * pass-through and logging;
  * nth-call rules;
  * path rules (`cfg` must not match `cfgx`), ranges, `Any`, pause and reset;
  * the space cap: a descriptor write lands its prefix, a whole-file write lands nothing;
  * a failed `close` still gives the descriptor back;
  * the sweep finding the in-place saver's bug and passing `write_atomic`;
  * a scenario that swallows errors, flagged as broken and silent at every point;
  * the layer on the real disk, in a temporary folder.
* `src/example_tests.blood` runs the example at the top of this README from another namespace,
  the way a user's test would call it.
* `tests/test_demo.py` (20 checks) is independent of the Blood code:
  * The in-place saver must break exactly where its write fails (EIO on the write, ENOSPC,
    all 16 disk-full limits) and nowhere else; `write_atomic` must never break.
  * On the real disk, running through the layer must leave the same files and bytes as
    running without it, read back with Python's own file reads.
  * The totals the demo prints must match totals computed independently.

## Benchmark

`benchmarks/run` measures the layer's cost when no fault fires. One binary runs 20,000 rounds of
`write_atomic` + `read` + `stat` on 64 small files in three ways:
* plain `std.sys.Fs`;
* wrapped by `FaultFs` (every call logged);
* wrapped with two rules that are checked on every call but never fire.

It runs once in memory and once on the real disk. The plain and wrapped runs must print the
same total.

Results from one run on 2026-12-25 (Apple M5, 10 cores, macOS; load average about 6;
median of 10 runs):

| 20,000 rounds (120,000 calls) | plain `std.sys.Fs` | `FaultFs`, logging | `FaultFs`, 2 rules |
|---|---:|---:|---:|
| in memory (`MemFs`) | 234 ms, 5.6 MB | 240 ms (+2%), 18.3 MB | 243 ms (+4%), 18.3 MB |
| real disk (APFS) | 2.60 s, 2.1 MB | 2.68 s (+3%), 27.5 MB | 2.64 s (+1%), 27.6 MB |

* The time the layer adds is small next to the file system calls themselves: 2–4% in memory,
  and within the run-to-run spread on disk.
* The call log costs memory, about 110 bytes per call in memory and 220 on disk, where the
  paths are longer. `reset()` clears it.
* All samples are in [benchmarks/results/](benchmarks/results/).

## Limits

* Only file system calls. No network, clock or memory faults (std has `SimNet` and
  `SimClock` for the first two).
* The call log keeps every call, so memory grows with the number of calls; `reset()` clears it.
* The space cap counts the bytes written through the layer since `set_space`. It doesn't model
  file sizes: deleting or truncating a file gives no space back.
* Calls the layer doesn't wrap go through unlogged and can't be failed: symlinks, locks and
  memory maps, among others.
* Errors are injected before the call reaches the file system below, so a failed call changes
  nothing. There are two exceptions. A descriptor write under the space cap lands its prefix,
  and a failing `close` closes the descriptor first and then reports the error (so nothing
  leaks). Faults that half-apply in other ways (a rename that leaves both names, a torn write in
  the middle of a file) aren't modelled; SimFs models some of them.

## License

MIT. See [LICENSE](LICENSE).
