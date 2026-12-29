<p align="center">
  <img src="docs/banner.svg" alt="BLOOD // STUDIO [1966] — Written in Blood" width="100%" />
</p>

```diff
- ╔════════════════════════════════════════════════════════════════════════════════════════════════════╗
- ║   ██████╗ ██╗      ██████╗  ██████╗ ██████╗         ███████╗████████╗██╗   ██╗██████╗ ██╗ ██████╗  ║
- ║   ██╔══██╗██║     ██╔═══██╗██╔═══██╗██╔══██╗        ██╔════╝╚══██╔══╝██║   ██║██╔══██╗██║██╔═══██╗ ║
- ║   ██████╔╝██║     ██║   ██║██║   ██║██║  ██║  ██╗   ███████╗   ██║   ██║   ██║██║  ██║██║██║   ██║ ║
- ║   ██╔══██╗██║     ██║   ██║██║   ██║██║  ██║ ╚═╝    ╚════██║   ██║   ██║   ██║██║  ██║██║██║   ██║ ║
- ║   ██████╔╝███████╗╚██████╔╝╚██████╔╝██████╔╝  ██╗   ███████║   ██║   ╚██████╔╝██████╔╝██║╚██████╔╝ ║
- ║   ╚═════╝ ╚══════╝ ╚═════╝  ╚═════╝ ╚═════╝  ╚═╝    ╚══════╝   ╚═╝    ╚═════╝ ╚═════╝ ╚═╝ ╚═════╝  ║
- ║                                                                                                    ║
- ║     YOKOTA AIR BASE [1966]   //   WRITTEN IN BLOOD v0.0.25   //   D3D12 + DXR 1.1   //   67 FPS    ║
- ╚════════════════════════════════════════════════════════════════════════════════════════════════════╝
```

<p align="center">
  <img src="https://img.shields.io/badge/LANGUAGE-BLOOD%20v0.0.25-c8102e?style=for-the-badge&labelColor=0a0609" alt="Blood v0.0.25"/>
  <img src="https://img.shields.io/badge/GPU-D3D12%20%2B%20DXR%201.1%20SM6.6-e61638?style=for-the-badge&labelColor=0a0609" alt="D3D12 DXR 1.1"/>
  <img src="https://img.shields.io/badge/SPEED-5.09×%20BLENDER%20CYCLES-ff294b?style=for-the-badge&labelColor=0a0609" alt="5.09x Faster than Blender Cycles"/>
  <img src="https://img.shields.io/badge/TESTS-169%2F169%20NATIVE-16a34a?style=for-the-badge&labelColor=0a0609" alt="169/169 Native Tests"/>
  <img src="https://img.shields.io/badge/LICENSE-MIT-8b0a20?style=for-the-badge&labelColor=0a0609" alt="MIT License"/>
</p>

**Blood Studio (`blood_gpu.exe`)** is a native Windows **Direct3D 12 + DXR 1.1** 3D modeler, cinema path tracer, Third-Space mixed-media engine, 8-era retro hardware renderer, and 32-bit pixel-art workstation written in **[Blood](https://blood-lang.org/) (`v0.0.25`)** + HLSL Shader Model 6.6 + a minimal zero-dependency C11 D3D12 host.

No Electron. No Python runtime in the render loop. Bare-metal GPU raytracing, live video-mapped surfaces casting global illumination, non-Euclidean portals between vintage console worlds, and a crisp 4K Yokota Lab workstation.

---

## Gallery — Rendered Live in `blood_gpu.exe`

| 4K `2×` Yokota Lab Workstation (`BLOOD // STUDIO [1966]`) | `NIGHT VISION / BLOOD LINEART` + `SUNLIGHT [FATAL]` |
| :---: | :---: |
| ![4K Yokota UI](docs/media/preview_4k_ui.jpg) | ![Blood Lineart Fatal](docs/media/preview_lineart_fatal.jpg) |
| **Yokota CRT Cathedral** *(38 stacked 3D CRTs + live video + PS1 portal)* | **Yokota Blood Monitor Shrine** *(live animated video CRT substrate + GI)* |
| ![Yokota CRT Cathedral](docs/media/preview_crt_cathedral.jpg) | ![Yokota Blood Shrine](docs/media/preview_blood_shrine.jpg) |
| **Obsidian Crimson Torii Corridor** *(wet reflections + Game Boy DMG portal)* | **M3.5 Cinema OpenPBR Atelier** *(16 spp DXR + AgX + SVGF)* |
| ![Obsidian Crimson Torii](docs/media/preview_crimson_torii.jpg) | ![M3.5 Atelier](docs/media/preview_atelier_16spp.jpg) |

---

## RTX 5090 Benchmark — Blood Studio M3.5 vs. Blender 5.1.2 Cycles (OptiX)

Head-to-head on the exact same `22,520`-triangle `.glb` scene (`1920×1080`, `24 fps`, `120` frames / `5.0 s`, `6` bounces, dynamic dolly + moving emissive hero, NVENC MP4 output):

```diff
- Blood Studio M3.5 (4 spp DXR + SVGF)    ██████████                              10.34 s  (14.9 ms/f · 67 FPS)  [ 5.09× FASTER ]
  Blender 5.1.2 Cycles OptiX (4 spp)      ██████████████████████████████████████████████████  52.68 s

- Blood Studio M3.5 (16 spp DXR + SVGF)   ████████████                            13.21 s  (50.2 ms/f · 20 FPS)  [ 4.96× FASTER ]
  Blender 5.1.2 Cycles OptiX (16 spp)     ██████████████████████████████████████████████████████████████  65.46 s
```

| Metric | Blood Studio M3.5 (`blood_gpu.exe`) | Blender 5.1.2 Cycles (OptiX) | Delta |
| :--- | :---: | :---: | :---: |
| **120-frame 1080p clip @ `4 spp`** | **`10.34 s`** (`14.93 ms/f` GPU = **`67 FPS`**) | `52.68 s` | **`5.09×` faster** |
| **120-frame 1080p clip @ `16 spp`** | **`13.21 s`** (`50.2 ms/f` GPU) | `65.46 s` | **`4.96×` faster** |
| **SVGF Temporal Denoiser Gain** | **`40.52 dB` PSNR** (`+10.64 dB` over raw) | OpenImageDenoise | Variance-clamped real-time |
| **D3D12 Validation Errors** | **`0`** | — | Clean InfoQueue gate |

---

## Core Architecture

```diff
- ┌────────────────────────────────────────────────────────────────────────────────────────┐
- │  BLOOD v0.0.25  (SceneDoc · BMesh · SDF · QEM · glTF 2.0 · Portals · Yokota UI)       │
- └──────────────────────────────┬─────────────────────────────────────────────────────────┘
                                 ▼  frozen C11 ABI (4096-slot bindless descriptor heap)
  ┌────────────────────────────────────────────────────────────────────────────────────────┐
  │  DIRECT3D 12 + DXR 1.1  (SM 6.6 · Hardware-Opaque BLAS/TLAS · Zero-Copy Swapchain)     │
  │                                                                                        │
  │   [0] CS_StudioGBuffer ─► [4] CS_Lineart ─► [1] CS_StudioTrace (OpenPBR GGX VNDF)      │
  │                                                   │                                    │
  │   [7] CS_StudioUi (32-bit Pixel Atlas) ◄─ [6] CS_StudioPost (AgX + 8 Retro Eras + CRT) │
  │                    ▲                              ▲                                    │
  │                    └── [5] CS_Halation ◄── [2/3] CS_SvgfReproject + 3× Atrous          │
  └────────────────────────────────────────────────────────────────────────────────────────┘
```

### What's Inside
- **M1 — CLI-First Procedural 3D Modeler:** Transactional `SceneDoc` with undo/redo op log, BMesh primitives (`box`, `uv_sphere`, `torus`, `cylinder`, `cone`, `plane`, `annulus`, `portal_frame`), modifiers (`subdiv`, `bevel`, `boolean`, `array`, `mirror`, `displace`), SDF surface nets, QEM decimation, silhouette relief, and full binary `.glb` import/export.
- **M2 — Third-Space Mixed-Media & Timepiece (8 Hardware Eras):**
  - **Living Video Textures:** Decode `.mp4` streams directly into bindless GPU slots with `substrate_mode: "crt"` and `emissive_gi_gain`, so video screens cast real raytraced light and reflections.
  - **Non-Euclidean Portals:** Fly seamlessly through 3D portal frames between independent worlds, each with its own lighting and console era pipeline.
  - **8 Composable Eras:** `Pathtrace` · `Ps1Gte` (vertex snap + affine texture warp + 15-bit dither) · `SaturnVdp1` (quad distortion) · `N64Rdp` (3-point bilerp + VI blur) · `DreamcastPvr2` · `Ps2Gs` · `SnesPpu` · `GbDmg` (4-shade olive phosphor) — plus toggleable **NTSC composite + CRT shadow-mask/scanline** post-processing.
- **M3 / M3.5 — Cinema PBR & Production Pipes:** Hardware-opaque `FORCE_OPAQUE` DXR traversal, world-bitmask `InstanceMask`, OpenPBR dielectric/conductor GGX VNDF, weighted-reservoir 1-light + stochastic 1-emitter Veach MIS, Russian Roulette, Troy Sobotka AgX tonemapping, variance-clamped SVGF, DLSS 5 / ControlNet AOV pack export, and direct H.264/HEVC/AV1 NVENC piping.
- **M4 — `BLOOD // STUDIO [1966]` Native Win32/D3D12 Workstation:** Zero-copy live DXR viewport, `512×512` 32-bit pixel-art atlas (`96`-glyph bitmap font, slashed wordmark, 8 console sprites, animated `HEMO` vial), automatic `2×` integer 4K HiDPI scaling (`]`/`[`/`0` live scale toggle), interactive X-Sheet portal-dolly timeline, `NIGHT VISION` 7-AOV switcher, `SUNLIGHT [FATAL]` warning badge, and 1-click **`BLEED`** (`.mp4`) & **`DRAIN`** (`.glb`) export.

---

## Quick Start (Windows 11 + DirectX 12 DXR 1.1 GPU)

### Prerequisites
- **[Blood compiler](https://blood-lang.org/)** (`blood` on `PATH`, tested with `v0.0.25`)
- **LLVM `clang.exe`** (set `$env:BLOOD_CC` to `clang.exe`)
- **Windows SDK `dxc.exe`** (for Shader Model 6.6 DXIL compilation)
- **FFmpeg with NVENC** (optional, required for direct `.mp4` `BLEED` / `--video` encoding and live video textures)

### Build & Test
```powershell
$env:BLOOD_CC = "$env:LOCALAPPDATA\Programs\LLVM\LLVM\bin\clang.exe"

blood test                              # 169/169 native unit & contract tests
blood lint                              # 0 lint findings
blood build --release -o blood_gpu.exe  # Native Win32/D3D12 executable
```

### Launch the Live Yokota Workstation
```powershell
# 4K / HiDPI (auto 2x crisp integer pixel-art UI over native 3D DXR)
.\blood_gpu.exe --studio-ui recipes\third_space_portal_era_demo.json --width 3200 --height 1800 --spp 2

# Standard 1600x900 (1x pixel-art UI)
.\blood_gpu.exe --studio-ui recipes\retro_portal_native.json --width 1600 --height 900 --spp 2
```

### Render a Headless 1080p Cinema Clip Straight to NVENC MP4
```powershell
$env:BLOOD_STUDIO_RELEASE_GPU = "1"
.\blood_gpu.exe --studio-render recipes\retro_portal_native.json `
  --width 1920 --height 1080 --frames 96 --spp 4 --svgf --halation 0.62 `
  --camera-dive 6.8 --video out_corridor.mp4
```

### Interactive Workstation Controls
| Input | Action |
| :--- | :--- |
| `LMB Drag` / `LMB Click` | Orbit camera / Exact GPU Object-ID pick |
| `RMB + WASDQE` (`Shift` fast) | Free-fly camera (crosses live Third-Space portals!) |
| `MMB` / `Shift + LMB` / `Scroll` | Pan / Smooth dolly |
| `1`–`7` | Switch `NIGHT VISION` AOV (`BTY`, `DEP`, `NRM`, `LNE`, `OBJ`, `WLD`, `ALB`) |
| `Space` / `R` / `C` / `T` / `N` | Play timeline / Reset camera / Toggle `COAGULATE` (SVGF) / `AGX` vs `ACES` / Spawn primitive |
| `]` / `[` / `0` | Live integer UI scale up / down / auto (`1×`, `2×`, `3×`) |
| `Ctrl+Z` / `Ctrl+Y` / `Ctrl+S` | `RESURRECT` Undo / Redo / Save `.studio.json` |

---

```diff
- // WRITTEN IN BLOOD. COMPILED TO BARE METAL. LET IT BLEED. //
```
