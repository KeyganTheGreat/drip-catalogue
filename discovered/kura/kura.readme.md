<p align="center">
  <img src="assets/icons/kura-512.png" alt="Kura" width="112" height="112">
</p>

# Kura 鞍

**A native on-screen keyboard for Linux and Windows.**

Kura runs on Linux (Wayland) and Windows. It brings word predictions, offline voice dictation, and updates together in one small native app.

![Kura on-screen keyboard with word predictions](docs/assets/kura-hero.png)

## Why Kura exists

Kura started because Linux didn’t have an on-screen keyboard I enjoyed using. It was built for my family member, who has special needs and controls his computer with a sip-and-puff mouse.

The Windows keyboard had the features he relied on: always-on-top behavior, autocomplete, a resizable layout, and modifier keys that worked like physical keys. He wanted to leave Windows, but those gaps kept him there.

I used AI to help close that gap. Kura is the result, released so other people in similar situations can use their computers the way they want.

It’s a passion project about a simple idea: using a computer you own should be a joy, not a fight.

## Install

### Linux (Wayland)

```bash
curl -fsSL https://raw.githubusercontent.com/CodePlue/kura/main/packaging/linux/install.sh | bash
```

The installer puts Kura, its voice tools, desktop launcher, icons, and AppStream metadata under `~/.local`. Kura should show up in your app launcher right away.

If you want voice dictation to start with your session:

```bash
mkdir -p ~/.config/systemd/user
cp ~/.local/share/kura/kura-voice.service ~/.config/systemd/user/
systemctl --user enable --now kura-voice.service
```

For a system-wide install, run `sudo PREFIX=/usr/local ./packaging/linux/install.sh` from the repo. The uninstall script is in `packaging/linux/uninstall.sh`; set `PURGE=1` if you also want to remove config and models.

### Windows (x64)

```powershell
irm https://raw.githubusercontent.com/CodePlue/kura/main/packaging/windows/install.ps1 | iex
```

This is a per-user install, so there is no administrator prompt. Kura and Kura Voice get Start Menu shortcuts, and the install directory is added to your user `PATH`.

## What’s inside

- **The keyboard he needed.** Always-on-top behavior, a resizable layout, autocomplete, and modifier keys that behave like physical keys.
- **Voice dictation that stays on your machine.** Cohere Transcribe 2 Nano handles the audio locally. Kura can remove filler words, understand spoken edits, keep per-app settings, and stay out of password fields.
- **A layout you can reshape.** Move the navigation keys, add a number pad, and sync a VIA-compatible keyboard over USB HID.
- **Updates without a side quest.** When a new GitHub Release is available, a download button appears in Kura’s top bar. It verifies the download, swaps the binary, and relaunches.
- **A little weirdness.** There are 12 themes and 10 opening animations. Glep may also show up when an update is ready. Because a tool you use every day should have a little joy in it.

## Themes

There are 12 themes. A few of them:

<p align="center">
  <img src="docs/assets/kura-theme-catppuccin.png" alt="Kura with the Catppuccin theme" width="340">
  <img src="docs/assets/kura-theme-sage-mist.png" alt="Kura with the Sage Mist theme" width="340">
  <img src="docs/assets/kura-theme-rose-dust.png" alt="Kura with the Rose Dust theme" width="340">
</p>
<p align="center">
  <img src="docs/assets/kura-menu.png" alt="Kura Control Center" width="560">
  <img src="docs/assets/kura-voice.png" alt="Kura voice dictation" width="560">
</p>
<p align="center">
  <img src="docs/assets/kura-arcane.gif" alt="Kura Arcane opening animation" width="560">
  <img src="docs/assets/kura-railgun.gif" alt="Kura Railgun opening animation" width="560">
</p>

## Voice dictation

Tap the microphone button in Kura, or start the standalone `kura-voice` daemon for a global hotkey. The [voice guide](docs/VOICE.md) covers hotkeys, spoken commands, app profiles, vocabulary hints, and privacy details.

## Useful commands

```bash
kura --toggle                 # Toggle the running instance
kura --private                # Don’t load, learn, or save user data
kura --predict hel            # Print word predictions
kura --render out.png --scale 2
kura --theme Abyss --menu     # Render the Control Center
kura --voice-preview 700      # Render a voice preview
kura --update                 # Check for and install an update
kura --selftest               # Run the behavior checks
```

Kura uses the usual OS locations for its files:

| Data | Linux | Windows |
| --- | --- | --- |
| Config | `~/.config/kura/` | `%APPDATA%\Kura\` |
| History and models | `~/.local/share/kura/` | `%LOCALAPPDATA%\Kura\` |
| Cache and update staging | `~/.cache/kura/` | `%LOCALAPPDATA%\Kura\cache\` |
| Voice IPC | `$XDG_RUNTIME_DIR/kura-voice.sock` | `\\.\pipe\kura-voice` |

Set `"auto_check_updates": false` in `config.json`, or use `KURA_NO_UPDATE_CHECK=1`, if you would rather check updates yourself.

## Building from source

Kura is written in [Blood](https://blood-lang.org). Linux builds need `wayland-client`, `cairo`, `pango`, `xkbcommon`, `libpulse-simple`, and `sqlite3`. The Windows cross-build uses the `xwin` SDK splat through `scripts/build-windows.sh`.

```bash
blood test
blood build osk.cli.main --release --opt 3 --lto thin -o ./kura
./kura --selftest

# Windows x64
./scripts/build-windows.sh ./kura.exe

# Linux and Windows release archives
./scripts/package-release.sh ./dist
```

Source lives in `src/`, installers in `packaging/`, and the landing page and screenshots in `docs/`.

## License

[MIT](LICENSE) © 2026 CodePlue