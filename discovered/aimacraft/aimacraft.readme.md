# AimaCraft

A native CAD program for Windows, written in [Blood](https://github.com/anomalyco/blood): sketch, extrude, cut and measure parts in a window laid out like other parametric CAD programs.

![A flange in AimaCraft](docs/aimacraft.png)

**Download:** the zip under [Releases](https://github.com/Joey2312/AimaCraft/releases). Unpack it and start `AimaCraft.exe`; keep `icons/` beside it. The program is not signed, so Windows may warn about it. If Windows says `VCRUNTIME140.dll` is missing, install the Microsoft Visual C++ Redistributable (x64).

**State:** models single parts. Sketch on planes and faces (lines, rectangles, circles, arcs, polygons, slots, ellipses, splines) with relations, dimensions, patterns and contour tint; Extrude and Cut (draft, second direction, thin, up to next or surface), Revolve, Hole, Fillet, Chamfer, Shell, linear and circular patterns, Mirror, reference planes; dragging end faces, mouse gestures, rollback bar, colours and transparency, mass and section properties, measure, section view, undo, autosave with recovery; `.bcpart` files, STEP import (parts and assemblies) and export, STL export, DXF import. Try `examples/bracket.bcpart`, or start `AimaCraft.exe FILE.step`. F1 lists the keyboard shortcuts.

**Not yet:** assemblies, drawings, sweep, loft, draft as a feature, modelled threads. Greyed commands are not built.

**Known limits:** curved faces are meshes of flat strips (a circle has 48 sides, or more when large, so round volumes read up to 0.4 % low, and curved faces of exported STEP files are strips; a STEP file that was opened and not changed is exported exactly as it came); an imported assembly becomes one part with several bodies; surfaces without a volume are not imported; fillets work on straight edges only, without smooth ball corners; the shell can cut into a taller wall beside an opened step face, and refuses many parts with a round in an inner corner ("too large").

## Pictures

| Section view | A selected face, its depth and the arrow to drag it |
|---|---|
| ![Flange cut open on the Right Plane](docs/section.png) | ![Front face of the flange selected](docs/drag-edit.png) |

## Speed

Measured with version 0.0.1 on a laptop with an AMD Ryzen 7 7435HS, 24 GB of memory and Windows 11. The part is `examples/plate-100-holes.bcpart`: a plate with 100 holes, each with 48 sides.

| What | Time |
|---|---|
| Start until the window is there, with or without a part | about 0.3 s (1.5 s the first time) |
| Rebuild the whole part | about 0.08 s |
| Draw one 1500 x 775 picture of it, on the processor | about 11 ms |
| Find what is under the pointer | under 1 ms |
| Write it as STEP (6.4 MB) | about 0.11 s |
| Read that STEP file | about 0.75 s |

The program file is 4.7 MB, and the program uses about 160 MB of memory with the part open.

![Rebuild Times of the plate with 100 holes: 0.0761 seconds](docs/performance.png)

Evaluate > Rebuild Times shows the rebuild time of your own part. To repeat the other times except the start: `./build.sh test --engine native --release -k perf --show-output`. They have not been compared with other CAD programs.

## Build

| Command (Git Bash) | Does |
|---|---|
| `./build.sh run` | quick build, then start |
| `./build.sh` | optimised `AimaCraft.exe` (keep `icons/` beside it) |
| `./build.sh check` | type check |
| `./build.sh test --engine native` | all tests |

How it is organised and how to add a command, tab or icon: [docs/ARCHITECTURE.md](docs/ARCHITECTURE.md).

## Tools

`.toolchain/` holds pinned copies and is not in version control. To recreate it:
- `.toolchain/blood`: `blood-0.0.28-windows-x86_64.zip` from the Blood releases, unpacked.
- `.toolchain/llvm`: `bin/clang.exe`, `bin/lld-link.exe`, `bin/llvm-lib.exe`, `bin/llvm-ar.exe` and `lib/clang` from the LLVM 23.1.7 `x86_64-pc-windows-msvc` archive.
- Visual Studio Build Tools (C++ workload) and a Windows SDK must be installed.

Blood is pre-alpha and changes without backward compatibility, so update it on purpose, not automatically.

## Licence

AimaCraft is under either the [MIT licence](LICENSE-MIT) or the [Apache License 2.0](LICENSE-APACHE), as you prefer. Work you send in for inclusion is under both, without further terms.

Keep `THIRD-PARTY-NOTICES.md` with every copy of the program you give away: the licences of Blood and its parts require it.
AimaCraft is an independent program, not affiliated with, sponsored by or endorsed by any other CAD vendor. Names, artwork and sources: [CONTRIBUTING.md](CONTRIBUTING.md).
