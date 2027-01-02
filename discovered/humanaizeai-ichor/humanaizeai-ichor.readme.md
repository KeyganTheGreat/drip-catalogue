<div align="center">
  <picture>
    <source media="(prefers-color-scheme: dark)" srcset="assets/ichor-banner-dark.svg">
    <img src="assets/ichor-banner.svg" width="520" alt="Ichor — Headless browser written in Blood">
  </picture>

**The blood of the gods, put to work on the web.**

Headless browser for scripts and agents written in [Blood](https://github.com/anomalyco/blood).

[Benchmarks](#benchmarks) · [Get started](#get-started) · [Commands](#commands) · [Run trusted scripts](#run-trusted-scripts) · [Develop](#develop)

</div>

Ichor extracts content, inspects documents, and automates pages through a JSON worker, MCP, CDP, or WebDriver.
In [*Iliad* 5](https://www.theoi.com/Text/HomerIliad5.html), ichor flows when Diomedes wounds Aphrodite — the mark is a drop of gold blood cut into a Corinthian helmet, framed in Blood crimson.

> [!NOTE]
> The default build works on static pages with no JavaScript engine. The [opt-in V8 build](#run-trusted-scripts)
> runs trusted scripts with a build-time Web API snapshot and pre-warmed isolate pool, matching Chromium and Playwright
> on **27 of 29** browser course stages (including `document.cookie`, ES modules, custom elements, observers, and DOM Range).
> Public-web script sandboxing remains open — see [Limits](#limits) and [PLAN.md](PLAN.md).

[AdarshJ173's Ichor](https://github.com/AdarshJ173/ichor) is a separate project with the same
name. It is a desktop browser for Linux, written in Blood, that draws pages with WebKitGTK. The
Ichor in this repository is a headless tool for scripts and agents.

## Benchmarks

Measured on `main` (`8e4e939`, Apple Silicon) against [Obscura 0.3.0](https://github.com/h4ckf0r0day/obscura), Chromium (CDP), and Playwright using local fixtures with verified outputs.

<div align="center">
  <img src="assets/ichor-compare.svg" width="820" alt="Ichor vs Obscura, Chromium, and Playwright benchmark comparison">
</div>

### Agent search-to-source (3-page verified journey)

Warm browser loads `/` → fills `#query` → submits GET form to `/search` → clicks `#hit` → verifies `#answer` on `/source` (4 rotated blocks, 12 measured runs per engine; [raw JSON](benchmarks/results/agent-search-main.json)).

| Engine | Passed | Median | p95 | vs. Ichor |
| --- | :---: | :---: | :---: | :---: |
| **Ichor** (`--release --static-v8`) | **12 / 12** | **5.04 ms** *(4.78 ms prior)* | **6.25 ms** | **1×** |
| **Obscura 0.3.0** | 12 / 12 | 12.69 ms | 13.95 ms | **2.5× slower** |
| **Chromium** (CDP) | 12 / 12 | 50.22 ms | 51.62 ms | **10.0× slower** |
| **Playwright** | 12 / 12 | 116.23 ms | 118.71 ms | **23.1× slower** |

### 33-stage browser & extraction course

7 measured runs per stage ([raw JSON](benchmarks/results/course-main.json)). Ichor passes **31 / 33** total (**4 / 4** static extraction + **27 / 29** browser stages, matching Chromium and Playwright; `selection` and `fingerprint` fail the Obscura fixture on all three).

- **Sweeps all 27 passing browser stages**: faster than **Obscura (27/27)**, **Chromium (27/27)**, and **Playwright (27/27)** on every single passing browser stage (30/31 overall vs. Obscura).

| Stage | Ichor | Obscura 0.3.0 | Chromium | Playwright |
| --- | :---: | :---: | :---: | :---: |
| `storage-roundtrip` | **0.86 ms** | 3.58 ms | 2.79 ms | 3.66 ms |
| `cookies` (`document.cookie`) | **1.00 ms** | 3.14 ms | 3.08 ms | 3.49 ms |
| `spa-router` (History API) | **1.02 ms** | 4.31 ms | 2.95 ms | 3.65 ms |
| `static` | **1.07 ms** | 3.55 ms | 2.66 ms | 3.86 ms |
| `observer-mutation` | **1.12 ms** | 4.27 ms | 2.79 ms | 3.64 ms |
| `async-render` | **1.36 ms** | 6.18 ms | 2.96 ms | 3.63 ms |
| `es-modules` | **1.53 ms** | 3.56 ms | 3.62 ms | 6.69 ms |
| `react` | **5.41 ms** | 8.35 ms | 6.38 ms | 6.71 ms |
| `vue` | **5.44 ms** | 9.76 ms | 7.68 ms | 8.06 ms |
| `dom-build` (5,000 rows) | **10.32 ms** | 10.63 ms | 32.43 ms | 36.82 ms |
| `raf-update` | **21.00 ms** | 39.37 ms | 33.20 ms | 33.12 ms |
| `observer-intersection` | **28.82 ms** | 96.75 ms | 83.03 ms | 83.22 ms |
| `timers` | **64.65 ms** | 67.09 ms | 67.62 ms | 66.92 ms |

### Static CLI extraction vs. Obscura

21 runs per side ([raw JSON](benchmarks/results/static-main.json)).

| Workload | Ichor (wall / CPU) | Obscura 0.3.0 (wall / CPU) | Speedup |
| --- | :---: | :---: | :---: |
| `startup` | **3.2 ms** / 2.1 ms | 6.9 ms / 4.6 ms | **2.2× faster** |
| `markdown small` | **3.7 ms** / 2.3 ms | 11.9 ms / 9.8 ms | **3.2× faster** |
| `markdown large` | **7.3 ms** / 5.7 ms | 99.6 ms / 111.0 ms | **13.6× faster** *(19.5× less CPU)* |

> [!TIP]
> Ichor disables V8 TurboFan (`--no-turbofan`) so script deadlines can always interrupt tight loops, and still beats Obscura, Chromium, and Playwright on React, Vue, and 5,000-row DOM construction via eager V8 bytecode caching, lazy element details, and on-demand CDP tree materialization. Public-site cookie persistence (`httpbingo.org`, `httpbin.org`, `postman-echo.com`) passes across redirects and fresh-session isolation.

## Get started

You need macOS 15 or later on Apple Silicon, or Linux on x86-64 or arm64. Install `make`,
`curl`, `shasum`, Python 3 and a C compiler. The compiler comes with Xcode Command Line Tools
on macOS, and Linux needs Clang 16 or later.

Run these commands from the repository root.

```sh
make setup
make build
./ichor fetch --dump markdown https://example.com
```

`make setup` downloads Blood 0.0.29 into `.tools/` and verifies its SHA-256 checksum.

## Commands

| Command | What it does |
| --- | --- |
| `fetch` | Loads one page, or HTML from stdin |
| `scrape` | Loads URLs concurrently and prints a report or JSON Lines |
| `identity` | Saves named user agents |
| `worker` | Answers JSON commands on stdin, one per line |
| `mcp` | Serves the Model Context Protocol over stdio or loopback HTTP |
| `serve` | Serves a subset of the Chrome DevTools Protocol (CDP) on loopback |
| `webdriver` | Serves a subset of WebDriver on loopback |

Run `./ichor --help` for all options.

### Extract content

```sh
./ichor fetch --dump links https://example.com
./ichor fetch --dump links --base-url https://example.com - < page.html
./ichor scrape --format text https://example.com https://example.org
./ichor scrape --dump text https://example.com https://example.org
```

Use `--base-url` to resolve relative links in HTML from stdin. A single `fetch` prints the page even on an
HTTP error such as 404. It warns on stderr unless you pass `-q`.

By default, `scrape` prints a JSON report with a result for each URL in input order. Check each result for
an `error`. Use `--format text` for a tab-separated report. Use `--dump` instead of `--format` to extract
content as JSON Lines. In this mode, a non-2xx response produces an error row and a failing exit status.

| `--dump` | Output |
| --- | --- |
| `html` | Parsed HTML (default) |
| `original` | The response body, byte for byte |
| `text` | Readable text |
| `markdown` | Markdown |
| `links` | Links and their text |
| `assets` | Scripts, styles, images and other files named in the HTML, as JSON Lines |
| `cookies` | Cookies the page set, as JSON |

### Fetch options

```sh
printf '<h1>Hello</h1>' | ./ichor fetch --selector h1 --dump text -
./ichor fetch --obey-robots --dump text https://example.com
./ichor fetch --file urls.txt
./ichor fetch --screenshot page.png --width 1280 --height 720 https://example.com
```

- `--obey-robots` checks `robots.txt` on every redirect. It also works with `scrape`.
- On a static page, `--selector` fails if no element matches. It leaves the output intact.
- `--file` reads one URL per line. Use `--file -` for a list on stdin. It prints one JSON status record
  per URL and never runs page scripts. Both the status records and scrape reports include the input URLs.
  Keep them private if the URLs contain sensitive data.
- `--concurrency` sets how many URLs `scrape` or `fetch --file` can load at once.
- `--screenshot` writes a PNG using the page's own `<style>`, `style` attributes and `data:` images.
  Add `--dump` or `--output` to get the page's content too.
- `--wait` delays output by up to 300 seconds. `--wait-until` accepts `load`, `domcontentloaded` and
  `networkidle`. Static pages reach all three on parsing. For content added by scripts, use a
  [trusted page](#run-trusted-scripts) and wait for a selector.

### Save a user agent

```sh
./ichor identity profiles
./ichor identity add work --user-agent "ExampleBot/1.0"
./ichor identity show work
./ichor fetch --identity work https://example.com
```

Use `identity add NAME --profile N` to choose a listed profile's user agent. An explicit `--user-agent`
takes precedence. Replacing a name requires `--force`. Settings live in
`~/.config/ichor/identities/NAME/identity.json`. An absolute `XDG_CONFIG_HOME` replaces `~/.config`.
An identity does not restore logins or reproduce a browser's network fingerprint.

### Connect other programs

The HTTP servers bind to `127.0.0.1` without access tokens. Any local program can connect, including
when you allow private requests or enable trusted scripts. Use them only on a machine you control.

```sh
printf '%s\n' '{"cmd":"navigate","url":"https://example.com"}' '{"cmd":"title"}' | ./ichor worker
./ichor mcp
./ichor mcp --http --port 3000
./ichor serve --port 9222
./ichor webdriver --port 4444
```

Run each service separately. The default build works with static documents.

| Interface | How to use it |
| --- | --- |
| [Worker](tests/worker.py) | Send one JSON command per line. `navigate` returns the final URL, title and status, including 404. `dump_html` returns the root element without a doctype. `dump_text` returns body text, including whitespace and script source. Use `close` to reset the page or `shutdown` to exit. |
| [MCP](tests/mcp.py) | Connect over stdio or at `http://127.0.0.1:3000/mcp`. Use `tools/list` to see the available tools. `--slim` shortens that list. Navigate tabs, inspect forms, extract content, take screenshots or call `browser_pdf`. |
| [CDP](tests/server.py) | Discover targets at `http://127.0.0.1:9222/json/list` and commands at `/json/protocol`. Inspect or edit the DOM, read layout and accessibility data, capture PNGs or call `Page.printToPDF`. Both builds support selected network controls and request interception. |
| [WebDriver](tests/webdriver.py) | Create a session at `POST /session` on port 4444. Each session can open, switch and close windows. Navigate, find elements, read properties and CSS, inspect bounds or take a screenshot. |

MCP tabs in one session share cookies. Separate clients have separate sessions. Use `browser_storage_state`
and `browser_set_storage_state` to transfer cookies and origin storage explicitly. Protect that JSON like
a login credential. CDP cookies belong to a browser context.

### Run trusted scripts

An opt-in build, `.tools/ichor-live`, adds the V8 JavaScript engine. It runs scripts only in HTML you pass
on stdin, or on pages from one local address that you name.

> [!CAUTION]
> Use it only with pages you wrote or trust. Scripts run inside the Ichor process with no operating system
> sandbox, and the time and memory limits do not contain a hostile script.

#### Build it

```sh
make live
```

This needs Homebrew's `node` on macOS (`brew install node`). The build script also accepts `libnode-dev` on
Linux, but that is untested.

On Apple Silicon, use this command for an optimized build with a pinned copy of V8.

```sh
make live LIVE_FLAGS="--release --static-v8"
```

This needs `cargo` (`brew install rust`) and, for the first build, a network connection. It does not need
`node`. The script downloads V8 15.8 from the Deno project's
[rusty_v8 158.1.0](https://github.com/denoland/rusty_v8/releases/tag/v158.1.0) and compiles `temporal_capi`
0.2.3, which V8 uses for dates and times. It checks both against pinned SHA-256 hashes and keeps the
result in `.tools/`.

#### Run scripts in HTML from stdin

```sh
.tools/ichor-live fetch --trusted-scripts --eval "document.title" - < page.html
```

Without `--eval`, it prints the changed page. Only inline scripts run here, and nothing is loaded over the
network. The heap limit is 512 MiB.

#### Run a trusted local page

Use only an HTTP server you control. The live build requires both `--allow-private-network` and
`--trusted-origin http://127.0.0.1:PORT`. The origin has no path or trailing slash. Ichor rejects
`localhost`, HTTPS and wildcards. It checks the final URL after redirects. A page on another port
can load as a static document, but it cannot run scripts or accept `evaluate`.

For a local example, start a server in one terminal.

```sh
site=$(mktemp -d)
printf '%s\n' '<title>Before</title><p>Hello</p><script>document.title="After"</script>' > "$site/index.html"
python3 -m http.server 8000 --bind 127.0.0.1 --directory "$site"
```

In another terminal, run these commands from the repository root. `fetch` prints `After`.
The worker returns the changed title, then `Hello` and `bye` in separate JSON replies.

```sh
origin=http://127.0.0.1:8000
.tools/ichor-live fetch --allow-private-network --trusted-origin "$origin" --eval document.title "$origin/"
printf '%s\n' '{"cmd":"navigate","url":"http://127.0.0.1:8000/"}' \
  '{"cmd":"evaluate","expression":"document.querySelector(\"p\").textContent"}' \
  '{"cmd":"shutdown"}' | .tools/ichor-live worker --allow-private-network --trusted-origin "$origin"
```

On trusted HTML, `fetch --selector` waits for a match and warns if it times out. Set the limit with
`--wait` in seconds. The default selector limit is five seconds. Without a selector, `--wait` lets
timers run for the requested interval. `scrape --eval` records each result in its report.
`--file`, `--dump original` and `--dump cookies` skip page scripts.

#### Keep a page live over CDP, WebDriver or MCP

With the same local server running, start one of these services. Point your client at the service
port and navigate to `http://127.0.0.1:8000/`.

```sh
.tools/ichor-live serve --port 9222 --allow-private-network --trusted-origin "$origin"
.tools/ichor-live webdriver --port 4444 --allow-private-network --trusted-origin "$origin"
.tools/ichor-live mcp --http --port 3000 --allow-private-network --trusted-origin "$origin"
```

The page keeps its variables and DOM between commands. Navigation, reload or closing the page ends
that script session. Stop the services and the example HTTP server with Ctrl+C when you finish.

- **CDP** supports `Runtime.evaluate`, `awaitPromise`, `Runtime.callFunctionOn`, object handles and
  property inspection on live pages. An awaited promise has a ten-second time limit. Use mouse and key events or `Input.insertText` for input.
  Look up nodes again if a change invalidates their IDs. On trusted pages, interception, URL blocking, extra headers
  and user-agent overrides also apply to script requests. Scripts stay on their original loopback origin.
- **WebDriver** adds synchronous script execution, clicks, typing, clearing fields, implicit waits
  and shadow-root queries on trusted pages.
- **MCP** adds clicks, form filling, keys, scrolling, evaluation, waits for page changes and console
  messages. Inspect requests with `browser_network_requests`. Omit `--http --port 3000` for stdio.

Classic external scripts and page `fetch()` calls use same-origin GET requests without cookies or
redirects. Each response must be UTF-8 text within the page size limit. Timers advance when Ichor
processes commands or waits for work. They do not run continuously in the background.

The V8 heap limit is 128 MiB per live page. Both script modes disable TurboFan so deadlines can
interrupt loops. Neither mode isolates page code from the Ichor process. The
[macOS process isolation experiment](experiments/isolation/README.md) runs separately.

## Limits

- Public pages remain static. Live pages lack `XMLHttpRequest`, cross-origin
  `fetch()`, POST form submission, and full frame support. (ES modules, `document.cookie`,
  custom elements, `MutationObserver`, `IntersectionObserver`, `ResizeObserver`, `<dialog>`,
  `Range`/`Selection`, `URL`/`URLSearchParams`, `History`, `Blob`/`FileReader`, `AbortSignal`,
  `structuredClone`, and Web Crypto basics are implemented on trusted pages.)
- CDP and WebDriver implement subsets. CDP lacks isolated script worlds and full event coverage.
  Wheel events reach listeners without scrolling the viewport. Do not assume every Playwright or
  Puppeteer call works because the client connects.
- Screenshots and PDFs use Ichor's layout engine. Linked stylesheets, remote images and web fonts
  do not contribute to the rendered page. Trusted MCP pages can request stylesheets and images
  for the network log.
- There is no proxy configuration or automatic persistent login profile. A single fetch keeps
  cookies for its redirect chain and sends them back only to the exact host.
- Pages can be up to 8 MiB. Parsed output requires UTF-8, Windows-1252 or Latin-1 text and HTML
  nested no more than 128 levels deep. The [malformed HTML fixtures](tests/html_mismatches.py)
  cover selected cases. Full HTML5 conformance remains unmeasured.
- Private network addresses are blocked by default. Grant access only to trusted targets.
  Blood is pre-alpha. HTTPS uses AWS-LC through a Blood wrapper that has not been audited separately.

## Develop

| Command | What it checks |
| --- | --- |
| `make check` or `make lint` | Default build, lint, Blood tests, loopback suites, malformed HTML fixtures, benchmark self-tests and the recorded static contract. Requires Node 22 or later. |
| `make check-live` | Separate V8 build, native live tests, live integration suites and the trusted contract. Requires Node even with `LIVE_FLAGS=--static-v8`. |
| `make setup-oracle` | Installs the pinned Obscura 0.3.0 binary for comparisons. |
| `make parity` | Compares selected static CLI outputs directly with that binary. |
| `make bench` | Times static pages against Obscura. |

After `make build` and `make live`, inspect each build's coverage.

```sh
CLI_BIN=./ichor python3 tests/coverage.py --full
CLI_BIN=.tools/ichor-live python3 tests/coverage.py --trusted-live --full
```

The [recorded contract](tests/obscura.json) distinguishes commands and methods a build offers from
cases that produce the expected result. Both builds must retain `verified` entries. The trusted run
also requires `verified_live`. Check `missing`, `different` and `not_measured` even when the gate passes.

The [test runner](scripts/gate.py) records failing tests in [tests/regressions.json](tests/regressions.json).
Keep the entries with the fix. Required tests must exist and pass. See the [plan](PLAN.md#tests)
for CI coverage and the [earlier hosted run](https://github.com/HumanaizeAI/Ichor/actions/runs/53046977801)
for results before the live-page work.

**Speed goal:** a median at least 100 times faster than Obscura 0.3.0 on every comparable workload, with
results checked to be equivalent. Cold and warm times are reported separately, each with its p95.
**Ichor does not meet this goal yet.** The [plan](PLAN.md#speed-goal) has the rules.

To time repeated questions about pages of 1,000, 6,000 and 24,000 records, run these one at a time on an
idle machine. They need Node 22 or later. The [query chart](benchmarks/results/queries.html) shows the latest
saved results for all three sizes.

```sh
make setup setup-oracle
.tools/blood/blood --frozen build --release --offline -o .tools/bench
node benchmarks/queries.cjs --runs 7 --records 1000 --json benchmarks/results/queries-1000.json
node benchmarks/queries.cjs --runs 7 --records 6000 --json benchmarks/results/queries-6000.json
node benchmarks/queries.cjs --runs 7 --records 24000 --json benchmarks/results/queries-24000.json
node benchmarks/report.cjs benchmarks/results/queries-{1000,6000,24000}.json > benchmarks/results/queries.html
```

Compare [Chromium, Chrome, Lightpanda, Obscura and Ichor](benchmarks/results/standings.html), [18 tasks against Obscura](benchmarks/results/comparison.html), [large catalog lookups](benchmarks/results/catalog/index.html) and [individual timing phases](benchmarks/profiling.md).

`make bench-browser` runs six suites: static CDP, live CDP, local JavaScript, HTTP, queries and load. The
[browser chart](benchmarks/results/browser.html) shows the suites saved in its last run.

**Other benchmarks:** see the [static page chart](benchmarks/results/integrated.html) and the
[screenshot data](benchmarks/results/render.json). Both were run on one busy Mac.
The static cases also ran on [hosted Linux](benchmarks/results/ubuntu-96d5e1d.json). The guides for
[static pages](benchmarks/README.md) and [screenshots](benchmarks/render.md) explain the limits. The
[automation guide](benchmarks/automation.md) covers the six suites.

Read [AGENTS.md](AGENTS.md) before changing code, and [PLAN.md](PLAN.md) for what comes next.

## License

[Apache-2.0](LICENSE).
