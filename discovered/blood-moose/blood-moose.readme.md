# Blood Moose

Your folder is the dungeon. Every subfolder is a cave, every file a monster, and the biggest file is the boss. You are
Caramel, a moose.

![Title screen](docs/title.jpg)

A real-time game for Linux, written in [Blood](https://github.com/anomalyco/blood) and drawn on the graphics card with
[raylib](https://www.raylib.com).

![Fighting through a test folder, then the boss](docs/play.webp)

## The dungeon

- Doors carry the names of your subfolders, `..` leads back up, and the path is at the top right
- A file's type picks its monster and its size sets its health: code becomes bugs, archives become slimes
- Fireflies lead the way to the boss, and a small map draws itself as you explore
- Your battery is the torch: at 15% or less it nearly goes out
- Caves you leave stay as they were, blood and all

The game only reads file names and sizes. It never opens, changes or deletes your files; the killing is pretend. Hidden
files and folders are left out.

## Install

For 64-bit Linux with glibc 2.38 or newer (Ubuntu 24.04, Fedora 39, Debian 13), a processor with AVX2 and OpenGL 3.3.
Download the archive from the [latest release](https://github.com/vamsikalagaturu/blood-moose/releases/latest), then:

```sh
tar xzf blood-moose-*-linux-x86_64.tar.gz
cd blood-moose-*-linux-x86_64
./blood_moose ~/some/folder
```

Keep the `fonts` folder beside the program. `--seed N` replays a dungeon and `--battery PERCENT` sets the torch.

## Play

| | |
|---|---|
| Run | move the mouse, or hold the arrow keys, WASD or HJKL |
| Charge | click or Space |
| Heal | walk over hay |
| Start, play again | Enter |
| Quit | Q or Esc |

A charge is your only attack. A red glow means a monster is about to strike, so hit it and get clear.

## Build

```sh
./build.sh         # the game -> ./blood_moose
./build.sh test    # the tests
```

This needs Blood 0.0.24, Clang, CMake, git and the packages listed in `.github/actions/setup/action.yml`. The script
downloads raylib 6.2 and builds it into `thirdparty/`.

| In `src/` | |
|---|---|
| `map`, `cave` | plan a cave for a folder and shape its walls |
| `brawl`, `liquid` | the rules, the fights and the flowing blood |
| `view`, `creatures`, `shapes`, `letters`, `minimap`, `hud` | list what to draw |
| `card`, `shaders`, `ray` | draw it on the graphics card, through raylib |
| `pilot`, `tests` | an autopilot that proves dungeons can be won, and the tests |

## Releasing

Changes reach `main` through pull requests that pass CI. A higher version in `package.blood` is released when it merges.

## License

MIT, see [LICENSE](LICENSE). raylib has the zlib license. The fonts, Inter and Linux Libertine, have the SIL Open Font
License, see [fonts/OFL.txt](fonts/OFL.txt).
