<div align="center">

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="docs/logo-dark.svg">
  <img src="docs/logo-light.svg" alt="" width="96" height="96">
</picture>

# AerosPanel Blood

[![Written in Blood](https://img.shields.io/badge/Written_in-Blood-a31d32?style=flat-square)](src/main.blood)

A rewrite of [AerosPanel](https://github.com/DevModee/Aeros-Panel) in [Blood](https://github.com/anomalyco/blood). One static binary, server-rendered pages, no Node runtime for the panel.

![User service controls on Alpine](docs/operations.png)

</div>

The [Linux x64 and ARM64 panel](src/) is written in Blood. The [native C adapters](native/) handle SQLite, idle memory release and WebSocket connections to log readers and pseudo-terminals. GitHub Linguist currently counts the recognized source languages separately. The [32-bit x86 edition](compat/) is a separate Go port because Blood 0.0.25 lacks a Linux i686 target.

Version 0.5.1 manages user services, deploys and rolls back Git revisions, archives apps in the background and configures Caddy. Projects follows live logs over WebSocket. The optional web terminal runs interactive editors such as `vi`. [Set up operator mode](docs/operations.md) to enable authentication and writes. The default is read-only.

The operator keeps settings and job status in a private SQLite database. The Blood build imports the previous flat-file settings on first start. It supports one active admin session. The production Node database has a different schema.

## Install on Linux

As a non-root user with curl, sha256sum and standard Unix tools, run:

```sh
curl -qfsSL --proto '=https' --proto-redir '=https' https://raw.githubusercontent.com/DevModee/Aeros-Panel-Blood/v0.5.1/install.sh | sh
```

[Inspect the installer](install.sh) before running it. It verifies a pinned SHA-256, installs to `~/.local/bin/aeros` and refuses to replace an existing file. Run `"$HOME/.local/bin/aeros"` for local read-only mode. For an admin account follow [operator setup](docs/operations.md). No Python is needed to install the binary or initialize the account.

[Download the binaries and SHA256SUMS](https://github.com/DevModee/Aeros-Panel-Blood/releases/tag/v0.5.1). Windows is a read-only demo. Verify the complete download with `sha256sum -c SHA256SUMS` or use `Get-FileHash -Algorithm SHA256 .\aeros.exe` on Windows.

| Platform | Download | Implementation |
| --- | --- | --- |
| Linux x86-64 | `aeros-linux-x64` | Blood, static musl |
| Linux ARM64 | `aeros-linux-arm64` | Blood, static musl |
| Linux x86 32-bit | `aeros-linux-386` | Go compatibility edition, static, soft float |
| Windows x64 | `aeros.exe` | Blood, read-only demo |

The installer selects the Linux build using `uname -m`. On an existing installation use a different `AEROS_BIN_DIR` to stage the new binary. Read the [upgrade notes](docs/operations.md#upgrading-and-persistence) before switching. ARMv7 is unsupported.

The [Ubuntu verification run](https://github.com/DevModee/Aeros-Panel-Blood/actions/runs/52213284503) exercised a real ARM64 runner and an x86-64 runner. The i386 executable ran on 64-bit kernels with 32-bit compatibility on both Ubuntu and Alpine. A physical 32-bit-only CPU remains untested.

The 32-bit edition has a smaller dashboard and a different API. It shares the terminal client, log streaming, SQLite settings, service templates, background backups and Git operations. It uses a Go runtime with garbage collection. It requires `127.0.0.1` as the host and an explicit port for the local HTTP monitor. Use a fresh workspace. The screenshots, performance results, detailed API and hardware views below describe the Blood build.

## Measurements for 0.5.1

Celeron J3160, Alpine 3.25.0, Linux x64 operator, December 28, 2026 in Argentina. The same [sequential benchmark](bench/bench.py) recorded **640 KiB RSS after 10 seconds idle** (2,692 KiB on 0.5.0), including 196 KiB anonymous memory (previously 328 KiB). The executable is 2,853,216 bytes. Median startup took 7.6 ms over 20 starts. RSS reached 1,612 KiB after login and 1,668 KiB immediately after 1,000 sensor requests. [Raw run](bench/operator-0.5.1-2026-12-28.jsonl)

After five seconds without an HTTP request or an open stream, the Linux Blood build closes SQLite and asks Linux to drop clean code and asset pages from the process resident set with `MADV_DONTNEED`. The one-shot cleanup thread then exits. Session state stays in memory. The kernel may keep file pages cached. A reduction in process RSS does not imply an equal reduction in system or cgroup usage.

We also measured three cycles after login, loading Dashboard, Operations, the terminal bundle, Projects, Monitor and sensors. Each cycle waits ten seconds and reads a known SQLite job through the same authenticated session.

| x64 version | RSS after loading pages | RSS after idle | Anonymous memory after idle | First job read, median |
| --- | ---: | ---: | ---: | ---: |
| [0.5.0](bench/resume-0.5.0-2026-12-28.jsonl) | 2,904 KiB | 2,904 KiB | 412 KiB | 1.878 ms |
| [0.5.1](bench/resume-0.5.1-2026-12-28.jsonl) | 2,984 to 2,988 KiB | 728 KiB | 284 KiB | 2.292 ms |

The first job read reopened SQLite and returned the process to 2,856 KiB RSS. The [stress run](bench/stress-0.5.1-2026-12-28.jsonl) had zero errors over 8,000 requests. With 64 clients it served 1,410.5 successful requests per second with p95 of 47.01 ms. Peak sampled sensor RSS was 2,960 KiB and peak login RSS was 19,088 KiB. The stress script samples its initial RSS after just two seconds, before cleanup. These are separate workloads. Open terminals, log readers, background jobs, the browser and other architectures have different costs. The Go edition is unchanged.

## Measurements for 0.5.0

Celeron J3160, Alpine 3.25.0, December 27, 2026 in Argentina, operator mode. The Linux x64 binary is **2,850,752 bytes**. With SQLite and the bundled terminal, median startup increased from 5.8 to **7.7 ms** over 20 starts. Idle RSS increased from 944 to **2,692 KiB**. It reached 2,696 KiB after authentication and 2,760 KiB after 1,000 sequential sensor requests. [Sequential run](bench/operator-0.5.0-2026-12-27.jsonl)

| Clients | Requests | Errors | Successful req/s | p95 | Peak sampled sensor RSS |
| ---: | ---: | ---: | ---: | ---: | ---: |
| 1 | 2,000 | 0 | 463.4 | 4.33 ms | 2,760 KiB |
| 8 | 2,000 | 0 | 1,385.4 | 6.42 ms | 2,768 KiB |
| 32 | 2,000 | 0 | 1,422.0 | 23.86 ms | 2,840 KiB |
| 64 | 2,000 | 0 | 1,443.2 | 44.93 ms | 2,868 KiB |

The highest process high-water mark during login was 19,040 KiB. [Stress run](bench/stress-0.5.0-2026-12-27.jsonl). These figures exclude browser memory, active terminal sessions, external log readers and worker processes. Use the commands below with a fresh operator home. The Node comparison further down is historical.

## Measurements for 0.4.1

On the same Celeron J3160 with Alpine 3.25.0 on December 27, 2026 (Argentina), the Linux executable was **921,864 bytes**. The median time to the first 200 was **5.8 ms** over 20 starts. RSS was **944 KiB idle**, 948 KiB after login and 996 KiB after 1,000 sequential authenticated sensor requests. [Raw sequential run](bench/operator-0.4.1-2026-12-27.jsonl).

| Concurrent clients | Requests | Errors | Successful req/s | p95 | Peak sampled sensor RSS |
| ---: | ---: | ---: | ---: | ---: | ---: |
| 1 | 2,000 | 0 | 688.5 | 1.77 ms | 992 KiB |
| 8 | 2,000 | 0 | 1,687.9 | 5.21 ms | 1,004 KiB |
| 32 | 2,000 | 0 | 1,536.9 | 23.03 ms | 1,040 KiB |
| 64 | 2,000 | 0 | 1,625.7 | 39.65 ms | 1,076 KiB |

The highest process RSS high-water mark was **17,232 KiB (16.83 MiB)** during scrypt login. The sensor column samples the panel's `smaps_rollup` about every 10 ms after authentication and may miss short spikes. Each level uses a fresh process, one login and a shared cookie. Each client requests `/api/sensors` over a fresh loopback connection, then waits for the response. The Python client shares the machine. Builds, terminal sessions and backup processes are outside this workload. [Raw stress results](bench/stress-0.4.1-2026-12-27.jsonl).

## Reproduce the 0.5.1 measurements

Run the stress test as a regular Linux user. It creates a temporary operator workspace and uses four consecutive ports. For the sequential run, use the operator environment and password described below.

```sh
python3 bench/resume.py ./dist/aeros-linux-x64 --port 17140
python3 bench/stress.py ./dist/aeros-linux-x64 --port 17130
AEROS_SERVICES=samba,crond AEROS_PORT=17134 BENCH_LOGIN="admin:$PW" python3 bench/bench.py blood-0.5.1 17134 /api/health /api/sensors 20 -- ./dist/aeros-linux-x64
```

## Earlier comparison with the Node.js panel (0.3.0)

Intel Celeron J3160 at 1.60 GHz, 8 GB RAM, Alpine 3.25.0, Linux 7.3.8, OpenRC. Node.js v26.15.0 and Blood 0.0.25. Measured on 2026-12-27 Argentina time, one benchmark instance at a time, warm file cache. [Raw results](bench/operator-2026-12-27.jsonl).

| Metric | Blood 0.3.0 | AerosPanel Node | Bare Node HTTP |
| :--- | ---: | ---: | ---: |
| Start to first HTTP 200, median | 4.6 ms | 1228 ms | 360 ms |
| Idle RSS | 900 KiB | 91,216 KiB | 69,200 KiB |
| Idle PSS | 892 KiB | 53,427 KiB | 35,210 KiB |
| Idle anonymous memory | 124 KiB | 33,500 KiB | 17,968 KiB |
| RSS after login | 904 KiB | 91,648 KiB | n/a |
| RSS after 1,000 requests | 952 KiB | 96,008 KiB | 82,260 KiB |
| Sensor latency, median | 1.38 ms | 5.51 ms | n/a |
| Sensor latency, p99 | 1.95 ms | 12.37 ms | n/a |
| CPU per sensor request | 0.78 ms | 5.25 ms | n/a |
| Idle threads | 1 | 11 | 7 |
| Idle CPU, 10 seconds | 0% | 0.1% | 0% |

These are process measurements from /proc, in KiB or MiB (1024-based). Idle is sampled ten seconds after startup, before login. An authenticated GET of sensor data is repeated 1,000 times on each panel, one request per connection. Node caches sensor data for a second. Blood reads the host on each request. The tiny Node control serves a fixed response without authentication or sensors.

RSS includes file-backed and shared pages. A running Node process can share pages with other services. The N3060 numbers from the original project's Debian cgroup measurements (27.1 MB, later 15.3 to 20.4 MB) are a different metric and machine. Do not use them to calculate a speedup.

The 0.3.0 Linux binary was **871,208 bytes**. The Alpine Node executable is 61,256,120 bytes, plus 31,020 KiB of allocated disk space across backend/dist, backend/node_modules and frontend/dist. The Blood binary does not include external tools like Git, tar, curl, Caddy or the applications' runtimes. The idle memory numbers do not measure peak memory while hashing passwords, compiling, deploying or backing up.

### Reproduce

Build first. Follow the [operator setup](docs/operations.md) on Alpine to create a fresh private home, export the three directory variables and set the password. Stop the panel before benchmarking. Run from this repository. Adjust the Node install path if needed.

```sh
read -rs -p 'Benchmark admin password: ' PW
AEROS_PORT=17080 AEROS_SERVICES=samba,crond BENCH_LOGIN="admin:$PW" \
  python3 bench/bench.py blood-operator 17080 /api/health /api/sensors 20 -- ./dist/aeros-linux-x64

PW="$(openssl rand -hex 24)"
DB="$(mktemp -d)/bench.db"
PORT=17081 HOST=127.0.0.1 AEROS_DB_PATH="$DB" AEROS_ADMIN_USER=bench AEROS_ADMIN_PASSWORD="$PW" BENCH_LOGIN="bench:$PW" \
  python3 bench/bench.py aerospanel-node 17081 /api/health /api/system/metrics 10 -- node /opt/aeros-panel/backend/dist/index.js
unset PW
PORT=17082 python3 bench/bench.py node-floor 17082 / / 10 -- node bench/node-floor.mjs
wc -c dist/aeros-linux-x64 /usr/bin/node
du -sk /opt/aeros-panel/backend/dist /opt/aeros-panel/backend/node_modules /opt/aeros-panel/frontend/dist
```

### Earlier versions

The [read-only run](bench/results-2026-12-27.jsonl) went from 2.11 MiB RSS in 0.1 to 0.81 MiB in 0.2. A dedicated loopback client, statvfs in place of df and size optimization with LTO reduced the binary from 2.36 MB to 0.73 MB. That run did not include a login.

![Dashboard with live data from an Alpine server](docs/dashboard.png)

## What it does

Screenshots show the Linux responses during an isolated OpenRC test with a real Python service. Its memory is separate from the panel.

| View | Data |
| :--- | :--- |
| Operations | User services, templates, environment, deploy and rollback, backups, Caddy, status and notifications. |
| Dashboard | CPU, memory, disk, temperature, battery and uptime, from `/proc`, `/sys` and `statvfs`. State of each service. |
| Projects | State, memory and CPU time of each service. Follow live output or page through 1,000 lines, 100 at a time. |
| Monitor | One request to a health URL on this machine: latency, HTTP status, app and database status. |
| Server info | System, hardware and network, with addresses hidden until you ask. Memory, threads and size of the panel itself. |

The monitoring code supports systemd (`systemctl show`, `journalctl`) and OpenRC (`/run/openrc`, `/var/log`). Pages render on the server. Projects and Operations load a small local script for live controls. The monitor performs no background polling.

![Services and logs](docs/projects.png)

![App monitor](docs/monitor.png)

![Server identity and panel footprint](docs/server.png)

There is a JSON API with the same data: `GET /api/health`, `/api/services`, `/api/services/{name}/logs?page=0`, `/api/sensors`, `/api/server` and `POST /api/monitor` with `{"url": "http://127.0.0.1:3000/health"}`.

## Run

Build it (next section), copy the binary to the server and start it:

```sh
AEROS_SERVICES=nginx,postgresql ./aeros-linux-x64
```

| Variable | Meaning | Default |
| :--- | :--- | :--- |
| `AEROS_SERVICES` | Services to show, separated by commas | none |
| `AEROS_MONITOR_URL` | Health URL checked by the Monitor view | none |
| `AEROS_PORT` | Port on `127.0.0.1` | `7080` |
| `AEROS_DEMO` | `1` shows sample data | off |

For login and write access follow the [operator setup](docs/operations.md). Then open `http://127.0.0.1:7080`. From another computer, use a tunnel: `ssh -L 7080:127.0.0.1:7080 you@server`.

The user that runs it needs read access to the logs: group `systemd-journal` on systemd, `wheel` or `adm` for `/var/log/messages` on others.

On Windows there is no init system to read, so the panel starts in `DEMO` mode. It says so on every page, and services, sensors and logs are sample data. The monitor is real.

## Build

You need [Blood 0.0.25](https://github.com/anomalyco/blood/releases/tag/v0.0.25) and Clang with LLD. Linux builds also require the target SQLite headers and static archive (`sqlite-dev` and `sqlite-static` on Alpine).

```sh
mkdir -p dist
blood check
blood lint
blood test
blood build --opt z --lto full -o dist/aeros

# Static Linux binary, from any system. "generic" keeps it running on CPUs without AVX, such as old Celerons.
BLOOD_CPU=generic blood build --target x86_64-unknown-linux-musl --opt z --lto full -o dist/aeros-linux-x64
# Select the ARM64 sysroot before cross-compiling.
BLOOD_CPU=generic blood build --target aarch64-unknown-linux-musl --opt z --lto full -o dist/aeros-linux-arm64
```

For the separate i386 binary, install Go 1.27.1 and Python 3 on the build machine. The generated files come from the same checked-in frontend. No Python is needed to run the panel.

```sh
python3 tools/compat_assets.py
(cd compat && CGO_ENABLED=0 GOOS=linux GOARCH=386 GO386=softfloat go build -trimpath -ldflags="-s -w" -o ../dist/aeros-linux-386 .)
```

To refresh the vendored xterm bundle, install `@xterm/xterm@6.0.0` and `@xterm/addon-fit@0.11.0` using `npm install --ignore-scripts` in a scratch directory. Run `python3 tools/terminal_assets.py /path/to/scratch` from the repo root. [MIT notices](docs/xterm-license.txt).

<details>
<summary>Building on Windows without installing Visual Studio components</summary>

This is the setup the published numbers were built with:

- `blood-windows-x64` 0.0.25 from the release page, checked against its `SHA256SUMS`.
- LLVM 22.1.8 unpacked with 7-Zip, not installed. `BLOOD_CC` points to its `clang.exe`.
- For `aeros.exe`: a Windows SDK in `LIB` and `INCLUDE`.
- For the Linux binary: a musl sysroot in `BLOOD_MUSL_SYSROOT`, made from the Alpine 3.22 packages `sqlite-dev` and `sqlite-static` (3.49.2-r2), `musl-dev` and `gcc` (for `crtbeginT.o`, `crtend.o`, `libgcc.a` and `libgcc_eh.a`). Debug sections were removed with `llvm-strip --strip-debug`, because this LLD build has no zlib.

</details>

## Security

- Listens on `127.0.0.1` only. Keep it private. Read-only mode has no login. Operator mode requires a private home and login.
- Answers only when `Host` is `localhost` or a loopback address, which stops DNS rebinding.
- A POST from another origin is refused.
- Service names go through the same rules as AerosPanel and must be on the configured list.
- The monitor accepts `http://127.0.0.1` and `http://localhost`, builds the request itself and does not follow redirects. The address it connects to is fixed to `127.0.0.1` in the code.
- Only generated user services can be changed. System services remain read-only.

## Limits

- Blood is a pre-alpha. Its Windows support is experimental and its formatter does not exist yet.
- Tested on Alpine OpenRC hardware and a GitHub-hosted Ubuntu 24.04.5 runner running systemd 255 with a real user bus. [Integration test](tools/smoke.py) and [Ubuntu verification workflow](.github/workflows/ubuntu.yml). No system services are modified by the panel.
- OpenRC has no memory accounting, so memory is the RSS of the service's process tree. Services without a pidfile show `N/A`.
- The HTTP handler processes requests serially. Connections queue at the 64-connection limit. Deploys, rollbacks and manual archives run separately. Other slow actions such as service control or Caddy reload can still block HTTP requests. The dashboard shows one battery and one temperature.

## License

[MIT](LICENSE)
