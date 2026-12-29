# Selene

<p align="center">
  <img src="assets/selene-mascot.jpg" alt="Selene Mascot" width="320" />
</p>

**A GPU-accelerated Wayland/Vulkan terminal emulator written in [Blood](https://blood-lang.org/), built natively for [Omarchy](https://omarchy.org/).**

> **Beta (`v0.1.0-beta`):** Selene is an early beta built on the experimental Blood `0.0.26` toolchain and `wgpu-native` v29. Expect rough edges and breaking changes as both Selene and Blood evolve.

Every theme, prompt style, and productivity feature is built directly into Selene in pure Blood (zero shell plugins or external tools required) and can be toggled live via the **Command Palette (`Ctrl+Shift+P`)** — including a one-click **Vanilla Mode** and **Save Current Settings as Default**.

## Highlights

- **Tabbed Command Palette (`Ctrl+Shift+P`, `Tab` switches tabs):** Split cleanly into **Customization** (themes, fonts, prompt styles, cursor, opacity, autosuggestions, Vanilla Mode, Save as Default) and **Actions** (splits, zoom, tabs, search, history, Omarchy reload) with fuzzy search.
- **One-Click Vanilla Mode (`--vanilla` or `Ctrl+Shift+P` → `Toggle Vanilla Mode`):** Instantly strips custom palettes, prompt wrappers, autosuggestions, and unfocused dimming for a completely raw terminal.
- **Built-in Color Palettes:** `omarchy` *(default, live hot-reload from `~/.local/state/omarchy/current/theme/colors.toml`)*, `selene-nocturne`, `catppuccin-mocha`, `tokyo-night`, `dracula`, `gruvbox-dark`, `nord`, `rose-pine`, and `vanilla`.
- **5 Built-in Prompt Styles (Bash & Zsh, zero plugins required):** `darkblood` *(default)*, `minimal` *(with slow-command timer)*, `powerline`, `robbyrussell`, and `vanilla` — all rendered strictly via ANSI 16-color codes so they adapt live to Omarchy dark & light themes.
- **Native Inline Autosuggestions:** Fish/`zsh-autosuggestions`-style ghost text built directly into Selene in pure Blood; works in Bash, Zsh, or any shell, seeds from `~/.bash_history`, `~/.zsh_history`, and `~/.local/share/selene/history`, and auto-suppresses in `nvim`/`btop`, password prompts, and while commands run.
- **Fuzzy History Picker (`Ctrl+R`):** Built-in Atuin/`fzf`-style history overlay (`Enter` to run, `Tab` to insert without running).
- **Split Panes & Auto-Hiding Tabs:** Horizontal/vertical binary splits per tab (`Ctrl+Shift+D` / `E`), `Alt+Arrows` focus navigation, `Ctrl+Shift+Z` pane zoom, subtle unfocused pane dimming, and an auto-hiding Omarchy tab bar.
- **Live-Switchable Fonts + 96-DPI Omarchy Scaling:** Switch live between your **Omarchy System Font** (`omarchy`, resolved via `omarchy-font-current`) and 6 preinstalled Nerd Fonts (`VictorMono Nerd Font`, `JetBrainsMono Nerd Font`, `FiraCode Nerd Font`, `CaskaydiaCove Nerd Font`, `Hack Nerd Font`, `IosevkaTerm Nerd Font`), scaled 1-to-1 with Omarchy's `~/.config/omarchy/shell.toml` `[font] base-size`.

## Shortcuts

| Shortcut | Action |
| :--- | :--- |
| `Ctrl+Shift+P` | **Command Palette** (`Tab` switches `Customization` / `Actions`) |
| `Ctrl+R` | **Fuzzy Command History Picker** (`Enter` run / `Tab` insert) |
| `Right` / `End` / `Ctrl+F` | Accept full inline autosuggestion |
| `Alt+Right` / `Ctrl+Right` | Accept next word / path segment of autosuggestion |
| `Esc` | Dismiss active autosuggestion |
| `Ctrl+Shift+D` / `Ctrl+Shift+E` | Split pane right / down |
| `Ctrl+Shift+X` | Close active split pane |
| `Ctrl+Shift+Z` | Toggle split pane zoom |
| `Alt+Arrows` | Move focus between split panes |
| `Ctrl+Shift+Up` / `Down` | Jump to previous / next prompt (OSC 133) |
| `Ctrl+Shift+T` / `Ctrl+Shift+W` | New tab (inherits CWD) / Close tab |
| `Ctrl+Tab` / `Ctrl+Shift+Tab` | Next / previous tab |
| `Alt+1`..`Alt+9` | Jump directly to tab 1..9 |
| `Ctrl+Shift+C` / `Ctrl+Shift+V` | Copy / Paste |
| `Ctrl+Shift+F` | Find in scrollback |
| `Ctrl+=` / `Ctrl+-` / `Ctrl+0` | Zoom font in / out / reset |
| `Ctrl+Shift+R` | Force reload Omarchy theme |
| `Ctrl+Shift+B` | Cycle tab bar mode (`auto` / `always` / `never`) |

## Configuration (`~/.config/selene/config.toml`)

Can be edited manually or saved directly from the Command Palette (`Ctrl+Shift+P` → `Save Current Settings as Default`):

```toml
vanilla = false
color-theme = "omarchy"       # omarchy | selene-nocturne | catppuccin-mocha | tokyo-night | dracula | gruvbox-dark | nord | rose-pine | vanilla
prompt-theme = "darkblood"    # darkblood | minimal | powerline | robbyrussell | vanilla
font-family = "VictorMono Nerd Font"  # or "omarchy", "JetBrainsMono Nerd Font", "FiraCode Nerd Font", "CaskaydiaCove Nerd Font", "Hack Nerd Font", "IosevkaTerm Nerd Font"
font-size = 14
padding-x = 14
padding-y = 12
scrollback = 25000
tab-bar = "auto"              # auto | always | never
cursor-style = "block"        # block | bar | underline
cursor-blink = true
copy-on-select = false
unfocused-dim = true
shell-integration = true
autosuggestions = true
opacity = 1.0
```

## Prerequisites

- **Blood `0.0.26`** (`blood toolchain install 0.0.26`)
- **`wgpu-native` v29** (`libwgpu_native.so` + `webgpu/webgpu.h` in `/usr/local`)
- Linux Wayland + Vulkan (`wayland-client`, `xkbcommon`, `harfbuzz`, `fontconfig`, `freetype2`)
- Optional: Nerd Fonts (`VictorMono Nerd Font`, `JetBrainsMono Nerd Font`, `FiraCode Nerd Font`, `CaskaydiaCove Nerd Font`, `Hack Nerd Font`, `IosevkaTerm Nerd Font`)

## Building, Testing & Installing

```sh
./bin/test
./bin/build
./bin/install           # Installs ~/.local/bin/selene + Omarchy launcher entry
./build/selene          # Launch Selene
./build/selene --vanilla
```

## License

MIT — see [LICENSE](LICENSE).
