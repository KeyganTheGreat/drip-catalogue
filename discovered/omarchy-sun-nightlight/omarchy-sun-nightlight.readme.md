# 🌅 omarchy-sun-nightlight

**[Omarchy](https://omarchy.org)'s Night Light, on at sunset and off at sunrise, wherever you are.**

![Animation of one day: at noon the schedule is updated, at sunset the screen turns warm, and at sunrise it turns back](docs/demo.gif)

<sub>An illustration with New York's times. The tint is the one hyprsunset applies at 4000K.</sub>

Omarchy's Night Light can follow a schedule, but only at fixed times. This keeps those times at your real sunrise
and sunset, all year.

- **Uses the location you already set** for Omarchy's weather.
- **Works offline.** It calculates the sun's position with NOAA's solar equations.
- **Keeps the Night Light toggle working**, and the bar icon up to date.
- **Leaves your config alone**, apart from the two `time` lines. It works with one day and one night profile, and a
  symlinked config stays a symlink.

## Why Blood?

It's written in [Blood](https://github.com/anomalyco/blood), which compiles to a small native program. There's no
runtime to start and no garbage collector.

| One full run | |
|---|---|
| Time | **0.8 ms** |
| Peak memory | **2.1 MB** |
| Heap allocations | **21**, 2.6 KiB in total |
| Program size | **545 KB** |

For scale, `console.log("hi")` in Bun 1.5 took 3.3 ms and 12 MB on the same laptop, using a 143 MB runtime.

<sub>Measured on an M1 running Arch Linux ARM, with Blood 0.0.24. Time and memory are medians of five runs in which the
schedule was already up to date, so they don't include restarting hyprsunset. Allocations are from
`blood profile --alloc`.</sub>

Would you notice the difference in something that runs once a day? No. But Blood helps in a way that matters more:
**the compiler checks what the program is allowed to touch.** [`package.blood`](package.blood) lists all of it:

```blood
caps: [.Clock, .Env, .Fs, .Process, .Stdio]
```

There's no `.Net`, so code here that opens a network connection doesn't compile. The program reads your home's
coordinates, and that's a good reason to want this checked. (`.Process` is there to run one command, `systemctl`.)

Failures are part of each function's type too, so the compiler makes the code handle a missing location, an odd config
file or a polar night with no sunrise.

## Install

You need Omarchy, on x86_64 or aarch64. To upgrade, see the [changelog](CHANGELOG.md).

1. Set your location, if you haven't already. It has to include coordinates:

   ```sh
   omarchy weather location --set Home 40.7128,-74.0060
   ```

2. Download and install the program, or [build it yourself](#build-it-yourself):

   ```sh
   curl -fL "https://github.com/BraedenKilburn/omarchy-sun-nightlight/releases/latest/download/sun-nightlight-linux-$(uname -m).tar.gz" | tar xz
   cd sun-nightlight
   install -Dm 755 sun-nightlight ~/.local/bin/sun-nightlight
   ```

3. Add the day and night profiles. This replaces `hyprsunset.conf` and keeps a backup:

   ```sh
   cp --backup=numbered hyprsunset.conf ~/.config/hypr/hyprsunset.conf
   ```

4. Start it now and at every login:

   ```sh
   mkdir -p ~/.config/systemd/user
   cp -r systemd/. ~/.config/systemd/user/
   systemctl --user daemon-reload
   systemctl --user enable --now hyprsunset.service sun-nightlight.service sun-nightlight.timer sun-nightlight-icon.service
   ```

To see the times it picked, run `journalctl --user -u sun-nightlight`.

### Build it yourself

This needs [Blood](https://github.com/anomalyco/blood), in the version `package.blood` names, and Clang 16 or newer. Do this in place of step 2:

```sh
git clone https://github.com/BraedenKilburn/omarchy-sun-nightlight
cd omarchy-sun-nightlight
blood build sun_nightlight.main -o sun-nightlight
install -Dm 755 sun-nightlight ~/.local/bin/sun-nightlight
```

## Use

- **Toggle Night Light** as usual. Your choice lasts until the next sunrise or sunset, the noon update, or a login.
- **Change the warmth** with `temperature` in `~/.config/hypr/hyprsunset.conf`, then run
  `systemctl --user restart hyprsunset`.
- **After moving**, set the new weather location and run `systemctl --user start sun-nightlight`.
- **After `omarchy refresh hyprsunset`**, repeat step 3 of the install and run `systemctl --user start sun-nightlight`.
  That command puts back Omarchy's own config, which has no night profile.

## How it works

| Part | Job |
|---|---|
| `sun-nightlight` | Works out the next sunrise and sunset, writes them to `hyprsunset.conf`, and restarts hyprsunset if they changed |
| `sun-nightlight.timer` | Runs it every day at noon, or on waking if the computer slept through noon. It also runs at login |
| `hyprsunset.service` | Comes with hyprsunset, and does the switching |
| `sun-nightlight-icon.service` | Watches hyprsunset's log and refreshes the bar icon after each switch, and once a minute in case it missed one |

If the sun doesn't rise or set in the next day, the schedule is left as it was.

## Uninstall

```sh
systemctl --user disable --now sun-nightlight.timer sun-nightlight.service sun-nightlight-icon.service hyprsunset.service
rm ~/.local/bin/sun-nightlight ~/.config/systemd/user/sun-nightlight{.service,.timer,-icon.service}
rm ~/.config/systemd/user/hyprsunset.service.d/single.conf
systemctl --user daemon-reload
```

## Develop

```sh
blood test
blood check && blood lint
```

[`sun.blood`](sun.blood) has the solar maths, [`config.blood`](config.blood) edits the config, and
[`main.blood`](main.blood) connects them. The tests compare the results with published times for New York, Sydney and
London. [`docs/demo.ts`](docs/demo.ts) draws the animation.

## License

[MIT](LICENSE)
