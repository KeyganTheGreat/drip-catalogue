# Devspace

Find which projects, Git worktrees and build artifacts are filling your disk.
Devspace is a read-only terminal explorer for Linux and macOS, written in
[Blood](https://blood-lang.org/). It runs locally without a daemon or account.

```sh
devspace ~/code
```

```text
  DEVSPACE  /home/me/code
  18.0 GiB allocated  ·  15.2 GiB artifacts  ·  138204 files

  [Projects]    Artifacts  1/3
›     9.0 GiB  ━━━━━·····  worktree    api-fix
      6.4 GiB  ━━━━······  git         storefront
      2.6 GiB  ━━········  package     experiments/cli

  /home/me/code/api-fix
  44360 files  ·  8.1 GiB in artifacts

  ↑↓ move   Enter inspect   Tab artifacts   / filter   q quit
```

## Install v0.1.0

Download your archive and [SHA256SUMS.txt](https://source.tanstack.com/@hapwi/devspace/releases/download/v0.1.0/SHA256SUMS.txt)
from the [Source release](https://source.tanstack.com/@hapwi/devspace/releases/tag/v0.1.0).

| Platform | Archive |
| --- | --- |
| Linux x86-64-v3, glibc 2.34+ | [devspace-v0.1.0-linux-x86_64.tar.gz](https://source.tanstack.com/@hapwi/devspace/releases/download/v0.1.0/devspace-v0.1.0-linux-x86_64.tar.gz) |
| macOS 15+ on Apple Silicon | [devspace-v0.1.0-macos-arm64.tar.gz](https://source.tanstack.com/@hapwi/devspace/releases/download/v0.1.0/devspace-v0.1.0-macos-arm64.tar.gz) |

From the download directory, run the following in a shell. Change `platform`
to `macos-arm64` on a Mac. Check `command -v devspace` before installing.
If another tool already uses this name, install as `devspace-du` instead.

```sh
platform=linux-x86_64
name="devspace-v0.1.0-$platform"
grep -F "  $name.tar.gz" SHA256SUMS.txt | shasum -a 256 -c - &&
  tar -xzf "$name.tar.gz" &&
  mkdir -p "$HOME/.local/bin" &&
  install -m 755 "$name/devspace" "$HOME/.local/bin/devspace"
```

On Linux, `sha256sum -c -` also works in place of `shasum -a 256 -c -`.
Add `$HOME/.local/bin` to your PATH if needed. The macOS binary is ad-hoc
signed and unnotarized. If Gatekeeper blocks the download, build from source.

## Use

```sh
devspace                          # explore the current directory
devspace ~/code                   # explore a folder of repositories
devspace scan ~/code              # artifact totals and ten largest projects
devspace projects ~/code          # all projects, largest first
devspace artifacts ~/code         # individual artifact directories
devspace scan ~/code --json       # full report for scripts
devspace ~/code --exclude .git --exclude .cache --apparent-size
```

With no command, Devspace opens the explorer when stdin and stdout are
terminals. Piping output, passing `--plain`, or setting `TERM=dumb` selects
the summary. Set `NO_COLOR` to disable styling. Use `--` before a path named
like a command or starting with a dash.

| Key | Action |
| --- | --- |
| ↑ / ↓ or k / j | Move by one row |
| Page Up / Page Down, g / G | Move by page, or jump to the first / last row |
| Enter or → | Inspect the selected project's artifacts |
| Tab | Switch between all projects and all artifacts |
| / | Filter by path, kind or category using ASCII text. Enter applies, Esc clears |
| b or ← | Return to projects |
| q | Quit |

## How accounting works

- Each directory with a `.git` directory, Git pointer file or recognized
  [manifest](classify.blood) starts a project. Nested packages own their
  own files. A Git marker takes precedence over a package manifest.
  Paths outside projects share the `other` row.
- A `.git` file pointing into `/worktrees/` or `/modules/` identifies a
  linked worktree or submodule by convention. Devspace reads up to 4 KiB
  of that pointer and never follows it. Shared Git data counts where it
  lives on disk. Excluding `.git` also disables Git marker detection.
- Devspace recognizes Node dependencies, web and Python caches, virtual
  environments, Cargo targets, Swift builds, Blood stores, Gradle and Dart
  caches, coverage and common build folders. The outermost artifact owns
  its contents, including nested packages. Labels are heuristics. Inspect
  files before deciding what to remove. Devspace never deletes anything.
- By default sizes sum regular files' allocated 512-byte blocks.
  `--apparent-size` sums logical lengths. Directory metadata, symlinks and
  special files are excluded. Each hard-linked file counts once, under the
  first path visited. Shared clone blocks, snapshots, compression and open
  files make actual free space after deletion unpredictable.
- Pick a real directory as the root. Traversal skips symlinks and other
  devices. `--exclude NAME` skips exact, case-sensitive names at every
  level. A scan is a live view. Concurrent changes, permission errors,
  unsupported names, file descriptor limits or depth beyond 256 can yield
  a partial report. Devspace shows up to five example locations.

## JSON and exit codes

`scan --json` returns `root`, `metric`, `bytes`, `artifact_bytes`, `files`,
`projects`, `artifacts`, `duplicate_links`, `other_devices`, `errors` and
`issues`. Sizes are integer bytes. Artifact bytes are included in the project
total. The `projects --json` and `artifacts --json` commands return just the
corresponding arrays. Paths use the supplied root, so relative scans return
relative paths. Diagnostics go to stderr.

```sh
devspace artifacts ~/code --json | jq '.[:5] | .[] | {path, bytes}'
```

| Exit | Meaning |
| --- | --- |
| 0 | Completed |
| 1 | Cannot open the root or an I/O failure |
| 2 | Invalid arguments |
| 3 | Partial report. Check stderr or the full report's `issues` |

## Build and contribute

[TanStack Source](https://source.tanstack.com/@hapwi/devspace) is the
canonical repository. [GitHub](https://github.com/hapwi/devspace) is a mirror.
Use Blood 0.0.22 and Clang 16+ or Apple's Command Line Tools. Blood is
pre-alpha, so the manifest pins the compiler. The small POSIX bridge in
[posix.c](posix.c) supplies directory handles and block counts.

```sh
git clone https://source.tanstack.com/@hapwi/devspace.git
cd devspace
blood build -o devspace
./devspace scan .
```

For changes, run `blood test`, `blood check` and `blood lint`. To build
and test a release archive on the current platform, run
`./scripts/package.sh` with Python 3.9+ installed. The integration tests
use temporary directories and pseudo-terminals. No Python runtime is
required for the app.

[MIT license](LICENSE)
