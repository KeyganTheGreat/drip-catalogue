# server-vitals

A lean, living dashboard for a homelab server, written in [Blood](https://blood-lang.org).

Repo: **https://github.com/iSparsh/server-vitals** · [Releases](https://github.com/iSparsh/server-vitals/releases)

One static binary. One thread. About **3.5 MB of RAM**. No JavaScript framework, no database, no
container. It reads `/proc`, `df`, your container runtime and HTTP health probes, then serves a
single-page dashboard and a small JSON API for agents.

![Server Vitals — desktop](docs/shots/app-final.png)

More screenshots: [`docs/shots/app-final-cpu.png`](docs/shots/app-final-cpu.png) (expanded CPU
detail), [`docs/shots/app-final-390.png`](docs/shots/app-final-390.png) (mobile).

---

## Run it

```sh
# demo: simulates the asus box (Arch, i3-8145U, 4 threads, 3 containers) with real local collectors off
./server-vitals --demo --port 4321          # -> http://127.0.0.1:4321

# live: real metrics from this machine, config from ./dashboard.json
./server-vitals --config dashboard.json     # default port 4321

# one-shot: collect once and print the JSON snapshot (no server) — handy over ssh
./server-vitals doctor --config dashboard.json
```

Build from source (needs `blood` 0.0.25 and Clang 16+):

```sh
export PATH="$HOME/.blood/bin:$PATH"
blood check && blood test
blood build --release -o server-vitals
```

### Flags

| Flag | Meaning |
| --- | --- |
| `-c, --config PATH` | Config file (default `dashboard.json`; missing file falls back to defaults) |
| `-p, --port N` | Listen port (overrides config) |
| `--bind ADDR` | `127.0.0.1` (default) or `0.0.0.0` / `any` |
| `--demo` | Simulated asus homelab data (no docker/health probing) |
| `--web-dir DIR` | Serve `web/` from disk instead of the embedded copy (development) |
| `doctor` | Print the state snapshot as pretty JSON and exit |
| `--version`, `--help` | Print and exit |

The release binary embeds the site. The main process used about 3.7 MB RSS on
the ASUS host during live viewing. Short-lived collectors such as Podman can
raise the service's total memory usage above the main process's RSS.

---

## Using the laptop

The red wireframe is an interactive schematic based on the
[ASUS VivoBook X512](https://www.asus.com/laptops/for-home/vivobook/vivobook-15-x512/techspec/)
and [X512 teardown photos](https://www.insidemylaptop.com/how-to-disassemble-asus-vivobook-15-f512-x512/).
It represents the same chassis on every host. The four exploded layers group
live measurements by function. Their component counts and positions are illustrative.

- Drag to orbit, Shift-drag to pan, and scroll or use **+** and **−** to zoom.
  The arrow keys rotate the focused canvas. **Reset** restores the camera.
- Click the keyboard or **Explore hardware** to separate the layers. Select a
  board to inspect CPU threads, RAM and swap, network interfaces, or storage.
- The laptop screen contains working app links and plots. Choose **Focus screen**
  for a larger view, especially on phones. The compact phone display hides signals
  and some secondary readings until you focus it.
- Choose a 30-second, one-minute or five-minute history. Hover to compare samples
  across all three graphs. The upper network trace shows downloads, the lower uploads.
  Open details directly with `?open=cpu`, `?open=mem`, `?open=net`, or `?open=disk`.
  Storage lists every configured mount with `/home` first.
- **Processes** shows the 12 largest RSS entries and up to 12 additional active CPU
  consumers. **Containers** shows runtime, image and usage. Both support filtering
  and sorting.
- Click the trackpad or press **Ctrl/Cmd+K** to launch an app, inspect a metric,
  pause, or export the current JSON snapshot. The prompt searches these commands
  and does not execute shell input.

History stays in the tab for at most five minutes. Hidden and paused tabs stop
polling and rendering telemetry. The daemon samples fast counters on demand and
shares a sample across requests within 750 ms. The monotonic `sample_ms` field
identifies each sample. Slow collectors have their own timers and stop after the
configured idle period. A slow subprocess can still delay a request.

---

## Configuration (`dashboard.json`)

Every field is optional except the ones you use. Missing fields take defaults. The file is
hot-reloaded when its mtime changes, and written back atomically when mutated through the API.

```json
{
  "title": "asus",
  "port": 4321,
  "bind": "127.0.0.1",
  "poll_ms": 1000,
  "docker": true,
  "docker_all": false,
  "docker_stats": true,
  "docker_poll_ms": 3000,
  "docker_stats_poll_ms": 8000,
  "health_poll_ms": 15000,
  "disk_poll_ms": 30000,
  "idle_pause_ms": 5000,
  "net_iface": "wlo1",
  "weather": { "lat": 43.0731, "lon": -89.4012, "place": "Madison, WI" },
  "disks": [
    { "mount": "/", "label": "root" },
    { "mount": "/home", "label": "home" },
    { "mount": "/boot", "label": "boot" }
  ],
  "apps": [
    {
      "id": "jellyfin",
      "name": "Jellyfin",
      "desc": "Asylum · media",
      "url": "https://asus.tail9b2c89.ts.net:8096/",
      "logo": "logos/jellyfin.svg",
      "health": "http://127.0.0.1:8097/"
    }
  ],
  "widgets": [
    {
      "id": "hermes",
      "title": "Hermes gateway",
      "value": "checking…",
      "tone": "idle",
      "age": "live",
      "cmd": "if systemctl --user is-active --quiet hermes-gateway.service; then p=$(systemctl --user show -p MainPID --value hermes-gateway.service); r=$(awk '/VmRSS/{printf \"%.0f\", $2/1024}' /proc/$p/status); echo \"ok|Up · ${r:-?} MB RSS\"; else echo \"bad|Hermes gateway is down\"; fi",
      "interval_s": 20
    },
    { "id": "backups", "title": "Nightly backup", "value": "Last run 2h ago · ok", "tone": "ok", "age": "2h" }
  ]
}
```

| Field | Notes |
| --- | --- |
| `poll_ms` | Visible browser poll interval in milliseconds, minimum 1000. |
| `docker`, `docker_all`, `docker_stats` | Works with Docker or the Podman `docker` shim. Stats spawn `docker stats --no-stream` only while active. |
| `idle_pause_ms` | Stop collecting when nobody has requested `/api/state` for this long. |
| `net_iface` | Interface for the Network row; empty = first non-virtual interface. |
| `weather` | Coordinates are sent to the browser, which fetches Open-Meteo directly; nothing is proxied. |
| `apps[].logo` | Path served by server-vitals (`logos/aurral.svg`, `logos/jellyfin.svg`, `logos/copyparty.svg`, `logos/hermes.png`) or any URL. Missing/empty → monogram tile. |
| `apps[].health` | Optional HTTP URL checked with `curl --max-time 2`; 2xx/3xx/401/403 = online. Falls back to `apps[].container` state if no health URL. |
| `widgets[].cmd` | Optional shell command (runs via `sh -c` as the service user, 3 s timeout). The first stdout line becomes `value`; prefix it with `ok\|`, `warn\|`, `bad\|` or `idle\|` to set the tone (e.g. `echo "warn|3 failed units"`). Without a prefix, exit 0 → `ok`, failure → `bad`. `age` becomes `live` for command widgets. Minimum interval 5 s. Inline values without `cmd` are agent-owned. |

Tone values: `ok`, `warn`, `bad`, `idle`.

---

## Agent API

No auth by default (loopback only). All mutating requests return JSON and persist to the config
file. See `AGENTS.md` for a compact cheat sheet.

| Method & path | Body | Effect |
| --- | --- | --- |
| `GET /api/state` | – | Full dashboard snapshot (host incl. `tz_offset_s`/`tz_name`, cpu, memory, disks, network, containers, apps, widgets, processes, weather) |
| `GET /api/health` | – | `{"ok":true,"service":"server-vitals"}` |
| `GET /api/config` | – | Current config JSON |
| `POST /api/reload` | – | Re-read config from disk |
| `POST /api/apps` | `{id, name, url, desc?, logo?, icon?, container?, health?}` | Upsert an app |
| `DELETE /api/apps/{id}` | – | Remove an app |
| `PUT /api/widgets/{id}` | `{title?, value?, tone?, age?, cmd?}` | Upsert a signal |
| `DELETE /api/widgets/{id}` | – | Remove a signal |

```sh
# add a quick link
curl -X POST http://127.0.0.1:4321/api/apps -H 'content-type: application/json' -d '{
  "id":"glances","name":"Glances","desc":"System monitor",
  "url":"http://asus.tail9b2c89.ts.net:61208/","logo":""}'

# push a signal from a bot
curl -X PUT http://127.0.0.1:4321/api/widgets/backups -H 'content-type: application/json' -d '{
  "title":"Nightly backup","value":"Last run 2h ago · succeeded","tone":"ok","age":"2h"}'

# read state
curl -s http://127.0.0.1:4321/api/state | jq '.cpu, .containers[].name'
```

---

## Install on a server (systemd + Tailscale)

Release binaries (single static Linux x86_64 executable) are attached to
[GitHub Releases](https://github.com/iSparsh/server-vitals/releases). The install script pulls the
latest release, writes the config and systemd user unit, restarts the service and health-checks it.

```sh
# on asus: clone the repo and install/update from it
git clone https://github.com/iSparsh/server-vitals ~/server-vitals
~/server-vitals/scripts/install.sh --update-config

# or install remotely without cloning
curl -fsSL https://raw.githubusercontent.com/iSparsh/server-vitals/main/scripts/install.sh | bash
```

What `scripts/install.sh` does:

1. downloads `server-vitals` from `releases/latest` → `~/.local/bin/server-vitals` (or uses `SV_BINARY=/path`),
2. installs `dashboard.json` → `~/.config/server-vitals/dashboard.json` (kept as-is unless missing or `--update-config`),
3. installs `deploy/server-vitals.service` → `~/.config/systemd/user/server-vitals.service`
   (`MemoryMax=32M`, `CPUQuota=20%`, `Restart=on-failure`),
4. `systemctl --user daemon-reload && enable && restart`, then checks `/api/health`.

Boot autostart needs linger once: `loginctl enable-linger "$USER"` (already enabled on asus).

Expose it on the tailnet (tailnet-only HTTPS, leaves the other serve ports alone):

```sh
tailscale serve --bg --https=443 http://127.0.0.1:4321
# https://asus.tail9b2c89.ts.net/
```

**Update later:** `cd ~/server-vitals && git pull && ./scripts/install.sh` (config is kept).

**Cut a release** from a machine with Blood installed:

```sh
blood build --release -o server-vitals
gh release create v0.1.1 server-vitals --title "server-vitals v0.1.1" --notes "…"
```

### Live state on asus (replaced Homarr)

- `server-vitals.service` (systemd user): enabled + active, ~3.5 MB RSS, 1 thread, cgroup peak ~16 MB
  while `podman stats` runs. Verified dynamically over several polls: CPU %, per-core, temperature,
  memory, network rates/totals, container CPU+memory, top processes, all four app health probes.
- `tailscale serve --https=443` now proxies `https://asus.tail9b2c89.ts.net/` → `127.0.0.1:4321`
  (all other tailnet services unchanged: `:3001` Aurral, `:8096` Jellyfin, `:8443` Copyparty,
  `:9120` Hermes, `:6080` noVNC).
- **Homarr stopped and disabled**: Quadlet file moved to
  `~/.config/containers/systemd/homarr.container.disabled` (backup also at
  `~/.config/server-vitals/backups/homarr.container`), `homarr.service` stopped, the generated unit
  is gone after `daemon-reload`, and its container is no longer running. The `homarr-appdata` volume
  is untouched if you ever want to roll back (rename the file back + `systemctl --user daemon-reload &&
  systemctl --user start homarr.service` and restore the serve entry).
- Remaining containers on asus: `glances`, `aurral` (Glances is no longer required by the dashboard;
  stop/disable its Quadlet when you want those ~40 MB back).

**Security:** the API is unauthenticated. Keep `bind` at `127.0.0.1` and put it behind
`tailscale serve` (tailnet-only), or front it with your own auth proxy. `widgets[].cmd` executes
arbitrary shell commands as the service user; only edit config from trusted sources.

## Project layout

```
package.blood            Blood package manifest (dep: pkg/http)
dashboard.json           asus config (apps, logos, health URLs, weather, mounts)
src/config.blood         config + wire structs (@derive(std.Json))
src/core.blood           Core runtime struct + helpers (parsers, process runners)
src/collect.blood        /proc, thermal, df, docker/podman, curl health, process scan, config save/reload
src/state.blood          live + demo StateOut builders
src/assets.blood         GENERATED: embedded HTML/CSS/JS/logos (fonts inlined as base64 in CSS)
src/main.blood           CLI, HTTP app (routes/API), tick loop, Shared<Mutex<Core>> state
src/core_tests.blood     parser/config/state tests
web/                     frontend source (index.html, style.css, app.js, fonts/, logos/)
tools/embed.mjs          web/ -> src/assets.blood
tools/snapshot-sheet.mjs screenshot -> Sheet-ready HTML frame
deploy/server-vitals.service  systemd user unit installed by scripts/install.sh
scripts/install.sh       download latest release + install/update config, unit, service
LICENSE                  MIT
docs/                    research notes, screenshots, frozen Sheet HTML, reference material
```

### Development loop

```sh
# fast UI loop without rebuilding:
./server-vitals --demo --web-dir web --port 4321    # reads web/ from disk on every request

# or fully embedded:
node tools/embed.mjs && blood check && blood test && blood build --release -o server-vitals

# Sheet design artifact (design id in Sheet: Blood Server Dashboard)
docs/shots/app-final.png  # 1440x900 final capture
node tools/snapshot-sheet.mjs   # writes docs/sheet-snapshot.html
```

`blood lint` reports only style advice (mostly `needless_clone` on string literals and two
`unmarked_copy` structs); `blood check` and `blood test` pass clean.

### Research

- `docs/research/research-homelab.md` — asus inventory, services, the r/homelab dashboard thread survey.
- `docs/research/research-blood.md` — Blood HTTP/WASM/process investigation and measured footprint.
- `docs/research/research-ui.md` — UI/design research notes.
- `docs/reference/` — Blood launch frames + site capture, font specimen, reference scratch servers,
  original logo SVGs (`logos/`).

### Credits

App logos belong to their projects: Aurral (lklynet/aurral), Jellyfin, Copyparty (9001/copyparty),
Hermes (local `~/.hermes` asset). Typefaces: Anton, Open Mono, OpenMono Kinky, OpenMono Cond from
blood-lang.org; Instrument Serif from Google Fonts (OFL).
