# burst

Fast X11 region capture for Linux, written in Blood: press Print, drag a box,
and get a PNG with a dashed border baked in plus a clipboard copy. Press
Shift+Print instead to record that same box as a WebM clip.

![burst overlay on a sample app: the selected region is sharp, the rest is dimmed, a white dashed border with a black edge surrounds the selection, and a crosshair follows the pointer](assets/hero.png)

Screenshots with a region tool should not make you wait. Burst grabs the pointer
about a millisecond after the display connection opens, freezes the screen once,
and then paints the selection from that snapshot only in dirty tiles. It is a
Print-key replacement for `scrot`/`maim`/`slop` on X11 with a Windows Snipping
Tool-style drag box and a Peek-style rectangular recorder for bugs and demos.

## Tech Stack And Why Chosen

| Layer | Choice | Why |
|---|---|---|
| Language | [Blood](https://github.com/anomalyco/blood) (`0.0.23`) | Native binary with direct C FFI, no runtime, no GC; 40 unit tests run with `blood test`. |
| Windowing | Xlib: `X11`, `Xext` (MIT-SHM), `Xinerama`, `Xfixes` | One SHM snapshot and one 24-bit override-redirect overlay need no toolkit; XShape/XFixes are only used to hide the pointer and query input. |
| Compositor | None in-process | Dimming, border, crosshair and tile pushes are hand-written in `frame.blood`, so the drag never waits on a GUI framework. |
| Image output | Blood `image` package (`image.png_encode`) | Straight RGBA to PNG without shelling out. |
| Clips | `ffmpeg` (`x11grab`, `libvpx-vp9`, `gif`) | Battle-tested region capture and VP9; GIF is an optional second pass. |
| Clipboard | `xclip` | Keeps clipboard selection ownership out of the long-lived burst process. |

## Quick Start

Needs Blood `0.0.23`, Clang 16+, and the X11 development libraries
`libX11`, `libXext`, `libXinerama`, `libXfixes`. Runtime needs `xclip` for the
clipboard and `ffmpeg` for clips.

```sh
git clone https://github.com/Kevin-Mok/burst.git
cd burst
blood pkg lock
bash scripts/install.sh
```

`scripts/install.sh` builds `burst.main` and installs `~/.local/bin/burst`
(mode `0755`). It works from any directory, is safe to re-run, and checks that
the installed binary's `--help` exits `0`.

Bind it in your i3 config:

```i3config
bindsym Print --release exec --no-startup-id ~/.local/bin/burst shot
bindsym Shift+Print --release exec --no-startup-id ~/.local/bin/burst clip
```

`--release` runs burst when the key comes up, so the drag does not start while
the modifier is still held.

## shot

```sh
burst shot [--out DIR] [--no-copy] [--plain]
```

Press the key, drag a rectangle, release: the selection is saved as
`screenshot-YYYY-MM-DD_HH:MM:SS.png` and copied to the clipboard as
`image/png`. The default folder is
`$HOME/Pictures/screenshots/desktop/unsorted`; `--out DIR` overrides it and
`--no-copy` skips `xclip`. A rectangle smaller than 4x4 is rejected.

![The saved 940x680 PNG from the hero drag, with the black edge and white dashed border baked into its edges](assets/saved-png.png)

What you drag is what lands in the PNG: the dashed white line and 1px black
edge that surround the selection are baked into the saved image (the crosshair
is preview-only). The saved file matches the preview pixel-for-pixel apart from
the crosshair.

Keys while selecting:

| Input | Action |
|---|---|
| Left drag | Select the rectangle |
| Release | Save when the rectangle is valid |
| Return | Save the current valid rectangle |
| Escape or right click | Cancel, exit 2 |

`burst shot` prints exactly one line on stdout:

```text
✅ saved: /home/you/Pictures/screenshots/desktop/unsorted/screenshot-2026-12-26_17:26:48.png (100x100)
```

`--plain` (or `CLI_PLAIN=1`) writes `saved <path> <w>x<h>` and prefixes stderr
with `ERROR:`/`WARN:` instead of emoji.

How it works:

1. Open the display, pick the Xinerama screen under the pointer, map a 1x1
   InputOnly window, grab pointer and keyboard, and flush. That is the latency
   endpoint.
2. Snapshot the monitor region once into a shared-memory image with
   `XShmGetImage`.
3. Map a 24-bit override-redirect overlay, hide the system pointer with
   `XFixesHideCursor`, and draw everything into one SHM frame buffer.
4. On motion, repaint only changed 64px tiles plus the old and new 2px border
   bands, then push them with `XShmPutImage`. No full-screen recomposition per
   motion event.
5. On release, compose the selection again from the snapshot without the
   crosshair and encode its crop with `image.png_encode`.

The segment is marked `IPC_RMID` right after `shmat`, so a killed run cannot
leak shared memory.

## clip

```sh
burst clip [--out DIR] [--fps N] [--seconds N] [--gif] [--plain]
```

Drag the same frozen-screen rectangle and release. Burst then records that
screen region with `ffmpeg -f x11grab` for `--seconds` (default `5`, range
`1..300`) at `--fps` (default `15`, range `1..60`) into
`clip-YYYY-MM-DD_HH:MM:SS.webm` (VP9, CRF 32, no audio). The default folder is
`$HOME/Pictures/screenshots/clips`, or `--out DIR`. `--gif` also writes a
same-stem `.gif` with a generated palette at `min(fps, 10)` frames per second.

Selection keys are the same as `shot`. The overlay is unmapped before ffmpeg
starts, so the recording contains neither the border nor the crosshair. While
recording, stderr gets one progress line per second:

```text
● recording 3/5s
```

`--plain` writes `saved <path> <w>x<h> <seconds>s` on stdout and uses
`ERROR:`/`WARN:` on stderr.

## Exit codes

| Code | Meaning |
|---|---|
| `0` | Saved (and copied unless `--no-copy`) |
| `1` | PNG/file/clipboard-write failure or ffmpeg failure |
| `2` | Bad usage or cancelled selection |
| `3` | No display, SHM, Xinerama or input grab |

`burst --help` and `burst -h` print usage on stderr and exit `0`.

## Limits And Notes

- X11 only. Needs MIT-SHM, XINERAMA, XFIXES and SHAPE; tested with and without a
  compositor (Xvfb and picom on a multi-monitor desktop).
- Clips stop after `--seconds`; there is no global stop hotkey yet.
- A clip records the live screen, so it never includes burst's dashed border.
- The overlay is a plain 24-bit window; transparency comes from compositing the
  dim inside the frame buffer yourself, not from an ARGB visual.
- E2E scripts and the latency probe are tied to this machine's monitor layout:
  `bash scripts/e2e-shot.sh`, `bash scripts/e2e-clip.sh`,
  `python3 scripts/latency.py --runs 5 -- ./burst shot`.
  On the test desktop, exec-to-`XGrabPointer` measured 7.25–22.56 ms with strace
  for burst against 21.6–45.2 ms for an equivalent `maim -s` launch.

## Tests And Design Notes

```sh
blood check
blood test
blood build burst.main -o ./burst
```

Pure geometry (`geom.blood`) and frame compositing (`frame.blood`) are covered
by 40 `blood test` cases. `x11.blood` holds the hand-verified C bindings (struct
layouts checked against `/usr/include/X11`). Implementation notes and task cards
live in [`plans/burst-capture.md`](plans/burst-capture.md) and
[`prompts/burst-cards.md`](prompts/burst-cards.md).

## License

MIT. See [LICENSE](LICENSE).
