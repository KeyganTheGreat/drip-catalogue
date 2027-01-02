<p align="center">
  <img src="docs/assets/banner.svg" alt="superblood — the coding agent that survives quota limits, guards your secrets, and takes approvals from Telegram. Pre-alpha: not safe for real keys." width="100%">
</p>

<p align="center">
  <img alt="Status: pre-alpha" src="https://img.shields.io/badge/status-pre--alpha-ff1739?style=flat-square">
  <img alt="Release: v0.1.0-alpha.1 prerelease" src="https://img.shields.io/badge/release-v0.1.0--alpha.1_prerelease-090909?style=flat-square">
  <img alt="Blood 0.0.30 pinned" src="https://img.shields.io/badge/Blood-0.0.30_pinned-090909?style=flat-square">
  <img alt="Linux-first" src="https://img.shields.io/badge/platform-Linux--first-090909?style=flat-square">
  <img alt="Unit tests 175 of 175" src="https://img.shields.io/badge/unit_tests-175%2F175-090909?style=flat-square">
  <img alt="Mock eval 348 of 348" src="https://img.shields.io/badge/mock_eval-348%2F348-090909?style=flat-square">
  <a href="LICENSE"><img alt="License: MIT" src="https://img.shields.io/badge/license-MIT-090909?style=flat-square"></a>
</p>

<p align="center">
  <strong>English</strong> ·
  <a href="docs/i18n/id/README.md">Bahasa Indonesia</a> ·
  <a href="docs/i18n/zh-Hans/README.md">简体中文</a> ·
  <a href="docs/i18n/zh-Hant/README.md">繁體中文</a>
</p>

# superblood

**The coding agent that survives quota limits, guards your secrets, and
takes approvals from Telegram — written in [Blood](https://blood-lang.org).**

Your quota pack runs out mid-task. The model greps your `.env`. You are on
your phone, not at the terminal. superblood is built for exactly that day:
a 429 switches model and explains itself instead of killing the task,
credential paths are denied in every mode and tool output is
secret-redacted before the model sees it, and the full coding chat —
approvals included — runs through your own Telegram bot or a local Web UI.
Every task declares up front what it may touch; anything outside that
scope stops and asks, on the record.

Quota awareness alone is not the pitch. It is one leg of three:
**quota/429 survival + a credential hard floor + supervision from your
phone**, on a cheap VPS, with any OpenAI-compatible model, in four
languages. That combination is the bet.

> [!WARNING]
> **Pre-alpha. `v0.1.0-alpha.1` is published as a Linux x86_64 prerelease
> (not marked latest); `v0.1.0-alpha.2` is also published; this tree is post-alpha.2 staging. superblood is not yet safe to use with real API keys.** Do not point it at real credentials, real workspaces,
> or production machines. The repository is public from day one so the design
> and the work happen in the open, not because the software is ready. A
> release will say so explicitly when that changes; until then, treat every
> command below as a staging build for evaluation with throwaway keys and
> disposable workspaces only.

## See the three moments

These are the moments superblood exists for. Each is mock-tested today
(175/175 unit tests, 348/348 mock eval checks); real-Telegram and
real-model proof are still open gates, named in the status table.

```text
1. QUOTA DIES MID-TASK        provider returns 429
   -> fallback model takes over, reason printed + logged, work kept
   -> quota panel labels every number: provider_header / manual / local

2. MODEL REACHES FOR SECRETS  read .env / grep finds a key
   -> credential path DENIED in every mode, even a Telegram approval
   -> secret-shaped tool output is redacted before the model sees it

3. YOU ARE NOT AT THE DESK     approval needed, diff ready
   -> full diff arrives in your Telegram bot, approve by hash-bound tap
   -> out-of-scope actions ask, labeled; widening never persists
```

## Why superblood

- **Quota you can audit.** Remaining requests, RPM, pack, and reset are shown
  only when a source reports them, and every figure carries its source:
  `provider_header`, `manual`, or `local`. No quota endpoint is assumed and
  no number is invented. A hard per-task budget stops the loop before the
  pack does.
- **A 429 is an event, not a death.** When a provider rate-limits a request,
  the fallback chain switches model and explains itself (origin,
  destination, reason) in the terminal and in the event log. Zero hidden
  retries.
- **Scope-lock before tools.** Paths, tools, hosts, budget, time, and
  provider are declared up front for each task and enforced by policy code.
  Tools outside the scope are not even offered to the model. Anything outside
  stops and asks, labeled out of scope; widening is hash-bound, recorded, and
  never persists into the next task.
- **A credential hard floor.** Credential paths are denied in every mode,
  including approvals tapped in Telegram or the Web UI. Tool output is
  secret-redacted and prompt-injection-flagged before it reaches the model.
  [bloodwall](https://github.com/yanstd888/bloodwall) is the security core
  of this design, not a plugin bolted on later.
- **Edits that refuse to go stale.** `read`/`grep` tag every line with a
  `lineno#hash` anchor; `edit` can target that anchor and is rejected if
  the file changed since the read, instead of landing on the wrong line.
  A token-budgeted `repomap` tool (and `superblood map`) gives the model
  a symbol/file index to orient without reading whole files.
- **Write subagents that cannot touch your tree.** `delegate` runs a
  one-level write child in an isolated git worktree, confined to a write
  slice intersected from the parent scope (no bash, no network, capped
  budget/RPM debited from the parent). Its patch merges back only with
  an approval bound to the patch hash; conflicts (parent HEAD moved,
  dirty-file overlap) are rejected with your tree untouched, and the
  worktree is always cleaned up.
- **Supervision beyond the terminal.** Full coding chat from your own
  Telegram bot, a local Web UI bound to `127.0.0.1` only, and a TUI, all
  behind the same policy, scope-lock, and approval rules. No telemetry, no
  account, sessions stay on your machine.
- **Four languages from the start.** The core UI catalog, this README, and
  the docs ship in English, Bahasa Indonesia, Simplified Chinese, and
  Traditional Chinese, with key-parity tests. Native review of the safety
  strings is still owed before v0.1.0.

What superblood deliberately does not do: hosted/cloud operation, silent
retries, telemetry, lock-in to the maintainer's services, or safety claims it
has not proven yet. The [status table](#status-at-a-glance) names the gaps.

## Status at a glance

M0–M6 are build order, not released versions. The core, surfaces, hardening,
mock eval, installers, and four-language Pages landing are staged in this
repository. **Published so far: the `v0.1.0-alpha.1` Linux prerelease and
the four-language Pages landing at yanstd.dev/superblood/. `v0.1.0-alpha.2` is also published; this tree is post-alpha.2 staging.**

| Area | State |
| --- | --- |
| Agent loop, tools, policy, scope-lock (Linux) | Built from source; unit tests 175/175, mock eval 348/348 |
| Prompt/tool contracts + loop gates | Built (staging); base workflow prompt + per-model-family delta and tool descriptions adapted from OpenCode (MIT, see `THIRD-PARTY-NOTICES.md`), prompt budget normal ~1497 / lean ~1120 est. tokens (compacted after A/B profiling; secondary tool schemas offered only when the task signals subagent/planning work), `temperature=0` always sent explicitly (config `provider.temperature`; `reasoning_effort` only when set); verify gate (dirty finish labeled `unverified`), `finish_reason=length` never executes truncated calls, doom-loop guard, read-before-edit enforced; **mock-tested only, no real-model quality claim** |
| Streaming chat via curl, quota panel, 429 fallback | Built; key only in the curl stdin config |
| Sessions, checkpoint, `undo`/`rewind` | Built; append-only, exportable |
| SKILL.md, MCP stdio, hooks | Built; hash-pinned, consent-gated |
| Telegram chat, local Web UI, TUI | Built; real Telegram/BotFather and browser-verified Web UI **not claimed** |
| Hashline edit anchors + repo map | Built; stale-anchor edits rejected, `repomap`/`superblood map` hard-capped by token budget, protected/binary files skipped |
| Delegate write subagent (`delegate` tool) | Built (staging); isolated git worktree + parent-scope write slice, hash-bound merge-back approval, conflicts rejected, cleanup on every path; mock-provider tested only |
| ACP v1 stdio server (`superblood acp`) | Minimal initialize/session/prompt/cancel + permission requests through the same policy/scope-lock gate; **mock-client tested only, real editor compatibility not claimed** |
| Headless PR review (`superblood review`) | Built (staging); read-only local `git diff` (external-diff/textconv disabled), deterministic rules, no network/model required, structured JSON findings, `--fail-on` exit gate, optional model JSONL merged as validated data; **no hosted PR integration claimed** |
| Config import (`superblood config import`) | Built (staging); OpenCode/Claude Code public config shapes converted to a superblood TOML fragment on stdout, conversion only tightens, secret values never copied, executable definitions (MCP/hooks/plugins) reported by name only, nothing written |
| Other channels (Slack/Discord/Matrix/webhook/CI comment) | **Design only** in `docs/channels.md`; not implemented, not claimed |
| Cron/heartbeat (`superblood cron\|heartbeat list\|run-once`) | Built (staging); declarative `[cron]` + `[schedule.*]` config, double opt-in default off, UTC cron/interval, per-job scope+budget locked, missed skip/coalesce, anti-overlap lock, state+events; **no daemon loop** (external timer calls run-once), mock-clock tested only |
| Installers (Linux/macOS/Windows) | Mandatory SHA256 checks; Linux archive exists for published `v0.1.0-alpha.1` (pass `--version 0.1.0-alpha.1`); no macOS/Windows archive; post-alpha.2 staging unpublished |
| macOS / Windows sandbox and clean-machine install | **Not proven, not claimed** |
| IME/CJK terminal handling | **Not claimed** |
| Anthropic-compatible providers | **Not claimed** until proven |
| Lay-user test (installer + wizard, no terminal) | **Not passed yet**; no lay-friendly claim |
| Real-model coding eval, named-harness benchmark | **Not run**; mock numbers only, see [Benchmark](#benchmark-honest-loss-included) |

Full record: [CHANGELOG.md](CHANGELOG.md).

## Install

The published build is the `v0.1.0-alpha.1` Linux x86_64 prerelease
(evaluation only, not marked latest). `v0.1.0-alpha.2` is also published; this tree is post-alpha.2 staging.

**Build from source (evaluation only).** You need
[Blood](https://github.com/anomalyco/blood) **0.0.30**, the version this
repository pins, plus `curl` and `git`. `bubblewrap` (`bwrap`) is used to
sandbox bash on Linux when present.

```sh
git clone https://github.com/yanstd888/superblood
cd superblood
blood test    # unit tests: 175/175 at the time of writing
blood check
blood build
```

`blood lint` is clean (0 findings) at the time of writing. The examples below call the
built binary `superblood`.

**Staged installers.** `install.sh` (Linux), `install-macos.sh`, and
`install.ps1` (Windows) already enforce their release-day rules: SHA256
verification against the release `SHA256SUMS` with no skip flag, HTTPS-only
downloads, no sudo/admin, and a post-install `superblood doctor` that must
pass. Pass an explicit published version (today:
`--version 0.1.0-alpha.1` on Linux); with no version the installer stops
and says so instead of guessing. The macOS and Windows installers additionally refuse to run without
an explicit unverified acknowledgement: clean-machine install, sandbox,
Gatekeeper/notarization, and SmartScreen/signing are unproven there.

## Quickstart

Use a throwaway key and a disposable workspace. Seriously: see the warning
at the top.

```sh
superblood doctor     # curl/git/bubblewrap, config, prompt budget, i18n parity
superblood setup      # guided: language, provider, key file (mode 600), test
superblood chat "hello"
superblood quota      # every figure labeled: provider_header / manual / local
```

`setup` writes `~/.config/superblood/config.toml`
(`SUPERBLOOD_CONFIG` overrides the path). The provider base URL must be
`https://`; plain `http://` is accepted only for `127.0.0.1`/`localhost`
gateways, and embedded credentials in the URL are rejected. Project config
may only tighten policy: provider and key settings are global-only.

Then the agent loop, inside a git workspace you can afford to lose:

```sh
superblood run "fix the failing parser test"   # approvals on, scope declared first
superblood exec "summarize this repo"          # headless, read-only by default, JSON out
superblood undo                                # restore the last git checkpoint
superblood sessions                            # append-only local sessions
superblood scan                                # trust-scan extensions; executes nothing
```

### Commands

| Command | What it does |
| --- | --- |
| `version` · `help` | Print version / usage, including the pre-alpha status |
| `doctor` | Check curl/git/bubblewrap, config, prompt budget, i18n parity |
| `config check` | Parse the config file; strict, no silent fallback to looser settings |
| `setup` | Guided setup: language, provider, key file (600), connection test |
| `chat <prompt>` | One streaming request via curl; TTFT and tokens/sec shown |
| `quota` | Source-labeled quota panel; no endpoint assumed |
| `run [--skill NAME] [--mcp SERVER] [--scope-tool server__tool] <prompt>` | Agent loop with approvals and per-task scope-lock |
| `exec <prompt>` | Headless; plan/read-only by default, JSON output, out-of-scope denied instead of asked |
| `review [--staged\|--base REF\|--diff-file PATH\|--stdin] [--fail-on high\|medium\|low\|never] [--model-jsonl PATH]` | Headless PR review of a local diff: read-only, deterministic rules (secrets, credential paths, TLS-off, pipe-to-shell, unpinned `@latest`, …), no network/model required, one JSON object of structured findings; exit 1 at/above `--fail-on` (default `high`), 2 on error |
| `config import [--from opencode\|claude] <path>` | Convert an OpenCode/Claude Code config to a superblood global-config TOML fragment (stdout; report on stderr). Only tightens (allow/bypass → ask, deny Edit → plan), secret values never copied (`{env:VAR}` / secret env names become `key_env` by name), MCP/hooks/plugins named but not imported, nothing written |
| `sessions` · `session show\|fork\|export\|import\|compact <id>` | Persistent append-only sessions; import rejects secret-bearing content |
| `scan` · `extensions` | Trust-scan / list skills, MCP servers, hooks with pin status; executes nothing |
| `undo` · `rewind` | Restore the last git checkpoint; files born after it move to a restorable trash |
| `daemon status\|pair\|unpair\|rotate\|workspace …` | Daemon and Telegram pairing/allowlist management |
| `daemon telegram-once` · `daemon run [--polls N]` | Telegram full coding chat |
| `ui serve [--port N] [--workspace DIR] [--lan HOST]` | Local Web UI on `127.0.0.1` |
| `tui [--cols N]` | Terminal UI on hash-pinned `pkg/tui`; IME not claimed |
| `acp [--mode plan\|ask\|auto-edit]` | ACP v1 stdio server; mock-client tested only |
| `cron\|heartbeat list\|run-once [--now EPOCH] [--job NAME]` | Opt-in schedules (default off); `--now` is a labeled mock clock |
| Roadmap surfaces (staging) | LSP diagnostics codec (`superblood lsp list`, global-only config, hash-pin consent, diagnostics are data only; **real server unproven, nothing spawned by list**), approval-gated memory (`memory propose/list/approve/reject/context`, never written silently), session fork tree (`session tree`), scope-narrowing recipes (`recipe list/render`), approval-gated skill drafts (`skill draft/pending/approve/reject`, never auto-installed); desktop shell is design-only in `docs/desktop-shell.md` |

Tools available to the model (`read`, `edit`, `write`, `bash`, `grep`,
`glob`, `repomap`, `todo`, a read-only `explore` subagent, and a `delegate`
write subagent confined to an isolated git worktree slice — both one level,
capped budget/RPM, scope intersected with the parent) are offered per task
from the declared scope. In plan-only scope and plan mode, write tools and
both subagents are not offered at all.

## Scheduled runs (cron / heartbeat, opt-in)

Schedules are declarative config and **off by default twice over**: the
global `[cron]` switch and each job's own `enabled` must both be `true`.
There is no daemon loop in this build — an external timer (system cron, a
systemd timer, or you) calls `superblood cron run-once`, which evaluates
the declared jobs, runs each due job headless and unattended inside its
locked scope, and records state plus events. `--now EPOCH` is a labeled
mock clock for tests; cron expressions are 5-field **UTC**.

```toml
[cron]
enabled = true

[schedule.nightly]
enabled = true
expr = "0 9 * * *"          # UTC; or kind="heartbeat" + every_minutes=60
prompt = "summarize yesterday's changes"
workspace = "/home/you/project"
mode = "plan"               # plan | auto-edit only; ask/loose refused
preset = "docs-only"        # optional: plan-only | docs-only
tools = "read,grep,glob,repomap,todo"
max_requests = 10           # hard cap 25, intersected with [budget]
max_steps = 20              # hard cap 50
missed = "skip"             # skip | coalesce (one run, never a burst)
```

Unattended rules are enforced in pure decision code and again in the
agent loop: no bash/explore/delegate/MCP tools, no skills/hooks/project
instructions, no network or git remote, out-of-scope and hard-floor
actions are denied (never asked), and the request/step budget is the
job's own. A per-job lock directory prevents overlapping runs and is
never auto-broken — if a run dies holding it, check nothing is alive
and remove `cron-locks/<job>.lock` under the superblood home by hand;
the slot is not consumed while locked. Missed slots follow the job's
policy: `skip` drops them, `coalesce` runs exactly once for all of
them. A newly declared cron job never backfills: it runs only inside
its scheduled minute, otherwise the first poll records a baseline.
Schedules are global-config only; project config cannot declare them.

## Security model

Order of decisions for every tool call: **credential hard floor →
scope-lock → shell classification → mode policy**. Each layer can only say
no louder than the one before it.

- **Hard floor.** Credential paths and secret-shaped content are denied in
  every mode, including loose mode and approvals from Telegram or
  the Web UI. There is no approval that crosses this floor.
- **Scope-lock.** The task declares paths, tools, hosts, budget, time, and
  provider before the loop starts. Out-of-scope tools are not offered to the
  model; out-of-scope actions stop and ask, labeled as such. Widening is
  hash-bound to the exact request, recorded in the session, and dies with
  the task.
- **Shell classification.** Bash commands are classified before they run;
  read-only claims are checked; destructive patterns escalate, and deletes
  go to a restorable trash instead of `unlink`. On Linux, bash runs under
  bubblewrap when present.
- **Redaction and injection flags.** Tool output passes secret redaction
  (PEM bodies, bearer/basic credentials, URL credentials, known key shapes)
  and prompt-injection flagging before the model sees it. Session export
  refuses secret-shaped content outright.
- **Hash-pinned extensions.** SKILL.md files, MCP servers, and hooks are
  pinned by content hash with your consent. A changed definition means a
  diff and re-approval, never a silent swap. MCP is global-config only,
  tools are named `server__tool`, out-of-scope MCP tools are denied without
  even spawning the server, and MCP output is redacted. The stdio client
  reads only the JSON-RPC response whose numeric id matches the request
  (initialize id 1 / tools/list id 2 / tools/call id 3): tools or result
  text planted in an initialize response or a server notification is never
  accepted, tool names are validated and deduplicated, descriptions and
  schemas are capped before the pin binds them, server stdout over 1 MiB
  is refused unparsed, and terminal escape bytes are stripped from tool
  results. Hooks
  (Claude/Codex-compatible) can only tighten policy. `superblood scan`
  inspects all of it and executes nothing.
- **Transport.** Providers are reached through `curl` by default, for every
  provider. The API key travels only inside the curl stdin config, never in
  argv, environment, or logs, with an explicit User-Agent. Blood's own
  crypto/TLS stack is pre-alpha and unaudited, so direct Blood TLS is not
  the default.
- **Context trust.** `AGENTS.md` (with `CLAUDE.md` fallback) is loaded only
  when its exact content hash is trusted; context that tries to loosen
  policy is stripped.

Honest limits, stated plainly:

- **Blood is pre-alpha.** No backward-compatibility guarantee before 1.0;
  the ownership checker has known gaps upstream. superblood pins Blood
  0.0.30 and says so.
- **The SUPERTOKEN key pattern is not yet in the redaction catalog.** Its
  official shape will be added when confirmed; it will not be guessed.
  Until then, do not assume SUPERTOKEN keys are redacted by pattern.
- **No absolute safety guarantee.** Policy-enforced bounds, not magic: a
  scope declared too wide, approval fatigue, or a bad change inside the
  allowed scope can still hurt. The design goal is narrower and checkable: widening always asks, and is always recorded.
- **No domain is claimed.** `superblood.dev` / `superblood.id` are not
  secured by this project at the time of writing. Do not trust a site on
  those domains as official unless this README says so.

Report vulnerabilities privately via [SECURITY.md](SECURITY.md). Never
include real keys in a report; use obviously fake fixtures.

## Quota and 429 fallback

superblood is built for quota packs and free tiers, so quota is a first-class
panel, not a debug print:

- Figures come from provider response headers when present, from manual
  limits you configure, or from local accounting, each labeled
  `provider_header`, `manual`, or `local`. Header figures appear after a
  chat request; `superblood quota` says so instead of inventing a number.
- No official quota endpoint is assumed for any provider. SUPERTOKEN, for
  example, does not currently expose an API to read a key's remaining
  requests/RPM/pack/reset, so superblood relies on headers, manual limits,
  and local counts there too.
- A hard per-task budget (requests, time) is part of the scope-lock. When
  the budget or a manual limit is reached, the request is not sent.
- On HTTP 429 the fallback chain switches to the configured fallback model
  and prints the reason; 5xx handling is decided explicitly, not retried in
  the dark. Partial streams execute no tool calls. Every attempt, fallback,
  and stop lands in the private, redacted, append-only event log.

## Surfaces: Telegram, Web UI, TUI

One policy core, three ways to watch it work. Approvals on every surface are
hash-bound to the exact action, and none of them can cross the credential
hard floor.

- **Telegram.** Full coding chat through your own bot: pairing and
  allowlist, locally registered workspaces only, bot token in a mode-600
  file passed via curl stdin config. Transcripts leave the machine to
  Telegram. That is inherent to the surface, and it is stated here rather
  than buried. Real Telegram/BotFather use is not claimed yet. Prompts
  sent mid-run queue (FIFO, max 5) instead of vanishing, `/stop` cancels
  the queue and halts at the next request/tool boundary, approval cards
  carry the full diff in numbered chunks with the hash buttons only on
  the last chunk, and `/diff` sends the tracked workspace diff, capped
  and redacted. `superblood session search <words...>` searches local
  sessions (AND terms, ranked, snippets re-redacted).
- **Web UI.** Served by the daemon on `127.0.0.1` only: a one-time token is
  exchanged for an HttpOnly, SameSite=Strict cookie, with CSRF/Origin/Host
  checks and embedded assets (SEC-41..48). The socket layer is a labeled
  python3-stdlib shim forwarding to Blood policy decisions, because the
  Blood HTTP server is unproven in this build. Browser-verified Web UI is
  not claimed yet.
- **TUI.** A terminal frame on hash-pinned `pkg/tui` (pinned in
  `package.lock`, Blood 0.0.30). Untrusted text is terminal-sanitized at
  the render boundary (no ESC/OSC/CR/C1 reaches the terminal), geometry
  is clamped (50–1000 cols, 8–200 rows; narrower/shorter terminals refuse
  toward exec mode in all four languages), and the quota panel, approval
  card, and input cannot be pushed out of the frame by long cards or
  transcripts (cards cap with a localized "+N more" marker). IME handling
  is not claimed.

- **Language.** The CLI, Telegram cards/help/steer replies, Web UI, and
  TUI speak the configured `ui.language` (id/en/zh-Hans/zh-Hant) from one
  142-key catalog with strong parity tests: no locale silently falls back
  to English, and safety strings (hard floor, out of scope, deny
  consequence, expiry) carry the same meaning in every language; native
  review is still required before v0.1.0. `ui.plain_language = true` adds
  one plain-words explanation next to approval/scope/quota surfaces; it
  never removes the exact detail. The Web UI is keyboard/screen-reader
  friendly (skip link, labelled nav/inputs, diff not color-only, visible
  focus, mobile wrap) and its settings section shows the real config
  keys instead of a form that changes nothing.

## Architecture

Security decisions are pure functions. The modules that decide (`policy`,
`scope`, `redact`, `config`, `event`, `sse`, `quota`, `provider`, `i18n`,
`prompt`, `shell`, `toolutil`, `session`, `ext`, `daemon`, `telegram`,
`webui`, `explore`, `acp`, `hashline`, `repomap`, `worktree`, `cron`) declare `needs {}`: no host effects, so they are tested
without filesystem or network. Effects live at the edge, in `main.blood`.

```text
  Telegram ─┐
  Web UI ───┤   surfaces (approvals hash-bound, hard floor applies)
  TUI / CLI ┘
            │
      agent loop ── scope-lock ── policy ── redact ── tools
            │            │           │          │     read/edit/write/
      quota + 429        │      hard floor     │     bash/grep/glob/
      fallback           │                      │     todo/explore/
      │            │           │          │     delegate
            │            └──── pure modules, needs {} ────┘
      curl transport (key in stdin config only)
            │
      OpenAI-compatible provider (custom base URL)
```

Sessions are local, append-only JSONL with resume/fork/export/import and
labeled deterministic compaction. Leaving should be easy: `AGENTS.md`,
`SKILL.md`, MCP, and Claude/Codex-shaped hooks are supported for
portability, and your sessions export with you.

## Benchmark: honest loss included

Measured 2027-01-02 against a bare local mock client
(`scripts/benchmark.py --runs 9`; scripted SSE on 127.0.0.1, no real
provider, model, key, or quota). Full method and caveats:
[docs/benchmark-aa.md](docs/benchmark-aa.md).

| Arm | TTFT median | Tokens/sec | Prompt (est.) |
| --- | ---: | ---: | ---: |
| Bare mock client (baseline) | 51.5 ms | 194.9 | 52 tokens |
| superblood | 60.0 ms | 193.5 | 211 tokens |
| superblood (lean prompt) | 59.0 ms | 193.5 | 113 tokens |

**superblood loses.** Median time-to-first-token is **8.5 ms worse** than the
bare client on this mock, and end-to-end wall time (process startup,
config, private temp files, log, curl spawn) is **12.8 ms worse**.
Spawning curl and running the transport is not
free, and its prompt is about 4.1× the bare client's, because a system
prompt costs tokens. Tokens/sec is capped by the mock's fixed rate, so the
table proves streaming is not meaningfully buffered; it does not prove
superblood makes any model faster, and superblood does not claim that. The
A/B against named, versioned harnesses on a real provider has not run yet,
and no public speed claim will be made before it does.

The eval suite is mock-only in the same way: 348/348 checks (security 169/169,
reliability 128/128, coding 33/33, perf 18/18) against a scripted local
provider. It proves harness gates, not model ability. See
[eval/README.md](eval/README.md).

Runnable proof, still mock-labeled: `python3 docs/demo/429-rescue.py`
plays a quota death mid-task against a scripted local provider and
asserts 12/12 — work before the 429 already on disk, reasoned sticky
fallback, task finished verified, checkpoint undo exact. The scripted
A/B in `eval/ab_harness.py` (same mock model, 11 fixtures, 3 runs each)
ties on score 33/33 vs a plain-prompt baseline loop and **loses on
tokens, 90,286 vs 28,104 (3.21x; down from 155,574 / 5.54x after
prompt/schema compaction and selective tool offering, same score)** —
prompt overhead is still real and published, not hidden. `eval/acp_client.py` drives the ACP server as a
mock editor (19/19, hard floor offers no approve option). A real
`blood lsp` server exists and returns real diagnostics, but superblood
does not spawn LSP servers yet; that wiring is an open gate, not a claim.

## Roadmap and release gates

No dates are promised. Full prioritized roadmap with gates:
[docs/roadmap.md](docs/roadmap.md). In short, before any big
promotion: real-model coding eval + named-harness A/B (losses
published), the three identity demos on real surfaces (429 Rescue,
secret redaction, Telegram approval), LSP spawn wiring, ACP editor
proof + non-empty `authMethods`, and clean-machine install +
first task under 3 minutes per OS (macOS/Windows/IME/Anthropic
proven or unclaimed). Then lay-user testing, maintainer daily use,
honestly sequenced distribution, and owned memory/skills/templates.
v0.1.0 ships only when its gates are proven, not merely written.
Hosted/cloud superblood is explicitly out of scope.

## FAQ

### Can I use superblood today?
Only to evaluate a staging build with throwaway keys and disposable
workspaces. `v0.1.0-alpha.2` is the current Linux x86_64 prerelease (not latest);
this tree is post-alpha.2 staging, and it is not yet safe for real API keys.

### Which providers work?
OpenAI-compatible endpoints via custom base URL, reached through curl, with
model switching and a configured fallback model. Anthropic-compatible
support is not claimed until proven. Local gateways on `127.0.0.1`/`localhost`
may use plain HTTP; everything else must be HTTPS.

### Why curl instead of native TLS?
Blood's crypto/TLS stack is pre-alpha and unaudited. curl is the audited,
boring choice, and the key stays inside its stdin config. The cost is real:
about 8.5 ms of TTFT on the local mock benchmark.

### Does superblood phone home?
No telemetry, no account, no update checks. Sessions and the event log stay
on your machine. The Telegram surface sends transcripts to Telegram by
design; the other surfaces do not leave the machine except to your provider.

### Is my quota number exact?
Only as exact as its label. `provider_header` figures come from the
provider; `manual` figures are limits you set; `local` figures are
superblood's own accounting. The panel never blends them into one
confident-looking number.

### How is this different from OpenCode, Codex, or Pi?
Those are mature, released tools; superblood is pre-alpha and says so.
Its bet is narrower: quota packs and 429 fallback as first-class behavior,
per-task scope-lock with a credential hard floor, supervision from Telegram
and a local Web UI, and four-language UI from the start, written in Blood,
with the security decisions as pure, testable functions.

### When is v0.1.0?
When the gates above are proven. No date is promised.

### What is a quota-aware coding agent?
A coding agent harness that treats request/RPM quota as a first-class limit instead of assuming an unlimited subscription. superblood shows remaining requests, RPM, pack, and reset only when a source reports them — every figure labeled `provider_header`, `manual`, or `local` — and enforces a hard per-task budget that stops the loop before the pack does. It is a self-hosted, open-source AI agent harness and Telegram coding agent by design.

### What is scope-lock?
Scope-lock is superblood's per-task declaration of paths, tools, hosts, budget, time, and provider, made before the model starts and enforced by policy code. Tools outside the scope are not offered to the model; anything outside stops and asks, labeled out of scope. Widening is hash-bound, recorded, and never persists into the next task. Credential paths are a hard floor no approval can cross.

### How does the 429 fallback work?
On HTTP 429 superblood switches to the configured fallback model and prints the reason — origin, destination, reason — in the terminal and the append-only event log. There are zero hidden retries, and partial streams execute no tool calls.

### Can I supervise superblood from Telegram?
Yes, by design: full coding chat through your own Telegram bot with pairing, an allowlist, and hash-bound approvals that cannot cross the credential hard floor. Transcripts leave the machine to Telegram — that is inherent to the surface. Real Telegram/BotFather use is not claimed yet, and superblood is pre-alpha: do not use real API keys.

### How does secret redaction work?
Tool output passes secret redaction (PEM bodies, bearer/basic credentials, URL credentials, known key shapes) and prompt-injection flagging before it reaches the model, and session export refuses secret-shaped content. The SUPERTOKEN key pattern is not yet in the redaction catalog and will not be guessed, so do not assume those keys are redacted by pattern yet.

### Can I run superblood on a cheap VPS?
That is a design goal — superblood is self-hosted, local-first, and has no telemetry or account — but it is not a proven claim yet: no cheap-VPS baseline has been published, and superblood is pre-alpha and not yet safe to use with real API keys on any machine, including a VPS. Evaluate on a disposable machine with throwaway keys only.

## Contributing

superblood is pre-alpha and built in the open — that is an invitation, not
a warning label. The fastest ways to help, in order:

1. **Break it on paper.** Real quota/429 pain, harness security failures,
   and non-CLI usability needs are the input this project wants most.
   Open an issue with the scenario; no code needed.
2. **Prove a gate.** The open gates are concrete starter work: macOS and
   Windows clean-machine install/sandbox reports, IME/CJK terminal
   testing, native review of the zh-Hans/zh-Hant safety strings, and
   real-Telegram/BotFather field reports. Each one closes a named gate in
   the roadmap above.
3. **Add a fixture.** Eval scenarios and redaction/policy test cases are
   small, self-contained, and run without a model key:
   `blood test` is the inner loop, `blood check` + `blood lint` before
   you finish.
4. **Code.** Open an issue before a large PR so the design lands first;
   security decisions stay pure functions (`needs {}`), per
   [AGENTS.md](AGENTS.md).

See [CONTRIBUTING.md](CONTRIBUTING.md) for the starter-task list. Never
send real API keys, tokens, or credentials in issues, PRs, logs, or
screenshots — obviously fake fixtures only.

## Disclosure

superblood is maintained by [yanstd888](https://github.com/yanstd888), who
also runs [SUPERTOKEN](https://supertoken.id) and
[9RouterX](https://github.com/yanstd888/9routerx). Both appear as presets,
on equal footing with other providers (custom OpenAI-compatible endpoints,
local Ollama/vLLM, manual setup). There is no lock-in: no feature, and
especially no security feature, is reserved for the maintainer's own
services.

## Disclaimer

superblood is an independent open-source project. It is **not affiliated
with, endorsed by, or sponsored by Anomaly or the Blood language team**.
"Blood" refers to the programming language superblood is written in.

## License

[MIT](LICENSE) © 2027 Muhammad Dian.

## How to cite

> Muhammad Dian (yanstd888). *superblood — coding agent that survives quota limits and 429s, denies credential paths in every mode, and takes approvals from Telegram.* Pre-alpha. https://github.com/yanstd888/superblood (landing: https://yanstd.dev/superblood/)

Please keep the status attached when you cite it: pre-alpha, not yet safe to use with real API keys, and not an official Anomaly or Blood language product.
