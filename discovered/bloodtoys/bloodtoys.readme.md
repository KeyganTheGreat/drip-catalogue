<p align="center">
  <img src="docs/assets/banner.png" alt="BloodToys — a stupidly fast launcher, key remapper and Windows power tools, written in Blood" width="100%">
</p>

<p align="center">
  <img alt="platform: Windows 10/11 x64" src="https://img.shields.io/badge/windows-10%2F11%20x64-dc1f3a?style=flat-square&labelColor=0a0a0a">
  <img alt="language: Blood 0.0.25" src="https://img.shields.io/badge/blood-0.0.25-dc1f3a?style=flat-square&labelColor=0a0a0a">
  <img alt="status: pre-alpha" src="https://img.shields.io/badge/status-pre--alpha-e8324c?style=flat-square&labelColor=0a0a0a">
  <img alt="license: MIT" src="https://img.shields.io/badge/license-MIT-dc1f3a?style=flat-square&labelColor=0a0a0a">
</p>

**BloodToys** is a native Windows power-tools suite written in [Blood](https://github.com/anomalyco/blood) — a ground-up replacement for PowerToys that starts with the tools people use every day and ships as one fast, small, portable `BloodToys.exe`. No .NET, WinUI, WebView2, Electron or JS runtime; PowerToys' x64 installer is 301 MB, BloodToys is built to stay under 8 MB.

**Status: pre-alpha.** The foundation, launcher core, calculator, quick commands, history and an Alt+Space panel spike are built and tested. System providers, the production launcher UI, keyboard remapping and the tray/Settings shell are still landing.

## What v1 replaces

PowerToys is 30+ tools. BloodToys v1 replaces the two everyday ones and the shell that holds them, in one process:

| Pillar | Replaces | What it covers |
| --- | --- | --- |
| **Launch** | PowerToys Run / Command Palette | Alt+Space panel; apps, files and open windows; `=` calculator; `??` web, `//` URI, `>` shell, `$` system commands; `!!` history; fuzzy + frecency ranking; `<` window switcher |
| **Keys** | Keyboard Manager | Remap key → key, shortcut, text, app or URL; disable a key; per-app rules; pause and health; a low-level hook with an injection guard |
| **Shell** | PowerToys tray / Settings shell | Tray menu, Settings window, start with Windows, single instance, one TOML config with atomic save and last-good backup |

Everything else in the PowerToys catalog is tracked as a later row, not in v1 unless promoted: FancyZones, PowerRename, Color Picker, Always On Top, Awake, Peek, Advanced Paste, Text Extractor, Crop And Lock, File Locksmith, Hosts File Editor, Image Resizer, Mouse Without Borders, Quick Accent, Registry Preview, Screen Ruler, ZoomIt, Command Not Found, unit conversion and value generators. See [Later: PowerToys parity](#later-powertoys-parity).

## Preview

<p align="center">
  <img src="design/screens/b-fluent-fire.png" alt="BloodToys launcher panel design, Fluent direction, showing search results for fire" width="760">
</p>

<p align="center">
  <sub>Launcher panel design prototype (Fluent direction; the chosen of three explored directions). This is the HTML design mockup; the native panel is built against the same tokens and currently runs as the Alt+Space spike. Keyboard remapping and Settings get their own HTML prototypes and approval before implementation.</sub>
</p>

## What it will do

### Launch — PowerToys Run / Command Palette replacement

- Instant, borderless, topmost panel on the active monitor; press Alt+Space again, `Esc` or click away to hide. *(panel spike in place)*
- Fuzzy search over apps, files and open windows with frecency ranking. *(launcher core built; providers in progress)*
- `=` calculator with a safe expression evaluator and readable formatting. *(core built)*
- Quick commands: `??` web search, `//` open a URI or path, `>` shell, `$` system commands. *(core built)*
- `!!` recent and frequently used items, persisted atomically. *(core built)*
- `<` window switcher: enumerate, switch and close windows. *(planned)*

### Keys — Keyboard Manager replacement

- Remap a key or shortcut to another key, a shortcut, typed text, an app, a URL, or disable it. *(planned)*
- Per-app (process name) rules, trigger recorder, live apply, toggle without deleting, pause and resume. *(planned)*
- A low-level keyboard hook that queues and returns, never reacts to its own injected input, and passes through when unsure. Documented limits: Win+L and Ctrl+Alt+Del stay with Windows; elevated windows need BloodToys elevated; games may lose FPS. *(planned)*

### Shell — tray, Settings, config

- Tray menu (open launcher, Settings, pause remapping, start with Windows, exit), Settings window, single instance, config hot reload, About. *(planned)*
- One TOML config at `%APPDATA%\BloodToys\config.toml`, atomic saves with a `.bak`; an invalid file is never overwritten silently. No telemetry, no background network. *(planned)*

## Later: PowerToys parity

The rest of the PowerToys catalog is recorded as later rows — not in v1 unless promoted, and none of it is claimed as shipped here: FancyZones, PowerRename, Color Picker, Always On Top, Awake, Peek, Advanced Paste, Text Extractor, Crop And Lock, File Locksmith, Hosts File Editor, Image Resizer, Mouse Without Borders, Quick Accent, Registry Preview, Screen Ruler, ZoomIt, Command Not Found, environment variables editor, unit conversion, time & date, value generator, file thumbnails.

## Status

| Area | State |
| --- | --- |
| CLI, selftest, CI, Windows build | working |
| Alt+Space panel spike | implemented on Windows; pending real-desktop verification |
| Launcher core (parse, fuzzy rank, frecency, 5k-app benchmark) | implemented, pure Blood, tested |
| Calculator (`=`), quick commands (`??` `//` `>` `$`), history (`!!`) | implemented as pure modules, not yet wired to the panel |
| System providers (apps, files, windows) | planned |
| Production launcher UI (Fluent direction) | planned |
| Keyboard remap engine, hook and Keys UI | planned |
| Config store, tray, Settings, autostart | planned |
| Later PowerToys tools (FancyZones, PowerRename, …) | later rows |

## Performance

The launcher core is pure Blood with no platform dependency, so it is benchmarked on its own. On the reference machine (Apple M5, Blood 0.0.25), a full query over 5,000 apps — prefix parse, fuzzy score/filter, rank, top 8 — measured **p99 ≤ 0.50 ms** in a release build, over 60× inside the 33 ms p99 gate. Methodology and the full tables are in [docs/performance.md](docs/performance.md); Windows numbers will follow with the benchmark lab.

The budgets are strict by design: hotkey → panel visible p95 ≤ 33 ms (hard gate 50 ms), keystroke → results p99 ≤ 33 ms hard gate, hidden idle ≤ 0 ms CPU / 0 B disk, panel ≤ 45 MB private working set, `BloodToys.exe` ≤ 8 MB.

## Build and test

Install Blood 0.0.25 from the [official release](https://github.com/anomalyco/blood/releases/tag/v0.0.25) (or run `blood toolchain use 0.0.25`).

On macOS or Linux:

```sh
export PATH="$HOME/.blood/bin:$PATH"
blood check --frozen
blood lint
blood test
```

On Windows x64 (Clang 16+ and `lld-link.exe` on PATH with MSVC Build Tools and the Windows SDK — a `.exe` can only be linked on Windows):

```powershell
blood check --frozen
blood lint
blood test
blood build bloodtoys.main -o BloodToys.exe
.\BloodToys.exe --selftest --report selftest.txt
```

GitHub Actions runs the same gates on macOS and Windows. The Windows job builds `BloodToys.exe`, runs `--selftest`, and uploads the exe as the `bloodtoys-windows-x64` artifact.

## CLI

| Command | What it does |
| --- | --- |
| `BloodToys.exe` | Windows: starts hidden in the background and listens for Alt+Space. On macOS/Linux (no hotkey backend) it prints the version. |
| `--show` | Opens the panel immediately; on Windows it also listens for Alt+Space. |
| `--panel-demo` | Opens the panel for UI checks without registering a hotkey; exits when hidden. |
| `--hotkey-check [--report FILE]` | Tries to register Alt+Space; prints `hotkey Alt+Space: ok\|taken\|unsupported` and exits 0 / 3 / 4. |
| `--version` | Prints `BloodToys 0.1.0`. |
| `--selftest [--report FILE]` | Runs headless checks and exits 0 on success, 1 on failure. |
| `--report FILE` | Also writes the output to `FILE` (`--version`, `--selftest`, `--hotkey-check`). |

Set `BLOODTOYS_TRACE=1` to log panel show latency; `BLOODTOYS_LOG_FILE` overrides the log path.

## Repository layout

- `src/core/launch/` — pure launcher core: query parser and provider contract, fuzzy scoring, ranking, frecency, calculator, quick commands, history, fixtures and benchmarks
- `src/platform/` — platform services and Win32 FFI layers with fakes (hotkey registration, history file)
- `src/ui/` — panel state machine, placement math, panel screen (`pkg/ui` + `ui.app`)
- `src/app/` — app runner, CLI flags, monitor placement, show trace
- `src/` — `main.blood`, `cli.blood`, `log.blood`, `version.blood`
- `design/` — HTML launcher prototypes, screenshots, and banner source (`design/banner/`)
- `docs/` — performance record and banner asset
- `.github/workflows/ci.yml` — macOS gates and Windows build + selftest CI

## License

MIT — see [LICENSE](LICENSE).

The banner and design follow the [Blood](https://github.com/anomalyco/blood) theme; Anton and IBM Plex Mono are used under the SIL Open Font License (see `design/banner/fonts/`).
