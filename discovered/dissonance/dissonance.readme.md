# Dissonance

A mod manager for Deadlock on Windows and Linux, written in [Blood](https://blood-lang.org). It is one native program without a browser inside.

![The Locker in Dissonance, with one card for each hero](docs/screenshot.png)

It has not been tested with a graphics card, the real game files or a real Windows PC yet. Back up your mods folder before the first start.

## Install

Download a file from the [latest release](https://github.com/aarsh21/dissonance/releases/latest).

Windows 10 or 11, 64-bit: run `Dissonance-Setup-1.2.0.exe`. It installs for your account only and needs no administrator rights. The file is not signed, so Windows may show a warning first.

Debian and Ubuntu 24.04 or newer:

```sh
sudo apt install ./dissonance_1.2.0_amd64.deb
dissonance
```

Omarchy, other Arch systems, and any other Linux with glibc 2.38 or newer:

```sh
curl --create-dirs -fLo ~/.local/bin/dissonance https://github.com/aarsh21/dissonance/releases/latest/download/Dissonance.AppImage && chmod +x ~/.local/bin/dissonance && ~/.local/bin/dissonance
```

The first start adds the menu entry, the icon and the one-click links from your browser. This is the recommended form on Arch, because it updates itself and never asks for a password. To remove it, delete `~/.local/bin/dissonance`, `~/.local/share/applications/dissonance.desktop` and `~/.local/share/icons/dissonance.png`.

Arch also has a pacman package. pacman owns its files, so it does not update itself: install each new version the same way.

```sh
sudo pacman -U dissonance-1.2.0-1-x86_64.pkg.tar.zst
```

`PKGBUILD` builds the same package with `makepkg -si`. It downloads the `.tar.gz` from the release, or uses the one beside it.

A fresh Omarchy has everything Dissonance needs, apart from Steam: run `omarchy-install-gaming-steam` for that.

Video wallpapers need two more packages:

```sh
sudo pacman -S gst-plugins-good gst-libav
```

`dissonance-1.2.0-linux-x64.tar.gz` holds the same files in a folder. Unpack it anywhere and run `Dissonance/dissonance`.

The AppImage and the folder use these libraries of your system: Wayland client, xkbcommon, xcb, xcb-randr, HarfBuzz, Fontconfig, FreeType, the Vulkan loader and a Vulkan driver. The AppImage also needs `fusermount3` or `fusermount`. The `.deb` and the pacman package install the libraries.

## Links from the browser

Dissonance opens two kinds of one-click install links:

- `grimoire:` links
- Deadlock Mod Manager links, which [deadlockmods.app](https://deadlockmods.app/) uses: `deadlock-mod-manager:`, `deadlock-modmanager:` and `dlmm:`

Both install mods from GameBanana. Deadlock Mod Manager's other links, such as its sign-in, squad invites and mod sources, do not work in Dissonance.

If you have another mod manager that opens these links, the one that started or was installed last gets them. To sign in to Deadlock Mod Manager, start it after Dissonance. Do not run another mod manager that keeps its data in the folder named `grimoire` at the same time as Dissonance.

## Updates

The installed Windows app and the AppImage update themselves. The `.deb`, the pacman package and the folder do not. They check at start and every four hours, download in the background, and install when you close the app. You can also install at once from the update window, or turn this off under Settings, Updates. Each download is checked against its SHA-512 first.

Updates come from the GitHub releases of the repository named in `platform/product.blood`. To publish one, raise `VERSION` in that file, build the packages, and attach every file from `release/` to a release with the tag `v` plus the version.

## Build from source

You need 64-bit Linux, about 5 GB of free disk and 4 GB of free memory. These commands are for Debian 13 and Ubuntu 24.04.

1. Install the tools and libraries:

   ```sh
   sudo apt install clang-19 lld-19 curl unzip libwayland-dev libxkbcommon-dev libxcb1-dev libxcb-randr0-dev \
     libharfbuzz-dev libfontconfig-dev libfreetype-dev mesa-vulkan-drivers squashfs-tools
   curl -fsSL https://blood-lang.org/install.sh | sh
   export PATH="$HOME/.blood/bin:$PATH"
   ```

2. Install wgpu-native, which draws the window:

   ```sh
   mkdir -p ~/.local/wgpu-native/bin
   curl -fsSLo /tmp/wgpu.zip https://github.com/gfx-rs/wgpu-native/releases/download/v29.0.1.1/wgpu-linux-x86_64-release.zip
   echo "95a4d90c071005a98d03eab348beaa6b07e16eb00d1dcdb9f8348f75eb97ec5a  /tmp/wgpu.zip" | sha256sum -c
   unzip -qo /tmp/wgpu.zip -d ~/.local/wgpu-native
   cat > ~/.local/wgpu-native/bin/wgpu-clang <<'EOF'
   #!/bin/sh
   prefix="$HOME/.local/wgpu-native"
   exec clang-19 -DUI_LINUX_HAS_WGPU=1 -I"$prefix/include" -L"$prefix/lib" -Wl,-rpath,"$prefix/lib" "$@"
   EOF
   chmod +x ~/.local/wgpu-native/bin/wgpu-clang
   export BLOOD_CC="$HOME/.local/wgpu-native/bin/wgpu-clang"
   ```

3. Fetch `vpkmerge`, the program that merges mods, and start the app:

   ```sh
   blood run dissonance.tools.package.main -- vpkmerge
   blood run
   ```

4. Build the packages:

   ```sh
   blood run dissonance.tools.package.main -- linux
   ```

   This writes the AppImage, the `.deb`, the pacman package, its `PKGBUILD`, the `.tar.gz`, `latest-linux.yml` and the checksums to `release/`.

`-- windows` also runs on Linux and writes the setup program and `latest.yml`. Run `.agents/setup-windows` once before it; that script accepts Microsoft's licence for the Windows SDK. See [the installer](docs/windows-installer.md).

`-- macos` lays out the app. Run it on macOS to get the finished `.zip`.

Check your changes before you commit them:

```sh
blood check settings/
blood lint settings/
blood test settings/
```

## Layout

One directory is one namespace. Tests are in `*_tests.blood` beside the code.

| Directory | Contents |
| --- | --- |
| `main.blood` | entry point |
| `ui/` | window, pages, dialogs and controls |
| `viewer/` | 3D preview: models, materials, particles, cloth |
| `mods/`, `vpk/`, `archive/` | installed mods, VPK files, ZIP, 7z and RAR |
| `gamebanana/`, `downloads/` | catalog, API and download queue |
| `locker/`, `foundry/` | hero cosmetics and skin editing |
| `game/` | Deadlock install, launch, autoexec, performance, servers |
| `profiles/`, `social/`, `stats/`, `updater/`, `integrations/` | one feature each |
| `audio/` | sound decoding and playback |
| `settings/`, `theme/`, `i18n/` | preferences, colors, translations |
| `platform/` | files, HTTPS, dialogs, secrets, window, logging |
| `core/`, `model/` | shared helpers and types |
| `tools/` | packaging and the setup program |
| `assets/` | art, translations, fonts and icons |

`AGENTS.md` has the coding rules and the language traps.

## Good to know

- Look: near-black surfaces, one crimson, a monospace typeface and torn print blocks. Your accent color, theme and wallpaper still apply.
- Linux: on a Wayland desktop the window runs through XWayland. File drops, the mouse back and forward buttons and the saved window position need it. Without XWayland the app opens a Wayland window without those three. On Hyprland the window takes the exact scale of the monitor in use when it opens, such as 1.25 or 1.6. It keeps that scale when you move it to a monitor with another one.
- Linux: glibc 2.38 or newer is needed. There is no `.rpm`, Flatpak or Nix package, and nothing in the AUR yet.
- Windows: tested under Wine only so far, not on a real PC.
- Windows: merging mods runs `vpkmerge`, which needs the [Visual C++ Redistributable](https://aka.ms/vs/17/release/vc_redist.x64.exe). Most PCs with games have it. The app itself does not need it.
- macOS: the code supports it, but nobody has run it there yet. There is no `.dmg`, only a `.zip`. The app is signed ad hoc.
- `vpkmerge` keeps its low priority on Linux after a merge starts, because Linux does not let a user raise it again.

## License

MIT. See `LICENSE` and `THIRD_PARTY_NOTICES.md`.
