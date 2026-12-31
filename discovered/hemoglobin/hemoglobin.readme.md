# Hemoglobin

A game engine written in [Blood](https://github.com/anomalyco/blood).

**Want to try it? Start with [Try it](docs/try-it.md).**

**Status: very early.** Today it loads OBJ and glTF models and shows a raft floating on
the sea under a cloudy evening sky, with physically based shading, soft sun
shadows and spray where waves hit the raft. You can walk on it, jump off, swim
and climb back, collect drifting debris, build onto the raft, and watch crates
float. It is drawn with DirectX 12 and written entirely in Blood without any C
code. There is a first editor with its own script editor. Small games can be
made from scene files and scripts, with spawning, triggers, buttons, pause
menus with volume settings, levels and save games, point and spot lights and own sounds, and exported as a folder that
starts on its own. A game can live in a project folder of its own, with its own
scripts. Files can be deleted, duplicated and renamed in the Content Browser. Scripts
read keys and named actions, send each other messages and push
rigid boxes that tip and tumble (see [physics](docs/physics.md)). There are first and third person controllers, walkable
ramps, pictures with tiling, glow and opacity on models, and the editor shows
what a played game prints. Play has a debug overlay, collider drawing and single
stepping (see [debugging](docs/debugging.md)). Scenes can hold particle effects and set their fog and
light. Animated glTF characters move in games, and nodes can be saved as
linked prefabs, scripts can draw 2D games and custom UI on a canvas, and glTF
material maps are shown. Spheres, cylinders, capsules, cones and planes are
built in, and balls roll. There is far to go: physics knows only boxes and balls, there are
no 2D scenes or 2D editor view and no co-op in a game, nobody has yet made a
game with it by hand, and mouse look has not been tried with a real
mouse. The walking raft demo is still written out in `src/core/main.blood` and `src/demo/demo.blood`.

## Build

Requirements on Windows 10 or 11 (x64):

- Blood 0.0.28
- LLVM / Clang
- Visual Studio Build Tools with the C++ workload and the Windows SDK

```sh
blood test
blood build hemoglobin.main -o hemoglobin.exe
./hemoglobin.exe          # the raft demo
./hemoglobin.exe editor   # the editor
```

The program opens no console window. To read what a mode such as `net-host` prints,
redirect or pipe its output: `./hemoglobin.exe net-host 7777 | cat`. The commands
here are written for a Unix-like shell such as Git Bash; in a Command Prompt use
`hemoglobin.exe ... 2>&1 | more`, in PowerShell write `.\hemoglobin.exe` and
`.\run-editor.bat`.

The linker prints a warning about `xinput.lib`; it is harmless. The build fails
while `hemoglobin.exe` is still running, so close the demo, the editor and games
started from it first.

The executable looks for the `assets` folder next to itself, so keep both
together when you copy it. On a machine without development tools it also needs
the Microsoft Visual C++ Redistributable (x64).

## Your own game

```sh
./hemoglobin.exe new D:/games/mygame "My Game"
./hemoglobin.exe editor D:/games/mygame
./hemoglobin.exe play D:/games/mygame
./hemoglobin.exe export D:/games/mygame <new folder>
./hemoglobin.exe sdk <folder>   # the engine as a folder of its own
```

`new` writes a small third person starter with a player, a camera and something
to pick up.
The project keeps its own scenes, assets and scripts; its scripts are built
together with the engine sources into `.build/play.exe` inside it, so the build
tools above are needed. In the editor, **File > New Project** and **Open
Project** take a typed path or one picked with **Browse**, **Recent Projects**
opens an earlier one, and **Project Settings** sets the title, window, start
scene and input actions. See the [tutorial](docs/tutorial.md).

`sdk` writes the program, the engine sources, the scripts, sample assets and
guides into one folder that works without the repository; Blood, Clang and the
Windows build tools are still needed to build a project's scripts, see
[installing](docs/install.md).

## Sample games

They are made only of a scene and scripts. In `collect` you walk on the raft and
collect three drifting barrels. In `dodge` you walk to the green block while
rocks fall, with a limited number of lives. `menu` is `collect` behind a title
screen made by a script. `flow_level1` has two levels: walk over the coins and
through the door; the score is kept and saved. `raft_survival` is a small
survival round on the raft: catch drifting food and wood and build a deck, a mast
and a sail before the food runs out. `animated_walker` shows an animated figure.
`crates` pushes boxes onto a pad and works a switch, `campfire` shows particles
and an environment node, `colored_demo` a model with vertex colours. `fps_arena`
is a first person shooting range and `adventure` a third person level with keys
and a door. `materials` shows pictures on models and `slopes` ramps and turned
colliders. `tumble` drops boxes that turn and tip, `memory` is a card game drawn
entirely on the 2D canvas and played with the mouse, and `bumps` shows the
material maps of a glTF model, `cutout` cut-out pictures and lamp light. In
`marbles` you kick a ball down a ramp into crates, and `lamp` shows scripts that
change lamps, move nodes and draw parts of pictures. `platformer` is a small 3D platformer: jumps, a
moving platform, a patrolling guard, a hunter that chases what it sees, spikes,
coins, a checkpoint, lives and a finish screen with time and coins.

```sh
./hemoglobin.exe play assets/collect.scene.json
./hemoglobin.exe play assets/dodge.scene.json
./hemoglobin.exe play assets/menu.scene.json
./hemoglobin.exe play assets/flow_level1.scene.json
./hemoglobin.exe play assets/raft_survival.scene.json
./hemoglobin.exe play assets/animated_walker.scene.json
./hemoglobin.exe play assets/crates.scene.json
./hemoglobin.exe play assets/campfire.scene.json
./hemoglobin.exe play assets/colored_demo.scene.json
./hemoglobin.exe play assets/fps_arena.scene.json
./hemoglobin.exe play assets/adventure.scene.json
./hemoglobin.exe play assets/materials.scene.json
./hemoglobin.exe play assets/slopes.scene.json
./hemoglobin.exe play assets/tumble.scene.json
./hemoglobin.exe play assets/platformer.scene.json
./hemoglobin.exe play assets/memory.scene.json
./hemoglobin.exe play assets/bumps.scene.json
./hemoglobin.exe play assets/cutout.scene.json
./hemoglobin.exe play assets/marbles.scene.json
./hemoglobin.exe play assets/lamp.scene.json
```

`W` `A` `S` `D` walk, `Space` jumps, dragging with the left mouse button turns,
`Esc` opens the pause menu, whose **Settings** page sets music and sound volume.

## A first scene

The [tutorial](docs/tutorial.md) builds a small game step by step; the
[reference](docs/reference.md) lists nodes, script calls, shortcuts and command
line arguments. The short version:

1. Build, then start the editor with `run-editor.bat` or
   `./hemoglobin.exe editor`.
2. Press `Ctrl+N` for a new scene. It holds a camera, a sun and water.
3. Drag `barrel.obj` from the **Content Browser** into the viewport, or double
   click it. Move the barrel with the arrows.
4. To make it solid: with the model selected choose **Add > Collider**; the box
   is fitted to the model and belongs to it.
5. To give it a script: select the barrel, press **Attach Script** at the top
   of **Details** and pick one. The script moves its parent. Set its values in
   **Details**.
6. Press `Ctrl+Shift+S`, type a name and press `Enter`.
7. Press **Play** (`F5`). **Stop** (`Shift+F5`) in the editor, or `Esc` and
   **Quit** in the game, ends it.

For a character to walk around, choose **Add > Floor** (a wooden platform with
its collider), then **Add > Player** and press Play. **Add > Wall** and
**Add > Ramp** bring their colliders along, and so do **Add > Cube**, **Sphere**,
**Cylinder**, **Capsule**, **Cone** and **Plane** (see [assets](docs/assets.md)).
Change **Size** under **Mesh** in **Details** to fit; the
colliders directly below a model grow with it. The camera follows the
player; `W` `A` `S` `D` walk and `Space` jumps. The scripts `FollowCamera`,
`Mover`, `Door` and `LevelInfo` give a third person camera, moving platforms,
doors and level settings, see [scripting](docs/scripting.md). `FirstPerson`,
`FirstPersonEye` and `ThirdPerson` give mouse-look controllers, see the
[reference](docs/reference.md).

The **Material** group in **Details** puts a picture from `assets` on a model,
see [assets](docs/assets.md).

Outside the editor a scene runs with
`./hemoglobin.exe play assets/name.scene.json`. To pass a game on, export it:

```sh
./hemoglobin.exe export assets/name.scene.json <new folder> "My Game"
```

**File > Export Game** in the editor does the same for the open scene (in a
project, for its start scene) and writes to `export/<scene name>` next to the
program, or in a project to `export/<project name>` inside it. The game starts by
double click. Export copies the Visual C++ runtime library next to the game, see
[exporting](docs/export.md).

To write a script of your own, choose **Script > New Script**, edit it in its
tab, **Build Scripts** (`F7`) and press Play; see
[scripts in the editor](docs/editor-scripts.md) and
[scripting](docs/scripting.md). This needs the build tools listed above.

**Add > Light** places a point or spot light (both cast shadows), see [lighting](docs/lighting.md).
For your own sounds and music, placed sounds and volume settings see
[sounds](docs/audio.md).
**Add > Particles** and **Add > Environment** are described in
[particles and environment](docs/particles.md).

## Debugging a game

In a game that is not exported, `F3` shows frame time, player state, variables
and the last problems, `F4` draws the colliders, `F6` freezes and `F8` runs one
tick. In the editor, **Play From Here** (right click in the viewport) and
**Play > Play From Camera** start the player at that place. Scripts can address
nodes by group and use one-shot particle bursts and camera shake, see
[scripting](docs/scripting.md).

`F5` while the game started from the editor is running restarts it, rebuilding
first if scripts changed. A game that is not exported reloads its scene file when
it is saved and keeps the player where it is; `F9` forces it (see
[debugging](docs/debugging.md#reloading-the-scene)).

## Editor

Start it with `run-editor.bat` or `hemoglobin.exe editor [windowed] [maximized]
[1080p] [low|medium|high] [assets/name.scene.json]`. It starts maximised, can be
resized like any window, follows the display scaling (the settings menu can set
another UI scale), and the borders between the panels can be dragged.

- **Menu bar and toolbar**: the menus; below them one row with the scene tab,
  save, undo, redo, **Add**, move, rotate and scale, a snap switch and step for
  each, **Play** and settings. Moving snaps to 0.5 m from the start. Long menus such as
  **Add** and **Attach Script** are searched by typing; `Enter` takes the first
  match.
- **Viewport**: move, rotate and scale gizmo, orange outline around selected
  models and a pale one around the model under the mouse, view menu (top, front,
  side), ground grid, axis indicator. Camera, sun, script and empty nodes show as
  round badges; the camera frustum and sun direction appear when selected. A
  right click without dragging opens a menu. With several nodes selected the
  gizmo moves, rotates and scales them together as one undo step.
- **Outliner**: the scene tree with search, an eye per node that hides it in the
  viewport (not saved, not used by Play), renaming (`F2`), drag and drop onto
  another parent and a context menu. `Ctrl+F` goes to the search field.
- **Details**: the values of the selected node, with number fields that drag or take typed input, a colour picker
  and azimuth and elevation sliders for the sun. With several nodes of one kind
  selected, position, size, finish, light and collider values apply to all of
  them; rotation does not. **Groups** at the bottom takes comma separated names.
- **Content Browser** with a folder tree (wide windows), thumbnails, search and
  filter, and the **Output Log**. The `scripts` folder lists the scripts; a
  double click opens one. While a game runs, the log shows what it prints,
  including `ctx.log`, missing names and the last lines of a crash.
- **Prefabs**: **Save as Prefab** (context menu or Edit menu) writes a node and
  its children to `assets/prefabs`; drag it into the viewport to place an
  instance, which follows the file when its scene is loaded. **Details** offers
  **Unlink** and **Apply to Prefab**.
- **Colliders** of the selection are drawn, with face handles that change their
  size. **View > Show All Colliders** draws every one. Point and spot lights have
  handles for their range and cone.
- **Script editor**: tabs over the viewport with syntax colouring, undo,
  find and replace, go to line, completion, `Ctrl+S` and jumping to build errors; **Open externally** uses Notepad or the
  program named by `HEMOGLOBIN_EDITOR`.
- `F1` lists all shortcuts.

It opens `assets/main.scene.json` if there is one, else the demo scene;
`Ctrl+O` lists the others. The first save of the demo or a new scene asks for a
name, `main` by default. Play saves such a scene without asking, to the first
free one of `main`, `main2`, ... A dialog asks before unsaved changes are given
up, another file is overwritten, more than one node is deleted or the window is
closed with unsaved changes. Undoing back to the saved state counts as saved.

While there are unsaved changes a copy is kept in `assets/unsaved.scene.json`, at
most a second old, so it survives a crash or a graphics error. At the next start
it is renamed to `recovered.scene.json` and listed in the Content Browser.
Files dragged from Explorer into the window are copied into `assets`, with the
materials, pictures and buffers a model names when they lie next to it.
Refresh in the Content Browser also reads changed models again. Text fields have
a caret, selection, the clipboard and `Tab` to the next field.

| Input in the viewport | Action |
| --- | --- |
| left click / drag | select / select with a box, `Shift` or `Ctrl` adds |
| `Alt` + drag a move handle | copy and move |
| drag the middle move handle with surface snapping on | rest the selection on the surface under the mouse |
| drag a picture onto a model | set its material picture |
| arrows, `PageUp` / `PageDown` | nudge the selection by the move step |
| right drag + `W` `A` `S` `D`, `Space`, `Shift` | fly |
| middle drag or `Alt` + left drag | orbit; with `Shift` pan, with `Ctrl` zoom |
| wheel | zoom |
| `F` / `Home` | focus the selection / frame everything |
| `H` / `G` | hide or show the selection / the grid |
| `W` `E` `R` | move, rotate, scale |
| `T` | gizmo along the world or along the node |
| `Ctrl` + left / right, up / down | turn or tilt the selection by the angle step |
| `Ctrl` + `PageUp` / `PageDown` | roll the selection by the angle step |
| `End` | rest everything selected on what is below it |
| `Ctrl+G`, `Ctrl+Shift+G` | group under an empty node, take a group apart |
| `Ctrl+A`, `Esc` | select all, select nothing |
| `Ctrl+C`, `Ctrl+V`, `Ctrl+D` | copy, paste, duplicate (copies of scene nodes) |
| `Ctrl+D` again | the next copy repeats how the last one was moved and turned |
| Add > Wall, Add > Ramp | a slab with its collider, the ramp tilted by 20 degrees |
| `Delete`, `Ctrl+Z`, `Ctrl+Y`, `Ctrl+S`, `Ctrl+O` | delete, undo, redo, save, open |
| `Esc` during a drag | cancel it |

The editor shows every node where it was placed, with waves and clouds standing
still. Floating, scripts and spray only happen in Play. Camera, sun,
script and empty nodes are drawn as badges. While a game started with Play runs,
the viewport is dimmed and says so, and the scene cannot be edited; the game has
its own window.

In Play you fly the camera with the keys of the demo. A camera that a script
moves, itself or through a parent node, is followed instead. Signals that scripts
send are only written to the log. Scripts receive `WASD` as well.

Mouse and keys come from the editor's window messages. This was tested with
posted messages and replays, not with real hardware.

`--replay FILE` drives the editor from a script of mouse and key input instead of
the real devices, see `src/editor/editor_replay.blood`.

## Building blocks not connected yet

Covered by unit tests, but not part of the demo, the editor or Play:

- co-op: replication (`replication*.blood`) runs over UDP only in the headless
  check `net-host` / `net-join`. The demo is single player, and buoyancy and
  building are not replicated
- sprites and tilemaps
- box collision sweeps (the demo only pushes the player out of built walls)
- the error message box and child supervision of `src/core/diagnostics_errors.blood`
- saving and loading a built raft (`src/demo/building_save.blood`)
- frustum culling, levels of detail and batching (`culling*.blood`)

See also [scripting](docs/scripting.md).

## Controls

| Input | Gamepad | Action |
| --- | --- | --- |
| `W` `A` `S` `D` | left stick | walk or swim |
| `Space` | `A` | jump; climb aboard while swimming next to the raft |
| drag with left mouse button, arrow keys | right stick | look around |
| `B` | `X` | build the chosen piece where the green frame is |
| `Q` | `LB` | choose foundation, wall, doorway or railing |
| `X` | `RB` | remove a built piece |
| hold `G` | `RT` | pull the nearest debris towards you |
| `F` | `Y` | switch between walking and free flight |
| `Space` / `Shift` in flight | `A` / `B` | up / down |
| `F3` | `Start` | frame time graph |
| `Esc` | `Back` | quit |

A file `controls.txt` next to the program changes the bindings, see
`src/platform/actions_file.blood` for its format. The gamepad has not been tried with real
hardware.

Aim down at the water next to the raft to see the frame. Debris is picked up
when you are close to it. Rope and nails are crafted from leaves and scrap when
a piece needs them. Floating things do not collide with the player or with each
other, and they do not rest on built foundations.

## Sound, log and automated runs

The demo and Play have sound: the sea, splashes, knocks and a tone for
collecting. It is off with `mute`, with a fixed start view (`view=`), with an
input script, or if the environment variable `HEMOGLOBIN_MUTE` is set.
`volume=N` (0 to 100) sets the volume, 20 by default; `volume=0` runs the sound path
silently. A game can bring its own WAV sounds and music, see
[sounds](docs/audio.md).

The demo and Play write `hemoglobin.log` next to the program and keep the one
before as `hemoglobin.log.previous`. The editor writes its messages to its log
panel and to standard error.

`input=FILE` drives the demo from a script instead of the devices. Each line is
`FROM TO ACTION` in milliseconds, for example `800 1300 ahead`.

`hemoglobin.exe net-host PORT` and, in a second process, `net-join PORT` play a
few seconds over the loopback interface without a window. Both print where the
two players ended up, and the two lines should agree.

## Picture quality

`hemoglobin.exe [1080p] [low|medium|high]`, `medium` is the default.

| | low | medium | high |
| --- | --- | --- | --- |
| Sun shadows | 2 cascades | 4 cascades | 4 cascades, twice the resolution |
| Sky map | 1024 x 384 | 2048 x 768 | 3072 x 1024, more cloud samples |
| Bloom | off | 5 levels | 6 levels |
| Edge smoothing (FXAA) | off | on | on |
| Ambient occlusion | off | off | on |
| Spot light shadows | off | 4 lamps, 512 | 4 lamps, 1024 |
| Point light shadows | off | 2 lamps, 256 per face | 2 lamps, 512 per face |

Measured on an Intel Iris Xe at 1920 x 1080, time the graphics card spends on a
frame: low about 8 ms, medium about 9 to 10 ms, high about 16 ms. Low and medium
hold 60 frames per second there, high does not (about 40). Single runs went up
to twice these times while the machine was busy.

For screenshots, `view=sun`, `view=up` or `view=deck` start with a fixed camera.
When the program ends it prints the average frame time.

The number in the top left corner is the frame rate, amber below 30. It cannot
exceed the refresh rate of the screen. `run-1080p.bat` (or `hemoglobin.exe 1080p`) starts a
borderless 1920 x 1080 picture for measuring.

## Goal

An open engine with the comfort of a node-based editor and its own rendering
techniques, in which you can build 3D, 2D and 2.5D games, including co-op
survival games. See [the roadmap](docs/roadmap.md) and
[the design decisions](docs/decisions.md).

## The renderer

The scene is drawn in linear light into a 16 bit float target, then bloom, ACES
tone mapping and FXAA bring it to the screen.

**Sky.** Air and haze are computed by single scattering, clouds are raymarched.
Neither runs per screen pixel: both go into a map of the upper half of the sky,
a few rows each frame. Three maps take turns, so the screen can fade from one
finished map to the next while the third is drawn. Water and shiny surfaces
reflect the same maps.

**Light.** The sun does not move. Point and spot lamps add to it, also on the
water; up to four spots and two point lamps cast shadows. Its color comes from the atmosphere model, the
light of the sky around it is projected onto spherical harmonics once at start.
Shadows are cascaded maps that follow the camera.

**Water.** A grid moved by six Gerstner waves, with foam on the crests. The same
wave table is evaluated on the processor, so floating things follow the surface.
It reflects the sky, not the objects around it.

**Surfaces.** Wood and painted metal textures are generated when the program
starts and laid onto models from three sides, so models need no texture
coordinates.

## Models

Models are Wavefront OBJ, glTF or GLB files in `assets`. Faces are counter
clockwise seen from the front. What is read of each format and how a model is
drawn is described in [models and textures](docs/assets.md). The models in
`assets` were
made for this project and are CC0.

Blood is pre-alpha and may break between versions, so the version is pinned in
`package.blood`.

## Layout

The engine sources are in `src`, one folder per topic, each test file next to what it tests.

| Folder | Contents |
| --- | --- |
| `src/core` | program start, math, the fixed-step simulation, settings, undo, diagnostics |
| `src/platform` | Windows bindings, window, keyboard, mouse, gamepad, named actions |
| `src/render` | the DirectX 12 renderer: lights, shadows, materials, sky, water, particles, 2D canvas |
| `src/assets` | loading models, glTF, pictures and animations |
| `src/scene` | scene tree, prefabs, projects, the script interface, game export |
| `src/physics` | collision, buoyancy and rigid bodies |
| `src/net` | UDP and replication |
| `src/audio` | sound and music |
| `src/sprites` | 2D sprites and tile maps |
| `src/ui` | the own UI toolkit, text and icons |
| `src/editor` | the editor |
| `src/demo` | the raft demo and running a saved scene |
| `scripts` | example game scripts |
| `tools/scriptgen` | writes `src/scene/script_registry.blood` from `scripts` |
| `tests` | tests of whole sample games |
| `assets`, `docs` | models, sample scenes and documentation |

## License

[MIT](LICENSE)
