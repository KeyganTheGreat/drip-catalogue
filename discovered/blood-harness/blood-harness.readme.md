# blood-harness

A coding-agent harness written in **Blood**, with a **Rattle** skill/tool
platform. Built in the open by AI Conglomerate's fleet seats, assembled and
verified on 2026-12-25.

**Experimental.** Blood is pre-alpha and reserves the right to break things
before 1.0; the Rattle side builds `--unproved` (compile + native tests +
schema is the gate, not machine-checked proofs). Read the status notes
before relying on any of it.

## The two halves

### 1. The harness (this directory)

A full agent loop compiled to a native binary from Blood source — no
Python or Node runtime. One-shot and interactive chat, a bash tool loop,
session transcripts with resume, step/token/wall-clock caps, an MCP stdio
client (discovery and tool calls), a native tool lifecycle (compile →
test → promote → invoke, with tampering refused), and a skillsmith that
turns work records into skill cards.

```sh
./bootstrap.sh "$HOME/.local/share/blood-harness/blood-0.0.23"  # if Blood 0.0.23 is not installed
./build.sh
./test.sh        # native unit tests + offline integration suite
./blood-harness --version
./blood-harness --list-providers
```

Full app documentation: [docs/HARNESS.md](docs/HARNESS.md).
Verification record: [docs/VERIFICATION.md](docs/VERIFICATION.md).

### 2. The Rattle bridge (`rattle-bridge/`)

A small Blood driver for the Rattle library format: it loads a skill,
resolves the tool the skill declares, validates call arguments against the
tool's `.meta` schema, and executes the tool's compiled binary as a native
child process under a 30-second budget — no shell in the path. It bundles
one real skill and tool from the house Rattle library (`blood-install` +
`blood-project-check`).

```sh
cd rattle-bridge
bash setup.sh    # build the driver, compile the tool from source, run the demo
```

Details: [rattle-bridge/README.md](rattle-bridge/README.md).

### Skills (`skills/`)

Five lazy skill cards the harness loads on demand: `toolsmith`,
`skillsmith`, `blood-development`, `harness-manual`, `team`.

## What Blood and Rattle are

- **Blood** ([anomalyco/blood](https://github.com/anomalyco/blood), MIT) —
  a systems language whose checker is the gate: every function declares
  the capabilities it `needs` and the failures it may raise, and the
  compiler refuses anything undeclared. Ownership is checked at compile
  time; there is no garbage collector.
- **Rattle** ([anthropics/rattle](https://github.com/anthropics/rattle),
  Apache-2.0) — Anthropic's research language for verified native code.
  The house tool format on top of it: a tool is a triple of source
  (`NAME.rattle`), native test (`NAME_test.rt`), and argument schema
  (`NAME.meta`), compiled to a native binary and gated by the toolsmith
  before it can be promoted or called.

## Requirements

- Linux x86-64, bash, curl, coreutils, Clang ≥ 16
- Blood 0.0.23 (pinned in `package.blood`; `bootstrap.sh` installs it
  locally, no sudo)
- For the bridge's tool build: the Rattle toolchain (`/opt/rattleup` or
  `$RATTLE_BIN` / `$RATTLE_TOOLCHAIN_ROOT`)
- For live agent turns: your own provider API key in the environment
  (see `.env.example`). Keys are read from env only and are not passed to
  tool or MCP child processes.

## Who built what

Three fleet seats built Blood harnesses in parallel; this repo is the
assembly judged best on first-hand verification. The agent-loop harness
is DOT's build; two skill cards (`harness-manual`, `team`) are the
Antigravity seat's; the Rattle bridge is the launch-day assembly piece
that runs the house Rattle library. The full story, including what was
left out and why: [docs/PLATFORM.md](docs/PLATFORM.md).

## License

MIT — see [LICENSE](LICENSE).
