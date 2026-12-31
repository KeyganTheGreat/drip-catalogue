<p align="center">
  <img src="assets/sideglide.png" alt="Sideglide logo" width="160">
</p>

<h1 align="center">Sideglide</h1>

<p align="center">Share one keyboard and mouse across your Linux computers.<br>
Move the pointer to the edge of your screen and it glides onto the computer beside it.</p>

Sideglide is a native Linux alternative to Microsoft Mouse Without Borders.
It is written in [Blood](https://github.com/anomalyco/blood), with a small C
layer for OpenSSL TLS, sockets, evdev capture and uinput injection.

![Sideglide app window on the Overview tab](assets/ui.png)

## Install

Run this in a terminal on Linux x86_64:

```sh
curl -fsSL https://raw.githubusercontent.com/Johnnycarriere215/sideglide/0ceb7db/scripts/install.sh | sh
```

The link names a commit, not `main`. That way GitHub never serves an old cached
copy of the script. On Arch-based desktops (Omarchy, CachyOS and others) the
installer also installs the Vulkan packages with pacman.

Then do these steps:

1. **Install the input rule (one time, needs sudo).** The Omarchy installer does
   this for you. On other systems, download
   [70-sideglide.rules](udev/70-sideglide.rules) and run:

   ```sh
   sudo install -m 644 70-sideglide.rules /etc/udev/rules.d/70-sideglide.rules
   sudo udevadm control --reload
   sudo udevadm trigger
   ```

   Log out and back in after this step. Without the rule, Sideglide can pair but
   cannot send your mouse and keyboard.
2. **Open Sideglide** from your app menu, or run `sideglide` in a terminal.
3. **Pair your computers.** See [Pairing](#pairing) below.

Check that it works:

```sh
sideglide-ctl status
```

You should see `Input capture: true  Virtual input: true`. If
`~/.local/bin` is not in your `PATH`, log in again or run
`~/.local/bin/sideglide`.

### What the installer does

It puts everything in `~/.local` (no root for the files) and checks the release
checksum:

- `~/.local/bin/sideglide`, `sideglide-daemon`, `sideglide-ctl`
- `~/.local/lib/sideglide/` (binaries and `libwgpu_native.so`)
- desktop entry and icon
- `~/.config/systemd/user/sideglide.service` (enabled and started)

The Omarchy installer also removes old Sideglide files, installs the needed
packages with pacman, installs the udev rule, and opens the app.

To remove Sideglide later, run
`curl -fsSL https://raw.githubusercontent.com/Johnnycarriere215/sideglide/0ceb7db/scripts/install.sh | sh -s -- --uninstall`.
The udev rule stays in `/etc/udev/rules.d/`; delete it with sudo if you want it gone.

Sideglide never runs as root. If the app does not open, read the error it prints
when you run `sideglide` in a terminal. More help: [docs/PERMISSIONS.md](docs/PERMISSIONS.md).
Arch users can also build from [PKGBUILD](PKGBUILD).

## Features

- **2 or more computers on one LAN.** TCP port `47820`, TLS 1.2+ through OpenSSL.
- **Certificate pinning.** Each computer creates its own self-signed ECDSA P-256
  certificate. After pairing, both sides pin the peer certificate SHA-256
  fingerprint. IP addresses are never used as identity.
- **One-time pairing code.** 80 bits from the OS random generator, 16 characters
  in four groups, 120 second expiry, single use, 5 bad tries maximum. The code is
  never sent over the network; both sides prove it with HMAC-SHA-256 bound to both
  certificate fingerprints.
- **LAN discovery (UDP broadcast)** for presence, plus manual IP entry.
- **Input forwarding.** Mouse motion, left/right/middle and extra buttons, wheel,
  keyboard keys and modifiers. Screen resolutions may differ.
- **Layout editor.** Drag each computer's screen to place it. Touching screens
  share that edge, and entry position scales with the neighbor's resolution.
- **Release-all on disconnect or failure**, so no key or button stays stuck.
- **Background daemon** with a systemd user service, autostart toggle, and a
  native desktop app with dark and light themes.
- **Overview, Layout, Devices and Settings** tabs. Settings are stored in
  `$XDG_CONFIG_HOME/sideglide/config.json`.

## Performance (measured)

All numbers below are real measurements from `scripts/bench-loopback.sh` on one
Linux machine: two daemon processes on `127.0.0.1`, real TLS, real evdev/uinput,
a synthetic uinput test source and a watcher on the peer's virtual device. The
raw data is in [docs/bench-results.json](docs/bench-results.json).

![Loopback timings](assets/perf-latency.svg)

| Measurement | Result |
|---|---|
| Pairing (TLS handshake + HMAC proof + config save) | 12 ms |
| Reconnect with pinned certificate | 11 ms |
| Ping round trip (daemon status `rtt_ms`) | 2 ms |
| Key event latency, 60 samples | min 5.1 ms, median 5.5 ms, mean 5.6 ms, p95 6.4 ms, max 8.0 ms |
| Wire size per key event | 15.75 bytes |
| Idle CPU per daemon (over 5 s) | 1.4 % |
| Memory per daemon (RSS) | 12.3 MiB (A), 13.6 MiB (B) |
| Binary size | daemon 487 KiB, ctl 331 KiB, UI 1.77 MiB |

![Event delivery at mouse-like rates](assets/perf-throughput.svg)

The latency test measures one key press from the test source to the peer's
virtual device: source uinput → daemon A evdev capture → TLS → daemon B uinput →
watcher. It includes the test harness overhead and scheduling on one machine.

Throughput test: 300 key events per rate, paced by the sender like a mouse report
rate:

| Target rate | Events received at B | Lost |
|---|---|---|
| 100 Hz | 299 / 300 | 1 |
| 250 Hz | 300 / 300 | 0 |
| 500 Hz | 300 / 300 | 0 |
| 1000 Hz | 300 / 300 | 0 |

At 100 Hz one event of 300 did not reach daemon A's event counter in each run;
the cause was not identified. At 250, 500 and 1000 Hz all events arrived.

**These are loopback numbers on one machine.** Two physical computers will add
network latency and real hardware interrupt load, which were not measured here.
The benchmark also showed one real bug that was fixed: the daemon used to wait
up to 5 ms in a session poll before reading input, which lost events from a
fast input stream. Local input is now polled first and idle waits are shorter.

## How it works

![Sideglide architecture](assets/architecture.svg)

Each computer runs `sideglide-daemon`. The daemon:

1. Reads local mouse and keyboard events from `/dev/input/event*` (evdev) and
   forwards them over the pinned TLS session.
2. Writes events from the peer into one virtual device named
   `Sideglide Virtual Input` through `/dev/uinput`.
3. Uses the layout map to decide when the pointer crosses a screen edge, and
   sends the entry point (warp) to the peer.
4. Releases every held key and button when control returns or the session ends.

It does not need a compositor plugin. On Hyprland, Sway and X11 it can also place
the remote pointer exactly at the entry point with the compositor's own tool
(`hyprctl`, `swaymsg`, `xdotool`). Without a warp tool, relative motion still
works, but the entry point is wherever the remote cursor was.

Clipboard sync is listed in Settings as a future item. It is stored but not active.

## Pairing

1. On computer A, open Sideglide and click **Create pairing code** (Overview tab).
   A code like `DQFJ-H3G7-CJPD-BXMX` appears for 120 seconds. Click **Copy code**
   to copy it.
2. On computer B, open the **Devices** tab. The address fills in from the computer
   that Sideglide found on your network. If there are more than one, click
   **Use this address**. Then type the pairing code and click **Pair**.
3. Both computers save each other with the other's certificate fingerprint. The
   connection stays open and is used for input forwarding. Later connections are
   automatic when the pointer crosses to a paired screen (if **Connect
   automatically** is on).

From a terminal:

```sh
sideglide-ctl pair-start
sideglide-ctl pair-join 192.168.1.20 ABCD-EFGH-IJKL-MNOP
sideglide-ctl status
sideglide-ctl disconnect
sideglide-ctl forget machine-a
```

Full command list: `sideglide-ctl help`.

## Testing

All tests were run on one CachyOS/Arch Linux machine (x86_64). See
[docs/TESTING.md](docs/TESTING.md) for exact steps and results.

| Test | Command | Result |
|---|---|---|
| Core unit tests (pairing, framing, layout math, release-all, config) | `blood test sideglide.core` | 10 / 10 pass |
| Two-daemon loopback (pairing, bad code, cert pin, reconnect after peer restart, disconnect, forget) | `scripts/test-loopback.sh` | 26 / 26 pass |
| Real input forwarding with udev rule (synthetic uinput source, TLS, virtual device, release on disconnect) | `scripts/test-input-loopback.sh` | 22 / 22 pass |
| Loopback benchmark (latency, rates, CPU, memory, binary size) | `scripts/bench-loopback.sh` | results above |

The input test briefly grabs the real input devices for about 1–2 seconds and
presses only unused keys (`F13`) and an extra mouse button (`BTN_SIDE`). Cursor
warping is disabled for the test receiver with `SIDEGLIDE_NO_WARP=1`.

### What was not tested

- **Two physical computers on a LAN**, and UDP discovery broadcast between them.
  Discovery was disabled in the automated tests.
- **Cursor warp under a compositor** during a live transfer. Relative motion was
  tested with warping disabled.
- **Real physical mouse and keyboard forwarding.** The test used a synthetic
  uinput device as the source. Real `/dev/input/event*` capture opened and status
  reported `capture=true virtual=true`, and real input devices were grabbed, but
  no physical mouse or keyboard events were forwarded in these tests.
- **Layout, Devices and Settings UI tabs.** The app window was opened on Hyprland
  and the Overview tab was checked by screenshot. The other tabs were not clicked
  through.
- **Tray icon.** Not implemented. The daemon runs as a user service and the app
  is a normal window.
- **PKGBUILD build** with `makepkg` was not run.

Out of scope: clipboard sync, file sync and remote desktop. Wayland compositors
without a cursor-warp tool get relative motion only.

## Development

Build prerequisites (Arch): `clang`, `openssl`, `dbus`, `wayland`, `xkbcommon`,
`freetype2`, `harfbuzz`, `fontconfig`, `vulkan`, and Blood 0.0.26 at
`~/.local/blood`.

```sh
export PATH="$HOME/.local/blood:$PATH"
blood check
blood test sideglide.core
blood build sideglide.daemon.main -o build/sideglide-daemon
blood build sideglide.ctl.main -o build/sideglide-ctl
BLOOD_CC=/path/to/wgpu-clang blood build sideglide.ui.main -o build/sideglide
```

Then run the tests:

```sh
scripts/test-loopback.sh
scripts/test-input-loopback.sh   # needs the udev rule
scripts/bench-loopback.sh        # needs the udev rule
```

`vendor/` holds the Blood `ui` toolkit and its local packages, with wgpu-native
headers and library, because Blood refuses headers outside an external package root.

### Layout of the code

| Path | Role |
|---|---|
| `core.blood` + `core_tests.blood` | config model, layout math, pairing rules, framing, input state |
| `native/sg_native.c`, `native/sg_input.c` | OpenSSL TLS/certs/random, sockets, evdev/uinput |
| `native.blood` | typed FFI bindings |
| `daemon.blood` | discovery, pairing, sessions, forwarding, control socket |
| `control.blood`, `ctl.blood` | control protocol client and CLI |
| `ui.blood` | Blood native UI |
| `tests/sg_input_probe.c` | synthetic uinput source and virtual-device watcher for the input test |
| `scripts/test-loopback.sh`, `scripts/test-input-loopback.sh`, `scripts/bench-loopback.sh` | automated tests and benchmark |
| `assets/`, `udev/`, `systemd/`, `PKGBUILD`, `scripts/install.sh`, `scripts/install-omarchy.sh` | packaging and graphics |

## License

MIT. See [LICENSE](LICENSE).
