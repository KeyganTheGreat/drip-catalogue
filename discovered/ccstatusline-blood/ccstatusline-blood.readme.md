<div align="center">

# ccstatusline-blood

*A Blood port of [ccstatusline](https://github.com/sirmalloc/ccstatusline)*

[![License: MIT](https://img.shields.io/badge/License-MIT-blue.svg)](LICENSE)

English | [日本語](README.ja.md)

</div>

ccstatusline-blood is a port of [ccstatusline](https://github.com/sirmalloc/ccstatusline), a tool for building your own Claude Code status line, to the programming language [Blood](https://blood-lang.org).

It is based on [ccstatusline-rust](https://github.com/dominion525/ccstatusline-rust), a Rust port of the same tool, and was made to compare the two languages.
Both show the same status line, so you can compare the amount of code, the speed, and the time that builds and tests take.

For everyday use, try ccstatusline-rust instead. It has a configuration screen, and you can install it with Homebrew and other tools.

## What it does

- Shows all 103 widgets of ccstatusline 2.2.34, and one of its own with the version of this port
- Supports 16 colors, 256 colors, truecolor, gradients, Powerline and multiple lines
- Shares its settings file and caches with ccstatusline, so the settings you have work as they are

## Quick Start

There are no prebuilt binaries, so build it from source.

You need Blood 0.0.30 and Clang. On macOS, Clang comes with the Xcode Command Line Tools.

```sh
# Install Blood
curl -fsSL https://blood-lang.org/install.sh | sh -s -- --version 0.0.30
export PATH="$HOME/.blood/bin:$PATH"

# Build
git clone https://github.com/dominion525/ccstatusline-blood.git
cd ccstatusline-blood
blood build --opt 2 -o build/ccstatusline-blood
```

Don't use `--release`. With Apple clang 21, a bug in Blood can make the program calculate wrong results ([anomalyco/blood#14399](https://github.com/anomalyco/blood/issues/14399)).

Add the absolute path of the program to `~/.claude/settings.json`:

```json
{
  "statusLine": {
    "type": "command",
    "command": "/path/to/ccstatusline-blood",
    "padding": 0
  }
}
```

Your settings are in `~/.config/ccstatusline/settings.json`. If there is no such file, the first run writes one with the defaults.
To use another file, add `--config <path>` to the command.

## Documentation

The widgets and their options work as in ccstatusline, so its [usage guide](https://github.com/sirmalloc/ccstatusline/blob/main/docs/USAGE.md) covers them.
Anything you save on the configuration screen of ccstatusline or ccstatusline-rust works here too.

## Compatibility

ccstatusline-blood follows ccstatusline 2.2.34. Two things are different on purpose, as in ccstatusline-rust:

- If Git fails, you see `(git error)` rather than a clean working tree
- Reset times support the 20 locales in ccstatusline's menu

These are different from ccstatusline-rust:

- There is no configuration screen
- It has been tested on macOS with Apple Silicon and on Linux (x86-64 and arm64)
- It only supports TLS 1.3. Behind a proxy that stops at TLS 1.2, it can't get the usage limits or the status of Claude
- It checks servers against the certificates that the operating system trusts, not a built-in list
- No widget tells you about new versions. `ccstatusline-blood-version` only shows the version of this port

## Comparison

The Rust port runs about 1 ms faster, and both use about the same memory.
Builds took less time in Blood, and tests took less time in Rust.

| | Blood | Rust |
|---|---:|---:|
| Run: model name only | 11.3 ms | 10.4 ms |
| Run: Git and a transcript | 12.1 ms | 11.3 ms |
| Run: a transcript of 56 MB | 62.0 ms | 60.7 ms |
| Peak memory: a transcript of 56 MB | 10.6 MB | 10.5 MB |
| Build: from scratch | 20.0 s | 51.3 s |
| Build: after one change | 0.6 s | 23.2 s |
| Tests: from scratch | 55.4 s | 23.2 s |
| Tests: after one change | 34.4 s | 5.8 s |
| Tests: nothing changed | 27.8 s | 3.1 s |
| Program size | 4.5 MB | 5.1 MB |
| Lines of code | 9,821 | 13,627 |
| Characters of code, without whitespace | 369,206 | 355,692 |

How this was measured:

- On an Apple M4 with 10 cores and 32 GB of memory
- With Blood 0.0.30 and `--opt 2`, and a release build of Rust 1.101.0. The Rust build includes LTO, an optimization that takes time
- Run times are medians, of 100 runs for the first two rows and 22 for the transcript of 56 MB
- Build and test times are from a single run
- Blood has 481 tests and Rust 557. Neither time includes the comparison with recordings described under Tests
- Lines and characters leave out tests, blank lines, comments, and the tables of character widths and time zones. For Rust, they also leave out the files for what this port doesn't have, such as the configuration screen
- Part of the difference in lines is their length: 989 lines have more than 100 columns in Blood, and 1 in Rust

## Tests

```sh
# Run the tests
blood test

# Compare with recordings of ccstatusline. Needs Ruby, Git and Jujutsu
ruby scripts/parity.rb build/ccstatusline-blood
```

The recordings in `tests/fixtures/parity.json` show what ccstatusline 2.2.34 did in 3,343 cases with different settings and input.
The output of this port matches all of them.

## Acknowledgments

The widgets, the Powerline themes and the settings format were all designed in ccstatusline.
Thank you to Matthew Breedlove, who created it, and to everyone who contributes to it.

This is an independent port, not an official ccstatusline release.

## License

[MIT](LICENSE)
