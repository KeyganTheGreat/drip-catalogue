# bledout

Find out why your laptop bled out overnight.

Your laptop was at 60% when you shut the lid, and dead in the morning. bledout reads the logs that Linux already keeps and draws the last three weeks: when the laptop was awake, asleep or off, when it died, and what the battery was doing. It's a single command, written in [Blood](https://github.com/anomalyco/blood).

![Three weeks as one row of bars per day. One day is chosen, and below it a list says that the laptop kept waking up 46 times with the lid shut until the battery ran out](images/timeline.png)

There's nothing to set up and nothing runs in the background. It works the first time you run it, for days that have already passed.

## Install

Copy the line for your distro.

**Fedora**

```sh
sudo dnf install https://github.com/ChaoticNebula5/bledout/releases/latest/download/bledout-$(uname -m).rpm
```

**Ubuntu, Debian, Mint, Pop!_OS**

```sh
wget -O /tmp/bledout.deb https://github.com/ChaoticNebula5/bledout/releases/latest/download/bledout-$(uname -m).deb && sudo apt install /tmp/bledout.deb
```

**Arch, Manjaro, EndeavourOS**

```sh
curl -fLo /tmp/bledout.pkg.tar.zst https://github.com/ChaoticNebula5/bledout/releases/latest/download/bledout-$(uname -m).pkg.tar.zst && sudo pacman -U /tmp/bledout.pkg.tar.zst
```

**openSUSE**

```sh
sudo zypper install --allow-unsigned-rpm https://github.com/ChaoticNebula5/bledout/releases/latest/download/bledout-$(uname -m).rpm
```

**Any other distro with systemd**

```sh
sudo curl -fLo /usr/local/bin/bledout https://github.com/ChaoticNebula5/bledout/releases/latest/download/bledout-$(uname -m) && sudo chmod +x /usr/local/bin/bledout
```

Then run `bledout`, or `bledout --demo` to look around with made-up history. To update, run the same line again. To uninstall, remove `bledout` with your package manager, or delete `/usr/local/bin/bledout`.

If bledout says that you aren't allowed to read the system log, run the command it prints, then log out and back in.

<details>
<summary>It says that the log only begins today</summary>

Either Linux is new on this laptop, or it forgets its log at every restart. If there's no folder `/var/log/journal`, it's the latter. This makes it keep the log from now on:

```sh
sudo mkdir -p /var/log/journal
sudo systemd-tmpfiles --create --prefix /var/log/journal
sudo journalctl --flush
```

</details>

<details>
<summary>Build it yourself</summary>

You need git, [just](https://just.systems/) and Clang 16 or newer:

| | |
| --- | --- |
| Fedora | `sudo dnf install git just clang` |
| Ubuntu 24.04, Debian 13 or newer | `sudo apt install git just clang curl` |
| Arch | `sudo pacman -S git just clang` |
| openSUSE | `sudo zypper install git just clang` |

```sh
git clone https://github.com/ChaoticNebula5/bledout.git
cd bledout
just install
```

This puts bledout in `~/.local/bin`. If [Blood](https://github.com/anomalyco/blood) isn't installed, the first build downloads it into the folder `.tools`. If yours is older than bledout needs, it downloads the right version itself. If yours is newer and refuses the version that bledout asks for, run `BLOOD_TOOLCHAIN=local just install`.

</details>

## Use

| Key | |
| --- | --- |
| `↑` `↓` or `k` `j` | Pick a day |
| `b` | Switch between the timeline and the battery |
| `t` | Next theme: blood, midnight, forest, orchid |
| `q`, `Esc`, `Enter` | Quit. The timeline stays in your terminal |

```sh
bledout --plain   # no colors, and a list of what went wrong, to paste somewhere
bledout --demo    # made-up history, for screenshots
```

Each row is a day. A tall bar means awake, a half bar asleep, dots mean off, and ✖ is where it died. The wider your terminal, the more detail you get, from an hour per character down to ten minutes. Stripes mean that it kept waking up, like a laptop in a bag that won't stay asleep.

In the battery view, the height of a bar is how full the battery was. The lines on top say what a night asleep costs, meaning 8 hours, and how much it loses an hour. Up to 12% a night counts as normal, because laptop owners in forums mostly report about 1% an hour. From 24% on it's too much, and something probably keeps the laptop from sleeping deeply.

![The same days with bars that rise while charging and fall while in use](images/battery.png)

## How it knows

| What | From |
| --- | --- |
| Starts, shutdowns, sleeps and the lid | The systemd journal |
| "Died" | The journal of that session ends without a shutdown |
| "The battery ran out" | There was a low battery warning in the last 15 minutes awake, or the last known level was 5% or less |
| "Right after waking up" or "starting up" | The journal ends less than a minute later |
| Battery levels | [UPower](https://upower.freedesktop.org/), which most desktops use |

bledout only reads. It never connects to the internet, and the only file it writes is `~/.config/bledout/theme`, when you pick another theme.

## What it can't know

- **Why every death happened.** After a crash, a freeze or a long press on the power button, the log just stops. bledout then says so, along with how much battery was left.
- **The exact moment.** A death is shown at the last log entry, so it may have come a few minutes later. Asleep, that can be hours.
- **What another system did.** If you also run Windows, that time shows as off. When the battery drained meanwhile, bledout asks: "another system?"
- **Battery levels from more than about a week ago,** because UPower forgets them. With two batteries in one laptop it doesn't show any.

It has only been used on one laptop so far, with Fedora. The packages were also tried on Ubuntu, Debian, Arch and openSUSE, but only with made-up history. If yours shows something odd, please open an issue with the output of `bledout --plain`.

## Develop

```sh
just check   # typecheck, lint and test
just run
```

Pushing a tag like `v0.1.0` builds the packages and publishes them as a release.

The tests use made-up logs, so they don't need systemd or a battery. `NO_COLOR` is respected, and terminals with fewer colors get the nearest ones.

## License

[MIT](LICENSE)
