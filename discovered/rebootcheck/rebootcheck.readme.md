# rebootcheck

Before you reboot Linux, check that every driver loaded now also exists for the kernel that boots next.

Project page: <https://burnaviour.github.io/rebootcheck/>
It only reads. **Experimental**: written in [Blood](https://blood-lang.org/), a pre-alpha language.

```
$ rebootcheck
running 7.0.0-56-generic, checking 99.0.0-1
MISSING for 99.0.0-1: 5 of 213 loaded modules
  nvidia
  ...
```

(Output from a replayed breakage.)

## Build

Needs [Blood](https://blood-lang.org/) 0.0.25 and Clang 16 or newer.

```
git clone https://github.com/Burnaviour/rebootcheck && cd rebootcheck
blood test
blood build --release -o rebootcheck
sh check.sh
```

## Use

`rebootcheck` checks the newest installed kernel; `rebootcheck VERSION` checks another.
`REBOOTCHECK_ROOT=/mnt` checks a mounted system.
Exit status: 0 nothing missing, 1 something missing, 2 could not check.

## What it does not check

- Which kernel your boot menu will really pick: it assumes the newest.
- The initramfs, Secure Boot signatures, or that the driver matches its user-space libraries.
- Drivers that are not loaded right now, such as for unplugged hardware.

Tried only on Ubuntu 24.04.

## Licence

MIT
