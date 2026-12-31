# bloodterm

A desktop terminal for Linux written in [Blood](https://github.com/anomalyco/blood), with GPU rendering through `wgpu-native`, a pure-Blood VT500/xterm emulator, tabs and split panes, 42 themes, and shell-aware file drop on X11.

[![Latest release](https://img.shields.io/github/v/release/iwanro/bloodterm?style=flat-square&color=b03a4a&label=release)](https://github.com/iwanro/bloodterm/releases/latest)
[![License](https://img.shields.io/badge/license-MIT-4b5563?style=flat-square)](LICENSE)
[![Platform](https://img.shields.io/badge/platform-linux%20x86__64%20%C2%B7%20glibc%202.34%2B-4b5563?style=flat-square)](#requirements)

![bloodterm split-pane session with two tabs and three panes](docs/screenshots/splits.png)

Split panes, the tab bar, truecolor output, and the memory indicator in the bottom-right corner.

## Download

Every package is attached to the [latest release](https://github.com/iwanro/bloodterm/releases/latest). The links below always point to that release.

| Format | Best for | Install |
|---|---|---|
| [.deb](https://github.com/iwanro/bloodterm/releases/latest/download/bloodterm_0.1.0-1_amd64.deb) | Debian, Ubuntu, Linux Mint | `sudo apt install ./bloodterm_0.1.0-1_amd64.deb` |
| [.rpm](https://github.com/iwanro/bloodterm/releases/latest/download/bloodterm-0.1.0-1.x86_64.rpm) | Fedora, RHEL, AlmaLinux, Rocky, openSUSE | `sudo dnf install ./bloodterm-0.1.0-1.x86_64.rpm` |
| [.AppImage](https://github.com/iwanro/bloodterm/releases/latest/download/bloodterm-0.1.0-x86_64.AppImage) | Any x86-64 desktop distribution | `chmod +x bloodterm-0.1.0-x86_64.AppImage` then run it |
| [Arch package](https://github.com/iwanro/bloodterm/releases/latest/download/bloodterm-0.1.0-1-x86_64.pkg.tar.zst) | Arch Linux, Manjaro, EndeavourOS | `sudo pacman -U ./bloodterm-0.1.0-1-x86_64.pkg.tar.zst` |
| [.run installer](https://github.com/iwanro/bloodterm/releases/latest/download/bloodterm-0.1.0-linux-x86_64.run) | Any distribution, installs to `~/.local` | `chmod +x bloodterm-0.1.0-linux-x86_64.run && ./bloodterm-0.1.0-linux-x86_64.run` |
| [.tar.gz](https://github.com/iwanro/bloodterm/releases/latest/download/bloodterm-0.1.0-linux-x86_64.tar.gz) | Manual or custom prefix install | `tar -xzf ... && ./bloodterm-0.1.0-linux-x86_64/install.sh` |

Checksums are published as `SHA256SUMS` on the release page.

The `.run` and `.tar.gz` installers accept `--prefix DIR`, `--system` (installs to `/usr/local`), and `--uninstall`. The AppImage runs directly; on systems without FUSE, start it with `--appimage-extract-and-run`.

## Features

### Terminal

- VT500/xterm emulation in Blood: SGR, 16/256/truecolor, cursor and scroll regions, alternate screen, mouse reporting, bracketed paste, wide and grapheme-aware cells.
- Color emoji through the system emoji font (`Noto Color Emoji`), rasterized into cached RGBA textures, plus Fontconfig fallback for CJK, symbols, and other scripts missing from the primary monospace face.
- Kitty graphics and custom glyphs, with GPU media sync and animation deadlines.
- OSC 8 hyperlinks and path detection with `ui.desktop` opening, OSC 133 prompt marks, OSC 7 / 9;9 working-directory tracking, OSC 9;4 progress, OSC 9 / 777 / 99 notification events.
- Shell integration hooks for zsh, bash, and fish.
- Find bar with case toggle, copy-on-select, safe-paste confirmation, configurable clipboard write policy (`allow`, `deny`, `ask`), IME preedit and cursor updates.

### Layout and appearance

- Multiple windows, tabs with overflow controls, resizable split panes, split zoom, equalize, keyboard pane focus, and a drop-down Quick Terminal with a configurable global hotkey.
- 42 built-in dark and light themes, including Catppuccin, Tokyo Night, Gruvbox, Rose Pine, Kanagawa, Everforest, Nord, Dracula, Ayu, Flexoki, Vesper, Poimandres, and Oxocarbon variants.
- Font family, size, line height, cell width, font features, padding, minimum contrast, cursor blink, visual and haptic bell, background opacity, inactive-pane opacity, and translucent window surfaces.
- Command Palette with 76 commands (tabs, panes, windows, edit, view, navigation, config, themes) and a tabbed Settings window. On Linux, the custom top bar appears when a window has more than one tab; keyboard shortcuts work in single-tab windows.

### Workflow additions in this fork

- **Shell-aware file drop (X11).** Drag files or folders from a file manager onto a terminal window to insert their absolute paths at the prompt, single-quoted for POSIX shells, separated by spaces, with a trailing space and no Enter key. Multiple items, spaces, apostrophes, UTF-8 names, and percent-encoded `file://` URIs are handled. Tested against a synthetic XDND source.
- **Memory indicator.** A quiet capsule in the bottom-right corner shows the total resident memory of every running `bloodterm` / `bterm` process, sampled from `/proc` once per second. With more than one process it appends the process count, for example `RAM 162 MB · 2×`. The label is only redrawn when its value changes.

### Configuration

TOML configuration with live hot-reload, a comment-preserving editor, and Ghostty config import. The default file is `~/.config/bterm/config.toml` (kept compatible with upstream `bterm`) or the path passed to `--config`.

```toml
theme = "Blood Dark"
font_size = 13.0
background_opacity = 0.95
scrollback_lines = 10000
copy_on_select = false
clipboard_write = "ask"
shell_integration = true
```

![Settings window with theme list and appearance controls](docs/screenshots/settings.png)

## Keyboard shortcuts

| Keys | Action | Keys | Action |
|---|---|---|---|
| `Ctrl+Shift+T` | New tab | `Ctrl+Shift+P` | Command Palette |
| `Ctrl+Shift+W` | Close pane | `Ctrl+,` | Settings |
| `Ctrl+Alt+Shift+W` | Close tab | `Ctrl+Shift+F` | Find |
| `Ctrl+Shift+N` | New window | `Ctrl+Shift+C` / `Ctrl+Shift+V` | Copy / Paste |
| `Ctrl+Shift+O` | Split right | `Ctrl+=` / `Ctrl+-` / `Ctrl+0` | Font size up / down / reset |
| `Ctrl+Shift+E` | Split down | `Alt+1` … `Alt+9` | Select tab |
| `Ctrl+Shift+Z` | Toggle split zoom | `Ctrl+Tab` / `Ctrl+Shift+Tab` | Next / previous tab |
| `Ctrl+Shift+←↑→↓` | Focus pane | `Ctrl+Shift+Q` | Quit |

The full set of 76 commands is searchable in the Command Palette.

## Performance

### Microbenchmarks

Measured on 31 December 2026 with `taskset -c 4 blood bench bench.blood --samples 30` (`-O3` builds):

| Benchmark | Work per iteration | Median | p95 | Allocations per iteration |
|---|---|---|---|---|
| `bench_vt_feed` | 12,928 bytes of styled ANSI text parsed through `PaneState.feed` | 46.8 µs (276 MB/s) | 69.8 µs | 21.6 allocations, 2,086 B heap |
| `bench_drop_format` | two percent-encoded `file://` URIs formatted into quoted shell paths | 550.9 ns | 668.1 ns | 14 allocations, 1,088 B heap |
| `bench_mem_parse` | `VmRSS` parsed from a `/proc/<pid>/status` sample | 144.9 ns | 182.3 ns | 2 allocations, 304 B heap |

Host: 12th Gen Intel Core i7-12700H (20 threads), Linux 7.0.0-56-generic, Clang 19.1.7, Blood toolchain 0.0.26. The VT benchmark holds a 40×120 pane with 256 scrollback pages and reports zero buffer copies per iteration. Numbers depend on CPU and frequency scaling.

### Runtime measurements

| Metric | Value | Method |
|---|---|---|
| Release binary | 6.86 MB | stripped, generic x86-64 build |
| `bloodterm --version` startup | 14.1 ms median | 15 process launches |
| Headless render to 1752×1136 PNG | 1.12 s median (0.77–1.42 s) | 10 runs including launch, GPU init, and PNG encoding |
| Idle resident memory, one window | 188 MiB RSS | `ps -o rss` after 3 s idle; includes shared Mesa/Vulkan driver pages |
| Test suite | 164 passed, 0 failed | `blood test`, 8.7 s |

Reproduce with:

```sh
blood test
taskset -c 4 blood bench bench.blood --samples 30
./bloodterm --demo --headless-mode splits --screenshot /tmp/splits.png
```

## Requirements

- Linux x86-64, glibc 2.34 or newer (Ubuntu 22.04+, Debian 12+, Fedora 35+, RHEL/Alma/Rocky 9+).
- A working Vulkan driver (`libvulkan.so.1` plus Mesa or vendor ICD).
- Runtime libraries: Wayland client, xkbcommon, xcb, HarfBuzz, Fontconfig, FreeType.
- Color emoji needs a color emoji font (recommended: `Noto Color Emoji`); CJK and symbol glyphs use Fontconfig fallback fonts when installed.
- X11 is required for file drag-and-drop; the drop protocol is not implemented on Wayland.

The `.deb`, `.rpm`, and Arch packages declare their own dependencies. The `.run`, `.tar.gz`, and AppImage bundles keep `libwgpu_native.so` private to the application and locate it through a relative RUNPATH (`$ORIGIN/lib` or `$ORIGIN/../lib/bloodterm`).

## Build from source

You need the Blood 0.0.26 toolchain, Clang 19, and a local wgpu-native v29 prefix (`~/.local/wgpu-native`) with `include/webgpu/` and `lib/libwgpu_native.so`.

```sh
./scripts/build.sh ./bloodterm --release
./bloodterm
./bloodterm --demo
```

`scripts/wgpu-clang` enables the local wgpu-native headers, stages Clang resource headers inside each sandboxed package, and keeps the binary on the glibc 2.34 baseline by disabling RELR packing. `scripts/build.sh` builds with `BLOOD_CPU=generic` unless overridden and copies the portable prebuilt `libwgpu_native.so` into `lib/`.

To rebuild all release artifacts:

```sh
./scripts/package-all.sh
```

This writes `.deb`, `.rpm`, `.AppImage`, `.pkg.tar.zst`, `.run`, `.tar.gz`, and `SHA256SUMS` to `dist/`. The RPM and Arch packages are built in Docker containers (`almalinux:9` and `archlinux`); AppImage uses `appimagetool`, downloaded once to `~/.cache/bloodterm-tools`.

Run individual packaging steps with `./scripts/package.sh` for the release binary and `.tar.gz`.

## CLI flags

<details>
<summary>All flags</summary>

| Flag | Effect |
|---|---|
| `--demo` | Show the static ANSI/Unicode/vector showcase |
| `--cmd <command>` | Run a shell command instead of the login shell |
| `--dir <path>` | Start the shell in a working directory |
| `--config <path>` | Load and save TOML configuration at a path |
| `--dark` / `--light` | Override the configured theme |
| `--cols <n>` / `--rows <n>` | Initial grid dimensions (default 100×30) |
| `--screenshot <path>` | Render one headless 2× PNG and exit |
| `--headless-mode terminal\|settings\|palette\|splits` | Initial view for `--demo --screenshot` |
| `--ws <url>` | Attach to a remote `/api/pty` WebSocket |
| `--auth-env <var>` | Read the WebSocket `Authorization` header from an environment variable |
| `--allow-insecure` / `--allow-private-ips` | Permissions for remote WebSocket use |
| `--version`, `--help` | Print version or usage and exit |

</details>

## Fork and credits

`bloodterm` is a fork of `bterm`, the standalone terminal application in [`anomalyco/blood`](https://github.com/anomalyco/blood/tree/v0.0.26/apps/bterm). Upstream `bterm` is MIT-licensed by Anomaly; this repository keeps the MIT license and the upstream notice in [THIRD-PARTY-NOTICES.md](THIRD-PARTY-NOTICES.md).

Changes specific to this fork:

- File drag-and-drop for X11 (`XdndAware`, `XdndEnter/Position/Status/Drop/Finished`, `text/uri-list`) in a local vendored `pkg/ui`, plus URI parsing and shell quoting in `drop.blood`.
- Color emoji rendered as RGBA textures on Linux (color icon capability plus a FreeType color-bitmap rasterizer), and Fontconfig per-codepoint fallback for CJK, symbols, and other missing scripts.
- The memory indicator, backed by `/proc` RSS sampling in `mem.blood`.
- Portable Linux packaging, relocatable RUNPATH, glibc 2.34 baseline, generic x86-64 build, and the benchmark suite in `bench.blood`.

Known limitations:

- File drop works on X11 only; Wayland drop is not implemented.
- The memory indicator sums RSS per process, not PSS, so shared driver pages are counted once per process.
- The binary is built for x86-64 Linux only; Windows and macOS builds are not provided.
- The config path and internal namespace remain `bterm` for compatibility with upstream.

## License

MIT. See [LICENSE](LICENSE).
