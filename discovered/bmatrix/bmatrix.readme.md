# bmatrix

Digital rain in the terminal, written in [Blood](https://github.com/anomalyco/blood). The default is a red pill: columns drip Blood words (`blood`, `fail`, `move`, `redpill`, …) that clot from plasma to dried black, odd columns are capillaries, and the field has a heartbeat. `-C matrix` is the old green trail. Flags and keys otherwise follow [cmatrix](https://github.com/abishekvashok/cmatrix).

Only even columns are live. A streak grows to a random length, then falls, with a random gap before the next one. `-a` gives each column its own speed. `-o` is the old whole-column scroll. `--ascii` is the classic random glyph set. `-c` is halfwidth katakana.

## Install

curl. The installer downloads a prebuilt binary for Linux x86_64, Linux arm64, or macOS arm64. It does not install or run the Blood compiler. Linux builds are static, so they do not need a particular glibc either. Once it is installed, `bmatrix` is just that binary.

```sh
curl -fsSL https://raw.githubusercontent.com/phall1/bmatrix/main/install.sh | sh
bmatrix
```

That puts `bmatrix` in `~/.local/bin`. If that directory is not on PATH, the script adds it to your shell rc. A later upgrade is the same command, or:

```sh
bmatrix update
```

`bmatrix update` downloads this installer and runs it. When the installed revision already matches the published binary, it stops. `BMATRIX_FORCE=1 bmatrix update` downloads again anyway. `BMATRIX_PREFIX` changes the install root (the binary goes in `$BMATRIX_PREFIX/bin`).

## Build from source

Blood 0.0.21, Clang 16+, and a terminal.

```sh
blood test
blood build -o bmatrix
./bmatrix
```

`q` quits. `p` pauses.

## Flags

```text
-a  asynchronous scroll
-b  bold some characters        -B  bold everything
-n  bold off (overrides -b/-B)
-o  old-style scrolling         -k  glyphs change as they fall
-c  halfwidth katakana          -m  lambda mode
-r  rainbow                     -s  exit on the first key
-L  lock (ignore q; default message "Computer locked.")
-u N   delay in 10ms units (default 4, so 40ms). 0 waits 1ms instead of spinning
-C color   blood, matrix, green, red, blue, white, yellow, cyan, magenta, black
--ascii    classic random glyphs
-M text    centered message
-h  help                        -V  version
```

With no `-C`, the tip is plasma and the trail is arterial red, clotting into dots eight cells back. `-C matrix` is the green fade. Any other `-C` is a flat color, tip still white. `-r` picks a color per cell and includes the tip. About one column in seven is a pure bleed of drops instead of a word.

## Keys

`a` toggles async. `b` `B` `n` set bold. `0`–`9` set the delay. `! @ # $ % ^ &` are red, green, yellow, blue, magenta, cyan, white. `r` rainbow, `k` mutate, `m` lambda, `L` lock, `p` pause. `q` and Ctrl-C quit, unless `-L`.

`-f`, `-l`, `-x`, and `-t` belong to the Linux console font and are rejected.

## Layout

`field.blood` is the screen model. `draw.blood` paints it through `pkg/terminal`. `options.blood` is the flag parser. Tests cover the gap countdown, async speeds, both character sets, the green ramp, and the message band.

MIT licensed. The motion and flags follow cmatrix; this program is a separate implementation.
