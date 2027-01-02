<p align="center"><img src="docs/logo.png" width="160" alt="Bloodstream logo: a pixel-art blood drop with a pedal knob in it"></p>

<h1 align="center">Bloodstream</h1>

A pixel-art guitar pedalboard for macOS, Windows and Linux. Plug in through your audio interface, drag pedals into any
order, and play. Written in Blood, with a small audio host in C.

![The board, with twelve pedals in two rows](docs/board.png)

Chain up to 12 pedals from ten types:

| Pedal | Variants |
|---|---|
| Booster | Clean, Treble, Mid Push |
| Overdrive | Green, Clear, Blues |
| Distortion | Hard Clip, Scoop, Fuzz |
| EQ | 3 Band, Graphic, Parametric |
| Chorus | Classic, Ensemble, Vibrato |
| Delay | Digital, Analog, Tape |
| Reverb | Room, Plate, Spring, Hall |
| Amp | Clean, Crunch, Hi Gain |
| Cab | 1x12, 2x12, 4x12, your own impulse response |
| Tuner | Thru, Mute |

## Screenshots

The board fills any window and rearranges the pedals to keep them as large as possible.

| Fullscreen | Tall window |
|---|---|
| <img src="docs/fullscreen.png" width="560" alt="Fullscreen: two rows of six pedals"> | <img src="docs/tall.png" width="220" alt="Tall window: three rows of four pedals"> |

## Install

**macOS** (Apple silicon) and **Linux** (x86-64 or arm64):

    curl -fsSL https://raw.githubusercontent.com/arganaphang/bloodstream/main/install.sh | sh

**Windows** 10 or 11 (x86-64), in PowerShell:

    irm https://raw.githubusercontent.com/arganaphang/bloodstream/main/install.ps1 | iex

Both install the [latest release](https://github.com/arganaphang/bloodstream/releases) for you alone,
without administrator rights, after checking its SHA-256. To remove the app, run `install.sh --uninstall`
or `install.ps1 -Uninstall`; your presets and recordings stay.

Output starts muted. Plug in, watch the IN meter, turn your speakers down, then click MUTED. Escape
mutes at any time. For the least delay, pick the same interface under IN and OUT, and the smallest BUF
that plays without crackling. The top bar shows the delay; built-in speakers add a lot.

- **macOS** asks for microphone access on first launch: that is how it guards every audio input.
- **Windows** uses WASAPI, not ASIO. If no sound comes in, allow desktop apps in Settings > Privacy >
  Microphone. The app is not signed, so SmartScreen may ask before it opens.
- **Linux** needs a Vulkan driver, and zenity or kdialog for file windows. It plays through PulseAudio or
  PipeWire. For less delay, `BLOODSTREAM_AUDIO=alsa bloodstream` uses the hardware directly.

## Build it

You need [Blood](https://blood-lang.org) 0.0.25; an older `blood` offers to download it. Then:

- **macOS**, with the Xcode command line tools: `./bundle.sh && open dist/Bloodstream.app`
- **Linux**: `./install.sh --build`. It needs Clang 19, patchelf, wgpu-native v29 in `/usr/local` and the
  development packages listed in `.github/workflows/build.yml`.
- **Windows**, with LLVM and the Visual Studio C++ build tools: `tools\package.ps1`

Pushing a tag such as `v0.2.0` builds every system and publishes a release.

## Use it

- Drag a knob up or down; hold Shift for fine control, double-click to reset, or scroll over it.
- Click the footswitch to bypass, the arrows to change variant, X to remove. Drag a pedal to move it.
- A cab set to USER IR loads a WAV file; click the pedal to choose another.
- REC records what you hear to a 24-bit stereo WAV in `Music/Bloodstream`; click it again to stop, then
  click the message beside it to see the file. A take ends if you change the interface or buffer size.
- SAVE keeps the board in the preset slot shown. Presets live in `~/Library/Application Support/Bloodstream`,
  `%APPDATA%\Bloodstream` or `~/.local/share/bloodstream`.
- EXPORT writes the board to a `.bsrig` file and IMPORT opens one. Your cab WAV travels inside the file, so
  only share cabs you are allowed to pass on.

## Source

- `src/dsp.blood`: the signal chain. Runs on the audio thread, so it must not allocate or block.
- `src/pedals.blood`: every pedal, variant and knob range, shared by the engine and the board.
- `src/rig.blood`, `src/cabs.blood`, `src/tuner.blood`: chain model, impulse responses, pitch detection.
- `src/packfile.blood`: the `.bsrig` binary format, described at the top of the file.
- `src/board.blood`, `src/pix.blood`, `src/font.blood`: interaction, layout and drawing. The pedal grid reflows to fit the window.
- `src/main.blood`: window, files, and the link to `native/`.
- `native/host.c`: what crosses between the app and the audio thread, and the recorder. `audio_mac.c` drives
  CoreAudio; `audio_mini.c` drives Windows and Linux through miniaudio.
- `tools/logo.py`: draws the logo and app icons.

`blood test` checks the signal chain. `blood run -- bench` measures CPU use.

## License

[MIT](LICENSE). [Third-party code](THIRD-PARTY.md) has its own.
