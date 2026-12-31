<p align="center"><img src="assets/logo/lockup.svg" alt="Vamp" width="320"></p>

<p align="center"><strong>The terminal emulator with a bite, written in Blood.</strong></p>

<p align="center">
  <a href="https://github.com/DonQuinleone/vamp/actions/workflows/check.yml"><img src="https://github.com/DonQuinleone/vamp/actions/workflows/check.yml/badge.svg" alt="Check"></a>
  <a href="LICENSE"><img src="https://img.shields.io/badge/licence-MIT-D90F2B" alt="MIT licence"></a>
  <img src="https://img.shields.io/badge/platform-macOS%20%7C%20Linux-4A0A17" alt="macOS and Linux">
</p>

<p align="center"><img src="docs/images/dark.png" alt="Vamp with two projects in the sidebar, three split terminals and the status bar" width="860"></p>

Vamp keeps your shells in projects, remembers every command you ran, and puts your servers and AI coding tools one shortcut away. It runs on macOS and Linux and is written entirely in [Blood](https://github.com/anomalyco/blood), on Blood's own terminal emulator and GPU interface.

## Features

- **Projects.** Group terminals into projects in the sidebar, each with its own colour and folder. Drag a terminal or project to move it, right-click one for its menu, collapse projects, and jump to any of them by number.
- **Splits.** Split a terminal side by side or one above the other, move between splits with the arrow keys, resize them and zoom one to fill the window. The split you're typing in is framed in its project's colour.
- **Command tracking.** Jump back through the commands you ran, highlight one or several, and copy their output with or without the command line. It reads the marks modern shells send and falls back to watching what you type, so it works over SSH and in shells that send nothing.
- **Find anything.** Cmd+K finds terminals, hosts, AI tools, macros and every action. Cmd+J lists the commands in a terminal and Cmd+L the links in it.
- **Hosts.** Connect to servers from your SSH config, known hosts, Ansible inventories, Terraform state, Tailscale, NetBird, Coder or a command of your own. The list opens at once with your SSH files and what was found last time, and hosts from programs join it as each one answers.
- **AI tools.** Start Claude Code, Codex, OpenCode, Gemini CLI, Aider and 18 more from the ones installed on your PATH. The sidebar shows whether each one is working, done or waiting for you.
- **Macros.** Run a command and copy, type or run its output. Passwords can be copied as a secret, which is cleared from the clipboard after 45 seconds.
- **Themes.** Vamp Dark, Vamp Light and 1,331 others, previewed as you move through the list.
- **Restore.** Projects, terminals, splits and the window size come back when you open Vamp again.
- **Safety.** Quitting and closing a terminal need the keys held for a second, and Vamp asks before pasting lines that would run as they arrive.

<p align="center">
  <img src="docs/images/palette.png" alt="The Cmd+K palette listing terminals, AI tools and actions" width="420">
  <img src="docs/images/light.png" alt="Vamp Light with the focused split framed in orange" width="420">
</p>

## Install

Vamp is built from source. Install Blood by following [its instructions](https://github.com/anomalyco/blood); Vamp pins toolchain 0.0.26, which Blood downloads on first use. Then:

```sh
git clone https://github.com/DonQuinleone/vamp.git
cd vamp
blood build --release -o build/vamp
```

On macOS, `tools/bundle-macos.sh` wraps the build in `build/Vamp.app`, which you can drag to Applications.

On Linux, Vamp needs Clang 19 or newer, a Vulkan driver, the Wayland, XCB, xkbcommon, FreeType, HarfBuzz and Fontconfig development packages, and [wgpu-native](https://github.com/gfx-rs/wgpu-native/releases) v29. On Debian 13 or Ubuntu 25.04:

```sh
sudo apt install clang lld libwayland-dev libxcb1-dev libxkbcommon-dev libxkbcommon-x11-dev \
  libfreetype-dev libharfbuzz-dev libfontconfig-dev mesa-vulkan-drivers
curl -fLO https://github.com/gfx-rs/wgpu-native/releases/download/v29.0.1.1/wgpu-linux-$(uname -m)-release.zip
unzip wgpu-linux-$(uname -m)-release.zip -d wgpu
sudo cp -r wgpu/include/webgpu /usr/local/include/
sudo cp wgpu/lib/libwgpu_native.so /usr/local/lib/
sudo ldconfig
```

Blood finds wgpu-native in the system paths on its own. Then build as above, and run `tools/install-linux.sh` to install the binary, the desktop entry and the icons under `~/.local`, or under `PREFIX` if you set it.

## Shortcuts

Mod is Cmd on macOS and Ctrl+Shift on Linux. Cmd+? lists every shortcut, and the `keys` setting changes any of them.

| Action | macOS | Linux |
| --- | --- | --- |
| Find anything | ⌘K | Ctrl+Shift+K |
| New terminal | ⌘T | Ctrl+Shift+T |
| New AI terminal | ⇧⌘T | Ctrl+Alt+Shift+T |
| New project | ⌘N | Ctrl+Shift+N |
| Split right, split down | ⌘D, ⇧⌘D | Ctrl+Shift+D, Ctrl+Alt+Shift+D |
| Move between splits | ⌃⌘ and an arrow | Ctrl+Alt and an arrow |
| Previous or next command | ⌘↑, ⌘↓ | Ctrl+Shift+Up, Ctrl+Shift+Down |
| Copy output, with the command | ⌘C, ⇧⌘C | Ctrl+Shift+C, Ctrl+Alt+Shift+C |
| List commands, links | ⌘J, ⌘L | Ctrl+Shift+J, Ctrl+Shift+L |
| Connect to a host | ⌘O | Ctrl+Shift+O |
| Next or previous terminal | ⌘], ⌘[ | Ctrl+Shift+Right, Ctrl+Shift+Left |
| Show or hide the projects | ⌘B | Ctrl+Shift+B |
| Settings | ⌘, | Ctrl+Shift+, |

If you'd rather work from a prefix key, set `"keymap": "tmux"` to add tmux's Ctrl+B bindings.

## Settings

Settings live in `~/.config/vamp/settings.json`, or under `$XDG_CONFIG_HOME` if you set it. Cmd+, opens the settings window, with pages for general behaviour, appearance, shortcuts (press Change, then the new keys), hosts, macros and AI tools. Each change there is written to the file straight away, keeping everything else in it, and its Open settings.json button opens the file for anything the window doesn't cover. Vamp picks up changes to the file within a second of you saving it. A shortcut can open one page, such as `"F2": "settings:keyboard"`. A value Vamp can't use keeps its default, and the status bar says why.

```json
{
  "fontSize": 14,
  "theme": "dark",
  "darkTheme": "Vamp Dark",
  "cursor": "bar",
  "transparency": 15,
  "opens": "terminals",
  "hosts": [
    { "from": "ssh-config" },
    { "from": "ansible", "path": "~/infra" },
    { "from": "tailscale" }
  ],
  "macros": [
    { "name": "Bank password", "command": "pass show bank", "then": "secret" }
  ],
  "statusParts": [
    "terminal", "branch", "folder", "host", "result", "space",
    { "name": "Battery", "command": "pmset -g batt | grep -o '[0-9]*%'", "every": 60 },
    "hints", "time"
  ],
  "keys": {
    "terminal": { "F5": "macro:Bank password", "Mod+P": "search" }
  }
}
```

`theme` is `system`, `dark` or `light`. With `system`, Vamp follows the operating system's appearance, switching between `darkTheme` and `lightTheme` within a few seconds of the change. It asks macOS with `defaults` and GNOME with `gsettings`, and assumes dark where neither answers.

`opens` chooses what comes back at start-up: `home` for one terminal, `projects` for the projects alone, `terminals` for projects with their terminals and splits, and what each showed, as plain text above the new prompt (up to 5,000 rows of scrollback, kept in `~/.local/share/vamp/history`, or under `$XDG_DATA_HOME`, readable only by you and deleted when a terminal closes or `opens` changes), or `chosen` for the `startProjects` you list. Set `"keepRunning": true` to keep every terminal's shell and programs running after you quit: a small background copy of Vamp (`vamp --hold`) holds them, listening on a socket in `$XDG_RUNTIME_DIR/vamp`, or `~/.local/state/vamp`, readable only by you, and the next start brings them back with their screens as they were, whatever `opens` says. It leaves once it holds no terminals; turning the setting off ends them at the next start. A macro's `then` is `copy`, `secret`, `type`, `here` to run the command in this terminal, or `open` to run it in a new one.

`statusParts` sets what the status bar shows, in order: `terminal`, `branch`, `folder`, `host` (the SSH host of a terminal opened with Connect), `result` (a red ✗ and the exit status of the last command that failed, when your shell marks its prompts), `time`, `hints` and `space`, a gap that pushes what follows to the right. An object with a `command` runs it with your shell in the terminal's folder every `every` seconds (30 by default) and shows the first line it prints, or nothing if it fails. A command that takes more than two seconds is stopped, and the bar waits for it meanwhile.

## Development

```sh
blood check   # type-check every file
blood test    # run the tests
```

The app is a set of small Blood modules: `projects`, `panes`, `keymap`, `commands`, `hosts`, `themes`, `tools`, `settings` and `restore` hold the logic, each with its own tests, and `app.blood` draws the window and handles input. `build/vamp --screenshot out.png --keys "Mod+T,Mod+D"` renders the window without showing it, which is how the screenshots above were made. Planned work is in the [issues](https://github.com/DonQuinleone/vamp/issues).

## Licence

MIT. See [LICENSE](LICENSE). The theme colours come from [iTerm2-Color-Schemes](https://github.com/mbadolato/iTerm2-Color-Schemes), under its own licence in `themes/`.
