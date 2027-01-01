<div align="center">
  <img src="assets/shutter-256.png" width="96" height="96" alt="Shutter app icon" />

  <h1>Shutter</h1>

  <p><strong>Low-VRAM, hardware-accelerated instant replay and screen recording utility for Windows.</strong></p>

  <p>
    <a href="https://github.com/asterxsk/shutter/releases/latest">
      <img src="https://img.shields.io/github/v/tag/asterxsk/shutter?sort=semver&style=flat-square&label=version&color=18181b" alt="Version" />
    </a>
    <a href="https://github.com/asterxsk/shutter/actions/workflows/ci.yml">
      <img src="https://img.shields.io/github/actions/workflow/status/asterxsk/shutter/ci.yml?branch=main&style=flat-square&label=ci" alt="CI Status" />
    </a>
    <a href="https://github.com/asterxsk/shutter/actions/workflows/release.yml">
      <img src="https://img.shields.io/github/actions/workflow/status/asterxsk/shutter/release.yml?style=flat-square&label=release" alt="Release Status" />
    </a>
    <a href="LICENSE">
      <img src="https://img.shields.io/github/license/asterxsk/shutter?style=flat-square&color=dc2626" alt="MIT License" />
    </a>
    <img src="https://img.shields.io/badge/platform-Windows%2010%2F11%20(x86__64)-52525b?style=flat-square" alt="Platform: Windows 10/11 x86_64" />
  </p>
</div>

Shutter is a lightweight, native Windows instant-replay and screen-recording utility built with **[Blood](https://github.com/anomalyco/blood)** + **[PoraUI](https://github.com/porabuild/poraui)** and a minimal native C++17 capture engine (**Windows Graphics Capture**, **D3D11 Video Processor**, **Media Foundation Hardware MFTs** for NVENC/AMF/QSV, and **WASAPI Process Loopback**). Everything runs 100% locally and stays invisible while capturing — zero background overlays, zero cloud accounts, and zero telemetry.

---

## Highlights

- **Zero-Copy Hardware Pipeline**: Captures via Windows Graphics Capture (2-surface pool), converts BGRA → NV12 on the GPU via `ID3D11VideoProcessor`, and encodes directly via hardware **H.264**, **HEVC**, or **AV1** (`IMFTransform`) with zero CPU frame readback.
- **Disk-Backed Instant Replay Ring**: Stores GOP-aligned replay segments on disk instead of RAM or VRAM, scaling from **10 seconds up to 5 minutes** with flat GPU memory usage and automatic 512 MB low-disk-space protection.
- **Concurrent Replay & Continuous Recording**: Record full sessions alongside an active Instant Replay buffer using a single hardware encode stream; continuous recordings write crash-recoverable fragmented MOV/MP4 (`moov` + `moof`/`mdat`) and auto-recover cleanly on next launch after an unexpected crash or power loss.
- **Smart Audio Capture**: Captures system audio via **WASAPI Process Loopback** (automatically excluding Shutter's own playback audio so clips never echo) plus optional microphone mixing (**muted by default**).
- **On-Demand Overlay & Desktop Library**: Completely hidden during gameplay and desktop use (`main_hwnd = 0`, zero active thumbnail decode). Summon the docked overlay sidebar (`Alt + Shift + S`) or open the Desktop app to browse clips by app folder and month, play clips in the built-in hardware Cinema Player, or adjust settings.
- **Flexible Global Hotkeys**: Customizable replay duration shortcuts (`10s–300s`, defaulting to `Alt + F8` 30s, `Shift + F8` 45s, `Ctrl + F8` 2m), plus `Ctrl + Shift + R` (Record), `Ctrl + Shift + M` (Mic Mute), and `Alt + Shift + C` (Open Clips) with duplicate and OS-reserved chord validation.

---

## Default Shortcuts

| Action | Default Shortcut |
| --- | --- |
| Toggle Overlay | `Alt + Shift + S` |
| Save Instant Replay (30s · Default) | `Alt + F8` |
| Save Instant Replay (45s) | `Shift + F8` |
| Save Instant Replay (2m) | `Ctrl + F8` |
| Start / Stop Recording | `Ctrl + Shift + R` |
| Mute / Unmute Microphone | `Ctrl + Shift + M` |
| Open Clips Library | `Alt + Shift + C` |

All shortcuts can be customized, added, or removed in **Settings → Shortcuts**.

---

## Installation

Download the latest Windows release from **[GitHub Releases](https://github.com/asterxsk/shutter/releases/latest)**:

### Windows 10/11 (`x86_64`)
- **Installer (Recommended)**: Run `Shutter-Setup-<version>.exe` (per-user installer, no admin rights required, optional start-with-Windows tray launch).
- **Portable**: Extract `Shutter-Portable-<version>-windows-x86_64.zip` and run `shutter.exe`.
- **Silent Tray Launch**: Run `shutter.exe --hidden` to start directly in the system tray with Instant Replay active and no visible window.

### Requirements
- Windows 10 (build 20348+) or Windows 11 (`x86_64`)
- Direct3D 11 GPU with a Media Foundation hardware video encoder (NVIDIA NVENC, AMD AMF, or Intel Quick Sync)

---

## Building from Source

Shutter is built with **[Blood](https://github.com/anomalyco/blood)** (`v0.0.26`) and Visual Studio C++ Build Tools (MSVC x64).

```powershell
# Build native engine + Blood UI + Windows Inno Setup installer -> dist\Shutter-Setup-1.0.0.exe
powershell -ExecutionPolicy Bypass -File .\build.ps1

# Build portable bundle only (skip Inno Setup) + native self-tests
powershell -ExecutionPolicy Bypass -File .\build.ps1 -SkipInstaller -BuildTests
.\native\build\shutter_selftest.exe --quick
```

---

## Data Locations

| Item | Default Windows Path |
| --- | --- |
| **Settings & Crash Journal** | `%LOCALAPPDATA%\Shutter\` |
| **Replay Buffer Segments** | `%LOCALAPPDATA%\Shutter\ReplayBuffer\` |
| **Saved Clips & Recordings** | `%USERPROFILE%\Videos\Shutter\<AppName>\` |

Both the clips save folder and the replay buffer folder are configurable in first-run setup and **Settings → Audio & Storage**.

---

## Acknowledgments & Licenses

- **Shutter** — MIT License ([LICENSE](LICENSE))
- **[Blood](https://github.com/anomalyco/blood)** (`ui`, `ui.app`, `ui.tokens`, `motion`)
- **[PoraUI](https://github.com/porabuild/poraui)** — Apache License 2.0 ([LICENSE](third_party/poraui/LICENSE), [NOTICE](third_party/poraui/NOTICE))
- **[Lucide Icons](https://lucide.dev)** (bundled via PoraUI) — ISC License & Feather MIT License (see [NOTICE](third_party/poraui/NOTICE))
