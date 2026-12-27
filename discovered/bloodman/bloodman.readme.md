<p align="center">
  <img src="assets/bloodman-logo.png" alt="Bloodman logo" width="128" height="128" />
</p>

<h1 align="center">Bloodman</h1>

<p align="center">
  A clean-room, Postman-compatible API client built in <strong>Blood</strong> (`0.0.23`), featuring a <strong>Native Desktop GUI</strong> (`pkg/ui` + `pkg/ui.app`), a <strong>concurrent background worker</strong>, and a <strong>CLI Runner</strong>.
</p>

<p align="center">
  <a href="assets/bloodman-ad.mp4">
    <img src="assets/bloodman-ad-poster.png" alt="Watch the Bloodman launch ad" width="760" />
  </a>
  <br/>
  <sub>Watch the 10-second promo ad: <a href="assets/bloodman-ad.mp4"><code>assets/bloodman-ad.mp4</code></a> · <a href="assets/bloodman-ad-sheet.png">Keyframe contact sheet</a> · Bloodshot script: <a href="ad/bloodman_ad.blood"><code>ad/bloodman_ad.blood</code></a></sub>
</p>

> Bloodman does not inspect, unpack, or reuse any proprietary Postman binaries or assets. It implements clean-room support for Postman's publicly documented Collection v2.1 and Environment JSON formats.

## Install on Windows

### Option 1: Windows Installer (`Setup.exe`) — Recommended
Download **`Bloodman-Setup-v0.3.1-win64.exe`** from the [Releases](https://github.com/javadroid/Bloodman/releases) page and run it. No admin rights required — installs to `%LOCALAPPDATA%\Programs\Bloodman`, adds `bloodman` and `bloodman-cli` to your User `PATH`, creates Start Menu & Desktop shortcuts with the Bloodman icon, and registers an uninstaller in Windows **Settings → Apps**.

### Option 2: PowerShell One-Liner (SHA-256 Verified)
```powershell
irm https://raw.githubusercontent.com/javadroid/Bloodman/main/installer/install.ps1 | iex
```

### Option 3: Portable ZIP
Download **`Bloodman-v0.3.1-win64.zip`** from [Releases](https://github.com/javadroid/Bloodman/releases), extract it anywhere, and launch `bloodman.exe` directly — or double-click `Install-Bloodman.cmd` to install it properly with shortcuts and `PATH`.

### Uninstall
Open **Settings → Apps → Bloodman → Uninstall**, or run:
```powershell
powershell -ExecutionPolicy Bypass -File "$env:LOCALAPPDATA\Programs\Bloodman\uninstall.ps1"
```
Your saved collections and environments in `%USERPROFILE%\.bloodman` are preserved unless you pass `-PurgeData`.

## Features

- **Native Desktop GUI** (`bloodman.exe`) — Obsidian Dark developer-workbench UI with **6 dedicated protocol workbenches**:
  - **HTTP/HTTPS** — Method dropdown, URL bar, Query Params, Auth (`None`, `Bearer`, `Basic`, `API Key`), Headers, Body (`JSON` formatter, `Raw Text`, `Form URL-Encoded`, `Multipart Form`), Assertions, line-numbered Pretty/Raw response viewer, and concurrent Collection Runner
  - **WebSocket (`ws://`/`wss://`)** — Dedicated live workbench with subprotocol support, Connect/Disconnect/Ping, Text/JSON/Hex frame composer, **saved message presets**, TX/RX counters, filterable message stream (`All`/`In`/`Out`/`Sys`) with search, and **Frame Inspector** (raw hex dump + byte size)
  - **Socket.IO (Listen & Emit)** — Dedicated Socket.IO workbench with `v4`/`v3`/`v2` Engine.IO support, query-string-preserving handshake URL + `Params` tab, **multi-argument emit** (`+ Arg`, `Arg 1`, `Arg 2`, ...), `Text`/`JSON`/`Base64`/`Hex` format selector with JSON validation, `Ack` toggle, default `'message'` event name, **Events** tab (`Listen All` + per-event `ON`/`OFF` + descriptions + duplicate check + live `Listening to` / `Stopped listening to` logs), **Settings** tab (client version, path, namespace, timeout, reconnect), `Listening to N events` badge, `Connected`/`Disconnected` pill, deterministic color-coded event pills, `HH:MM:SS.mmm` timestamps, and Message Inspector
  - **Raw TCP/TLS Sockets** — Dedicated raw socket workbench with TCP/TLS toggle (`std.sys.Net` + `tls.io`), `host:port`, **Listen ON/OFF** pause/resume, TX/RX byte counters, Text/Hex composer with `None`/`LF`/`CRLF` line endings, quick snippets (`PING`, `HTTP GET`, `HEX 00..03`), and UTF-8/Hex log + Packet Inspector
  - **Server-Sent Events (SSE)** — Dedicated EventStream workbench with parsed `event_type` / `id` / `data` event cards
  - **gRPC Studio** — Dedicated gRPC workbench supporting **Unary, Server Stream, Client Stream, and Bidi Stream**, TLS toggle, compression (`Identity`/`Gzip`), **`.proto` Schema parser** with clickable RPC picker, **Proto Fields wire builder**, JSON↔Protobuf encoder, raw Hex mode, **Wire Inspector** (decoded + wire summary + raw hex), metadata, headers & trailers, and assertions
  - **Core UX & Concurrency:**
    - Native vector Bloodman logo emblem (`assets/bloodman-logo.svg`, `assets/bloodman-logo.png`, `assets/bloodman.ico`)
    - **Non-blocking concurrent worker thread** (`src/worker.blood`) — `Send`, `Run All`, WebSocket, Socket.IO, Raw Socket, and gRPC streaming run off the UI thread with live spinner, progress bar, and instant **Cancel** button (zero "Not Responding" freezes)
    - Collapsible collections with inline **+ Add Request**, **Run**, and **`...` context menu** buttons
    - **Context menus** (right-click, `Shift+Click`, or `...`) for Collections, Requests (including **Move to Collection**, Rename, Duplicate, Copy as cURL, Send, Delete), History, and empty sidebar
    - **Click-and-drag** requests directly onto any collection header with live drop highlight and floating drag ghost pill
    - **Floating root-level dropdown menus** for Environment, Protocol, HTTP Method, Auth Type, Body Mode, gRPC Call/Payload/Compression, WebSocket Format, and Raw Socket Line Ending
    - Toast notifications and automatic local workspace persistence (`~/.bloodman/workspace.json` or `$BLOODMAN_HOME`)
- **CLI Runner** (`bloodman.exe <cmd>` or standalone `bloodman-cli.exe`):
  - `send`, `run`, `import`, `import-curl`, `export`, `export-env`, `export-curl`, `sse`, `ws`, `socketio`, `socket`, `grpc` (`--mode unary|server-stream`, `--gzip`, `--proto <file.proto>`), `history`, `help`
- **Templating & Auth**:
  - `{{variable}}` interpolation (precedence: Environment > Collection > Globals, cycle guard depth 8)
  - Dynamic built-ins: `{{$timestamp}}`, `{{$randomInt}}`, `{{$guid}}` / `{{$uuid}}`
  - RFC 4648 Base64 Basic Auth, Bearer tokens, API keys, RFC 3986 percent encoding
- **Postman v2.1 & cURL Interop**:
  - Nested folder Postman Collection v2.1 JSON import & export
  - Postman Environment JSON import & export
  - Shell-aware cURL import & export
- **Assertions & Collection Runner**:
  - `StatusEquals`, `StatusInRange`, `BodyContains`, `HeaderExists`, `HeaderEquals`, `JsonPathExists`, `JsonPathEquals`, `LatencyUnderMs`
  - Lightweight JSONPath (`$.user.name`, `$.items[0].id`, `$.items.length()`)

## Benchmarks: Postman Desktop vs Bloodman

Measured on Windows (same machine). Postman Desktop was launched fresh and sampled every 2 s for 30 s; Bloodman Desktop was sampled across a 16 s idle window while open; Bloodman CLI (`bloodman-cli.exe`, 2.98 MB) was benchmarked against a local `127.0.0.1` HTTP server returning a 48-byte JSON payload.

### Desktop Resource Usage

| Metric | Postman Desktop | Bloodman Desktop | Bloodman vs Postman |
| --- | ---: | ---: | ---: |
| **Processes** | 5 (Electron) | 1 (native D3D12) | **5× fewer** |
| **CPU time (to idle)** | 23.55 s | 2.22 s *(0.00 s idle delta)* | **10.6× less** |
| **Idle Working Set** | 1,153.3 MB | 77.6 MB | **14.9× less** |
| **Idle Private Memory** | 968.2 MB | 87.0 MB | **11.1× less** |
| **Peak Working Set** | 1,259.2 MB *(sum of per-process peaks)* | 89.0 MB | **14.1× less** |
| **Executable size** | Electron bundle | 4.08 MB (`bloodman.exe`) | — |

### Postman Desktop Startup Breakdown (at 30 s)

| Process | CPU (s) | Working Set | Private | Peak WS |
| --- | ---: | ---: | ---: | ---: |
| Largest renderer | 13.02 | 753.5 MB | 672.9 MB | 790.4 MB |
| Secondary processes (×4) | 10.53 | 399.7 MB | 295.3 MB | 468.7 MB |
| **Total (5 processes)** | **23.55** | **1,153.3 MB** | **968.2 MB** | **1,259.2 MB** |

### Bloodman CLI Response Time (Loopback `127.0.0.1`)

| Workload | Runs | Min | Median | Mean | Max | CPU Time* | Peak WS | Peak Commit |
| --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| `help` (cold start) | 10 | 19.75 ms | 22.93 ms | 29.19 ms | 87.51 ms | 15.62 ms | 7.00 MB | 2.87 MB |
| `send GET` (1 req + assert) | 10 | 27.42 ms | 29.61 ms | 34.95 ms | 74.45 ms | 0.00 ms | 8.12 MB | 4.07 MB |
| `run` (10 reqs + assert) | 5 | 35.09 ms | 67.23 ms | 75.21 ms | 125.51 ms | — | — | — |
| `run` (100 reqs + assert) | 1 | — | 866.45 ms | — | — | 15.62 ms | 8.07 MB | 4.36 MB |

*\*Win32 `GetProcessTimes` uses ~15.625 ms tick resolution, so sub-tick runs report `0.00 ms`. `newman` was not installed on this machine, so automated CLI request-latency numbers are Bloodman-only.*

## Quick Start

```cmd
:: Load MSVC + Windows SDK, LLVM/Clang, and Blood on Windows
call "C:\Program Files\Microsoft Visual Studio\2022\Community\VC\Auxiliary\Build\vcvars64.bat"
set "PATH=C:\Program Files\LLVM\bin;%LOCALAPPDATA%\Programs\Blood\bin;%PATH%"

:: Run tests
blood test

:: Check and lint
blood check
blood lint

:: Build native binaries
blood build bloodman.main -o bloodman.exe
blood build bloodman.cli_main.main -o bloodman-cli.exe
```

```powershell
# Launch GUI
.\bloodman.exe

# CLI examples
.\bloodman.exe help
.\bloodman.exe send GET https://httpbin.org/get --assert-status 200
.\bloodman.exe run collection.json -e env.json
.\bloodman.exe import-curl "curl -X POST https://example.com/api -H 'Content-Type: application/json' -d '{\"hello\":\"blood\"}'"
.\bloodman.exe export "Sample APIs" -o sample.postman_collection.json
.\bloodman.exe export-env "Local Dev" -o local.postman_environment.json
.\bloodman.exe sse https://httpbin.org/stream/3 --max-events 3
.\bloodman.exe ws wss://echo.websocket.events --send "hello"
.\bloodman.exe socketio http://127.0.0.1:3000 --event chat:message --data '{"text":"hi"}'
.\bloodman.exe socket 127.0.0.1:9000 --send "PING" --ending crlf
.\bloodman.exe grpc http://127.0.0.1:50051 /helloworld.Greeter/SayHello --mode unary --proto greeter.proto --data '{"name":"Bloodman"}'
```

## Architecture

| Module | Responsibility |
| --- | --- |
| `src/model.blood` | Core types (`RequestSpec`, `ResponseSnapshot`, `Collection`, `Environment`, `WorkspaceData`, protocol configs) |
| `src/template.blood` | `{{var}}` interpolation with cycle guard, dynamic built-ins, Base64, URL/form/multipart encoders, hex codec |
| `src/assertions.blood` | Lightweight JSONPath evaluator and assertion engine |
| `src/postman.blood` | Postman Collection v2.1 and Environment JSON import/export |
| `src/curl.blood` | Shell-aware cURL parser and command generator |
| `src/storage.blood` | Local JSON workspace persistence, starter seed data for all 6 protocols, and history cap |
| `src/socketio.blood` | Engine.IO v4 / Socket.IO v4 URL builder, packet encoder/decoder, and listener matching |
| `src/raw_socket.blood` | Raw TCP & TLS socket client (`std.sys.Net` + `tls.io` + `http.Socket`) with Text/Hex & line-ending codecs |
| `src/proto_codec.blood` | `.proto` (proto3) schema parser, sample JSON generator, Proto Fields & JSON↔Protobuf encoder, wire decoder |
| `src/http_exec.blood` | HTTP/HTTPS execution via `pkg/http` |
| `src/sse_exec.blood` | Server-Sent Events streaming via `http.SseParser` |
| `src/ws_exec.blood` | WebSocket (`ws://`/`wss://`) client (Text/Binary/Ping, subprotocols) and Socket.IO exchange |
| `src/grpc_exec.blood` | gRPC client (Unary + Server/Client/Bidi Streaming, compression, metadata, `.proto` JSON codec) |
| `src/runner.blood` | Unified protocol dispatch, sequential and concurrent collection runner |
| `src/worker.blood` | Background OS-thread worker for non-blocking `Send`, concurrent `RunCol`, WS, Socket.IO, Raw Socket, and gRPC streams |
| `src/cli.blood` / `src/cli_entry.blood` | CLI commands and standalone CLI entry |
| `src/gui_theme.blood` / `gui_state.blood` / `gui_view.blood` / `gui.blood` | Obsidian Dark desktop GUI with 6 dedicated protocol workbenches, floating dropdowns, context menus, and drag-and-drop |
| `installer/` | Windows `install.ps1`, `uninstall.ps1`, `Install-Bloodman.cmd`, and `package-windows.ps1` (`Setup.exe` + portable ZIP + SHA-256) |
| `ad/bloodman_ad.blood` / `src/ad_render.blood` | Bloodshot launch ad script and pure-Blood deterministic video + stereo WAV renderer |
| `src/main.blood` | Unified entry point (launches GUI by default or dispatches CLI args) |

## Contributing

Contributions are welcome! See [CONTRIBUTING.md](CONTRIBUTING.md) for prerequisites, workflow, and conventions.

## License

MIT License — see [LICENSE](LICENSE).
