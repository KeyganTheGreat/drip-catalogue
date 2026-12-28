# Glance

A minimalist camera and mirror for the Mac. Open it, check how you look, take a photo. It is a native
app written in Blood, drawn with Metal, with a small Objective-C bridge to
AVFoundation.

https://github.com/user-attachments/assets/a4d45c50-ceff-410e-9c3a-5c49e64c3f46

![Glance mirror view](docs/screenshots/hero-mirror.png)

## Install

Download [Glance.dmg](https://github.com/DaniGarridoNunez/glance/releases/latest/download/Glance.dmg), open it, drag
Glance to Applications and open it. macOS asks for the camera the first time.
You need macOS 15 or newer on a Mac with Apple silicon.

## Privacy

Everything stays on your Mac. Glance makes no network connections and has no account, telemetry or
analytics. The picture is saved only when you take a photo, and the camera is off when Glance is closed.
See [SECURITY.md](SECURITY.md).

## What it does

| ![Photo gallery](docs/screenshots/gallery.png) | ![Countdown with ring light](docs/screenshots/countdown-ringlight.png) | ![Minimized dock in True View](docs/screenshots/minimized-trueview.png) |
|:---:|:---:|:---:|
| *Photo gallery with viewer & filmstrip* | *Timer countdown, warm ring light & meeting eye-line* | *Minimized dock (`D`) & True View ("As Others See You")* |

The screenshots show the app's real interface, with a sample picture in place of the camera.

### Camera and mirror

- **Mirror or True View.** See yourself as in a mirror, or as others see you.
- **Photos hold what you see.** In Fill, a photo is cropped to the window; in Fit, it is the whole
  picture. Mirroring and zoom apply too. Guides cover exactly what the photo will hold.
- **Instant or timed.** Take a photo at once, or after 3, 5, 7 or 10 seconds or any length from 1 to 60. The
  timer counts down in the corner and in the shutter, clear of your face. Changing the timer, opening a menu
  or the gallery, or a camera that drops out cancels it.
- **The camera stays live** after a photo, so you can take several in a row.

### Photo gallery

- **Always there.** The gallery holds every photo in your folder, also those from earlier runs. The last one is
  in the dock as soon as Glance opens; click it, or press V.
- **However many there are.** It lists the newest 256 first and counts them all. Older ones follow by themselves as
  you step towards them, or with *Load more* at the end of the grid.
- **One photo or all of them.** The viewer shows a photo large, with a filmstrip under it; the arrow keys step
  through. The grid shows them all; click one to see it large.
- **Copy, Reveal in Finder, Save As and Delete.** Copy puts a PNG on the clipboard, which every app can paste.
  Save As keeps the format of the original; a copy saved into the same folder is in the gallery at once. Delete
  asks once more, *Confirm Delete*, then moves the photo to the Trash, where Finder can put it back.
- **PNG, JPEG, HEIC and WebP.** Glance saves PNG and shows the other pictures in the folder too. It leaves out
  hidden files and pictures that are only in iCloud.

### Your folder

- Photos go to `~/Pictures/Glance`, or to **any folder you choose** with *Change…* in Quick Tools or the gallery.
- Glance remembers it in `~/Library/Application Support/Glance/prefs.txt`. If the folder is not there the next
  time, for example on a disk that is not connected, Glance says so and uses the default until it is back.
- *Reset*, in Quick Tools and the gallery, forgets the folder and goes back to the default. It is there whenever a
  folder is remembered, also one that can't be found.
- A click on the folder's name, in either place, shows it in Finder.

### Minimizable dock

- Press D or the arrow at the dock's end, and the dock shrinks to **a small pill with only the shutter**. The
  shutter, the timer and all shortcuts go on working. D or the arrow brings the rest back.
- All controls fade away when you stop moving the pointer.

### Quick Tools and options

| Option | Choices |
|---|---|
| Zoom | 1×, 1.25×, 1.5×, 2× and 2.5×, or in steps of 0.1 with +, = and − |
| Framing | Fill covers the window, Fit shows the whole picture |
| Sound | Shutter and countdown sounds on or muted |
| Ring light | Lights your face from the edges of the window: neutral, warm or cool |
| Guide | Rule of thirds, or an eye line for meetings |
| Window | On top of all other windows |
| Freeze | Holds the picture still, to check details; you can save it too |
| Save to | The folder for photos: show it in Finder, change it or reset it |
| Camera | Any camera connected to the Mac, from the top right corner |

## Shortcuts and controls

Press ? in Glance to see these:

### Camera & Shutter

| Key or button | Action |
|---|---|
| Space / Return | Take photo / Cancel timer |
| M | Mirror / True View |
| F | Freeze / Resume |
| L | Ring Light |
| G | Framing Guide |
| A | Fill / Fit |
| + / = / − | Zoom in or out |
| C | Switch camera |
| S | Mute / Unmute sound |
| P | Pin on top |
| D | Minimize / Expand dock |

### Timer

| Key or button | Action |
|---|---|
| T | Timer menu |
| 0 | Instant |
| 1 – 4 | 3s / 5s / 7s / 10s |
| 0 – 9 | Custom: type the seconds |
| ↑ / ↓ | Custom: one more / less |
| Backspace | Custom: delete a digit |
| Return / Esc | Custom: set / cancel |

The last four are for the custom timer, while its length is being typed: 1 to 60 seconds.

### Gallery & Photos

| Key or button | Action |
|---|---|
| V | Open / Close Gallery |
| ← / → | Previous / Next photo |
| G | All photos / One photo |
| Space / Return | Close Gallery |
| ⌘C | Copy photo |
| ⌘S | Save copy as |
| Click Reveal | Show photo in Finder |
| Click Delete | Twice: move photo to Trash |
| Click Load more | List older photos |
| Click Change… | Choose the save folder |
| Click Reset | Back to the default folder |

G and the arrows do this while the gallery is open. ⌘C and ⌘S are about the photo you look at, or the last one while
the gallery is closed. *Change…* and *Reset* are also in Quick Tools; there is a *Reset* only when a folder is
remembered.

### App

| Key or button | Action |
|---|---|
| Esc | Cancel / Dismiss, step by step |
| ? | This help |
| ⌘Q | Quit |

Esc ends one thing at a time: the countdown, typing a timer, an open menu, this help, the question about deleting, the
gallery and then a freeze. Holding a key down acts once, except for +, = and −, the arrows, and what types a timer.

## Build from source

You need macOS 15 or newer, the Xcode Command Line Tools and Blood 0.0.25.

```sh
./scripts/bundle_mac.sh && open dist/Glance.app
```

Open the app bundle rather than the bare binary: only the bundle may ask for the camera. With an "Apple
Development" certificate on your Mac, macOS remembers the camera permission between builds. Without one
the app is signed ad hoc, which works too, but macOS may ask again after a rebuild.

To try it without a camera or any permission, with a synthetic picture:

```sh
open dist/Glance.app --args --demo
```

The demo has a folder of its own, `Glance-demo` among the temporary files. It leaves your
preferences alone, and your photos too unless you choose their folder.

To look at the interface without opening a window, draw a scene to a PNG:

```sh
build/Glance --headless-render out.png --scene countdown --width 960 --height 640
```

Scenes: `default`, `trueview`, `timer`, `custom_timer`, `countdown`, `zoomed_countdown`, `ringlight`, `eyeline`,
`fit`, `permission`, `shortcuts`, `tools`, `tools_toast`, `tools_save_dir`, `dock_photos`, `dock_minimized`,
`dock_minimized_countdown`, `preview`, `delete`, `gallery_viewer`, `gallery_grid`, `gallery_empty`,
`gallery_delete`, `gallery_toast`, `gallery_more` and `gallery_reset`.

| File | Holds |
|---|---|
| `src/state.blood` | The app's state, messages and side effects |
| `src/reducer.blood` | Every state change, with no input or output |
| `src/view.blood`, `src/theme.blood` | The interface |
| `src/live.blood` | The window loop, which performs the side effects and owns the gallery's textures |
| `src/camera.blood`, `native/` | The camera, and reading picture files |
| `src/storage.blood` | Photo files, the Trash, clipboard and Finder |
| `src/prefs.blood` | The folder you chose, kept between runs |
| `src/scenes.blood`, `src/cli.blood` | Off-screen renders and the command line |

## Test

```sh
blood check                  # types and ownership
blood lint                   # style and dead code
blood test                   # the app
./scripts/test_native.sh     # the camera bridge, under the address and undefined behavior sanitizers
```

No test uses the camera, your photos or your preferences. [CONTRIBUTING.md](CONTRIBUTING.md) says what a pull
request needs.

## Make a release

This makes `dist/Glance.dmg` and the app in it, signed and notarized so that any Mac opens them. It needs a paid Apple
developer account with a "Developer ID Application" certificate, and [uv](https://docs.astral.sh/uv),
which fetches the tool that lays out the disk image. Store your notary credentials once, under any name:

```sh
xcrun notarytool store-credentials "example-notary"
```

Then, with everything committed:

```sh
NOTARY_PROFILE="example-notary" ./scripts/release.sh
```

The app and the disk image in `dist/` are replaced only once Apple has accepted both. With more than one
"Developer ID Application" certificate, `SIGN="Developer ID Application: Example Name"` picks one.

## License

[MIT](LICENSE). Blood and what it includes have licenses of their own, which the app carries in
`Contents/Resources/Licenses`.
