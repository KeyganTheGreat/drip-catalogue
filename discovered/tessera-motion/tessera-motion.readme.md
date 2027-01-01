# Tessera

An animation engine written in [Blood](https://github.com/anomalyco/blood), with an offline editor for 2D and 3D motion design.

[Download Studio](https://github.com/2Leo1/tessera-motion/releases/download/v0.1.0-beta.1/Tessera.html) · [Watch the 55-second reel](https://github.com/2Leo1/tessera-motion/releases/download/v0.1.0-beta.1/Tessera-Signal-garden-1080p60.mp4) · [Editor guide](docs/studio.md) · [По-русски](README.ru.md)

[![Signal garden, a selection of scenes made in Tessera](docs/media/reel.webp)](examples/film/signal-garden.tessera)

Every shot in *Signal garden* is editable. Open **Scenes → Play the sample film**, pause with **Space** and drag the playhead through a transition. The [project](examples/film/signal-garden.tessera) includes the layers, timing and recorded gestures.

## Get started

Download [Tessera.html](https://github.com/2Leo1/tessera-motion/releases/download/v0.1.0-beta.1/Tessera.html) and open it in a recent desktop browser. It includes the editor, rendering engine and 17 example scenes. It works offline without an account, local server or package manager.

For a separate window, the command-line renderer and the C and Python interfaces, extract the package for your system.

| Package | Launch | Requirements |
| --- | --- | --- |
| [Windows x64](https://github.com/2Leo1/tessera-motion/releases/download/v0.1.0-beta.1/Tessera-0.1.0-windows-x86_64.zip) | `TesseraStudio.exe` | [WebView2](desktop/windows/README.md) |
| [macOS Apple silicon](https://github.com/2Leo1/tessera-motion/releases/download/v0.1.0-beta.1/Tessera-0.1.0-macos-arm64.tar.gz) | `Tessera Studio.app` | [macOS 15+](desktop/macos/README.md) |
| [Linux x64](https://github.com/2Leo1/tessera-motion/releases/download/v0.1.0-beta.1/Tessera-0.1.0-linux-x86_64.tar.gz) · [ARM64](https://github.com/2Leo1/tessera-motion/releases/download/v0.1.0-beta.1/Tessera-0.1.0-linux-arm64.tar.gz) | `./tessera-studio` | [GTK 3 and WebKitGTK 4.1](desktop/linux/README.md) |
| [Portable editor, projects and guides](https://github.com/2Leo1/tessera-motion/releases/download/v0.1.0-beta.1/Tessera-0.1.0-Portable.zip) | `Tessera.html` | Browser with WebGL 2 for all effects |

These are beta builds. The Mac app is ad hoc signed and unnotarized. Windows builds have no publisher certificate. Linux hosts with restricted WebKit sandbox support offer a browser launch. Every package includes the offline HTML file. See [platform details](docs/platforms.md) for native CPU requirements.

## Try it on a scene

![Nocturne open in Studio, showing the drawing controls and keyframe timeline](docs/media/studio-en.jpg)

- **Draw a blink.** Open *Nocturne* and double-click a line. Duplicate a drawing, pull a stroke and scrub between the two poses. [How strokes match](docs/sketch.md)
- **Paint timing.** Press **W** and draw across a field of objects. Their reactions follow the order and rhythm of your stroke. [Time brush](docs/time-brush.md)
- **Make a moving sculpture.** Press **D** and draw the profile of a vase or the path of a tube. Export the mesh as OBJ. [Drawing in 3D](docs/drawing.md)
- **Make layers interact.** Move a brush through particles to part them or reveal a second surface in its wake. [Contact trails](docs/contact.md)
- **Cut to sound.** Load a local track, mark cues or drive animation with frequency bands. Keep the original file to reconnect it later. [Sound](docs/sound.md) · [Montage](docs/montage.md)

Save an editable `.tessera` project or export PNG, a frame sequence, GIF, MP4, WebM or a self-contained HTML player. Video and audio encoders depend on the browser. The [FFmpeg exporter](docs/film.md) also supports ProRes and lossless FFV1.

## Use the engine

The [Blood core](engine/) samples motion and geometry at a requested time. It compiles to native code and WebAssembly. Studio uses JavaScript for editing and browser APIs, with WebGL 2 for GPU drawing. The CPU renderer works without a window. Browser fonts, custom [GLSL](docs/shaders.md) and some effects require Studio.

[Blood examples](examples/blood/) · [Browser SDK](docs/engine.md) · [Developer Kit](https://github.com/2Leo1/tessera-motion/releases/download/v0.1.0-beta.1/Tessera-Developer-Kit.zip) · [C and C++](docs/abi.md) · [Python](docs/python.md)

From the extracted `Tessera` directory, render a still at exactly two seconds. Use `.\tessera.exe` on Windows.

```sh
./tessera frame examples/02-china-blue.tessera still.png --time 2
```

Or put this script in the package's `native` folder and run it with 64-bit Python 3.10 or later. Open `pulse.tessera` in Studio to edit the result.

```python
from tessera import Scene

scene = Scene(960, 540, duration=4, fps=30)
ring = scene.add("rect", layout="ring", radius=175, count=144, size=3, sy=18, fan=1)
ring.sweep("twist", 0, 4, 0, 3)
scene.save("pulse.tessera")
with scene.render() as film:
    film.save("still.png", seconds=1.5)
```

## Build and test

See [build instructions](docs/build.md) for Blood 0.0.26, Python, Clang and WebAssembly setup. The [performance guide](docs/performance.md) explains how to measure your own machine.

```sh
python3 tools/build.py --native
python3 tools/verify.py --all --long --keep-going
```

[Report a bug](https://github.com/2Leo1/tessera-motion/issues/new) with your OS, Studio or CLI version, renderer, reproduction steps and a small example you can share.

## License

Tessera is licensed under the [MIT License](LICENSE). Copyright © 2026 2Leo1.
