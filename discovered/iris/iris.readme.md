<p align="center">
  <img src="assets/hero.svg" alt="IRIS, a sharp viewer and markup app written in Blood" width="100%">
</p>

<p align="center">
  <img src="https://img.shields.io/badge/blood-0.0.23-dc1f3a?style=flat-square&labelColor=131211" alt="Blood 0.0.23">
  <img src="https://img.shields.io/badge/window-pkg%2Fui_%2B_wgpu-f2f0eb?style=flat-square&labelColor=131211" alt="pkg/ui and wgpu">
  <img src="https://img.shields.io/badge/tests-3%2F3_passing-84e6ae?style=flat-square&labelColor=131211" alt="3 of 3 tests passing">
  <img src="https://img.shields.io/badge/lint-0_findings-dc1f3a?style=flat-square&labelColor=131211" alt="0 lint findings">
  <img src="https://img.shields.io/badge/platform-linux_wayland-a2a2a2?style=flat-square&labelColor=131211" alt="Linux, Wayland">
  <img src="https://img.shields.io/badge/license-MIT-9e9a94?style=flat-square&labelColor=131211" alt="MIT">
</p>

<p align="center">
  a sharp image, PDF &amp; document viewer with markup for linux, written in <strong>Blood</strong>.<br/>
  near-black ground (<code>#0a0a0a</code>) · one accent (<code>#dc1f3a</code>) · square corners · built to work hand-in-hand with <a href="https://github.com/xyzleonn/artery">artery</a>.<br/>
  part of the Blood ecosystem with <a href="https://github.com/xyzleonn/artery">artery</a>, <a href="https://github.com/xyzleonn/bloodline">bloodline</a>, <a href="https://github.com/xyzleonn/blood-notes">blood-notes</a> &amp; <a href="https://github.com/xyzleonn/blood-dotfiles">blood-dotfiles</a>.
</p>

<p align="center">
  <img src="assets/divider.svg" width="100%" alt="" />
</p>

## `▸` features

- **Images:** native `pkg/image` decoding (PNG, JPEG, WebP, GIF, BMP, QOI, PPM) with ImageMagick fallback (SVG, TIFF, HEIC, AVIF, EXIF auto-orient). Smooth zoom, click-drag pan, rotate, flip, and fullscreen.
- **PDFs:** lazy page rendering (`pdftoppm` + `pdfinfo`), page sidebar, wheel &amp; keyboard paging, full-document search (`pdftotext`), and PNG page export.
- **Text &amp; code:** virtualized scrollable viewer with line numbers and instant `Ctrl+F` search.
- **Vector markup &amp; crop (`M`):** non-destructive pen, line, arrow, box, highlight, and crop rectangle drawn on GPU `ui.canvas`, undo (`Ctrl+Z`), burned in atomically on export.
- **Hand-in-hand with Artery:** launch from Artery with `P`, step through sibling files in the same folder with `Left`/`Right`, export via Artery's `--pick-save` dialog, and jump back with `Ctrl+E` (`artery --reveal`).
- **Inspector (`Ctrl+I`) &amp; clipboard (`Ctrl+C`):** dimensions, size, modified date, PDF/media metadata, copy image/text/path via `wl-copy`.

<p align="center">
  <img src="assets/divider.svg" width="100%" alt="" />
</p>

## `▸` install &amp; run (linux, wayland)

Needs: **Blood 0.0.23**, Clang 19+, Git, a Vulkan driver, [wgpu-native](https://github.com/gfx-rs/wgpu-native/releases) v29 unpacked to `~/.local/wgpu-native`, the Wayland, XCB, xkbcommon, FreeType, HarfBuzz and Fontconfig development packages, **JetBrainsMono Nerd Font** and **Anton**, plus `poppler` (`pdfinfo`, `pdftoppm`, `pdftotext`), `imagemagick` (`magick`), `wl-clipboard`, `ffmpegthumbnailer`, `ffprobe`, `xdg-utils`, and `python3`.

```sh
git clone https://github.com/xyzleonn/iris.git
cd iris
./install.sh               # binary, launcher and desktop entry
./install.sh --default     # also make it the default handler for images & PDFs
./install.sh --undefault   # restore each previous per-MIME handler
```

<p align="center">
  <img src="assets/divider.svg" width="100%" alt="" />
</p>

## `▸` shortcuts

`F1` or the keyboard button shows them in the app.

| Key | Does |
|---|---|
| Left, Right | previous / next file in folder |
| PageUp, PageDown | previous / next PDF page |
| +, -, 0, 1 | zoom in, zoom out, fit, 100% |
| R, Shift+R | rotate right / left |
| M | toggle markup &amp; crop toolbar |
| Ctrl+Z | undo last markup stroke |
| Ctrl+F, Ctrl+G | search text or PDF / next match |
| Ctrl+S | export / save copy |
| Ctrl+C | copy image or text to clipboard |
| Ctrl+I | toggle inspector |
| Ctrl+B | toggle sidebar |
| Ctrl+E | reveal file in Artery |
| F11 | fullscreen |
| Escape / Ctrl+Q | close bar / quit |

<p align="center">
  <img src="assets/divider.svg" width="100%" alt="" />
</p>

## `▸` verification

```sh
./build.sh test
./build.sh check                 # type check and lint
```

<p align="center">
  <sub>MIT License · part of the Blood ecosystem.</sub>
</p>
