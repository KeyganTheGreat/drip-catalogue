<div align="center">

<img src="ui/icons/icon.svg" alt="Bloodpress" width="112" />

# The Bloodpress

**Your morning edition, written in [Blood](https://github.com/anomalyco/blood).**

A single-user, local-first daily newspaper and command center: one small native
binary, one SQLite file, one installable PWA. No cloud, no trackers, no feed
algorithm deciding what matters today.

[![CI](https://github.com/BenMcH/bloodpress/actions/workflows/ci.yml/badge.svg)](https://github.com/BenMcH/bloodpress/actions/workflows/ci.yml)
[![Release](https://img.shields.io/github/v/release/BenMcH/bloodpress?color=a81723)](https://github.com/BenMcH/bloodpress/releases)
[![Blood 0.0.22](https://img.shields.io/badge/Blood-0.0.22-a81723)](https://github.com/anomalyco/blood)
[![Container](https://img.shields.io/badge/ghcr.io-benmch%2Fbloodpress-1b1916)](https://github.com/BenMcH/bloodpress/pkgs/container/bloodpress)
[![License: MIT](https://img.shields.io/badge/license-MIT-3f6b4b)](LICENSE)

</div>

![The Bloodpress front page in Paper mode](docs/screenshots/front-page-desktop.png)

<p align="center"><sub><a href="docs/screenshots/front-page-full.png">See the full front page →</a></sub></p>

## What is this?

Bloodpress is the page Ben opens with the first cup of coffee. It is part
newspaper, part desk, part almanac:

- **A front page that changes every morning** — a greeting and editor's note
  composed from the day itself, the weather in Urbandale, what's leading Hacker
  News, what happened in Ben's GitHub workshop, and a few things that happened
  on this day in history.
- **The Big Three** — three priorities that actually matter today. Unfinished
  priorities carry over on their own; when a slot is full, the paper says so.
  Smaller tasks live in "Also on the docket" and can be promoted, demoted, edited
  or filed.
- **A focus timer** — 5 to 180 minutes tied to a priority or a free-form label.
  It lives in the header, survives reloads, and records deep-work minutes.
- **The Ledger** — a quick morning check-in (energy + intention) and a short
  evening edition (mood, three wins, gratitude, notes).
- **The Daily Glyph** — a fresh, deterministic 7×7 nonogram generated from the
  date. It is verified to have exactly one solution, remembers your progress, and
  tracks a solve streak.
- **The Almanac** — a 12-week activity heatmap, streaks, totals, a mood/energy
  line, bound journal entries, and a way to reopen any past day's edition.

Everything works as an installable PWA with an offline shell. No external API is
required for the app to be useful; if the weather desk or GitHub is unreachable,
the paper still prints, with a calm note in place of that section.

## Gallery

| Midnight edition | The Almanac |
| --- | --- |
| ![Bloodpress front page in Midnight mode](docs/screenshots/front-page-dark.png) | ![Bloodpress almanac with heatmap and stats](docs/screenshots/almanac-desktop.png) |

| Mobile front page | Mobile check-in | The Daily Glyph |
| --- | --- | --- |
| ![Bloodpress on a phone](docs/screenshots/front-page-mobile.png) | ![Evening check-in sheet](docs/screenshots/checkin-mobile.png) | ![Daily Glyph nonogram](docs/screenshots/glyph.png) |

## Quick start

Prerequisites: **Blood 0.0.22** and **Clang 16+**. The client has no build step
and no npm dependencies.

```sh
git clone https://github.com/BenMcH/bloodpress.git
cd bloodpress

blood check
blood test
blood build --release -o bloodpress

# Optional: give the Workshop authenticated GitHub requests.
export GITHUB_TOKEN="$(gh auth token)"

./bloodpress --host 127.0.0.1 --port 8787 --db bloodpress.db --ui-dir ui
# or: ./scripts/run.sh   (picks up gh auth and stores data in ~/.local/share/bloodpress)
```

Open <http://127.0.0.1:8787/>. On first run the Settings dialog (gear icon) lets
you change the name, location, coordinates, timezone and GitHub login. Weather
uses latitude/longitude and defaults to Urbandale, Iowa.

> **Local by default.** There is no login in v1 and the server binds to
> `127.0.0.1`. Do not bind it to a public interface without putting an
> authenticating proxy in front of it. The API sends no CORS headers and refuses
> mutating requests whose `Origin` is not the server's own host, so another
> website open in your browser cannot edit the paper. The app stores everything
> in one SQLite file; delete that file to start a fresh paper.

### CLI

```text
bloodpress [--host ADDR] [--port N] [--db PATH] [--ui-dir DIR] [--version] [--help]
```

| Flag | Default | Meaning |
| --- | --- | --- |
| `--host ADDR` | `127.0.0.1` | IPv4 listen address |
| `--port N` | `8787` | Listen port (1–65535) |
| `--db PATH` | `bloodpress.db` (or `$BLOODPRESS_DB`) | SQLite database file |
| `--ui-dir DIR` | `ui` (or `$BLOODPRESS_UI_DIR`) | Static PWA assets |
| `--version`, `--help` | | Print and exit |

Environment:

- `GITHUB_TOKEN` or `GH_TOKEN` — optional; used only server-side for the Workshop
  (never sent to the browser). Without it the Workshop uses public GitHub
  endpoints and shows a `public` badge.
- `BLOODPRESS_NAME`, `BLOODPRESS_LOCATION`, `BLOODPRESS_LAT`, `BLOODPRESS_LON` —
  seed first-run settings only. Later changes live in the Settings dialog.
- `BLOODPRESS_DB`, `BLOODPRESS_UI_DIR` — server defaults.

## Run it every morning

### systemd user service (Linux)

A ready unit is in [`deploy/bloodpress.service`](deploy/bloodpress.service). It
assumes the repository lives at `~/Documents/projects/bloodpress` and keeps its
database in `~/.local/share/bloodpress/`.

```sh
mkdir -p ~/.local/share/bloodpress ~/.config/systemd/user
cp deploy/bloodpress.service ~/.config/systemd/user/bloodpress.service
systemctl --user daemon-reload
systemctl --user enable --now bloodpress.service
systemctl --user status bloodpress.service
```

The unit launches [`scripts/run.sh`](scripts/run.sh), which uses `GITHUB_TOKEN`
if set, otherwise asks the local `gh` CLI for a token when available, and falls
back to public GitHub endpoints. You can also put `GITHUB_TOKEN=...` in
`~/.config/bloodpress/env` (mode `600`); the unit loads it via
`EnvironmentFile`. Then `systemctl --user restart bloodpress`.

### Docker

The release image is a tiny `scratch` container (non-root UID 65532) with the
binary, PWA assets, glibc runtime, NSS resolver modules and CA certificates.

```sh
docker run -d --name bloodpress --restart unless-stopped \
  -p 127.0.0.1:8787:8787 \
  -v bloodpress-data:/data \
  -e GITHUB_TOKEN="${GITHUB_TOKEN:-}" \
  ghcr.io/benmch/bloodpress:0.1.0
```

Or with Compose (builds locally if you omit the image):

```sh
docker compose up -d --build
```

Open <http://127.0.0.1:8787/>. The container listens on `0.0.0.0:8787` inside
Docker, so keep the host port bound to `127.0.0.1` unless you add auth in front.

### Install as an app

In a Chromium-based browser or Safari on desktop/Android, use the **Install**
button in the header or the browser's "Install app" action. On iOS, Share → Add to
Home Screen. The service worker caches the shell, fonts and icons, so the paper and
the Daily Glyph still open offline; server-backed sections show their designed
offline states, and an "Offline edition" note points back to the press room.

## The sections

### Front Page

- **Masthead & dateline** — volume, edition number (Jan 1, 2026 is No. 1),
  location, date, live morning/evening status, weather ticker, focus chip, theme
  toggle, install and settings controls.
- **Greeting & editor's note** — composed locally from the clock, weather, Big
  Three state and the latest headline/workshop item. No LLM calls; the same facts
  always produce the same copy.
- **Weather ear** — current conditions, feels-like, high/low, precipitation
  chance, UV, wind, humidity, sunrise/sunset, next eight hours, and custom line-art
  icons for the WMO weather codes. Powered by [Open-Meteo](https://open-meteo.com/)
  (no API key).
- **The Big Three / Also on the docket** — inline add, check, edit, promote,
  demote, delete, carried badges, optimistic updates and friendly `409` handling
  when all three slots are full.
- **Around the Web** — up to eight Hacker News top stories with score, domain and
  comment link.
- **The Workshop** — recent public GitHub events normalized into readable items
  (pushes, pull requests, issues, comments, reviews, releases, stars, forks) plus
  open issues assigned to you and pull requests awaiting your review. Result and
  avatar-free, with a quiet `public`/`live` badge.
- **On This Day** — up to three selected Wikipedia events for today's date.
- **The Daily Glyph** — a brand-new 7×7 nonogram each day (see below).
- **Today's Ledger** — morning and evening check-in summary.
- **Focus timer** — start from the header or ledger; choose 25/50/90 or a custom
  length, optionally link a task; finish early, cancel, or let the chime mark it
  done. Only one session runs at a time; reloads pick it back up from the server.

### The Almanac

A 12-week (84-day, 7–180 configurable) view of the same data, drawn from
`/api/almanac`: stat strip (current/longest streak, active days, tasks filed, big
priorities filed, focus minutes, entries), an activity heatmap, a selected-day
detail panel, a 30-day energy/mood line, and the bound editions (journal
clippings). Selecting a day can reopen that day's Front Page with `?date=`.

A day counts as **active** when it has a non-empty entry, a completed task, or a
completed focus session. The current streak counts through yesterday until today
is finished, so breakfast does not break your streak.

### The Daily Glyph

`ui/puzzle.js` is a dependency-free, deterministic nonogram engine:

1. Hash the local `YYYY-MM-DD` date into a seed.
2. Grow a horizontally symmetric 7×7 pixel pattern with a seeded PRNG.
3. Turn rows and columns into run-length clues.
4. Use an exact constraint-propagation solver to count solutions and accept only
   patterns with **exactly one** solution (15–30 filled cells, varied rows and
   columns).
5. Return `{ size, date, seed, solution, rowClues, colClues, dayNumber }`.

The UI stores cell progress and solved-day streaks in `localStorage`. Generation
averages well under a millisecond. Run `node --test tests/puzzle.test.mjs` to see
the year-long determinism, symmetry, uniqueness and solver checks.

## Data, privacy, and caching

- **Local data**: tasks, entries, focus sessions, settings and cached source
  payloads live in SQLite (`settings`, `tasks`, `entries`, `focus_sessions`,
  `cache`). There is no telemetry, analytics, account, or outbound call from the
  browser to a third party.
- **Outbound calls** (server only, with per-source cache + stale fallback):

  | Source | Upstream | Fresh window |
  | --- | --- | --- |
  | `weather` | `api.open-meteo.com` | 15 min (keyed by coordinates + label) |
  | `headlines` | `hacker-news.firebaseio.com` (top 8 items) | 15 min |
  | `github` | `api.github.com` public events + issue search | 10 min (keyed by login) |
  | `onthisday` | `en.wikipedia.org` REST "on this day" | 12 h (keyed by MM-DD) |

  A failed refresh falls back to the last usable payload with `stale: true` and a
  short message. If nothing was ever cached, the payload is `null` and the UI
  shows a designed empty state. `?refresh=1` asks the server to refresh all
  sources.
- **No secret leakage**: the GitHub token lives only in the Blood process. It is
  never logged, returned by the API, or embedded in the client. Error messages
  are sanitized (no URLs or headers).
- **Untrusted text**: headlines, GitHub titles, Wikipedia text, journal entries
  and task titles are inserted by DOM/text APIs, never as HTML. Link targets from
  upstream data are restricted to `http(s)`.

## Architecture

```text
┌──────────────────────────── Browser (installable PWA) ────────────────────────────┐
│  ui/index.html · styles.css · app.js · puzzle.js · sw.js · manifest · localStorage │
└───────────────────────────────────────┬───────────────────────────────────────────┘
                                        │ JSON over HTTP (same origin, no auth in v1)
┌───────────────────────────────────────▼───────────────────────────────────────────┐
│                         bloodpress (single Blood 0.0.22 binary)                    │
│  main.blood      CLI, env seeding, serve loop, service wiring                      │
│  api.blood       router layer, validation, static PWA + SPA fallback              │
│  brief.blood     Open-Meteo / HN / GitHub / Wikipedia fetch, normalize, cache     │
│  almanac.blood   heatmap days, range aggregates, streak engine                     │
│  store.blood     schema + SQL (bsqlite / sql.sqlite)                               │
│  model.blood     types, date/validation helpers, JSON writers                      │
└───────────────────────────────────────┬───────────────────────────────────────────┘
                                        │
                                  bloodpress.db (SQLite)
```

- **[CONTRACT.md](CONTRACT.md)** — exact JSON API, data shapes, cache rules,
  errors and CLI contract shared by server and client.
- **[DESIGN.md](DESIGN.md)** — product brief, editorial art direction, every view
  and interaction, PWA constraints and definition of done.
- **[AGENTS.md](AGENTS.md)** — layout and working notes for future agents.

The HTTP server uses Blood's own `http` reactor and OpenTelemetry-free,
batteries-included storage via `sql.sqlite`; outbound HTTPS uses Blood's `http`
client and TLS. Blood's crypto/TLS stack is pre-alpha and unaudited upstream: this
project is meant for local and trusted-network use. Keep the default loopback
binding.

### API at a glance

| Method | Path | Purpose |
| --- | --- | --- |
| `GET` | `/api/health` | Service health and version |
| `GET` | `/api/today?date=YYYY-MM-DD` | Tasks (carried Big Three, done, small), entry, focus, counts, settings, edition |
| `POST` | `/api/tasks` | Add a Big Three or small task |
| `PATCH` | `/api/tasks/:id` | Edit, complete/reopen, promote/demote, move day |
| `DELETE` | `/api/tasks/:id` | Remove a task |
| `PATCH` | `/api/checkin` | Partial upsert of a day's entry |
| `POST` | `/api/focus/start` | Start a focus session (cancels any active one) |
| `POST` | `/api/focus/:id/finish` | Finish (`done`/`cancelled`), idempotent |
| `GET` / `PATCH` | `/api/settings` | Read or update identity, place, timezone, GitHub login |
| `GET` | `/api/brief?date=…&refresh=1` | Cached outside-world payloads with per-source status |
| `GET` | `/api/almanac?date=…&days=84` | Day aggregates, entries, range/all-time stats |

Errors are `{ "error": "…", "code": "…" }` with meaningful HTTP status codes
(`400`, `404`, `405`, `409` for a full Big Three). See `CONTRACT.md` for every
field, limit and example.

## Development

```sh
blood test                     # Blood unit tests (model, store, almanac, normalizers)
blood check && blood lint      # finish gate (lint exits non-zero on warnings)
blood build -o bloodpress.debug
node --test tests/puzzle.test.mjs tests/editorial.test.mjs
node --test tests/api.test.mjs # boots a binary on a temp DB, no network required

# Optional browser E2E: boots a binary on a temp DB and drives Chromium.
# Uses Playwright if resolvable (or PLAYWRIGHT_MODULE=/path/to/playwright);
# set CHROMIUM_PATH=/usr/bin/chromium if the bundled browser is not installed.
node tests/e2e.mjs
```

The CI workflow runs Blood checks/tests/lint, the Daily Glyph and copy-desk tests,
builds the release binary, runs the API contract tests against it, drives the PWA
in Chromium with the Playwright browser E2E, and builds and smoke-tests the
container image. Tag pushes (`v*`) build the binary, push
`ghcr.io/benmch/bloodpress` (`x.y.z`, `x.y`, `latest`), smoke-test the pushed
digest, and create the GitHub Release.

Release checklist: bump `package.blood`, `VERSION` in `model.blood`, `USAGE` in
`main.blood`, and the cache version in `ui/sw.js`; run the gates above; tag
`vX.Y.Z`.

## Design notes

- **Paper / Midnight** themes follow the system unless you flip the header toggle;
  the choice is stored in `localStorage` (`bp.theme`).
- **Type**: [Fraunces](https://fonts.google.com/specimen/Fraunces) for display,
  [Inter](https://fonts.google.com/specimen/Inter) for UI, and
  [JetBrains Mono](https://fonts.google.com/specimen/JetBrains+Mono) for labels.
  All three are bundled locally as WOFF2 under the SIL Open Font License (license
  texts in `ui/fonts/`).
- **No client framework**: plain ES modules and CSS, zero runtime dependencies,
  no build step. The Blood binary serves `ui/` directly and falls back to
  `index.html` for `/almanac`-style routes.
- **Accessibility**: keyboard-operable controls, labelled icon buttons, visible
  focus rings, dialog focus management, `aria-live` toasts, reduced-motion
  support, and colour contrast tuned for both themes.

## Credits

Built overnight on December 24–25, 2026 with
[Blood](https://github.com/anomalyco/blood), using DeepSeek subagents for the
editorial PWA and the Daily Glyph engine. Weather data by
[Open-Meteo](https://open-meteo.com/); headlines by
[Hacker News](https://news.ycombinator.com/); almanac text by
[Wikipedia](https://www.wikipedia.org/); workshop data by the
[GitHub REST API](https://docs.github.com/rest).

Independent project. Not affiliated with any of the data providers above.

## License

[MIT](LICENSE) © Ben McHone
