# Native Blood agent presence telemetry (Linux)

One-shot, read-only, local CLI. Separate from the mission-control dashboard.
No service, cron, background daemon, dashboard modification or network access.
No token, paid model, API call, agent conversation, logs, private work content,
arguments, environment variables, process IDs, executable paths or unrecognized
process names are emitted. The only procfs reads are:
1. enumerate visible numeric entries in /proc (at most 20,000 examined);
2. read bounded `/proc/<pid>/comm` (64 bytes);
3. only if an exact known process name matches, read bounded
   `/proc/<pid>/status` (16 KiB) and extract matching Name and VmRSS.
No arbitrary paths. Final components opened without following symlinks; numeric
parent entries are the kernel's procfs entries. All reads are ordinary
nonprivileged system metadata. The application's .Fs capability is general
because Blood's type system has no path-specific capability; code only uses
the fixed paths above. No filesystem writes.

## Build / run

```sh
blood check
blood test
blood lint main.blood telemetry.blood telemetry_tests.blood
blood build --opt 2 --lto off -o build/agent-telemetry
./build/agent-telemetry
python3 smoke.py
```

Compiler 0.0.22; standard library only. Linux x86-64, procfs required.

## Schema and safe interpretation

Stdout is exactly one JSON object, newline terminated, on each successful
invocation. No args accepted (unexpected args exit 2, no stdout). Caller
should treat invalid/missing/stale snapshots as unknown. Example (synthetic):

```json
{
  "schema": 1,
  "source": "/proc/<pid>/comm + /proc/<pid>/status",
  "captured_unix_ms": 1798138068791,
  "groups": [
    {"id":"blood","processes":0,"rss_kib":0,"presence":"not_observed","task_status":"unknown"},
    {"id":"hermes","processes":1,"rss_kib":100,"presence":"present","task_status":"unknown"},
    {"id":"codex","processes":2,"rss_kib":200,"presence":"present","task_status":"unknown"},
    {"id":"opencode","processes":0,"rss_kib":0,"presence":"not_observed","task_status":"unknown"},
    {"id":"swoopr","processes":0,"rss_kib":0,"presence":"not_observed","task_status":"unknown"}
  ],
  "sample_complete": true,
  "scanned": 500,
  "unreadable": 0
}
```

- Group names are exact lowercase comm matches `blood, hermes, codex,
  opencode, swoopr`. Not all possible launch methods are represented:
  Python/Node/interpreter wrappers and other names are deliberately excluded.
  "not_observed" does not mean the service is closed or unavailable.
- Process presence does not imply a user session or active task. Even an idle
  or zombie process may have a name. **task_status is always unknown**.
  No task completion/activity percentage, inference or name attribution by
  command-line similarity.
- Process count is the observed number of exact comm matches, not the number
  of process-parent trees or actual individual agents. A count from an
  incomplete snapshot is a lower bound only. "present" means at least one
  was observed. With incomplete scan and zero observations, presence is
  "unknown". Incomplete scans include read errors, cap exceeded and proc
  listing failure. "sample_complete" means all enumerated visible numeric
  entries had readable UTF-8 comms, not proof against namespaces, hidepid or
  process creation/exit/PID reuse during sampling. Capture time is the wall
  clock at scan end; it is not an atomic system-wide snapshot.
- Resident RSS is a sum of the matching process VmRSS estimates in KiB,
  not unique memory (shared pages may be counted more than once). Incomplete
  enumeration or missing/malformed/mismatched RSS makes the group total
  null; zero is used only for no observed match in a complete scan. CPU
  time/% omitted intentionally: would need verified interval/process identity.
- Process comm is OS metadata and can be changed by a process; this is
  observation, not authentication or a verified application identity.

Caller may invoke on demand or bounded polling (e.g. 1–2 s) with a deadline.
No persistent refresh service installed. No write to parent status.json or
dashboard files. Evidence verifier can ingest CLI stdout directly; if writing
its own snapshot, use atomic replace and explicit timestamp/staleness handling.

## Verification

Four deterministic unit tests cover exact process names, canonical numeric PID
leaves, bounded RSS parsing/name agreement and incomplete-snapshot behavior.
Run the compiler checks and tests above on a Linux host. The optional smoke
script independently observes local process metadata and checks counts when
its before/after snapshots are stable; it prints only the documented schema.
Run it on your own machine if you want that local comparison. No historic
machine-specific logs or results are bundled. The optional benchmark accepts
one or more separately built binaries; process activity changes between runs,
so timings are specific to your host and not a universal speed claim.

## License

MIT, Copyright (c) 2026 Peter Fotis. See LICENSE. Project direction and
agent-assisted implementation; local process presence only, not task
monitoring or verified application identity.
