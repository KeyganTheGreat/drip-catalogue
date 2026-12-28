# styptic

**Your AI coding agent has been saving your API keys. Find them in seconds.**

Claude Code, Codex, Cursor and the rest write every session to disk as plain text. If a key was ever pasted into a chat, or an agent ran `cat .env`, that key is still sitting in a log file. styptic finds it.

![styptic listing four leaked keys from fake demo history](assets/term.png)

One 700 KB program, written in [Blood](https://github.com/anomalyco/blood). It only reads, and it has no network access.

## Install

```sh
curl -fsSL https://raw.githubusercontent.com/Anishpras/styptic/main/install.sh | sh
styptic
```

macOS (Apple silicon) and Linux (x86-64, arm64). You don't need Blood installed.

## Use

```sh
styptic              # scan every agent's history
styptic ~/project    # scan any file or folder
styptic --all        # list every file that holds each key
styptic --json       # for scripts
```

It exits with 0 if nothing was found, 1 if something was, and 2 if a path could not be read.

It looks at Claude Code (including `~/.claude-*` profiles), Codex, Cursor, OpenCode and Gemini / Antigravity. It knows about 40 kinds of secret: Anthropic, OpenAI, OpenRouter, AWS, GitHub, GitLab, Stripe, Slack, Google, npm, PyPI, Hugging Face, database URLs with passwords, private keys, unexpired login tokens and more. The list is in [`rules.blood`](rules.blood).

### Stop keys before they get in

This Claude Code hook blocks a prompt that contains a key. Add it to `~/.claude/settings.json`:

```json
{
  "hooks": {
    "UserPromptSubmit": [
      { "hooks": [{ "type": "command", "command": "styptic - >&2; [ $? -eq 1 ] && exit 2 || exit 0" }] }
    ]
  }
}
```

## Why not use an existing scanner?

They are built for source code, and agent logs trip them up. Logs are JSON, so a line break is stored as the two characters `\n`:

```
"cat key.txt\nsk-ant-api03-..."
```

Most scanners only accept a key at a word boundary. Here the character before `sk-ant-` is the letter `n`, so there is no boundary and the key is skipped. styptic understands these escapes, including JSON inside JSON and terminal colours.

![Bar charts of keys found and scan time for five scanners](assets/chart.png)

| | Keys found, stored 20 ways | Keys in agent history | Decoys flagged | Time for 480 MB |
|---|---:|---:|---:|---:|
| **styptic** 0.1.1 (Blood) | **570 / 600** | **300 / 300** | **0 / 100** | **0.08 s** |
| Betterleaks 2.0.3 (Go) | 399 / 600 | 174 / 300 | 20 / 100 | 0.17 s |
| TruffleHog 3.101.0 (Go) | 394 / 600 | 162 / 300 | 0 / 100 | 1.30 s |
| gitleaks 8.30.1 (Go), archives on | 363 / 600 | 174 / 300 | 10 / 100 | 6.88 s |
| Nosey Parker 0.24.0 (Rust) | 246 / 600 | 72 / 300 | 16 / 100 | 0.43 s |

- **Stored 20 ways** is 600 small files. Each holds one key in a layout such as an `.env` line, a numbered line, a URL, coloured output or nested JSON.
- **Agent history** is 400 larger files, 60 of them `.zst`, the format Codex uses for old sessions. 300 hold a key and 100 hold a decoy.

**Read this table with care.**

- The author of styptic wrote the tests. They use ten common key types, all of which styptic supports. The other tools know hundreds more.
- styptic misses every key that is inside base64. Betterleaks and gitleaks find those, and TruffleHog finds most of them.
- Some decoys are a judgement call. The ones Betterleaks flags are Stripe test keys and a database password for `localhost`, which you may want to hear about.
- On keys in plain spots, such as an unquoted `.env` line, Betterleaks and gitleaks found everything too. For a git repository, use one of those or TruffleHog.
- This compares tools, not languages. The others check far more rules. A plain ripgrep (Rust) search for the same key prefixes is faster than styptic, at 0.04 s on the uncompressed files.

styptic was also run on the source of Kubernetes, Django and VS Code (692 MB). It reported 115 distinct secrets, all of them in test code.

Times are the median of 2 to 7 runs on an Apple M4 Pro, with TruffleHog's online verification off. To reproduce:

```sh
python3 bench/make_corpus.py /tmp/corpus 1.2
python3 bench/make_corpus.py /tmp/layouts layouts
python3 bench/run.py /tmp/corpus styptic=$(which styptic) gitleaks=$(which gitleaks)
python3 bench/run.py /tmp/layouts styptic=$(which styptic) gitleaks=$(which gitleaks)
```

## Can I trust it with my keys?

- **It can't send them anywhere.** A Blood package declares what it may touch, and the compiler refuses the rest. [`package.blood`](package.blood) lists files, environment, terminal, clock and threads. There is no network and no way to start another program. Add a network call and the build fails.
- **It never prints a full key.** You see the first and last four characters. For database URLs you see everything except the password.
- **It never changes a file.** You decide what to delete.

Blood itself is a very young, pre-alpha language and its safety checks have [known gaps](https://github.com/anomalyco/blood/blob/dev/.github/SECURITY.md). That guarantee is only as good as its compiler.

## What it misses

- Keys with no fixed prefix, such as a bare password or an AWS secret access key.
- Keys inside base64, such as a Kubernetes secret or a Basic auth header.
- Keys split in two by the internal layout of a SQLite file, which Cursor and OpenCode use.
- Text inside images.

Found a key? Revoke it where it was issued. Deleting the log is not enough, because the key was also sent to the model provider.

## Post about it

Anyone can write about styptic, no need to ask. Copy any of this and change it however you like. The images are [`card.png`](assets/card.png) (1280 × 640), [`chart.png`](assets/chart.png) and [`term.png`](assets/term.png).

**One line**

```text
styptic finds the API keys your AI coding agent saved to disk.
```

**X, Bluesky, Threads**

```text
Your AI coding agent has been saving your API keys.

Claude Code, Codex and Cursor keep old sessions on disk. Paste a key once and it stays there.

styptic finds them in seconds. Free, open source, no network access.

https://github.com/Anishpras/styptic
```

**LinkedIn, Reddit, newsletters**

```text
AI coding agents keep a copy of every session on your disk. If you ever pasted an API key into one, or it read your .env file, that key is probably still there in plain text.

styptic is a small free tool that finds them. It reads the history of Claude Code, Codex, Cursor, OpenCode and Gemini, and shows you which keys to revoke.

It can't send your keys anywhere: it is written in Blood, a new language where the compiler blocks network access unless a program declares it.

In the author's own test it found 570 of 600 planted keys. The next best scanner found 399, mostly because agent logs store line breaks in a way that hides the key.

https://github.com/Anishpras/styptic
```

**Hacker News title**

```text
Styptic: find API keys your AI coding agent saved to disk
```

Three things to keep right:

- The benchmark numbers come from the author's own synthetic test, so please say so.
- It is not "faster because of Blood". See the notes under the table.
- Before you share a screenshot of your own scan, crop it. Keys are masked, but file paths and database hosts are not.

## Build from source

With Blood 0.0.25: `blood test && blood build --release styptic.main -o styptic`

## License

MIT
