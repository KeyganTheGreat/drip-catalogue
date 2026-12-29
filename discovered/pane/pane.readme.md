<img src="docs/icon.png" width="112" alt="">

# Pane

A window of web pages for a second monitor. Everything sits in one sidebar: address, buttons and a row per page. A tab holds one page, or several split any way you like. Written in [Blood](https://github.com/anomalyco/blood), drawn by the WebKit that ships with macOS.

![Pane with three pages, one being dragged beside another](docs/pane.png)

The app is about 350 KB and uses about 24 MB with nothing open. Pages cost what they cost in Safari, since the same engine draws them.

## Install

Needs macOS 15 or later on Apple silicon, Clang 16 or later, and Blood 0.0.24 (`blood toolchain install 0.0.24`). Blood is pre-alpha, so another version may not build it.

```sh
./build.sh && cp -R build/Pane.app /Applications/
```

## Use

| Key | Does |
| --- | --- |
| Cmd T, Cmd W | new tab, close page |
| Cmd D, Cmd Shift D | split right, split down |
| Cmd L | address or search |
| Cmd B | hide or show the sidebar |
| Cmd 1 to 9, Cmd Shift ] and [ | switch page |
| Cmd R, Cmd [ and ] | reload, back, forward |
| Cmd = - 0 | zoom, remembered per page |

Drag a page from the sidebar onto another page to split it; an outline shows where it will go. Drag it between rows to give it its own tab. With the sidebar hidden, move the mouse to the left edge to bring it back.

`open -a Pane https://example.com` opens a page from a terminal.

A tab hidden for 5 minutes is unloaded, unless it is playing sound, and comes back where it was. `defaults write local.pane sleepAfter 60` changes that, in seconds.

## Tests

`test/drive.sh test/steps.txt` drives the built app with real events (run `test/serve.py` first), and `test/measure.py` reports its memory and CPU. Both run on an invisible display they make for themselves, so nothing appears on screen.

Pane has no downloads, uploads, extensions or message boxes, on purpose.
