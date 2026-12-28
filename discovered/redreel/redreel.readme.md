# RedReel

> **Your agent worked for 2 hours. Watch it in 10 seconds.**

![RedReel demo](./docs/demo.gif)

A native macOS (Apple Silicon) GPU workbench written in [Blood](https://blood-lang.org/) for scrubbing through AI coding agent sessions **prompt by prompt**, spotting silent reversions since your last review checkpoint, and exporting inline review notes straight back to your agent.

- **Local-only**: Reads session logs and Git state without ever changing them, with zero network calls and zero TLS dependency.
- **Prompt-level timeline scrubbing**: Jump across every prompt turn to see *why* and *in what order* code changed—including edits written and later undone.
- **3-point review checkpoints (`HEAD` · `Reviewed` · `Current`)**: Catch regressions where an agent silently reverts an already-reviewed change back to `HEAD` (invisible in `git diff HEAD`).
- **One-click `Copy for agent`**: Attach inline notes to any line/hunk and copy structured file, line, code, and restoration context back into your coding agent.

## Status

v0.2, built with Blood `v0.0.25` and tested on one Apple M3 Mac. It reads Claude Code and Codex sessions.
See [PLAN.md](./PLAN.md) for the architecture and milestones.

## Install

You need macOS 15 or later on Apple Silicon.

```sh
curl -fL -o /tmp/redreel.zip https://github.com/1uv0cean/redreel/releases/download/v0.2.0/redreel-0.2.0-arm64.zip
ditto -x -k /tmp/redreel.zip /Applications
```

Open RedReel from Spotlight to see your newest session. To start it from a project folder instead, link the command:

```sh
sudo mkdir -p /usr/local/bin
sudo ln -s /Applications/RedReel.app/Contents/MacOS/redreel /usr/local/bin/redreel
```

The app is not notarized by Apple yet. If you download the zip with a browser, macOS blocks it until you choose **Open Anyway** in System Settings > Privacy & Security.

## Build and run

You need the Blood `v0.0.25` toolchain on your `PATH`. `blood pkg fetch` downloads Blood's own packages once. The built app opens no network connections.

```sh
blood pkg fetch
blood check
blood test
blood build redreel.main -o target/redreel

./target/redreel fixtures/demo-session.jsonl   # the synthetic demo session
./target/redreel path/to/project               # the newest Claude Code or Codex session for that folder
./target/redreel                               # the same for the current folder, or else your newest session

packaging/package.sh                           # target/RedReel.app and a zip of it
```

Other commands:

| Command | What it does |
| --- | --- |
| `redreel --summary SESSION.jsonl` | Prints counts only, never content |
| `redreel --shot OUT.png SESSION.jsonl [KEYS]` | Renders without a window after comma-separated keys, for example `left,left,r,right,2` |
| `redreel --bench-scroll [OUT.png]` | Runs the 50,000-line scroll benchmark |

## Using it

1. Scrub to the last prompt you trust and press `R` to mark it reviewed.
2. Move forward. Prompts that undid reviewed work turn red, and **Since review** lists the hunks as `Reverted`, `Rewritten`, `Moved` or `New`.
3. Press `C` to write a note on the selected lines, then `Y` to copy every note for your agent.

| Key | Action |
| --- | --- |
| `←` `→` or `H` `L` | Previous or next prompt |
| `J` `K` | Next or previous hunk |
| `N` | Next reverted hunk, in another prompt if there is none here |
| `R` | Mark this point reviewed, or clear it |
| `1` `2` `3` | This prompt, Since review, vs HEAD |
| Click, Shift-click | Select a line or a range |
| `C`, then `Enter` or `Esc` | Write a note, then save or cancel |
| `Y` or `⌘C` | Copy for agent |
| `A` | Copy every reverted hunk in this view, with your notes |
| `U` | Undo the last checkpoint or note change; again to redo |
| `S` | Choose another session: this project first, then all others |
| `⌘R` | Read the log and files again |

Click a bar in the timeline to jump to that prompt. Times are on your computer's clock. A note you are writing stays open while you move around.

An open session updates by itself, usually within a few seconds, while the agent works. Your place, checkpoint and notes stay as they are.

`Reverted` means the code went back to what it was when the session began. RedReel takes that from the log, or from the commit that was current at the time. Edits by subagents count toward the prompt that started them. Files in other repositories and worktrees are compared with their own repository.

Without a Git repository, the start of the session stands in for `HEAD`.

## Saved reviews

RedReel saves the checkpoint and notes of each session as you change them and restores them the next time you open that session. They are in `$XDG_STATE_HOME/redreel/`, or `~/.local/state/redreel/` when that is not set. RedReel never writes to your session logs or your repositories.

Each session has two files named after a hash of its log's path, so a log you move starts clean: `HASH.json` holds the notes and `HASH.json.checkpoint` the checkpoint. They contain copies of reviewed code, so new files are readable only by you. Delete both to forget that review. If RedReel cannot read one, it warns you, keeps it with a `.bad` ending and starts without it. Reviews saved by older versions in one file still open.

**Clear notes** removes every note of the session, including notes on lines that are no longer in the diff.

## Measured scroll cost

One run of `--bench-scroll` on an Apple M3: 50,000 highlighted lines, 600 frames, 1200×800 pt at 2x. Every tenth frame jumps far away in the file. These are offscreen timings, **not on-screen frame rates**.

| | p50 | p95 | p99 | max |
| --- | --- | --- | --- | --- |
| Text node per token, lexed every frame: build, layout, encode | 643 µs | 723 µs | 742 µs | 879 µs |
| Highlighting cached, painted as flat marks: build, layout, encode | 99 µs | 162 µs | 262 µs | 285 µs |
| Whole app window: build, layout, encode | 150 µs | 183 µs | 341 µs | 1010 µs |
| Whole app window, plus waiting for the GPU | 3.9 ms | 6.1 ms | 7.1 ms | 8.4 ms |

RedReel uses the cached form. Highlighting 50,000 lines up front took 36 ms. GPU times vary between runs.

## Known limits

- If two windows show the same session, the last one to save wins.
- Logs do not record what shell commands did to files. RedReel infers those changes from gaps between recorded edits and marks them **unrecorded**.
- When a log does not prove a file's full contents, only its recorded hunks are shown, and the file is counted as not comparable.
- This is common in Codex sessions, because Codex logs only the changed lines. RedReel needs the file or its repository to still be there to work out the rest.
- Codex compresses older logs to `.zst`. RedReel does not read those, and it shows a file Codex renamed under its old name.
- Moves are detected only for whole blocks. Notebook edits are not read.
- Wide characters such as Korean or Japanese can drift from the column grid in code rows.
- Code rows are painted directly, so screen readers cannot read them yet.
- Some Git storage formats, such as reftable, are not supported. RedReel says so and falls back to the session start.

## License

[MIT](./LICENSE)
