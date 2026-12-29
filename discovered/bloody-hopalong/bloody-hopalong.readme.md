<!-- readme-gen:start:hero -->
<div align="center">

<img src="assets/icon.png" width="132" alt="Hopalong Orbits app icon" />

# Bloody Hopalong

**Hopalong Orbits** — a real-time Barry Martin Hopalong orbit visualizer written in Blood.

<!-- readme-gen:start:badges -->
[![License: MIT](https://img.shields.io/badge/license-MIT-171717?style=flat-square)](LICENSE)
![Blood 0.0.19](https://img.shields.io/badge/Blood-0.0.19-cf2f2f?style=flat-square)
![Platforms](https://img.shields.io/badge/platforms-macOS%20%7C%20Linux%20%7C%20Windows-171717?style=flat-square)
![Tests](https://img.shields.io/badge/tests-115%20passing-1f883d?style=flat-square)
[![Remake of Hopalong Visoxide](https://img.shields.io/badge/remake%20of-Hopalong%20Visoxide-171717?style=flat-square)](https://github.com/Aditeya/hopalong-visoxide)
<!-- readme-gen:end:badges -->

</div>
<!-- readme-gen:end:hero -->

![Hopalong Orbits — dark theme, Simulation page](assets/screenshot.webp)

*Dark theme with the settings window open on the Simulation page.*

<!-- readme-gen:start:hook -->
Bloody Hopalong draws a tunnel of Hopalong orbits in real time: 196,000 glowing particles on a black canvas, arranged as orbit sets that rotate, recede, and wrap past the camera. It runs on a Metal point-primitive renderer on macOS and on a portable CPU rasterizer for macOS, Linux, and Windows. It is a remake of [Hopalong Visoxide](https://github.com/Aditeya/hopalong-visoxide) (Rust, eframe/egui, wgpu).
<!-- readme-gen:end:hook -->

## Highlights

<!-- readme-gen:start:features -->
<table>
<tr>
<td width="50%" valign="top">

### Metal GPU particles
`ffi/gpu_mac.m` draws one point primitive for each particle and accumulates linear light into an RGBA16F texture. A full-resolution, half, or quarter target is picked by particle count. The 5,000,000-particle frame finishes with p95 7.4 ms, inside the 16.7 ms period of a 60 Hz display.

</td>
<td width="50%" valign="top">

### Portable CPU rasterizer
`raster.blood` and `sprite.blood` use `std.tasks` worker chunks and `std.simd` stores only. Chunked projection feeds band buckets and a u16 linear buffer, then a 64K tone-map lookup table. The 196k CPU frame has p50 7,989 µs.

</td>
</tr>
<tr>
<td width="50%" valign="top">

### Deterministic and shareable
Two runs with the same `--seed`, `--steps`, and `--dt` produce identical pixels. Orbit shape depends only on `a`..`e`, the formula, the subset count, and the point count, so a shared preset reproduces the same points and colors under a different seed.

</td>
<td width="50%" valign="top">

### Hex-style settings window
Seven sidebar pages (Simulation, Orbit, Camera, Particles, Appearance, Presets, Shortcuts) in a neutral light or charcoal window, with custom monochrome sliders, capsule switches, segmented pickers, and key chips. The particle canvas stays black.

</td>
</tr>
<tr>
<td width="50%" valign="top">

### SeaLook pet-vision mode
Press `V` or use the Appearance page to map every particle color into the dichromatic palette that cats and dogs see: blue-violet, yellow, and muted gray. Reds, oranges, and greens become gray or brown shades.

</td>
<td width="50%" valign="top">

### Presets, screenshots, and a built-in benchmark
Copy a versioned `hopalong-preset v1` text to the clipboard, save it to a file, or load one with `--preset`. Capture a clean PNG with `S`. `--bench` reports frame percentiles, a particle sweep, and a warning when the host stalls.

</td>
</tr>
</table>
<!-- readme-gen:end:features -->

## Screenshots

<table>
<tr>
<td width="50%" valign="top">
<img src="assets/screenshot-light.webp" alt="Light theme on the Orbit page" width="100%" />
<br/>
<sub><strong>Light theme, Orbit page.</strong> Formula picker, orbit parameters, and Look sliders.</sub>
</td>
<td width="50%" valign="top">
<img src="assets/sealook.webp" alt="SeaLook mode on the Appearance page" width="100%" />
<br/>
<sub><strong>SeaLook, Appearance page.</strong> The same scene in the cat and dog dichromatic palette.</sub>
</td>
</tr>
</table>

![Metal GPU point-primitive renderer](assets/gpu-prototype.webp)

*Metal GPU point-primitive renderer at 2560×1440.*

## Quick start

<!-- readme-gen:start:quick-start -->
**Requirements**

- Blood 0.0.19 (`blood`)
- Clang 16 or newer
- macOS 15 or newer on arm64 (Metal GPU path), Linux x86-64-v3 or arm64 (CPU path), or Windows x86-64 (CPU path)

**Build and run**

```sh
blood test      # run the 115-test suite
blood build     # release build: ./bloody_hopalong
./bloody_hopalong
```

`blood build` writes the release executable `bloody_hopalong` in the package directory. On macOS with a Metal device the application starts in GPU mode and falls back to the CPU path if Metal is unavailable. On other targets it starts in CPU mode.

```sh
./bloody_hopalong --cpu    # force the CPU rasterizer
./bloody_hopalong --gpu    # request the Metal renderer
```

The app icon is a glowing four-petal Hopalong rose (`assets/icon.svg`, `assets/icon.png`, `assets/icon.icns`). On macOS the window sets its Dock icon from the embedded copy at startup.
<!-- readme-gen:end:quick-start -->

### Command-line options

| Option | Effect |
|--------|--------|
| `--gpu` | Request GPU particle rendering |
| `--cpu` | Force CPU particle rendering |
| `--seed N` | Set the simulation seed for a reproducible orbit |
| `--steps N` | Run N frames, then exit |
| `--dt F` | Use the fixed frame step F seconds (clamped to 1/60..1/20) |
| `--preset PATH` | Load a preset text file before the first frame |
| `--panel` | Open the settings window at startup |
| `--page NAME` | Open the settings window on a page: `simulation`, `orbit`, `camera`, `particles`, `appearance`, `presets`, or `shortcuts` |
| `--theme MODE` | Set the theme mode: `system`, `dark`, or `light` |
| `--sealook` | Start in SeaLook pet-vision color mode |
| `--bench` | Run the benchmark and print percentiles and sweeps (with `--seed N`, benchmark that seed) |
| `--help`, `-h` | Print the option list and exit |
| `--version` | Print the version and exit |

At startup, the application prints the active seed, formula, orbit parameters, and GPU mode to stderr.

Two runs with the same seed, step count, and fixed step produce identical pixels:

```sh
./bloody_hopalong --cpu --seed 42 --steps 5 --dt 0.016 --headless-render out.png
```

Add `--panel` to open the settings window at startup, and `--page` to select a page. This is useful for headless captures:

```sh
./bloody_hopalong --cpu --theme dark --panel --seed 42 --steps 10 --dt 0.016 --headless-render out.png
./bloody_hopalong --cpu --theme light --page orbit --seed 42 --steps 10 --dt 0.016 --headless-render orbit.png
```

The Mac host also accepts offscreen render flags:

```sh
./bloody_hopalong --headless-render out.png --frames 60
BLOOD_UI_HEADLESS_SCRIPT=1 ./bloody_hopalong --headless-render out.png
```

The second command runs the host script: one pointer move, the Tab, Right, Down, and fullscreen keys, then frame ticks until it quits.

## What it does

- It computes 2D orbits with the Hopalong equations and three formula variants: square root, fourth root, and logarithm.
- It replicates the orbit across depth levels and color subsets. The default configuration has 7 levels and 7 subsets, with 4000 points for each set (196,000 particles).
- It moves all particle sets toward the camera. A set that passes the camera goes back to the far end of the tunnel.
- It generates a new orbit each 3 seconds. Each set accepts the new orbit data when it next goes past the camera.
- You can edit orbit parameters `a` through `e`, select the formula variant, set the automatic orbit interval, and adjust brightness, saturation, hue shift, fog density, and particle size on the Orbit page.
- SeaLook mode (`V` or the Appearance page switch) restricts particle colors to the dichromatic palette that cats and dogs see: blue-violet, yellow, and muted grays.
- You can pause the simulation, hold the current orbit, and move to the previous or next orbit. The Simulation page shows the orbit position and the countdown to the next orbit.
- You can follow the desktop appearance or pin the dark or light theme from the Appearance page, the `T` key, or `--theme`.
- You can save a clean PNG screenshot and share presets through the clipboard, a file, or the `--preset` CLI option.
- It draws the settings window, slider value readouts, the FPS overlay, and the keyboard shortcut list.
- It follows the system desktop appearance by default. The settings window uses a near-white palette in light mode and a charcoal palette in dark mode. The particle canvas stays black.

## Controls

| Key | Action |
|-----|--------|
| Tab | Show or hide the settings window |
| Space | Pause or resume the simulation (rendering and FPS stay active) |
| Up / Down | Increase or decrease speed |
| Left / Right | Increase or decrease rotation speed |
| H | Hold the current orbit (stop automatic regeneration) |
| N | Switch to the next orbit |
| P | Switch to the previous orbit |
| L | Switch mouse lock |
| C | Center the camera (does not change mouse lock) |
| R | Reset all settings to their default values |
| F | Switch fullscreen mode |
| G | Switch GPU particle rendering on or off |
| T | Cycle the theme mode: System, Dark, Light |
| V | Switch SeaLook pet-vision colors on or off |
| S | Save a screenshot to `hopalong.png` |
| Q | Quit |

With mouse lock off, the pointer steers the camera. Drag on the canvas to pan the camera. The settings window area ignores canvas drag events. Scroll to zoom the field of view. The Camera page shows a hint for the mouse lock state.

### Settings window

Click a sidebar item to switch pages. The sidebar has a Quit button and the version number at the bottom.

| Page | Controls |
|------|----------|
| Simulation | Speed and Rotation speed sliders with numeric readouts; Pause simulation (`Space`) and Hold orbit (`H`) switch rows; Previous and Next orbit buttons; orbit status line with position and countdown |
| Orbit | Auto change interval slider; Formula segmented picker (Sqrt, Root4, Log); Parameter `a` through `e` sliders; Look sliders for Brightness, Saturation, Fog density (x1000), Particle size, and Hue shift |
| Camera | Field of view slider; Mouse locked and Center camera switch rows with hints |
| Particles | Total particle count card; Points per subset, Subset count, and Level count sliders; GPU particles switch; renderer status line |
| Appearance | Mode segmented picker (System, Dark, Light); SeaLook (cat/dog vision) switch; Show FPS counter switch |
| Presets | Screenshot card with a Save button; preset buttons Copy, Paste, Save file, and Load file; action status line; Reset defaults |
| Shortcuts | Every keyboard shortcut as an action row with a key chip |

### Presets

The Presets page has `Copy`, `Paste`, `Save file`, and `Load file` buttons. Save and Load use `hopalong.preset` in the working directory. The clipboard and file text has a version header and one `key=value` pair for each line:

```text
hopalong-preset v1
speed=480
rotation=0.3
fov=60
points=4000
subsets=7
levels=7
mouse_locked=1
sealook=0
brightness=1
saturation=0.8
fog=0.001
particle_scale=1
orbit_interval=3
hue_shift=0
hues=0.12,0.48,0.73,0.31,0.92,0.05,0.61
a=1.25
b=0.85
c=10.5
d=4.2
e=5.1
formula=sqrt
theme=dark
theme_mode=dark
gpu=1
```

`sealook` is `1` for the cat/dog dichromatic palette and `0` for normal colors. `hue_shift` is in turns (-0.5..0.5, shown as -180..180 degrees). `hues` lists one hue in [0, 1) for each subset so a shared preset reproduces the subset colors; the count must not exceed 10. Orbit shape depends only on `a`..`e`, `formula`, `subsets`, and `points`, so a shared preset reproduces the same points under different simulation seeds. `formula` is `sqrt`, `root4`, or `log`. `theme` is `dark` or `light`. `theme_mode` is `system`, `dark`, or `light`; a preset without `theme_mode` pins the theme given by `theme`. Boolean fields accept `0`, `1`, `true`, or `false`. Import rejects a bad header, syntax errors, non-finite numbers, and invalid enum text. Import clamps all numeric values to their valid ranges, and missing keys keep their default values. Use the saved file with `--preset my.preset`. An explicit `--theme` flag overrides the preset theme.

### Screenshots

Press `S` or click `Save` in the Screenshot card on the Presets page. The application writes `hopalong.png` and shows the result on the Presets page.

- CPU mode encodes the clean rasterizer frame directly. The PNG has no panel, cursor, or FPS overlay.
- GPU mode hides the panel and FPS overlay for one frame, presents it, and calls `Window.screenshot`. The host includes the window content in the PNG.

## How it works

<!-- readme-gen:start:architecture -->
```mermaid
flowchart LR
    SIM["sim.blood<br/>Hopalong equations, snapshot pool, camera"]
    CPU["raster.blood + sprite.blood<br/>project, band buckets, u16 accumulate, tone map"]
    GPU["gpu.blood + ffi/gpu_mac.m<br/>point primitives, RGBA16F accumulate, composite"]
    UI["app.blood + hex_ui.blood<br/>settings window, FPS overlay, screenshots"]
    SIM --> CPU --> UI
    SIM --> GPU --> UI
```
<!-- readme-gen:end:architecture -->

1. `sim.blood` computes 2D points with the Hopalong equations, then normalizes all points to `[-1500, 1500]`.
2. `HopalongSim` keeps one shared snapshot for each orbit epoch. A particle set holds a snapshot slot and subset index, and switches to the latest snapshot when it goes past the camera. A wrap copies no point storage.
3. `raster.blood` renders in two parallel phases with `std.tasks.par_for_chunks_mut`. Phase 1 projects fixed 512-particle chunks into compact splat records. A counting pass buckets splats by output band, and a prefix sum gives each chunk a disjoint slice in each band. Phase 2a clears each band into a u16 fixed-point linear buffer and adds 8-bit fractional kernel weights. Phase 2b maps each accumulated value through a 64K tone-map lookup table to sRGB RGBA8.
4. The splat radius comes from the frame height: 3×3 at 720p and 5×5 (25 taps) at 1440p. Ultrawide frames widen the horizontal radius from the frame width. `sprite.blood` integrates `lum * lum` over the sprite area that each buffer pixel cell covers, for the billboard footprint of 1% of the frame in each axis.
5. `app.blood` reads the window physical pixel size and renders the frame at that size. It uploads the frame as one UI image. The UI draws the image at the logical viewport size, so the output is 1:1 on Retina displays.
6. The loop presents the same UI scene again while only the image texture changes. It rebuilds the scene only for input, theme, or overlay changes. The FPS text refreshes at 2 Hz (each 30 frames), not on each frame.
7. Each 30 frames, `app.blood` asks the native probe for the system appearance. A change updates the palette and the window theme.
8. The event loop uses a monotonic timer for the frame delta and paces frames against an absolute 60 Hz deadline (16.667 ms). A late frame does not sleep.
9. GPU mode: `gpu.blood` uploads each shared `(snapshot version, subset)` point array once and points each set's metadata at its offset. `ffi/gpu_mac.m` draws one point primitive for each particle for each set. The vertex shader culls behind-camera and faint particles, converts sRGB color and fog once for each vertex, and sets the point size from the CPU radius. The particle pass accumulates linear light into an RGBA16F offscreen texture at full, half, or quarter resolution. A composite pass upsamples the texture and applies the shared tone curve `c / (1 + c)` into the sRGB target. The shader discards particles behind the shared panel and FPS pill rectangles.

## Performance

The benchmark measures 2560×1440 frames on an Apple M1 Pro with 10 workers on macOS 27.2.1, Blood 0.0.19, commit `5fd09b6`:

```sh
blood build && ./bloody_hopalong --bench
```

The main sections use 101 warmed frames. The GPU sweep uses 31 samples for each count. Times are in microseconds.

| Stage | p50 | p95 | p99 | Minimum |
|-------|-----|-----|-----|---------|
| CPU render (project + splat, 196k) | 4721 | 6708 | 8057 | 3950 |
| CPU clear + tone map (0 particles) | 1288 | 1794 | 2353 | 1226 |
| CPU upload (`replace_image`) | 1005 | 1367 | 1564 | 923 |
| CPU present (UI frame) | 1193 | 1569 | 1890 | 1124 |
| CPU full frame (196k) | 7989 | 10748 | 11731 | 7040 |
| CPU floor frame (0 particles) | 4248 | 5025 | 5112 | 3936 |
| GPU send (pack + upload) | 0 | 1 | 1 | 0 |
| GPU full frame (196k) | 1378 | 1639 | 1930 | 1317 |

GPU particle sweep (full frame, p50 / p95):

| Particles | Sets × points | p50 (µs) | p95 (µs) | GPU pass (µs, last frame) |
|-----------|---------------|----------|----------|---------------------------|
| 196,000 | 7 × 7 × 4,000 | 1343 | 1469 | 1053 |
| 490,000 | 7 × 7 × 10,000 | 2261 | 2611 | 1941 |
| 980,000 | 7 × 7 × 20,000 | 4143 | 4462 | 3800 |
| 2,450,000 | 7 × 7 × 50,000 | 5729 | 5988 | 5450 |
| 5,000,000 (UI maximum) | 10 × 10 × 50,000 | 7054 | 7358 | 6467 |

- The same-run CPU baseline is 7989 µs. The 196k GPU frame is 5.80× faster than that baseline.
- Both the 2,450,000-particle and 5,000,000-particle GPU frames have p95 below the 16.7 ms period of a 60 Hz display (6.0 ms and 7.4 ms).
- CPU band sweep at 196k (render only): 10 bands = 5661 µs, 20 bands = 4564 µs, 40 bands = 4472 µs. The renderer derives the default band count from the worker count (2 bands for each worker).
- Write bandwidth for a 64 MiB fill was 33.6 GB/s in this recorded run.
- The benchmark prints a warning when `present` p50 is more than 3× its minimum or more than 3 ms above it, which marks host stalls that make frame times unreliable.
- A 1000× gain needs 13.4 µs per frame. That frame write alone needs 1100 GB/s of memory bandwidth. [docs/performance.md](docs/performance.md) has the stage measurements, the lower bounds, and the reproducibility steps.
- A headless 2560×1440 CPU/GPU comparison on the same code with `--seed 42 --steps 3 --dt 0.016` measured a mean absolute channel difference of 4.87 levels, lit-pixel ratios of 28.91% (CPU) and 28.75% (GPU), 90.1% overlap, and a brightness ratio of 0.971.
- The Rust Hopalong Visoxide Criterion benchmark (`sim_perf` at commit `3395d72`) on the same machine measured `generate_orbit` 5×4000 at 256.9 µs, 10×10000 at 1.311 ms, default 196k full rebuild at 375.6 µs, and 60 update frames at 5.88 µs. It measures simulation and orbit work, not frame rendering. See [docs/performance.md](docs/performance.md).
- A 30-minute wall-clock soak of the windowed app kept RSS flat around 74–76 MB (fitted slope −0.09 MB/min after startup); see [docs/performance.md](docs/performance.md#long-run-memory-stability).

The GPU path sends a frame in 0–1 µs when no set wraps. Orbit points live in shared Metal buffer slots, and each unique snapshot subset uploads one time. The GPU draws one point primitive for each particle and uses an RGBA16F accumulation texture at full resolution up to 2M particles, half resolution above 2M, and quarter resolution above 4M; the composite pass upsamples it with the linear sampler. The whole 128 px galaxy sprite is filtered 4× to 32×32, and the shader maps the same central sprite region as the CPU kernel, so the soft halo and crisp core stay consistent between the two paths.

## Project files

| File | Responsibility |
|------|----------------|
| `main.blood` | Entry point and CLI option dispatch |
| `sim.blood` | Orbit math, camera state, settings, shared orbit snapshots, and particle-set data |
| `render.blood` | View-projection uniforms and camera math |
| `sprite.blood` | `galaxy.png` luminance sprite, sampling, and the `(2r+1)`-tap splat kernel |
| `raster.blood` | Parallel software particle rasterizer: chunked projection, band buckets, linear fixed-point accumulation, and tone mapping |
| `theme.blood` | System appearance probe, Dock icon setter, and the light/dark neutral palette |
| `hex_ui.blood` | Hex-style UI primitives: sidebar items, cards, sliders, switches, segmented pickers, buttons, and chips |
| `app.blood` | Event loop, CLI parsing, screenshot capture, settings window pages, input messages, and FPS overlay |
| `preset.blood` | Versioned preset text format and validated import/export |
| `bench.blood` | Frame pipeline benchmark with percentiles and sweeps (`--bench`) |
| `gpu.blood` | GPU particle glue: Metal post-pass FFI, shared snapshot uploads, and frame packing |
| `ffi/gpu_mac.m` | Metal particle renderer (per-set point primitives, galaxy sprite, adaptive RGBA16F accumulation, composite tone map) |
| `ffi/gpu_stub.c` | GPU stub for Linux and Windows |
| `assets/icon.svg`, `assets/icon.png`, `assets/icon.icns` | App icon: vector source, 512 px PNG, and macOS icon bundle |
| `icon_data.blood` | Embedded `assets/icon.png` bytes for the macOS Dock icon |
| `galaxy_data.blood` | Embedded `assets/galaxy.png` bytes |
| `ffi/theme_mac.m` | AppKit probe for the macOS system appearance and Dock icon setter |
| `ffi/theme_linux.c`, `ffi/theme_windows.c` | Dark-theme and icon stubs for other targets |
| `docs/performance.md` | Measurements, roofline bounds, and the speedup proof |
| `sim_tests.blood` | Tests for the simulation, colors, history, and shared snapshots |
| `render_tests.blood` | Test for the camera uniforms |
| `sprite_tests.blood` | Tests for sprite decode, sampling, kernels, and embedded data equality |
| `raster_tests.blood` | Tests for the rasterizer, dense tone mapping, and bucket equality |
| `gpu_tests.blood` | Tests for GPU sprite filtering, matrix flattening, and metadata packing |
| `theme_tests.blood` | Tests for the light and dark palettes, theme probe, and embedded app icon |
| `app_tests.blood` | Tests for messages, CLI options, pacing, readouts, presets, screenshots, determinism, pointer controls, and headless frames |

## Theme support

- On macOS, `ffi/theme_mac.m` reads `NSApp.effectiveAppearance` and reports dark or light mode.
- The application starts with the system theme. It polls the probe each 30 frames and switches when the system appearance changes.
- The application starts in System theme mode. Pin Dark or Light with the Appearance page selector, the `T` key, `--theme`, or a preset.
- The particle field stays on a black canvas in both themes. The settings window, controls, and overlay use `Palette.dark()` or `Palette.light()`.
- The Linux and Windows files are stubs that report dark mode. They do not read a desktop theme.

## Limits and open work

- Linux and Windows runtime execution is not verified yet. Their stubs compile-check, and the runtime checks are tracked in [#54](https://github.com/Aditeya/bloody-hopalong/issues/54) and [#55](https://github.com/Aditeya/bloody-hopalong/issues/55).
- The macOS Metal path is tested on Apple silicon only. Non-Apple GPU behavior and point-size limits are untested.
- The recorded benchmark numbers come from one shared M1 Pro host. Rerun `./bloody_hopalong --bench` on an idle host; a stalled host prints a warning.
- The benchmark covers the frame pipeline, not the simulation and orbit math. The Rust Criterion suite is not ported.

## Differences from Hopalong Visoxide

- The particle renderer runs on the CPU across worker threads. It does not use wgpu or a WGSL shader.
- Each particle is a 3×3 splat at 720p and a 5×5 splat at 1440p. The kernel weights are integrated from the embedded `galaxy.png` sprite at the original billboard footprint.
- The CPU renderer uses only portable Blood code: `std.tasks` worker chunks and `std.simd` stores, with no architecture-specific intrinsics. It builds for macOS, Linux, and Windows targets.
- The rasterizer accumulates linear light in a u16 fixed-point buffer and applies one tone curve `c / (1 + c)` for each band. The GPU path uses the same curve after linear RGBA16F accumulation.
- The UI uses `pkg/ui` from Blood. The settings window uses custom Hex-style cards and monochrome controls in `hex_ui.blood`; it reuses the `ui.kit` slider math helpers. Layout uses host text metrics so labels match the rendered text.
- The settings window uses a sidebar of pages and a scroll area for each page.
- The criterion benchmark suite is not ported. `--bench` prints percentiles and sweeps instead.

## Tests

```sh
blood test
```

The test suite has 115 tests:

- 36 simulation tests, ported from the Rust unit tests plus snapshot, history, formula, look, hue, determinism, timing, reset, soak, and SeaLook tests
- 1 camera-uniform test
- 8 rasterizer tests, including tone mapping, bucket equality, and particle size scaling
- 6 sprite tests
- 6 GPU glue tests
- 7 theme tests, including theme modes and the embedded app icon data
- 1 benchmark host-reliability test
- 50 application tests, including CLI help/version, version-manifest check, full-frame CPU/GPU parity, pacing, presets, file save/load, screenshots, determinism, look controls, theme modes, orbit status, renderer status, reset, page navigation and pointer controls, and headless Metal frame checks for both themes, the GPU post pass, and adaptive-resolution accumulation

## License

This project uses the MIT License. See [LICENSE](LICENSE) and [NOTICE.md](NOTICE.md).

<div align="center">
<sub>Hopalong Orbits · written in Blood 0.0.19 · MIT License</sub>
</div>
