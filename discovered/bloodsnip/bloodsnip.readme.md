# BloodSnip 1.0

A fast, lightweight, standalone native cross-platform (**Windows, macOS & Linux**) Snipping Tool, Markup Editor, Color Picker, Offline OCR Text Extractor, Scrolling Capture, and H.264 Screen Recorder written in **[Blood Lang](https://blood-lang.org/)** (`v0.0.30`).

Original project by **M2AF** (ManCave Productions). Standalone macOS & Windows desktop implementations contributed by **Lord Emo / The Emonad Foundation**.

## Features (v1.0.0)

- **10-Tool Capture Dock**: Area (`A`), Window (`W`/`Space`), Full Screen (`F`), Freeform Lasso (`D`), Offline Text OCR (`T`), Color Picker (`C`), Mark Up (`E`), Video Recording (`V`), Scrolling Capture (`S`), and Auto-Redact (`R`).
- **Markup & Opaque Redaction**: Annotate captures with pen, highlighter, arrows, rectangles, ovals, mosaic pixelation, and opaque redaction with Undo/Redo before copying or saving.
- **Pin on Screen & Recent Snips History**: Float captures always-on-top while you work and keep up to 8 recent snips in memory with a floating thumbnail preview.
- **Scrolling Capture**: Capture and seamlessly stitch tall scrolling regions into a single crisp image.
- **Screen Recording, Trimming & GIF Export**: Record H.264 `.mp4` video with optional microphone & system audio, cursor/click highlights, interactive video trimming, and high-quality GIF export.
- **Multiple Formats & Presentation**: Export to PNG, TIFF, JPEG/BMP (plus HEIC on macOS & supported Windows systems), optional window drop-shadow framing, countdown timer (`3s / 5s / 10s`), configurable global shortcuts, and launch-at-login.

## Download (v1.0.0)

Grab the standalone release for your platform from [GitHub Releases](https://github.com/M2AF/bloodsnip/releases/latest):

| Platform | Artifact | Default Shortcut |
|---|---|---|
| **Windows (x64)** | `BloodSnip-windows-x64.exe` / `BloodSnip-windows-x64.zip` | `Print Screen`, `Win + Shift + S`, `Ctrl + Shift + F8` (customizable) |
| **macOS (Apple Silicon, 15.2+)** | `BloodSnip-macos-arm64.zip` (`BloodSnip.app`) | `Shift + Command + 7` (customizable) |
| **Linux (x86_64)** | `bloodsnip-linux-x86_64` / `bloodsnip-linux-x86_64.tar.gz` | `Print Screen` / `Super + Shift + S` |
| **Linux (ARM64)** | `bloodsnip-linux-arm64` / `bloodsnip-linux-arm64.tar.gz` | `Print Screen` / `Super + Shift + S` |

### Linux Runtime Dependencies
- **Required**: Standard X11 desktop libraries (`libX11`, `libXext`, `libXrandr`, `libXfixes`) — preinstalled on virtually all Linux desktop distributions (X11 and XWayland).
- **Optional (auto-detected at runtime)**:
  - `libcairo2` + `libpangocairo-1.0` — crisp antialiased text rendering (falls back to built-in bitmap font if absent).
  - `ffmpeg` + `ffprobe` — H.264 `.mp4` recording, video trimming, and 2-pass GIF export (`pactl` for PulseAudio/PipeWire mic & system audio).
  - `tesseract-ocr` — offline Text Extractor (OCR) and OCR-guided Auto-Redact.
  - `zenity` or `kdialog` — native Save-As file dialog.
  - `wl-copy` — mirrors clipboard entries to Wayland clients when running under XWayland.

## Usage

### Windows
Run `BloodSnip-windows-x64.exe` to open the 10-tool capture dock immediately and stay resident in the system tray. Press **`Print Screen`**, **`Win + Shift + S`**, **`Alt + Print Screen`** (window capture), or **`Ctrl + Shift + F8`** (customizable) anytime from the background. Left-click the tray icon to capture; right-click the tray icon for **Preferences → Replace Windows PrtSc key**, **Launch at sign-in**, recent snips, timer, formats, and Quit.

CLI flags: `--tray` / `--resident`, `--install-prtsc`, `--uninstall-prtsc`, `--install-startup`, `--uninstall-startup`, `--once`, `--self-test`.

### macOS (Apple Silicon)
Unzip `BloodSnip-macos-arm64.zip`, drag `BloodSnip.app` to `/Applications`, launch it, and grant Screen Recording permission in **System Settings → Privacy & Security → Screen & System Audio Recording**. Press **`Shift + Command + 7`** to capture.

### Linux
```bash
chmod +x ./bloodsnip-linux-x86_64

# Launch with 10-tool Capture Dock open
./bloodsnip-linux-x86_64

# Start silently in System Tray
./bloodsnip-linux-x86_64 --tray

# Enable global Print Screen shortcut + XDG Autostart (~/.config/autostart/bloodsnip.desktop)
./bloodsnip-linux-x86_64 --install-prtsc

# Remove global Print Screen config + XDG Autostart
./bloodsnip-linux-x86_64 --uninstall-prtsc

# Run built-in headless self-test
./bloodsnip-linux-x86_64 --self-test
```

## Building from Source

Requires **[Blood 0.0.30](https://github.com/anomalyco/blood/releases/tag/v0.0.30)**. See [desktop/README.md](desktop/README.md) for per-platform build and test instructions:

- **Windows 1.0**: `desktop/windows/` (`blood test && blood check && blood lint && blood build --release`)
- **macOS 1.0**: `desktop/mac/` (Apple Silicon, macOS 15.2+, Xcode CLT)
- **Linux 1.0**: `desktop/linux/` (`blood check && blood lint && blood test && blood build --release`)
- **Legacy v0.2 root package**: `src/` + `native/` (still compiles cleanly on Blood 0.0.30 via `./build.sh` / `.\build.ps1`)

## Licenses & Credits

- MIT License — see [LICENSE](LICENSE)
- Blood Lang & third-party notices — see [desktop/docs/licenses/blood/](desktop/docs/licenses/blood/)
- Created by **M2AF** (ManCave Productions) with major desktop contributions from **Lord Emo / The Emonad Foundation**.
