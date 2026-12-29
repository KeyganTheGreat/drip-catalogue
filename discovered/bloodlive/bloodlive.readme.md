<p align="center"><img src="assets/icon/bloodlive.png" width="112" alt=""></p>
<h1 align="center">BloodLive</h1>
<p align="center">Live TV for Windows, Linux and macOS, written in <a href="https://github.com/anomalyco/blood">Blood</a>.</p>
<p align="center">
  <a href="https://github.com/DIRIKtv/bloodlive/releases/latest">Download</a> ·
  <a href="CHANGELOG.md">Changelog</a> ·
  <a href="LICENSE">MIT license</a>
</p>

![The home page: the last channel watched, recent channels and favorites](docs/screens/home.png)

BloodLive plays the channels in your M3U playlist or Xtream account. It is a small native program, not
a web page in a window: the interface is drawn on the graphics card and
[mpv](https://mpv.io) plays the video. The look follows [React Bits](https://reactbits.dev), rebuilt
from scratch in Blood.

BloodLive comes with no channels of its own. Bring a playlist or a login, or start with the public
[Free-TV](https://github.com/Free-TV/IPTV) list from the first screen.

| | |
|---|---|
| ![The player, with its time bar](docs/screens/player.jpg) | ![Four channels at once](docs/screens/multi.jpg) |
| ![The programme guide](docs/screens/guide.png) | ![Films](docs/screens/demand.png) |
| ![A series and its episodes](docs/screens/series.png) | ![Recordings](docs/screens/tapes.png) |
| ![Live TV](docs/screens/live.png) | ![Search](docs/screens/search.png) |

![Picture settings: the original on the left, sharpened on the right](docs/screens/picture.jpg)

![Player settings: every control can be dragged to where you want it](docs/screens/controls.png)

![The Blood theme](docs/screens/blood.png)

## What it does

**Watching**

- **Pause and rewind live TV**, up to an hour back. Jump back 15 seconds, or as far as you set, or see that stretch again in slow motion.
- **Catch-up:** play programmes that already aired, or start the one that is on from its beginning, on channels whose provider keeps them.
- **Films and series** from Xtream logins, with details, "Continue watching" and the next episode by itself.
- **A player you arrange yourself:** drag its buttons where you want them or hide them, and pick their size, shape, color and what they stand on. The hover and click effects can be switched off.
- **Several channels at once**, up to four. The one you point at is the one you hear.
- **A small window** that stays on top of everything else.
- **Recording:** now, later from the guide, or every showing of a programme. Files are ordinary `.ts` video.

**Finding**

- **Search** covers channels, the whole guide, films and series.
- **The guide** reads XMLTV, plain or gzipped, up to a week ahead and as far back as your provider keeps programmes. Show one category at a time, or only your favorites. Drag the edge beside the channel names to give them more or less room, or let long names take two lines.
- **Hide categories** you never watch with **Edit** beside "Categories".
- **Tidy names** turn "US| ESPN ᴴᴰ" into "ESPN" with a small HD mark.

**Picture and sound**

- Sharpening, a noise filter, brightness, contrast, color and gamma. **See the difference** by dragging a line between the original and your picture, in the settings or over what you are watching.
- Even loudness, extra volume for quiet channels, stereo or mono, the sound output, and an audio delay kept for each channel.
- Preferred audio and subtitle languages, a buffer that starts fast or runs steady, deinterlacing, and smoother upscaling.
- Subtitles in the size, color and position you like. Audio tracks, picture shape, and a glow that spills onto the black bars.

**Your provider**

- **Stream health** shows what is arriving, what was dropped, and which channels keep giving trouble.
- A warning before you go past the number of streams your login allows, and a countdown before it runs out.

**The rest**

- M3U links, M3U files and Xtream logins, as many as you like.
- Two themes: charcoal, or the black and crimson of [blood-lang.org](https://blood-lang.org).
- Updates inside the app, backups in one file, and a shared folder that keeps several computers the same.
- Opening with the computer, and going straight to the last channel.

All of it can be changed or switched off under **Settings**.

### Good to know

- Bookings are recorded only while BloodLive is open and the computer is awake. On Windows it keeps the computer awake while it plays or records.
- With a login that allows one stream, recording takes the channel you are watching, and changing channels ends it. BloodLive asks first.
- Rewinding keeps the last stretch on disk, 1 to 4 GB an hour for most channels, and removes it when you change channels.

## Install

Get the file for your system from the [latest release](https://github.com/DIRIKtv/bloodlive/releases/latest).
`SHA256SUMS.txt` there lists the checksums.

### Windows 10 or 11, 64-bit

Unzip `BloodLive-…-windows-x86_64.zip` anywhere and run `BloodLive.exe`. Everything it needs is in the
folder. The program is not signed, so Windows may show a SmartScreen warning the first time: choose
**More info**, then **Run anyway**.

### Linux, x86-64

You need a Vulkan driver, `curl` and mpv's library, on a system as new as Ubuntu 24.04 (glibc 2.39).

```sh
sudo apt install libmpv2 curl        # Debian, Ubuntu
sudo dnf install mpv-libs curl       # Fedora
sudo pacman -S mpv curl              # Arch

tar xf BloodLive-*-linux-x86_64.tar.gz
cd BloodLive-*-linux-x86_64
./bloodlive                          # try it from here
sh install.sh                        # or add it to your app menu
```

`sh install.sh --remove` takes it away again. To choose a playlist file, `zenity` or `kdialog` must be
installed.

### macOS 14 or newer, Apple silicon

```sh
brew install mpv
```

Unzip `BloodLive-…-macos-arm64.zip` and move `BloodLive.app` to Applications. The app is not notarized,
so macOS blocks it the first time: open it once, then go to **System Settings > Privacy & Security** and
choose **Open Anyway**. Macs with an Intel processor are not supported, because Blood does not build for them.

BloodLive needs a processor from 2013 or later (AVX2) on Windows and Linux.

## Keys

| Key | Anywhere |
|---|---|
| Ctrl+K, or Cmd+K on a Mac | Search |
| Esc | Close, or go back |
| Space | Pause or play |
| B | Back 15 seconds, or the jump you set |
| N | That stretch again, in slow motion |
| G | Go live |
| R | Start or stop recording |
| M | Mute |
| Page Up, Page Down | Previous or next channel |

| Key | In the player |
|---|---|
| Left, Right | Back or ahead by the same jump. Previous or next channel when rewinding is off |
| Up, Down | Volume |
| F or F11 | Full screen. A double click on the picture does the same |
| W | The small window that stays on top |
| V | Add another channel beside this one |
| L | Channel list |
| C | Subtitles |
| X | Compare the picture with the original |
| I | Stream details |
| S | Add to or remove from favorites |

## Command line

```sh
bloodlive --play "ESPN"                       # open on the channel that fits best
bloodlive --play "ESPN" --fullscreen          # or --float for the small window
bloodlive --list news                         # print channels with "news" in their name
bloodlive --record "ESPN" --minutes 90        # record without opening a window
bloodlive --source "Home" --list              # use another of your sources
```

On Windows the program is `BloodLive.exe`, and on a Mac `BloodLive.app/Contents/MacOS/bloodlive`.

## Your data

BloodLive talks to the addresses in your sources: playlists, guides, logos, posters and streams. It has
no accounts and no analytics. It asks GitHub for a new version only when you press **Look now**, or once a
day if you switch that on, and sends nothing about you. An update is used only if it matches the checksum
published with it.

| System | Settings | Saved lists, guides and logos |
|---|---|---|
| Windows | `%APPDATA%\BloodLive` | `%LOCALAPPDATA%\BloodLive\cache` |
| Linux, macOS | `~/.config/BloodLive` | `~/.cache/BloodLive/cache` |

**Logins are stored unencrypted** in `settings.json`, in a folder only your account can open. Many
providers also use plain `http`, which sends your login over the network unprotected; use their `https`
address if they have one. A backup file, and the file in a shared folder, hold your logins too, so keep
them where only you can read them. Set `BLOODLIVE_HOME` to keep everything in a folder of your choice.

## Build it yourself

You need [Blood 0.0.26](https://github.com/anomalyco/blood/releases/tag/v0.0.26) and, for each system:

- **Windows:** LLVM and the Visual Studio C++ build tools. Put `libmpv-2.dll` next to the program.
- **Linux:** Clang 19, [wgpu-native](https://github.com/gfx-rs/wgpu-native/releases) 29 with its `include` and `lib` folders copied into `/usr/local`, and the packages listed in [`build.yml`](.github/workflows/build.yml).
- **macOS:** Xcode Command Line Tools 16.3 and `brew install mpv`.

```sh
git clone https://github.com/DIRIKtv/bloodlive
cd bloodlive
blood pkg fetch
blood test
blood build -o build/bloodlive        # build/bloodlive.exe on Windows
```

If `clang` is not version 19 or newer on your system, set `BLOOD_CC=/usr/bin/clang-19` first.

Blood is a young language and still changes between versions, so `package.blood` pins the exact compiler.

| Folder | What is in it |
|---|---|
| `src/` | The app. `main.blood` is the loop, `state.blood` what is on screen and how it changes, `view*.blood` the pages, `fx.blood` the effects, `player.blood` the mpv binding, `native*.blood` what is asked of each system |
| `tools/` | A made-up profile and provider for testing (`demo.py`, `serve.py`), page screenshots (`shots.sh`), the icon (`icon.py`) and the Blood theme's fonts (`fonts.py`) |
| `packaging/` | Release archives and the checks run on them |
| `licenses/` | The licenses of what comes with the app |

## Problems and ideas

Open an [issue](https://github.com/DIRIKtv/bloodlive/issues/new/choose), without your playlist address or
login in it. Security problems go [here](SECURITY.md) instead.

## Releases

Every update is a release with notes. To make one:

1. Change the version in `package.blood` and `src/state.blood`.
2. Describe the changes in a new section of `CHANGELOG.md`.
3. Commit, then `git tag v0.5.1` and `git push origin main v0.5.1`.

GitHub Actions tests and builds each system, draws every page with the packaged app, and publishes the
release with that changelog section as its notes.

## License

[MIT](LICENSE). See [THIRD-PARTY.md](THIRD-PARTY.md) for mpv, Figtree and the rest.
