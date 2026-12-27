<p align="center">
  <img src="assets/icons/kura-512.png" alt="Kura" width="112" height="112">
</p>

<h1 align="center">Kura 鞍</h1>

<p align="center">
  <strong>The saddle between rider and machine.</strong><br>
  An ultra-fast, zero-runtime native on-screen keyboard and local AI voice dictation overlay for <strong>Linux (Wayland)</strong> and <strong>Windows</strong>.
</p>

<p align="center">
  <a href="https://codeplue.github.io/kura/">Landing Page</a> &middot;
  <a href="https://github.com/CodePlue/kura/releases/latest">Latest Release</a> &middot;
  <a href="docs/VOICE.md">Voice Dictation Guide</a> &middot;
  <a href="LICENSE">MIT License</a>
</p>

<p align="center">
  <img src="docs/assets/kura-hero.png" alt="Kura On-Screen Keyboard" width="840">
</p>

---

## Highlights

- **Single Native Binary, Zero Runtime** — Written in Blood and compiled to a ~2 MB native executable with direct Wayland layer-shell + Cairo/Pango (Linux) and Win32 layered windows + GDI+ (Windows) bindings. No Electron, Qt, GTK, or VC++ Redistributable required; **0% CPU when idle**.
- **100% Local AI Voice Dictation** — Built-in streaming speech recognition powered on-device by **Cohere Transcribe 2 Nano**. Includes filler-word removal, spoken editing commands, per-app profiles, a standalone `kura-voice` daemon, and automatic password-field blocking. Zero cloud APIs or telemetry.
- **One-Click Auto-Updates** — Silently checks GitHub Releases on startup. When a newer release is available, a glowing download icon appears in the top bar: click once to download, SHA-256 verify, atomically replace the binary, and relaunch — or run `kura --update` from your terminal.
- **10 Opening Animations & 12 Themes** — Choose from *Arcane, Clockwork, Anvil, Mecha, Shatter, Gravity, Railgun, Katana, Iris,* and *Drop* openings alongside 12 dark and light themes with live hover preview.
- **Chime Neural Word Prediction** — Fast local neural ranking backed by an on-device SQLite user history database, Tab-accept, and right-click-to-forget.
- **Customizable Navigation & VIA Sync** — Drag-and-drop customizable nav keys, optional numpad, multi-monitor DPI awareness, and direct USB HID sync for VIA-compatible mechanical keyboards.

<p align="center">
  <img src="docs/assets/kura-menu.png" alt="Kura Control Center" width="415">
  <img src="docs/assets/kura-voice.png" alt="Kura Voice Dictation" width="415">
</p>
<p align="center">
  <img src="docs/assets/kura-arcane.png" alt="Kura Arcane Opening" width="415">
  <img src="docs/assets/kura-railgun.png" alt="Kura Railgun Opening" width="415">
</p>

---

## Install

### Linux (Wayland)

```bash
curl -fsSL https://raw.githubusercontent.com/CodePlue/kura/main/packaging/linux/install.sh | bash
```

Installs `kura`, `kura-voice`, dictionary/Chime data, FreeDesktop `.desktop` launcher (`io.github.codeplue.Kura`), AppStream metainfo, `hicolor` icons, and an optional `kura-voice.service` systemd user unit template into `~/.local` so **Kura** appears immediately in your desktop app launcher and system search.

To autostart the local voice daemon with your session (optional):
```bash
mkdir -p ~/.config/systemd/user
cp ~/.local/share/kura/kura-voice.service ~/.config/systemd/user/
systemctl --user enable --now kura-voice.service
```

For a system-wide install:
```bash
sudo PREFIX=/usr/local ./packaging/linux/install.sh
```

To uninstall:
```bash
./packaging/linux/uninstall.sh          # keeps config & models
PURGE=1 ./packaging/linux/uninstall.sh  # removes everything
```

### Windows (x64)

```powershell
irm https://raw.githubusercontent.com/CodePlue/kura/main/packaging/windows/install.ps1 | iex
```

Per-user install (no administrator prompt required) into `%LOCALAPPDATA%\Programs\Kura` with Start Menu shortcuts (`Kura` & `Kura Voice`), custom icon, Windows Installed Apps registration, and automatic user `PATH` setup.

To uninstall, use **Windows Settings → Apps → Installed apps → Kura**, or run:
```powershell
& "$env:LOCALAPPDATA\Programs\Kura\uninstall.ps1"
```

---

## Standard App Folders

Kura uses native OS conventions on both platforms (and automatically migrates legacy `osk` config, history, or models if present):

| Data | Linux (XDG) | Windows |
| --- | --- | --- |
| Config (`config.json`, `voice.tsv`) | `~/.config/kura/` | `%APPDATA%\Kura\` |
| Learned History & Voice Models | `~/.local/share/kura/` | `%LOCALAPPDATA%\Kura\` |
| Cache & Update Staging | `~/.cache/kura/` | `%LOCALAPPDATA%\Kura\cache\` |
| Runtime Voice IPC | `$XDG_RUNTIME_DIR/kura-voice.sock` | `\\.\pipe\kura-voice` |

---

## Auto-Updating

- **In-app**: When a newer GitHub Release exists, a glowing download button appears on the left side of Kura's top bar. Click it once to download, verify its SHA-256 checksum against `SHA256SUMS.txt`, run a pre-swap self-check, replace the binary, and relaunch automatically.
- **CLI**:
  ```bash
  kura --check-update
  kura --update
  ```
- **Opt out**: Set `"auto_check_updates": false` in `config.json` or set `KURA_NO_UPDATE_CHECK=1`.

---

## Voice Dictation (`kura-voice`)

Tap the microphone button in Kura's top bar, or run the standalone background dictation daemon (`kura-voice`) bound to any global push-to-talk hotkey on Linux or Windows.

See [docs/VOICE.md](docs/VOICE.md) for push-to-talk bindings, spoken editing commands, per-app profiles, custom vocabulary bias, and privacy guarantees.

---

## Common CLI Options

Kura runs as a single instance by default — launching `kura` or `kura --toggle` while already open toggles the overlay cleanly. Pass `--new-instance` to allow overlapping instances, or `--private` to disable loading, learning, and saving user data.

```bash
kura --version                      # Print version
kura --toggle                       # Toggle running instance (close if open, else launch)
kura --private                      # Incognito mode (no history/config reads or writes)
kura --new-instance                 # Allow an additional overlapping instance
kura --selftest                     # Run the 81-case behavior self-test suite
kura --predict hel                  # Print top word predictions
kura --render out.png --scale 2     # Headless high-DPI PNG render
kura --theme Abyss --menu           # Preview theme and Control Center
kura --opening railgun --summon 240 # Preview opening animation
kura --voice-preview 1500           # Preview voice dictation pill
kura --update-preview 0.2.0         # Preview top-bar update download button
kura --backend auto|vk|uinput|win32|noop
```

---

## Building from Source

Requires the [Blood](https://blood-lang.org) compiler and:
- **Linux**: `wayland-client`, `cairo`, `pango`, `xkbcommon`, `libpulse-simple`, `sqlite3`
- **Windows (cross-compiled from Linux)**: `xwin` Windows SDK splat (`./scripts/build-windows.sh`)

```bash
# Run unit tests
blood test

# Build Linux release binary
blood build osk.cli.main --release --opt 3 --lto thin -o ./kura
./kura --selftest

# Cross-compile standalone Windows x64 binary from Linux
./scripts/build-windows.sh ./kura.exe

# Package both Linux (.tar.gz) and Windows (.zip + .exe) release bundles
./scripts/package-release.sh ./dist
```

---

## Project Structure

```
kura/
├── src/
│   ├── app/        # CLI entrypoint, state, UI host, config, auto-updater & selftest
│   ├── input/      # Layouts, keys, modifiers, controller, interaction, IME & VIA HID
│   ├── platform/   # OS FFI bindings, Wayland layer-shell, Win32 overlay & backends
│   ├── ui/         # Cairo/GDI+ canvas, geometry, metrics, themes, motion & 10 openings
│   ├── predict/    # Lexicon, n-grams, spelling, Chime neural model & SQLite history
│   ├── voice/      # Local Cohere Transcribe 2 Nano inference & kura-voice daemon
│   └── tools/      # Dev harnesses, fuzzers & protocol probes
├── bin/            # Portable voice CLI launchers (kura-voice, kura-voice.cmd)
├── data/           # Lexicon, n-gram tables & Chime neural weights
├── assets/icons/   # App icons (PNG 16–512, SVG, Windows ICO)
├── packaging/      # Linux (.desktop, AppStream, install.sh) & Windows (install.ps1)
├── scripts/        # Cross-compilation, release packaging & diagnostics
├── docs/           # GitHub Pages landing page, screenshots & VOICE.md
└── tests/tear/     # Property-based behavioral tests
```

---

## License

[MIT](LICENSE) © 2026 CodePlue
