<img src="docs/icon.png" alt="" width="112">

# Blood Draw

An infinite whiteboard for sketching ideas, diagrams and notes in a hand-drawn style. It is a real desktop app for macOS
and Linux, drawn on the GPU and written in [Blood](https://blood-lang.org). It needs no account, makes no network
connections, and your drawings stay on your computer.

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="docs/screenshots/board-dark.png">
  <img src="docs/screenshots/board-light.png" alt="A checkout architecture drawn in Blood Draw, with shapes, arrows and sticky notes">
</picture>

## Install

**macOS:** [Download Blood Draw](https://github.com/DaniGarridoNunez/blood-draw/releases/latest/download/BloodDraw.dmg), open
it and drag Blood Draw to Applications. It needs macOS 15 or later on Apple silicon, and is signed and notarized.

**Linux:** [Build it from source](#build-from-source).

## What it does

- **Draw** boxes, diamonds, ellipses, arrows, lines, freehand strokes, text, sticky notes and frames. Arrows stay attached
  to the shapes they connect.
- **Style** with three levels of roughness, hatched or solid fills, colors, stroke styles, arrowheads and opacity.
- **Arrange** with smart guides, snapping, groups, layers, locking, alignment and even spacing.
- **Add images** up to 32 MB and 64 megapixels: PNG, JPEG, WebP, GIF, BMP, TIFF, TGA or QOI. The original is kept unchanged.
  On a Mac you can drag them in.
- **Export** the board or a selection as PNG, up to 3× and with a transparent background, or as SVG.
- **Open Excalidraw files.** Shapes, labels, arrows and images come along. Saving writes Blood Draw's own `.bdraw` format.
- **Keep your work.** Closing asks about unsaved changes, and after a crash the next start offers them back.

| | |
| :---: | :---: |
| ![The welcome screen](docs/screenshots/welcome.png) | ![The inspector beside a selection](docs/screenshots/inspector.png) |
| *A blank board* | *Every style in one panel* |
| ![The command palette](docs/screenshots/commands.png) | ![The export window](docs/screenshots/export.png) |
| *Every command, by name* | *PNG and SVG export* |

## Shortcuts

Use `Ctrl` instead of `⌘` on Linux. Press `?` in the app for the full list.

| Key | Does | Key | Does |
| --- | --- | --- | --- |
| `V` or `1` | Select | `⌘K` | Command palette |
| `R` or `2` | Rectangle | `⌘F` | Find on the board |
| `D` or `3` | Diamond | `⌘` + scroll, or pinch on a Mac | Zoom |
| `O` or `4` | Ellipse | `⇧1` | Fit the drawing |
| `A` or `5` | Arrow | `⇧2` | Fit the selection |
| `L` or `6` | Line | `Q` | Keep the tool after drawing |
| `P` or `7` | Draw | `M` | Minimap |
| `T` or `8` | Text | `⌥Z` (`Alt+Z`) | Hide the panels |
| `I` or `9` | Image | `⇧D` | Light or dark |
| `E` or `0` | Eraser | `⌘S` | Save |
| `N` | Sticky note | `⇧⌘E` | Export |

## Build from source

Install [Blood](https://blood-lang.org), then:

```sh
git clone https://github.com/DaniGarridoNunez/blood-draw.git && cd blood-draw
blood build blood_draw.main --release -o blood-draw
./blood-draw --demo
```

The project pins Blood 0.0.26, which `blood` downloads if you have another version.

On a Mac, `./scripts/bundle_mac.sh` makes `dist/Blood Draw.app` instead. It needs Xcode 26 or later.

On Linux the app needs `libwgpu_native.so` with a Vulkan driver, and Wayland or XCB, xkbcommon, HarfBuzz, FreeType and
Fontconfig. `zenity` or `kdialog` gives you the desktop's file dialogs, and `wl-clipboard` or `xclip` lets you copy and paste
images.

## Command line

```sh
./blood-draw plan.bdraw                                         # open a drawing
./blood-draw --insert-image photo.jpg                           # start with an image
./blood-draw plan.bdraw --export-png plan.png --scale 2         # export without a window
./blood-draw plan.bdraw --export-svg plan.svg --transparent
```

## Contributing

Bug reports and pull requests are welcome. [CONTRIBUTING.md](CONTRIBUTING.md) explains the code and the checks.

## License

[MIT](LICENSE). The bundled fonts, Inter, JetBrains Mono and Patrick Hand, are under the SIL Open Font License, with their
licenses in [`assets/fonts`](assets/fonts). Blood Draw is inspired by [Excalidraw](https://excalidraw.com) and is not
affiliated with it.
