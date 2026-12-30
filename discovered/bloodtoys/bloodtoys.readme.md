<p align="center">
  <img src="docs/assets/banner.png" alt="BloodToys — a stupidly fast launcher, key remapper and Windows power tools, written in Blood" width="100%">
</p>

<p align="center">
  <img alt="platform: Windows 10/11 x64" src="https://img.shields.io/badge/windows-10%2F11%20x64-dc1f3a?style=flat-square&labelColor=0a0a0a">
  <img alt="language: Blood 0.0.25" src="https://img.shields.io/badge/blood-0.0.25-dc1f3a?style=flat-square&labelColor=0a0a0a">
  <img alt="binary: 1.74 MiB single exe" src="https://img.shields.io/badge/single%20exe-1.74%20MiB-dc1f3a?style=flat-square&labelColor=0a0a0a">
  <img alt="warm show: 16.2 ms" src="https://img.shields.io/badge/Alt%2BSpace%20show-16.2%20ms-dc1f3a?style=flat-square&labelColor=0a0a0a">
  <img alt="status: pre-alpha" src="https://img.shields.io/badge/status-pre--alpha-e8324c?style=flat-square&labelColor=0a0a0a">
  <img alt="license: MIT" src="https://img.shields.io/badge/license-MIT-dc1f3a?style=flat-square&labelColor=0a0a0a">
</p>

<p align="center">
  <strong>One portable native <code>BloodToys.exe</code> replacing all of PowerToys — written from scratch in <a href="https://github.com/anomalyco/blood">Blood</a>.</strong><br>
  Native Win32 + Direct3D 12 + DirectWrite. Zero .NET, WinUI, WebView2, Electron, or JS runtime.
</p>

<p align="center">
  <a href="#bloodtoys-vs-powertoys">Measured vs PowerToys</a> ·
  <a href="#why-rewrite-powertoys">Why BloodToys</a> ·
  <a href="#preview">Preview</a> ·
  <a href="#the-suite">The Suite</a> ·
  <a href="#performance-budgets">Budgets</a> ·
  <a href="#build-and-test">Build &amp; Test</a> ·
  <a href="#cli">CLI</a>
</p>

---

> **Pre-alpha:** Built and running live on Windows 11 x64 (`Alt+Space` native D3D12 panel spike + pure launcher, calculator, quick commands, history, local answers, and Zones core). Full system providers, input bus, tray/Settings workbench, and the rest of the suite are actively landing against the approved designs below.

## BloodToys vs PowerToys

Measured live on the **same Windows 11 x64 machine** (NVIDIA GPU, 1920×1080 @ 100% DPI) against **Microsoft PowerToys v0.100.2** (11 running background processes):

| Metric | PowerToys v0.100.2 | BloodToys (`0.1.0` pre-alpha) | Difference |
| --- | ---: | ---: | --- |
| **Install size on disk** | 959.99 MiB *(2,845 files)* | **1.74 MiB** *(1 portable `.exe`)* | **551× smaller** *(733× incl. PowerToys config/logs)* |
| **Total Working Set (`WorkingSet64`)** | 757.25 MiB *(11 procs)* · 170.70 MiB *(Launcher alone)* | **128.88 MiB** untrimmed → **0.86 MiB** after trim-on-hide | **5.9× → 881× lower** |
| **Active Private RAM (`WorkingSetPrivate`)** | 84.16 MiB *(11 procs)* · 21.36 MiB *(Launcher alone)* | **0.32 MiB** after trim-on-hide *(92.63 MiB before trim wiring)* | **263× lower** *(66× lower than Launcher alone)* |
| **Committed Private (`PrivateUsage`)** | 764.59 MiB *(11 procs)* · 140.05 MiB *(Launcher alone)* | **169.81 MiB** *(NVIDIA D3D12)* · **105.52 MiB** *(WARP)* | **4.5× lower** vs suite *(~64 MiB is NVIDIA driver JIT)* |
| **Warm `Alt+Space` → first frame** | Reported 80–300+ ms *(WinUI/WPF wake)* | **16.2 ms** *(1 frame @ 60 Hz, live trace)* | **Instant, zero blank frame** |
| **5,000-app fuzzy search + rank** | — | **0.23 ms p50 · 0.56 ms p99** *(0 hot-path allocs)* | **>50× inside the 33 ms gate** |
| **Runtime & background sprawl** | .NET + WinUI + 11+ persistent processes | **Native Win32 + D3D12 + DirectWrite** | **No runtime install, portable** |

<sub><em>Honest context: BloodToys is currently a pre-alpha spike (native panel + pure core modules, not yet running all providers or tray), while the PowerToys snapshot reflects 11 live modules. Trim-on-hide (<code>EmptyWorkingSet</code>) is verified on Windows and being wired directly into the default hide path alongside strict per-tool performance gates so BloodToys stays light as every tool lands. Full tables and methodology live in <a href="docs/performance.md">docs/performance.md</a>.</em></sub>

## Why rewrite PowerToys?

PowerToys ships 30+ useful utilities, but pays a steep .NET/WinUI tax: a ~300 MB installer (~1 GB extracted), a dozen persistent background processes, slow first-open wakes, and modules fighting over low-level hooks. BloodToys is engineered from day one around five rules:

- **One portable `.exe`, two lifecycles** — Resident tools (launcher, hooks, zones, small overlays) share one fast native process. Heavy viewers, editors, OCR, and elevated actions spawn as short-lived `BloodToys.exe --tool <id>` children that exit on close and return 100% of their RAM to Windows.
- **Off means zero** — A disabled tool installs no hook, no hotkey, no thread, no timer, no watcher, and no Explorer verb. Toggling tools requires no restart.
- **Pre-warm, then shrink** — The panel opens in one frame (~16 ms) with zero IO or decoding on the show path, then drops transient state and trims its working set on hide.
- **One self-healing input bus** — One shared keyboard hook and one mouse hook with zero-allocation lookup tables, tagged injection guards, AltGr safety, and automatic recovery after wake/UAC — no tools fighting over hooks or leaving stuck modifiers.
- **Private & reversible by default** — Zero telemetry, zero background network calls, one atomic TOML config (`config.toml` + `.bak`), and a restore journal that undoes window/system changes on exit or after a crash.

## Preview

<p align="center">
  <img src="design/screens/b-fluent-fire.png" alt="BloodToys Fluent launcher panel searching apps, commands, and math" width="760">
</p>

<table>
  <tr>
    <td width="50%" align="center">
      <img src="design/screens/suite-f-home.png" alt="BloodToys Workbench settings screen showing active live tool panels and off-tool drawers" width="100%">
      <sub><strong>Suite Workbench</strong> — only enabled tools appear as live panels; off tools stay tucked in drawers with zero background cost.</sub>
    </td>
    <td width="50%" align="center">
      <img src="design/screens/suite-f-colon.png" alt="BloodToys Launcher colon command mode to toggle and configure tools from the keyboard" width="100%">
      <sub><strong>Keyboard-first <code>:</code> mode</strong> — toggle tools, inspect conflicts, and adjust settings directly from <code>Alt+Space</code>.</sub>
    </td>
  </tr>
</table>

<p align="center">
  <sub><em>Design contracts (Fluent direction &amp; Suite F workbench) approved ahead of native UI implementation. Every BloodToys screen is prototyped and verified before native <code>pkg/ui</code> code is written; the native D3D12 <code>Alt+Space</code> panel spike already renders against these exact tokens on Windows 11.</em></sub>
</p>

## The Suite

BloodToys aims to replace **all of PowerToys** in one portable binary, plus power-user capabilities PowerToys does not have:

| Pillar | What it covers | Current state |
| --- | --- | --- |
| **Launch** | `Alt+Space` instant panel; apps, files, `<` windows, `=` calculator, unit/time/value answers & timers, `??` web, `//` URI, `>` shell, `$` system commands, `!!` history, `:` tool controls | Panel spike live on Windows · core, calc, commands, history & local answers built and tested · providers & full UI next |
| **Keys & Input** | Key/shortcut remapping, per-app rules, tap/hold, layers, macros, mouse buttons, text snippets, Quick Accent, Shortcut Guide, on-screen keys | Designs approved · shared input bus & remap engine next |
| **Windows & Zones** | FancyZones replacement + PowerToys layout import, auto-tiling, magnetic window grab, Always on Top / opacity / focus border / dimmer, Crop & Lock, Workspaces | Zones pure engine & PowerToys import built (269 tests, ~75–136 ns hit test, 0 alloc) · runtime & overlays next |
| **Screen & Clipboard** | Color Picker (averages, contrast, palettes), Screen Ruler, Text & QR Extractor, Zoom & Draw, Screenshots & Pin, MP4/GIF Recorder, Clipboard History, Advanced Paste, local-first opt-in AI Paste | Designs approved · screen capture & clipboard services next |
| **Files & System** | Peek instant preview, Bulk Rename with live diff & undo, Image Resize/Convert, File Locksmith, Folder Sizes & Duplicates, Hosts / Env / Registry live-diff editors, Awake & Theme schedule, Display & Audio control, Perf Dock, Sandboxed Extensions | Designs approved · tool host & Windows interop layer landing |
| **Shared PCs** | Encrypted LAN pairing (Schannel + pinned certs) for shared mouse, keyboard, and clipboard | Designs approved · planned |

## Performance Budgets

Performance is a hard gate, not a slogan. Every budget is measured automatically on real Windows x64 hardware (see [docs/performance.md](docs/performance.md)):

| Budget | Target | Hard Gate | Measured So Far |
| --- | --- | --- | --- |
| **P1** · Hotkey → panel visible (warm) | ≤ 16 ms p50 / ≤ 33 ms p95 | p95 ≤ 50 ms | **16.2 ms** *(Windows 11 live trace)* |
| **P3** · First frame usable (no blank/spinner) | Always | 0 violations | Verified on Windows 11 |
| **P4** · Keystroke → ranked results (5,000 apps) | ≤ 8 ms p95 / ≤ 16 ms p99 | p99 ≤ 33 ms | **0.23 ms p50 · 0.56 ms p99** |
| **P5** · Cold start → warmed hidden panel | ≤ 200 ms | ≤ 400 ms | ~340 ms incl. process start |
| **P7 / P8** · Hidden idle (60 s) CPU & disk | 0 ms CPU · 0 B disk | ≤ 50 ms · 0 growth | Tuning hidden-idle wakes |
| **P9** · Hidden idle Private Working Set (trimmed) | ≤ 20 MB | ≤ 35 MB | **0.32 MiB** *(after `EmptyWorkingSet`)* |
| **P10** · Visible panel Private Working Set | ≤ 45 MB | ≤ 75 MB | Tuning D3D12/atlas footprint |
| **P12** · `BloodToys.exe` size on disk | ≤ 8 MB | ≤ 15 MB | **1.74 MiB** |
| **P13** · vs PowerToys Run on same machine | ≥ 5× faster · ≤ ¼ RAM | Must beat both | **551× smaller disk · 263× less trimmed RAM** |

## Build and Test

Install **Blood 0.0.25** from the [official release](https://github.com/anomalyco/blood/releases/tag/v0.0.25).

### macOS / Linux (pure tests, headless UI tests, lint, Windows IR)

```sh
export PATH="$HOME/.blood/bin:$PATH"
blood pkg fetch
blood check --frozen
blood lint
blood test
```

### Windows x64 (native `BloodToys.exe`)

Requires Clang 16+ and `lld-link.exe` on `PATH`, plus MSVC Build Tools and the Windows 10/11 SDK (a `.exe` can only be linked on Windows):

```powershell
blood pkg fetch
blood check --frozen
blood lint
blood test
blood build bloodtoys.main -o BloodToys.exe
.\BloodToys.exe --selftest --report selftest.txt
```

GitHub Actions runs the same checks on macOS and Windows and uploads `BloodToys.exe` as the `bloodtoys-windows-x64` artifact.

## CLI

| Command | What it does |
| --- | --- |
| `BloodToys.exe` | Windows: starts hidden in the background and listens for `Alt+Space`. On macOS/Linux it prints the version. |
| `--show` | Opens the panel immediately; on Windows it also listens for `Alt+Space`. |
| `--panel-demo` | Opens the panel for UI checks without registering a hotkey; exits when hidden. |
| `--hotkey-check [--report FILE]` | Probes `Alt+Space` registration; prints `hotkey Alt+Space: ok\|taken\|unsupported` and exits `0` / `3` / `4`. |
| `--version` | Prints `BloodToys 0.1.0`. |
| `--selftest [--report FILE]` | Runs headless checks and exits `0` on success, `1` on failure. |
| `--report FILE` | Writes command output to `FILE` (`--version`, `--selftest`, `--hotkey-check`). |

Set `BLOODTOYS_TRACE=1` to log show-frame latency (`show hotkey_ns=... frame_ns=... latency_us=...`); `BLOODTOYS_LOG_FILE` overrides the log path.

## Repository Layout

- `src/core/launch/` — pure launcher engine: query parser, provider contract, fuzzy scoring, frecency ranking, calculator, quick commands, history, local answers (units, time, values, timers), fixtures, and benchmarks
- `src/core/zones/` — pure Zones engine: layouts, zero-alloc hit testing, history, and PowerToys layout import
- `src/platform/` — platform service interfaces and Win32 FFI layers with fakes
- `src/ui/` — native `pkg/ui` panel state machine, placement math, and panel screen
- `src/app/` — app runner, CLI flags, monitor/DPI placement, show-latency trace
- `design/` — approved interactive HTML prototypes, screenshots, and banner source
- `docs/` — benchmark methodology, performance tables, and banner asset
- `.github/workflows/ci.yml` — macOS gates and Windows build + selftest CI

## License

MIT — see [LICENSE](LICENSE).

The banner and visual identity follow the [Blood](https://github.com/anomalyco/blood) aesthetic; Anton and IBM Plex Mono are used under the SIL Open Font License (see `design/banner/fonts/`).
