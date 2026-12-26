# BDirStat

Inspired by [QDirStat](https://github.com/shundhammer/qdirstat), BDirStat is a
read-only disk usage explorer for Linux written in [Blood](https://blood-lang.org/).
Each rectangle represents a file. Its area shows how much space it takes, and
its color identifies the file type.

![BDirStat showing a sample folder with a 3× loupe over video files](docs/treemap.png)

## Run on Linux

[Download BDirStat for x86-64](https://github.com/Nay78/BDirStat/releases/latest)
and save the archive and `SHA256SUMS` in the same directory. From that directory, run

```sh
sha256sum -c SHA256SUMS
tar -xzf BDirStat-0.1.0-linux-x86_64.tar.gz
cd BDirStat-0.1.0-linux-x86_64
./bdirstat ~/Downloads
```

Keep the bundled `lib` directory beside the executable. Without a folder argument,
BDirStat scans the current directory. Press **O** to pick another folder.

The binary targets modern glibc Linux desktops with Vulkan and Wayland or X11.
It was tested on Ubuntu 24.04 with X11 and Mesa software Vulkan. If you need
the runtime libraries on Ubuntu 24.04, install them with

```sh
sudo apt install libwayland-client0 libxkbcommon0 libxcb1 libxcb-randr0 \
  libvulkan1 libharfbuzz0b libfontconfig1 libfreetype6
```

Use a Vulkan driver for your GPU or Mesa's software driver from
`mesa-vulkan-drivers`. On NixOS, build from source using the instructions below.

## Explore the map

Move the pointer over a file. The white outline marks the file, and the mint
outline shows the whole folder you'll enter next. Zooming back briefly marks
the folder you left in gold. The minimap shows where you are.

| Control | Action |
| --- | --- |
| Wheel up | Enter one folder level. Over a direct file, zoom in 2× up to 64×. |
| Wheel down | Return to your previous view in one step. At the start, fit the map or go up. |
| Left click | Enter the highlighted folder or pin a direct file's details. |
| Right click or Backspace | Go up, including beyond the initial folder. |
| Middle click | Fit the current map to the window. |
| **Z** or **3×** | Inspect tiny files with the loupe. |
| Hover a legend color | Highlight that file type and see totals. |
| **L** / **C** | Toggle the sortable list or switch between rectangles and discs. |
| **M** / **R** | Toggle motion or rescan the indexed root. |
| **Esc** / **Q** | Dismiss details, cancel a parent scan or go up / quit. |

## Read the numbers

The map appears while the scanner is still working. Gold bars count finished
directory listings against directories discovered so far. Both numbers can grow.
You can enter a folder before the rest of the scan finishes.

- **On disk** counts allocated blocks. **File size** counts logical bytes.
  Sparse files can differ dramatically between the two.
- The scanner counts a hard-linked file once per scan, skips symlinks below the
  root and stays on one device. Hover the path to see skipped entries and errors.
- Directory metadata is excluded. Shared blocks may be counted more than once
  across distinct files, so totals can exceed the space a deletion would free.
- Returning to an indexed folder reuses its in-memory snapshot. Press **R**
  after files change. Very large trees can use substantial memory.

## Build from source

Use [Blood 0.0.22](https://github.com/anomalyco/blood/releases/tag/v0.0.22)
with Git, Bash, GNU patch, Clang with C23 support and LLD. The build script
uses a Nix shell on NixOS. On other Linux systems, install development headers
for Wayland, XKB common, XCB and XCB RandR, HarfBuzz, Fontconfig and FreeType.
Install [wgpu-native 29.0.1.1](https://github.com/gfx-rs/wgpu-native/releases/tag/v29.0.1.1)
with its headers in `/usr/local/include/webgpu` and its shared library on the
linker and runtime search paths.

```sh
git clone https://github.com/Nay78/BDirStat.git
cd BDirStat
./build check
./bdirstat ~/Downloads
```

The build verifies the locked packages, then applies the mouse event patch
and cushion shader to a temporary copy of Blood UI. Use `./build` to build
without the test, type-check and lint steps.

## License

[MIT](LICENSE). The Linux release includes the [Blood license](tools/BLOOD-LICENSE),
[Wayland protocol notices](licenses/WAYLAND) and wgpu-native's
[MIT](licenses/WGPU-LICENSE.MIT) and [Apache 2.0](licenses/WGPU-LICENSE.APACHE)
licenses.
