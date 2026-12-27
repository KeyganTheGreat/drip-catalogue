# qcap

`q` runs a command for a coding agent. It keeps the command's exit code, saves the full output
to a log file, and prints a short summary: one header line, the first error, and the last 15
lines. When the output is short and the command succeeded, it prints just the output.

```console
$ q cargo test --workspace
q: exit 101 · 0.9s · cpu 8.1s · peak 516M · 323 lines · log /tmp/q/cargo-test-4.log
-- first error: line 307 --
304:
305: ---- tests::empty_set_works stdout ----
306:
307: thread 'tests::empty_set_works' panicked at crates/globset/src/lib.rs:1158:9:
308: assertion failed: set.is_match("a")
-- last lines: 309-323 --
...
test result: FAILED. 290 passed; 2 failed; 0 ignored; 0 measured; 0 filtered out
error: test failed, to rerun pass `-p globset --lib`
```

The full output is still in the log. `q show 280-320` prints a numbered slice of it, so the agent
can read more without running the command again.

## Why

Agents usually deal with long command output in one of two ways, and both have a cost.

- **`cmd 2>&1 | tail -20`**: the shell reports `tail`'s exit code, which is 0, so a failing test
  run looks like a pass. When the first error is above the last 20 lines, it never reaches the
  agent.
- **The full output**: a test suite can print thousands of lines. All of it goes into the context
  window, and the agent pays for it on every later turn.

`q` keeps the exit code and the first error and leaves the rest in a file.

## Measurements

We ran 13 commands once each through `q` on four widely used open-source projects, each pinned
to a fixed commit: [ripgrep](https://github.com/BurntSushi/ripgrep) (Rust, cargo),
[hono](https://github.com/honojs/hono) (TypeScript, vitest and tsc),
[flask](https://github.com/pallets/flask) (Python, pytest) and
[express](https://github.com/expressjs/express) (JavaScript, mocha and eslint). Six runs are the
projects' own test, build and lint commands as they ship. The other seven fail on a bug we
injected: a broken assertion, a type error, a compile error or an import error. For each run we
counted the tokens in the raw output, in `tail -15` and `tail -50` of it, and in `q`'s summary.
We also checked whether each view contained the line that names the real failure.

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="docs/bench-dark.svg">
  <img alt="Tokens per command on a log scale. Express tests used 14,906 tokens raw and 154 with q." src="docs/bench-light.svg">
</picture>

| view | tokens, all 13 runs | failure visible (7 failing runs) | exit code kept |
|---|---|---|---|
| raw output | 57,694 | 7/7 | yes |
| `tail -50` | 5,984 | 6/7 | no |
| **`q`** | **4,054** | **7/7** | **yes** |
| `tail -15` | 2,256 | 6/7 | no |

- **Long output gets much smaller.** The express test suite printed 1,972 lines and 14,906
  tokens. The summary used 154 tokens. For ripgrep's 1,404-line test run, the summary used
  275 tokens out of 16,001. Across all 13 runs, raw output used 14.2 times as many tokens.
- **A repeated failure shows once.** pytest and vitest print the same assertion message for every
  failing test and again in their closing summary. After the first failure, the error block skips
  a failure line it has already shown or that the tail will show. Hono's failing run used
  420 tokens with q and 698 with `tail -50`.
- **Short output costs nothing extra when it passes.** When a command prints 55 lines or fewer
  and exits 0, `q` prints exactly its output, with no header. If it failed or was stopped, a short
  header comes first (`q: exit 4 · 0.4s · cpu 0.3s · peak 40M · 12 lines`, about 28 tokens), because the exit code is
  the point. `q last` prints the log path either way. Six of the 13 runs were that short.
- **`tail` is cheaper but misses failures.** On hono, vitest named the failing test more than 50
  lines from the end, so `tail -15` and `tail -50` both missed it. `tail` also hides every exit
  code.
- **A failure can cost more than `tail -50`.** On a failing run `q` prints the error block (up to
  40 lines, `-n` changes it) and the tail. For flask's failing test that was 521 tokens against
  `tail -50`'s 486.

Per-run numbers are in [bench/results.md](bench/results.md). Tokens are counted with tiktoken's
`o200k_base` encoding as a stand-in, so absolute numbers differ from Claude's tokenizer. The
ratios between views hold. [bench/cases.tsv](bench/cases.tsv) lists the pinned commits, the commands and
the injected bugs. These runs used q 0.1, written in Rust. Version 0.2 prints the same summaries.

## Install

q runs on Linux and on macOS 15 or newer with Apple Silicon. CI tests both. To build it you need
[Blood](https://github.com/anomalyco/blood) 0.0.24, Clang 16 or newer and Make.

```sh
git clone https://github.com/alia0209/qcap
cd qcap
make install
```

This puts the binary at `~/.local/bin/q`. It replaces an existing file or symlink in one step, so an
update is safe while q runs. `make install PREFIX=/usr/local` installs elsewhere and `DESTDIR` stages the
files for a package. The binary needs neither Blood nor the checkout to run.

Then tell your agent to use it. One line in `AGENTS.md` or `CLAUDE.md` is enough:

```md
Run tests, builds and anything with long output through `q` (`q cargo test`), never `| tail`.
Read more of a log with `q show A-B`.
```

## Usage

```sh
q cargo test                  # run, summarize, keep the exit code
q "make lint && make test"    # a shell string runs through bash -o pipefail -c
q -t 100s bun test            # stop it after 100s and still print a summary
q -n 80 npm run validate      # allow an 80-line error block (default 40)
q --grep 'FAIL|panicked' cargo test
q --json cargo test           # capture the exit status before passing the JSON to jq
q --diagnostics cargo check   # add compiler and test findings to the JSON

q last                        # path of the newest log from this directory
q show 120-160                # numbered lines 120-160 of that log
q show -50                    # its last 50 lines
q show /tmp/q/x.log 1-40
```

Prefer `q make check && next` for a gate. In a quoted pipeline such as `q 'make check | cat'`,
Bash returns the rightmost nonzero status. That includes SIGPIPE if a reader exits early.
Use `q bash -c '…'` when you need Bash's default pipeline rules. A pipe **outside** q still
follows your calling shell's rules.

`q last` falls back to the newest available log if this directory has none. Concurrent runs in
one directory share that pointer. Use the exact path from the header or JSON for a specific run.
`q show` accepts a path and range in either order. It prints up to 500 lines. For `-N` it keeps
the last 500, and for a longer forward range it prints a continuation command.

### Exit codes

| code | meaning |
|---|---|
| the command's | it ran to the end |
| 128+N | killed by signal N |
| 124 | stopped by `q`: `-t` timeout, or output passed 512 MiB |
| 125 | `q` itself failed (for example, it could not create the log) |
| 126 | command found but could not be executed |
| 127 | command not found |
| 2 | bad `q` usage |

### Finding the first error

`q` first looks for strong signals: `panicked`, `error:`, `error[E0308]`, `error TS2322`,
`SomethingError`, `Traceback`, `FAIL` at the start of a line, TAP `not ok`, `✗`. If
there are none, it falls back to a leading `assert` or a word starting with `error` or `fail`. Lines like
`0 failed`, `test foo ... ok` and `✓` never count. The error block is the matches with 3 lines
of context, limited to `-n` lines and only from above the tail. A match whose text the block
already shows, or that the tail repeats, starts no new group (the first failure always shows).
The block prints only when the command failed.

### Heavy commands queue

Test suites, builds and `validate`, `check` and `test` targets start through `weave turn`, the queue all
repos on the machine share. The command waits for free cores and memory, then runs pinned to eight
threads, so test runners start eight workers. This adds about 0.1 seconds.

- While it waits, `q` prints `q: in the queue, waiting for ...` after 10 seconds. The log names the running jobs.
- `-t DUR` counts the wait.
- Exit 75 means memory stayed short for ten minutes and the command never ran.
- Type checks, linters and formatters start at once. So does everything when stdin is a terminal,
  `Q_TURN=0` is set or `weave` is not installed.

`src/turn.blood` holds the list. For other sizes call it yourself: `weave turn --cpus 24 --ram 6000 -- q make build`.

### CPU time and memory

The header shows what the command used: `q: exit 1 · 43.2s · queued 40.0s · cpu 11.0s · peak 1.8G`.

- The wall time includes the queue. `queued` appears from one second.
- `cpu` is user plus system time of the command and every descendant that was waited for. `weave turn`
  itself is left out. After a timeout or a kill it is the last sampled value if that is higher.
- `peak` is the highest total of the process tree. `q` samples `/proc` from 50 ms on, at most 20 times a
  second and for under 1% of a core. It adds up the anonymous memory of all processes and the file-backed
  pages of the largest. Page cache and swapped-out memory are not in it.
- `largest process` replaces `peak` when the command ended before the first sample, and on macOS.

It misses spikes between samples (the largest single process is still exact without the queue), and
processes that detach from the tree. Memory shared by a process and its forks counts once for each.

If Ledger's stream directory (`~/.local/share/ledger/streams`) exists, each run of a second or longer
adds a line to `command-usage.jsonl` there. It holds the program and subcommand (`bun run validate`), never
other arguments or environment variables.

```json
{"ts":"2026-12-25T15:05:55.560Z","project":"my-app","session":"t3code-claude-1a2b3c4d","command":"svelte-check","exit":0,"wall_s":1.477,"queue_s":0.0,"cpu_s":7.341,"peak_mib":884.6,"peak_proc_mib":729.7,"swap_mib":0.0}
```

If Ledger's dashboard directory exists, `make install` links a dashboard from the checkout. Typical and high use per project and command, with run counts:

```sh
ledger query --dashboard command-usage --query by-command --var project=my-app --table
```

### Agent harness timeouts

Agent harnesses kill commands that run too long. `q` handles that:

- Without a terminal on stdin, `q` forwards SIGTERM, SIGINT and SIGHUP to the command's process
  group. With a terminal it forwards to the direct child so interactive prompts still work.
  The child has up to one second to exit. Once it exits, q kills any remaining members of
  the group it created for the stopped command.
- A run longer than 10 seconds prints `q: still running · log <path>` first. If `q` is killed
  with SIGKILL, the log path is still on screen.
- `-t DUR` sends SIGTERM at the deadline. Allow another three seconds for SIGKILL if needed,
  plus time to read the log and print the summary.

### Output handling

ANSI color codes are stripped, only the last frame of `\r` progress bars is kept, and lines
longer than 400 characters are cut. If the first 64 KiB contain a NUL or more than 10% invalid
UTF-8 bytes, q reports only the byte count and `q show` declines to print the contents. The log file is the raw,
unchanged output. `q` reads the log in one streaming pass and keeps only what it may print, so
summarizing a 500 MiB log takes about 5 MB of memory. `/tmp` is often RAM-backed, so `q` stops a
command once its log passes 512 MiB.
Use a dedicated log directory. When creating a log, q prunes files named like
`<slug>-<number>.log` older than two days in `Q_DIR` (default `/tmp/q`).

### `--json`

`--json` prints a single object for tools: `exit`, `seconds`, `log`, `command`, `bytes`, `lines`,
`binary`, `stopped` (timeout, signal or output cap), `killed_by`, `complete`, `first_error`,
`error_block`, `more_errors`, `tail` and `grep`. Line entries are `{line, text}`, 1-based.
`complete` means the tail contains all display lines. `first_error` is null when there is
no separate error block. Invalid UTF-8 in arguments appears as replacement characters in
JSON. The child receives the original bytes. `queue_s`, `cpu_s`, `peak_mib`, `peak_proc_mib` and
`swap_mib` have the same meaning as in the Ledger record. Unknown values are null.

### Compiler and test diagnostics

`--diagnostics` implies `--json` and adds one field. Plain `--json` leaves it out.
Use the exit status to decide whether the command passed. A successful build can have warnings,
and an unrecognised failure can have zero matches.

```sh
q --diagnostics cargo test
q --diagnostics bun test --parallel
q --diagnostics tsc --noEmit --pretty false
```

To inspect the first finding in a script, save the status before running jq. Use the report's
log path even if another command has run since.

```sh
status=0
report=$(q --diagnostics -n 5 cargo check) || status=$?
if line=$(printf '%s\n' "$report" | jq -er '.diagnostics.matches[0].log_line'); then
  log=$(printf '%s\n' "$report" | jq -r '.log')
  q show "$line" "$log"
fi
exit "$status"
```

`diagnostics.total` counts recognised occurrences across the whole text log, including repeats.
`diagnostics.matches` holds the first `-n` in order (default 40), independent of grep and the
error block. Use `-n 0` to count only. A match looks like this.

```json
{"kind":"rustc","severity":"error","code":"E0308","message":"mismatched types",
 "log_line":6,"location":{"file":"bad input.rs","line":1,"column":32}}
```

`log_line` points to the first line of the finding in `log`. Source coordinates are also 1-based.
Paths keep the tool's spelling. `code` is null when absent.

| Kind | What q recognises |
| --- | --- |
| `rustc` | Errors and warnings with a `.rs` position on the next `-->` line or in Rust's short format |
| `rust-panic` | A Rust thread panic header with file, line and column |
| `typescript` | Plain and pretty tsc errors with a TS code and position |
| `bun-test` | Timed `(fail)` or `✗` lines after a Bun test banner. The message is the test name and location is null |

q reads cleaned lines, skips clipped lines and binary logs, and leaves unmatched output in the
raw log. It doesn't join separated Rust headers and positions or infer a test's file from a stack
trace. Check `error_block`, `tail` and `log` for context.

## Wait for a background job

`q wait` replaces `sleep 60; tail run.log` and `until grep DONE run.log; do sleep 5; done`. It
finds the job by who has the log open for writing, so it also returns when the job crashes. It uses
inotify and pidfd, and never polls. Linux only.

```sh
q wait run.log                    # until the job writing run.log ends, then the last 15 lines
q wait --for 'port \d+' run.log   # until a line matches, or the job ends without one
q wait -t 9m a.log b.log          # until both jobs end (default limit 110s)
q wait 41237 run.log              # process 41237 is the job, whoever writes run.log
```

| Exit | Meaning |
| --- | --- |
| 0 | The job ended, or a line matched |
| 1 | It ended without a match, or the log was removed or never appeared |
| 2 | Bad arguments, or a path whose directory doesn't exist |
| 124 | Still running at the limit. The last line names the processes |
| other | The job's own exit code, from the `[exited with code N]` line in a Claude Code task file |

A log that doesn't exist yet is waited for. Until it appears q can't tell that its job died, so
pass the PID too. Do the same for a script that opens the log anew for each step: q follows the
script once it sees a step running, but between steps nothing has the log open. Don't use
`--for 'q: exit'` on a q run. A clean short run prints no header.

## Claude Code hook

`q hook` is an optional PreToolUse hook. When the agent pipes a test, build, lint or validate
command through `head` or `tail`, the hook adds a hint naming the `q` command to run instead. It
never blocks a command. Read-only commands (`rg`, `git log`, `ls`), heredoc bodies and quoted
strings don't trigger it. Each session gets one full hint and up to nine short reminders.

```json
{
  "hooks": {
    "PreToolUse": [
      { "matcher": "Bash", "hooks": [{ "type": "command", "command": "q hook" }] }
    ]
  }
}
```

`q hook --check "cargo test | tail -5"` explains the decision for one command.

`q hook --wait` also hints at `q wait` when a foreground command loops on a log, file or pid with
`sleep`, or sleeps 10 s or more before reading a log. These hints have their own count.

## Development

`make validate` checks types and lint, runs the Blood tests, builds `bin/q` and runs the black-box tests in
`test/cli.test.sh` against it. It needs `shellcheck` and `jq`. [AGENTS.md](AGENTS.md) has the code map and
the full behaviour contract.

## License

[MIT](LICENSE)
