# tokens-per-day

Tokens per model per day from your Claude Code session logs, in one pass. Written in [Blood](https://github.com/anomalyco/blood).

```sh
git clone --depth 1 https://github.com/bedda-tech/tokens-per-day && cd tokens-per-day && blood build -o tokens-per-day
```

```sh
./tokens-per-day                     # reads ~/.claude/projects
./tokens-per-day /path/to/projects   # or any folder of *.jsonl session logs
```

Needs a working [Blood](https://github.com/anomalyco/blood) install (tested with 0.0.19, linux-arm64). It prints a tab-separated table to stdout and one line of counts to stderr. Only the table's own columns are read: no prompts, paths or project names are kept or printed.

```
$ ./tokens-per-day examples/sample
files=1 unreadable=0 lines=5 messages=4 duplicates=1 skipped=0
day         model               input  output  cache_write  cache_read  messages
2026-12-01  claude-sonnet-5-6   4      420     4000         4000        2
2026-12-02  claude-haiku-5-5    10     55      0            0           1
total                           14     475     4000         4000        3
```

(The real output is tab-separated; spaces here for reading. `examples/sample` is made up.)

## What it counts

- A log line counts when `type` is `assistant` and `message.usage` is an object. Everything else is skipped.
- Columns: `input_tokens`, `output_tokens`, `cache_creation_input_tokens` (cache_write) and `cache_read_input_tokens` (cache_read) from `message.usage`, plus the number of messages.
- **Days are UTC**: the first 10 characters of the line's `timestamp`.
- **Repeated records.** Claude Code writes the same API message into the logs more than once (several content blocks of one message, and resumed sessions copy history). A message is identified by `message.id` plus `requestId`, and it counts **once**. If the copies disagree, the one with the earliest `timestamp` wins, and the first one read wins a tie. A line with no `message.id` can't be matched, so it always counts. In the logs we tested, every repeated copy carried the same numbers, so the choice only matters for the 2 messages whose copies straddle midnight UTC.
- Files are read in sorted path order. A line that isn't valid JSON is counted in `skipped` and ignored. A file or folder that vanishes while you read live logs is counted in `unreadable` and left out.

## Checked against an independent script

`verify/reference.py` is the same table in 60 lines of Python (`json`, no shared code). `verify/compare.sh DIR` runs both and compares the output byte for byte.

On one frozen copy of 17,006 session files (4.19 GB, 637,179 lines, 72,645 assistant records, 41,449 distinct messages) both printed the same table: same SHA-256. Warm page cache, 20-core arm64 box, Blood 0.0.19 inside a container with no network and the logs mounted read-only:

| | time |
|---|---|
| tokens-per-day (Blood) | 2.2 s |
| reference.py (Python 3) | 8.0 s |

## Test

```sh
blood test
```

## Limits

- Claude Code's log format only. Other agents' formats are not read.
- No config, no charts, no prices. It prints counts.
- Blood is early pre-alpha and its ownership checker has known gaps. We built and ran this inside a container with `--network none` and the logs mounted read-only. You may want to do the same.

MIT, BeddaTech, LLC.
