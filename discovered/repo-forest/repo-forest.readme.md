# repo-forest

A command-line tool that will draw all your local Git repos as a forest, in one HTML file.

**Current state:** early. It does not draw anything yet. It reads the Git status of the folders you give it, many at once, and prints one line for each:

```console
$ build/repo-forest ~/code/site ~/code/api ~/code/slow
/home/me/code/site: main, +1 -2, 0 uncommitted
/home/me/code/api: main, no upstream, 4 uncommitted
/home/me/code/slow: error: timed out
```

- `+1 -2` means one commit ahead of the upstream branch and two behind, as of the last fetch. `+? -?` means Git cannot compare them, for example because the upstream branch is gone.
- `uncommitted` counts changed, conflicted and untracked files.
- A repo that takes longer than 10 seconds is stopped.
- Your repos are only read, never changed.

It runs on Linux (x86-64) and is meant to run on Macs with Apple silicon and macOS 15 or newer. It needs `git`.

## Build and test

repo-forest is written in [Blood](https://github.com/anomalyco/blood), which is pre-alpha, so the compiler version is fixed in `package.blood`. You need `curl`. On Linux you also need Clang 16 or newer, glibc 2.27 or newer and a CPU with AVX2. On macOS you need the Xcode Command Line Tools.

| Command | What it does |
|---|---|
| `scripts/install-blood.sh` | Downloads Blood into `.toolchain`, about 140 MB, and checks it against `scripts/blood.sha256` |
| `scripts/test.sh` | Checks, lints and tests the code |
| `scripts/build.sh` | Builds `build/repo-forest` |
| `tests/smoke.sh build/repo-forest` | Runs the built program on ten temporary repos |
| `scripts/check-clean-linux.sh` | Does the same in a clean Ubuntu 22.04 container. Needs Docker |

The built Linux program needs glibc 2.34 or newer. Blood keeps its cache in `~/.cache/blood`.
