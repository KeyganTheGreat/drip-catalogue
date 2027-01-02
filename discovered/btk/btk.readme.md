<p align="center">
  <img src="docs/assets/hero.svg" width="100%" alt="BTK · Blood Token Killer">
</p>

<p align="center">
  <strong>Save tokens and keep more context.</strong><br>
  BTK shrinks terminal output and searches files, logs, and past sessions locally.<br>
  For Claude Code, Codex, Cursor, and <a href="docs/compatibility.md#host-coverage">more</a>.
</p>

<p align="center">
  <a href="docs/v06-benchmarks.md#tool-context"><img height="26" src="docs/assets/output.svg" alt="55% less context per task on average across nine tasks"></a>
  <a href="#speed"><img height="26" src="docs/assets/search.svg" alt="5.39× faster warm search than Context Mode"></a>
  <a href="#speed"><img height="26" src="docs/assets/recovery.svg" alt="2.47× faster full log recovery than RTK"></a>
  <a href="#package-size"><img height="26" src="docs/assets/size.svg" alt="47% smaller install than RTK and Context Mode combined on Apple silicon"></a>
</p>

<p align="center">
  <a href="#install"><strong>Install</strong></a> &nbsp;·&nbsp;
  <a href="#track-your-savings">Dashboard</a> &nbsp;·&nbsp;
  <a href="#see-it-work">Demo</a> &nbsp;·&nbsp;
  <a href="#speed">Benchmarks</a> &nbsp;·&nbsp;
  <a href="docs/guide.md">Docs</a>
</p>

## Install

For macOS and Linux. No API key needed.

```sh
curl -fsSL https://github.com/lhqezio/BTK/releases/latest/download/install.sh | sh
export PATH="$HOME/.local/bin:$PATH"
```

Already using BTK? Run the same installer to [upgrade](docs/install.md#upgrade), then restart your agent.

First install? Run the command for your agent, then restart it.

| Agent | Setup |
|---|---|
| Claude Code | `btk init --install --agent claude` |
| Codex | `btk init --install --agent codex` |
| Cursor | `btk init --install --agent cursor` |
| OpenCode | `btk init --install --agent opencode` |

Claude Code and Cursor automatically run supported commands through BTK. In Codex and OpenCode, tell your agent to use `btk` for terminal commands. In Codex, review `/hooks` once to make large command results searchable automatically.

[More agents](docs/compatibility.md#host-coverage) · [Download binaries](https://github.com/lhqezio/BTK/releases/latest) · [Inspect the installer](https://raw.githubusercontent.com/lhqezio/BTK/v0.6.0/install.sh) · [Setup and uninstall](docs/install.md)

## Where you save tokens

| When your agent… | BTK gives it… |
|---|---|
| Reviews a pull request | A shorter diff with the changed files and lines |
| Runs tests or builds | The failures, error messages, and exit code |
| Reruns a test suite | New and changed failures, plus a count of unchanged ones |
| Reads a large file or log | The matching function, error, diff hunk, or JSON record |
| Picks up another agent’s work | Searchable results from the same checkout |
| Needs a detail the summary left out | The saved output of a failed command, without running it again |
| Picks up an earlier session | A short recap and access to saved decisions |

You can use BTK directly in your terminal, too.

```sh
btk git diff             # Review code
btk pytest               # Run tests
btk err npm run build    # See errors
btk ctx index build.log  # Save a log
btk ctx search timeout   # Search it
btk ctx resume           # Get a recap
btk gain                 # See how many tokens you saved
```

Across [nine tasks](docs/v06-benchmarks.md#tool-context) in this repo, tool results used **55% less context on average**. BTK cut a Git diff by **25%**, two test runs by **71% and 97%**, and a documentation lookup by **97%**.

## Track your savings

Run `btk gain` to see estimated token savings across commands, searches, and sessions. BTK subtracts every reply your agents read back.

<p align="center">
  <img src="docs/assets/gain.gif" width="756" alt="Animated btk gain dashboard showing an estimated 196,217 tokens saved, a breakdown by feature, and confetti around the counter.">
</p>

Press `1`–`4` to explore, `c` for confetti and `q` to quit. Use `btk gain --text` for a [text report](docs/guide.md#usage-reports).

**[Readback](docs/guide.md#how-much-hidden-output-did-agents-need-later)** shows how much hidden text agents actually needed. If two agents read the same 200 bytes out of 10,000 omitted, readback is **2%**.

## Share runs across agents

**One log, two agents.** Agents in the same checkout can search each other’s saved runs. BTK remembers what each conversation has already seen.

Here, one agent runs the [sample suite](examples/checkout.sh) twice. The other checks whether test 5,555 passed.

```sh
BTK_SESSION=debug btk test sh examples/checkout.sh
BTK_SESSION=debug btk test sh examples/checkout.sh
BTK_SESSION=review btk ctx search case_05555
```

The first agent sees `Rerun: 1 unchanged`. The second finds `test checkout::case_05555 ... ok` without running the suite.

In our [two-agent test](docs/v06-benchmarks.md#against-the-control-build), sharing one log used **52.6% less context** and took **52.9% less time** than indexing it separately. [How it works](docs/guide.md#working-across-conversations)

## See it work

One test fails out of 10,001. Your agent gets the failure in **5 lines**. BTK keeps all **10,004 lines** on your machine.

<p align="center">
  <picture>
    <source media="(max-width: 600px)" srcset="docs/assets/demo-mobile.svg">
    <img width="100%" src="docs/assets/btk.svg" alt="BTK shows the failing checkout test, the assertion and a command to recover the full log.">
  </picture>
</p>

Try the [sample suite](examples/checkout.sh). It fails on purpose.

```sh
curl -fsSL https://raw.githubusercontent.com/lhqezio/BTK/main/examples/checkout.sh | btk test sh
```

The summary leaves out the passing tests. To check whether test 5,555 passed, search the saved log using the first eight characters of the recovery ID.

```sh
btk recall 831f59c9 --full |
  btk ctx index - --source checkout
btk ctx search case_05555 \
  --source checkout
```

The search brings back the missing line.

```text
test checkout::case_05555 ... ok
```

[Verify every byte of the recovered log](tests/demo.sh)

## Speed

BTK is written in [Blood](https://blood-lang.org/), including its local search engine and database.

<p align="center">
  <a href="docs/v06-benchmarks.md#speed-and-size"><img src="docs/assets/speed-search.svg" width="367" alt="BTK versus Context Mode. Warm search took 0.31 vs 1.67 ms. Bulk indexing took 23.14 vs 75.83 ms."></a>
  <a href="docs/v06-benchmarks.md#speed-and-size"><img src="docs/assets/speed-recovery.svg" width="367" alt="BTK versus RTK. Full recovery took 3.26 vs 8.04 ms. A failed command plus recovery took 17.22 vs 21.76 ms."></a>
</p>

Median times on an Apple M3 Pro with BTK, Context Mode 2.2.26, and RTK 1.4.0. Shorter bars are faster. [Raw results and reproduction steps](docs/v06-benchmarks.md#speed-and-size)

Compared with a [BTK control build](docs/v06-benchmarks.md#against-the-control-build) that already filters commands and searches files, four routine workflows used **43.9% less context**. All five workflows, including full log recovery, took **21.4% less time**. All 200 recovered logs matched the originals byte for byte.

## Package size

On Apple silicon, **BTK takes 47% less space than RTK and Context Mode combined**. The full install includes the CLI, proxy, and fetch helper.

<p align="center">
  <a href="docs/v06-benchmarks.md#speed-and-size"><img src="docs/assets/size-download.svg" width="367" alt="Compressed package size on macOS ARM64. BTK 6.02 MB versus 8.20 MB combined."></a>
  <a href="docs/v06-benchmarks.md#speed-and-size"><img src="docs/assets/size-installed.svg" width="367" alt="Installed size on macOS ARM64. BTK 11.33 MB versus 21.33 MB combined."></a>
</p>

BTK needs no Node.js runtime. We excluded Node.js from the Context Mode total. [Package measurements](docs/v06-benchmarks.md#speed-and-size).

## More features

- **Give your agent local search.** [Nine MCP tools](docs/guide.md#search-and-session-memory) let it index folders, search output, run batches, and resume sessions.
- **Save room in long sessions.** BTK skips repeated excerpts and trims optional details when context runs low.
- **Learn what to keep.** If agents keep looking up a missing stack frame, BTK tries including it. It rolls back if that stops saving context. [Inspect or reset learning](docs/guide.md#working-across-conversations).
- **Customize what your agent sees.** [Chain filters or write a Blood plugin](docs/guide.md#filters-pipelines-and-blood-plugins). You can also [send tasks to a local model](docs/guide.md#local-model-tasks) or [compress tool results through the relay](docs/guide.md#local-model-relay).

BTK sends no usage telemetry. Saved logs are local and unencrypted. MCP file access, network access, and code execution are opt-in. Code runs with your permissions. [Security guide](SECURITY.md)

## Build from source

Install [Blood 0.0.30](https://github.com/anomalyco/blood/releases/tag/v0.0.30), Make and `patch`.

```sh
git clone --branch v0.6.0 https://github.com/lhqezio/BTK.git
cd BTK
make
./btk --help
```

To use this build with your agent, copy `btk` to a directory on your PATH before running [setup](#install).

[Contributing](CONTRIBUTING.md) · [Run the demo](examples/checkout.sh)

## Credits

BTK builds on [RTK](https://github.com/rtk-ai/rtk) for command filtering and recovery, and [Context Mode](https://github.com/mksglu/context-mode) for search and session memory. It includes RTK’s Apache-licensed filter definitions and pipeline profiles.

[Apache 2.0](LICENSE) · [Third-party notices](third_party/NOTICE)
