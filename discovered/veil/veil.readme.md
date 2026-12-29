# Veil

**A fast, translucent native macOS Markdown reader & notes app built in 100% pure [Blood](https://github.com/anomalyco/blood) — zero Swift, zero Objective-C source files, zero Electron.**

Veil opens `.md` and `.txt` files over your desktop with Ghostty-grade obsidian optical glass, live split editing, interactive checklists, syntax-highlighted code blocks, and a frosted `Cmd+K` Command Palette in a single ~2.8 MB Apple Silicon native binary.

![Veil Obsidian Glass](docs/screenshots/veil-obsidian.png)

## Gallery

| Frosted Command Palette (`Cmd+K`) | Split View + Notes Sidebar (`Cmd+\` / `Cmd+B`) |
| --- | --- |
| ![Veil Command Palette](docs/screenshots/veil-palette.png) | ![Veil Split View](docs/screenshots/veil-split.png) |

| Paper Frost Light Glass (`Cmd+T`) |
| --- |
| ![Veil Paper Frost](docs/screenshots/veil-paper.png) |

## Features

- **Ghostty-Grade Optical Glass:** Pitch-dark obsidian translucency (`RGB <= 14`) powered by WindowServer's optical Gaussian blur (`CGSSetWindowBackgroundBlurRadius`) with zero milky `NSVisualEffectView` fog, plus 5 glass themes (`Obsidian`, `Ocean`, `Plum`, `Forest`, `Paper Frost`, and `Auto` macOS appearance sync).
- **Rich GFM Markdown Rendering:** Syntax-highlighted fenced code blocks (`pkg/syntax`) with one-click SF Symbol copy pills, unified glass table cards, inline code chips, sleek left-accent blockquotes, and Bear/iA Writer editorial typography (`line_height` rhythm).
- **Interactive Reading:** Click task checkboxes directly in Read mode to toggle `- [ ]` / `- [x]` in place with undo support and trackpad haptic feedback; click Markdown links and autolinks to open them in your default browser.
- **Instant Read, Edit & Split Modes:** Plain files on disk with atomic saves (`tmp` + `rename`), native macOS editing shortcuts (`Opt+←/→`, `Cmd+←/→`, `Cmd+↑/↓`, `Opt+Backspace`, `Cmd+Backspace`, `Cmd+Z`), and live auto-reload when edited externally.
- **Frosted `Cmd+K` / `Cmd+P` Command Palette:** Real GPU-blurred overlay filtering across recent files, folder notes, document headings, and quick actions (`Reveal in Finder`, `Copy File Path`, `Toggle Split`, `Toggle Auto-save`, `Cycle Glass Theme`).
- **Persistent Preferences & Native Polish:** Automatically saves theme, glass opacity, font size, sidebar visibility, auto-save preference, and recent files to `~/.config/veil/prefs.json`; includes native macOS trackpad haptics and Spring/FLIP motion.

## Keyboard Shortcuts

| Shortcut | Action |
| --- | --- |
| `Cmd+K` / `Cmd+P` | Open frosted Command Palette |
| `e` / `Cmd+E` | Toggle between Read and Edit mode |
| `Cmd+\` | Toggle Split Markdown + Live Preview |
| `t` / `Cmd+B` | Toggle Notes Folder & Heading Outline sidebar |
| `Cmd+N` | Create a new `.md` or `.txt` note |
| `Cmd+O` | Open any `.md` or `.txt` file |
| `Cmd+S` / `Cmd+Shift+S` | Save / Save As atomically |
| `Cmd+Shift+R` | Reveal current file in Finder |
| `/` / `Cmd+F` | Search inside the current document |
| `r` | Toggle Raw Markdown view (in Read mode) |
| `[` / `]` | Adjust glass translucency live |
| `Cmd+T` | Cycle glass tint (`Auto`, `Obsidian`, `Ocean`, `Plum`, `Forest`, `Paper`) |
| `Cmd+=` / `Cmd+-` | Increase or decrease font size |
| `Esc` | Dismiss palette / search / new-note bar, or exit Edit mode |

## How Pure-Blood Ghostty Glass Works

Default macOS glass stacks (`NSVisualEffectView` + Metal sRGB framebuffers) often produce washed-out gray windows and muddy pills. Veil solves three root causes entirely in pure Blood — **zero Swift and zero `.c`/`.m` files**:

1. **Optical WindowServer Blur (`mac_glass.blood` + `package.blood`):** Declares a minimal 5-symbol FFI allowlist (`objc_getClass`, `sel_registerName`, `objc_msgSend`, `CGSMainConnectionID`, `CGSSetWindowBackgroundBlurRadius`), sets `NSWindow.opaque = NO` and `backgroundColor = clearColor`, surgically hides opaque/milky backing subviews while keeping `UiMetalView` intact, and invokes `CGSSetWindowBackgroundBlurRadius` for Ghostty-style optical Gaussian blur.
2. **Linear-sRGB Calibration (`theme.blood`):** Blood's Metal surface renders to `MTLPixelFormatBGRA8Unorm_sRGB` (linear-light alpha blending), where `white @ 7%` gamma-encodes to `#4B4B4B` muddy gray. Veil calibrates every dark surface using deep dark RGBs (`rgb(4, 5, 8)` canvas, `rgb(18, 20, 28)` pills, `white @ 0.022–0.042` hairlines) and recessed dark wells for inputs.
3. **Zero Fresnel Interior Wash (`theme.blood` + `render_md.blood`):** Eliminates `QUAD_GLASS_PILL` interior white wash (`glow: 0.0, wash: 0.0`) and uses `Glass.Flat` with crisp `0.75pt` hairlines on tables, code blocks, copy pills, and inputs.

Want to drop this exact glass engine into your own Blood macOS app? Check out the standalone reusable library: **[blood-mac-glass](https://github.com/joeynyc/blood-mac-glass)**.

## Build & Install

Requires the [Blood](https://github.com/anomalyco/blood) toolchain on macOS (Apple Silicon).

```bash
# Build release binary and assemble ./dist/Veil.app
./scripts/build-app.sh

# Build, run check/test/lint, install /Applications/Veil.app, and link the `veil` CLI
./scripts/build-app.sh --install
```

`build-app.sh` automatically runs `blood check`, `blood test`, `blood lint`, compiles `veil.main --release`, verifies zero `libswift` dependencies via `otool -L`, packages `packaging/Info.plist` + `assets/AppIcon.icns`, and ad-hoc signs + verifies the bundle with `codesign --verify --deep --strict`.

### CLI Usage

```bash
veil                         # Launch with Welcome.md
veil path/to/README.md       # Open a Markdown or text file directly
veil ~/Notes                 # Open a folder with sidebar enabled
veil --headless-png out.png  # Render an offscreen 980x720 Retina Metal snapshot
```

## macOS Private API Note

`mac_glass.blood` calls CoreGraphics's private `CGSSetWindowBackgroundBlurRadius` API — the same optical blur mechanism used by Ghostty, Alacritty, and Kitty on macOS. It is ideal for open-source, direct downloads, and Homebrew distribution, but apps calling private CGS symbols are not eligible for Mac App Store sandboxing.

## Tested Environment

- **Toolchain:** Blood `0.0.23`
- **OS:** macOS `26` (Apple Silicon `arm64`)

## License

[MIT](LICENSE) — Copyright (c) 2026 joeynyc.
