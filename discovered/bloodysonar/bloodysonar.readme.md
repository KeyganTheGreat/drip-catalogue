# BloodySonar

A free equalizer, mixer and microphone processor for everything Windows plays, in one 7 MB program with no driver of its own and no installer, written in [Blood](https://github.com/anomalyco/blood).

- **Mixer** with Game, Chat and Media, plus a spare channel. Each has its own equalizer, preset, volume and output. ChatMix fades between the game and the voices.
- **Duo**, a channel that is heard on two devices at once, for two people with a pair of headphones each. Both hear the same programs, but each device has its own volume, equalizer, preset, spatial sound and smart volume. *Add a duo channel* in the mixer brings it up, and the switch at the top of its page goes from one device to the other.
- **Equalizer** with up to 20 bands per channel (bell, shelves, cuts, notch), drawn over the live spectrum. Quick knobs for bass, mids and treble. A/B comparison, undo, and a preamp from **-30 to +30 dB**. When a boost asks for more room than there is, the boost gives way instead of the voices, and a limiter keeps the rest from distorting. Both let go slowly while a sound dies away, so that the room behind it isn't pumped up into a reverb, and not at all between the waves of deep bass.
- **Device profiles**. Every output has its own correction equalizer and preamp on top of the channels, and they switch by themselves when the output changes or is plugged in. One device can hold several profiles, for example one for each pair of headphones on the same DAC, and a profile can bring its own set of channel sounds.
- **Microphone** with DeepFilterNet 3 noise removal, noise gate, compressor, low cut, equalizer and preamp. Every microphone remembers its own settings.
- **Smart volume** and **spatial sound** for each channel, for headphones and for speakers, with 7.1 input where the silent device offers it.
- **Themes**: Graphite, Blood, Dot matrix, Arctic, Tube amp, Forest, Neon and Daylight, one click each in the settings. Dot matrix is made of dots: letters, numbers, icons and meters. The icons in the taskbar and the notification area go along.
- **BloodySonar in every program**: on request it adds "BloodySonar - Gaming", "Chat", "Media", "Aux", "Duo" and "Microphone" to Windows, for programs that let you pick a device.
- **Presets**: built in, your own, or brought over from SteelSeries Sonar. The equalizer text of AutoEq, squig.link and Equalizer APO can be pasted and copied.

![The equalizer of the game channel](docs/equalizer.png)

| ![The mixer with the duo channel, which plays on two devices at once](docs/duo.png) | ![The equalizer of the second device](docs/duo-second.png) |
| --- | --- |

| ![Mixer](docs/mixer.png) | ![Microphone](docs/microphone.png) |
| --- | --- |

[![The mixer in all eight themes, and the icons that go along](docs/overview.png)](docs/themes.png)

![The equalizer in the theme Dot matrix](docs/dot-matrix.png)

Everything starts out neutral: flat equalizers, no boost, and every effect off. Only the microphone begins with noise removal and a low cut, once you put it to use. How it should sound is up to you.

## Getting started

1. Download `BloodySonar.exe` from the [latest release](https://github.com/AlaCLD/BloodySonar/releases/latest) and put it where it can stay. There is nothing to install.
2. Start it. The program isn't signed, so Windows may say that it protected your PC. *More info > Run anyway* starts it.
3. If you use SteelSeries Sonar, switch it off first. Two mixers fight over the default device.
4. Choose where you listen, and turn it on with the button at the bottom left.

It is made for 64-bit Windows 11. A recent Windows 10 should do as well, but has not been tried. The interface speaks English and Turkish, and starts in the language of Windows if it can.

It was called Tizbas until version 2.0, and began as a program in Rust. The folder with the settings still has that name, so both use the same ones, and only one of them runs at a time. Coming from Tizbas, quit it from the icon in the notification area, start BloodySonar, and delete `Tizbas.exe`. If it was started together with Windows, BloodySonar takes that over.

It is new and has run on very few PCs. If something is wrong on yours, an issue with the log is a great help.

### Updates

Since version 2.3, BloodySonar keeps itself up to date. Once a day it asks GitHub for the latest release of this project. If there is a newer one, it downloads it, and puts it in place the next time BloodySonar starts, never while you are listening. *Restart now* in the settings does it at once, and the sound pauses for a moment. If the new version doesn't start, the old one comes back by itself and stays.

- That is all it ever uses the internet for. Nothing about you or your PC is sent, apart from the internet address that every website sees.
- A download is only used if it comes from this project's releases, has the SHA-256 checksum that GitHub names for it, and says it is the version it should be.
- *Update by itself* in the settings turns it off. *Look now* works either way.
- `BloodySonar.exe` has to be in a folder you can write to without administrator rights. Versions before 2.3 have to be replaced by hand once.

## How it works

Windows has no place where a program could put an equalizer without a driver. BloodySonar goes around that:

1. Programs play into a **silent device**, one for each channel. That is any output nobody listens to.
2. BloodySonar picks the sound up there, shapes it, mixes it, and plays it on the output you really use.

To make programs do that, turning BloodySonar on

- makes the silent devices the default ones: Game for everything, Chat for calls,
- sends single programs to their channel with the same setting that Windows offers under *Sound > Volume mixer*,
- makes the virtual cable the default microphone, if the microphone is in use,
- mirrors the volume, so that the volume keys work as usual.

Turning it off puts all of that back, including the channels that programs were given in Sonar. The default device is the exception: Windows goes on playing where you listened last, so that switching off changes the sound and nothing else.

Whoever has used Sonar before starts with the output and the microphone that were chosen there.

### Silent devices

They are found automatically and can be chosen in the settings:

1. **BloodySonar's own devices**, if they were added in the settings.
2. **The devices of SteelSeries Sonar**, as long as Sonar itself is switched off. Channels go to the device of the same name, so programs that are still set to "SteelSeries Sonar - Chat" keep working. Sonar's plugin also plays them on the speakers by itself, even after Sonar was closed, which would be heard as an echo of everything. BloodySonar mutes that while it uses them.
3. **Virtual devices and digital outputs that are switched off in Windows**, such as "Steam Streaming Speakers" or an unused optical output. BloodySonar switches them on while it runs.
4. **Anything else you pick**, such as the headphone socket of a microphone or a monitor without speakers. It should have nothing plugged in: BloodySonar mutes it only if the device can do that itself, because Windows' own mute would silence the sound for BloodySonar too. While BloodySonar is off such a device stays switched off in Windows, because a program that was sent there would play into nothing. Set the channel to *Automatic* to get it back.

### BloodySonar's own devices

A sound device needs a driver, and Windows only loads drivers that Microsoft has signed. Steam brings one along that does what is needed: it plays into nothing, and has a recording end where the same sound comes out again. Any number of devices can share a driver, so *Settings > BloodySonar in every program > Add devices* makes six more of them, with names of their own. Steam's device stays as it is.

- Adding and removing them takes administrator rights, so Windows asks, unless it is set never to. Only that one step runs with them: `BloodySonar.exe --devices add` starts, does its work, writes into the log what it did, and ends. If something goes wrong, it removes what it has added.
- Without Steam's driver on the PC there is no button. Steam installs it when it streams a game for the first time.
- They are switched on while BloodySonar uses them and off otherwise. A program that is set to one of them then plays on the default device instead of into nothing.
- A program that has picked one of them by itself belongs to that channel.
- "BloodySonar - Duo" came with version 2.4. Where the others were added before that, *Add devices* adds the missing one and leaves the rest alone. Until then the duo channel uses another silent device.

### The microphone

Other programs can only record from a device. So the finished voice is played into a virtual cable, and the others record from its other end. "BloodySonar - Microphone", the microphone device of Sonar (while Sonar is off) and [VB-CABLE](https://vb-audio.com/Cable/) all work. The real microphone is only open while somebody records from the cable and for ten minutes after that (calls stop recording while you are muted, and the first word afterwards should not be lost), while its page is open, or while you listen to yourself.

## If something goes wrong

BloodySonar must never leave a PC silent. Before it changes anything, it writes down how things were, and three things put them back if it ends unexpectedly:

- a second small `BloodySonar.exe`, which waits for the first one to end (that is why there are two in the Task Manager),
- an entry that Windows runs once at the next sign-in,
- the next start of BloodySonar.

To do it by hand, run `BloodySonar.exe --recover`.

Worth knowing:

- **SteelSeries Sonar** has to be off. Two mixers fight over the default device. BloodySonar warns if it is running.
- **A program that chose a device by itself** that isn't one of the channels stays there and gets a warning sign in the mixer. Set its output to *Default* in its own settings.
- **Programs that use a device exclusively**, such as some music players and studio software, cannot be picked up. Switch exclusive mode off in the program.
- **Programs in Windows' fast mode** (shared streams with short periods) are left out by Windows when sound is picked up on a device that offers this mode. Sonar's do. BloodySonar notices and listens to such a program directly instead. It is heard about 35 ms later than the others that way, and the first third of a second of its sound is lost. Point at the program in the mixer to see whether that is the case. Such a program also leaves the volume of the silent device stuck for everybody else on it. BloodySonar measures that after every move of the slider, and makes up for it.
- **Sharing the screen with sound**, for example in a call, sends what programs play before BloodySonar has worked on it. BloodySonar keeps its own output out of that. Otherwise the others would hear themselves, and everything else twice.
- **Recording programs** such as OBS hear the finished sound on the output you listen on, not on the default device.
- **The delay** depends on the devices: 35 to 45 ms on top of what the program already has, or 20 to 35 ms with *Lowest* in the settings. The mixer shows the exact value. Sonar's devices are at the upper end, because they pass sound on in uneven steps.

## Files

Everything is in `%APPDATA%\Tizbas`:

| File | Content |
| --- | --- |
| `settings.json` | All settings, with the version before in `settings.backup.json` |
| `state.json` | What has to be put back |
| `update.json` | When it last looked for a new version, and what came of it. A downloaded one waits next to it as `update.exe` |
| `log.txt` | What was switched in Windows, and what Windows said to it. The part before that is in `log.old.txt`. Neither leaves the PC |
| `crash.txt` | Only there if the program has crashed |

The variable `TIZBAS_FOLDER` moves them elsewhere. To remove BloodySonar, remove its devices in the settings if you have added them, turn it off, switch off *Start with Windows* in its settings, quit it from the icon in the notification area, and delete the exe and this folder.

## Building

Run `build.bat`. It needs [Blood](https://github.com/anomalyco/blood) 0.0.23 and what that needs on Windows, and puts `BloodySonar.exe` into this folder. Blood has no way to put an icon, a version and data into a program, so a small tool in `tools/finish` does that afterwards.

| Command line | |
| --- | --- |
| `BloodySonar.exe` | Opens the window, or brings the running one to the front |
| `BloodySonar.exe --tray` | Starts with only the icon in the notification area |
| `BloodySonar.exe --recover` | Puts Windows back in order after a crash |
| `BloodySonar.exe --devices add` or `remove` | Adds or removes BloodySonar's own devices. Needs administrator rights |
| `BloodySonar.exe --quiet` | For checks: everything works as usual, but nobody gets to see the window |

### Source

| Folder | |
| --- | --- |
| `win` | Everything this program asks of Windows: functions, files, the diary, and the thread the window belongs to |
| `dsp` | Filters, limiter, dynamics, spatial sound, resampling, and DeepFilterNet written out in Blood. Knows nothing about Windows |
| `audio` | Devices, streams and the real-time engine (WASAPI) |
| `app` | Settings, presets, and the switching logic in `arrange.blood`. All of it talks to Windows through one service, so the tests run it against a make-believe PC |
| `ui` | The interface (Direct2D), drawn from scratch |
| `main` | Puts it all together |

Three threads share the work besides those for the sound. One only takes in what Windows has to say to the window, one draws and does what the user wants, and the main thread does the switching in Windows. Looking for a new version is left to another short-lived `BloodySonar.exe`, so nothing that waits for the internet runs next to the sound.

### Checks

`blood test --release --timeout=120` covers the sound processing against reference values, the switching logic including a crash after every single change it makes to Windows, the interface with a pretend user and with random input, the real window together with the brain on a make-believe PC, without showing it, and updates from a pretend GitHub with damaged downloads and a version that does not start. The tests in `tests/engine_live_tests.blood` use a real output nobody plays on and a real microphone, and can't be heard.

| Variable | |
| --- | --- |
| `TIZBAS_FOLDER` | A folder for the settings and the diary of the tests. Set it, so that they stay away from your own |
| `TIZBAS_PICTURES` | A folder for pictures of every page in both languages |
| `TIZBAS_MONKEY` | How many pictures long the random input goes on, instead of 1500 |
| `TIZBAS_LONG` | How many seconds one sound plays on two devices, instead of 2 |

## Licence

BloodySonar is available under the [MIT licence](LICENSE).

DeepFilterNet 3 is by Hendrik Schröter (MIT or Apache 2.0). Its texts and that of Blood's library are in `licenses`, and in the program under *Settings > Licences*.

BloodySonar is an independent project. It isn't connected to SteelSeries, Valve or VB-Audio, and contains nothing of theirs: it can use the devices and drivers of their programs if they are installed.
