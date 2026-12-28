# tidy

[![check](https://github.com/CryptoYogiLLC/tidy-mac/actions/workflows/check.yml/badge.svg)](https://github.com/CryptoYogiLLC/tidy-mac/actions/workflows/check.yml)

**See where your Mac's disk went, and safely clear what development work leaves behind.**

![tidy scans a folder, ticks five merged worktrees, shows the commands and moves them to the Trash](docs/images/demo.gif)

*The real app, on a made-up home folder. The pointer was added afterwards.*

Coding agents leave worktrees, clones, scratch folders and containers everywhere. tidy finds them,
says which are safe to remove and why, and removes nothing until you confirm.

1. **Scan** any folder or the whole disk: what is big, what is new, what looks left over.
2. **Read the verdict** on each item: **safe**, **check** or **keep**, with the reason beside it.
3. **Tick, review, confirm.** You see the exact commands first. Folders go to the Trash.

tidy is written in [Blood](https://github.com/anomalyco/blood), a new programming language. I built it
with a coding agent over a Christmas weekend, and wrote up
**[what that was like and what went wrong](docs/building-with-blood.md)**.

[Install](#install) · [Use it](#use-it) · [What it will and will not delete](#what-it-will-and-will-not-delete) ·
[Privacy](#privacy-and-untrusted-repositories) · [Limits](#limits)

## What it shows

- **Home:** free disk, memory in use, what could be freed, and what tidy has freed so far.
- **Folder sizes:** scan any folder or the whole disk, then see what is big, what is new today, this
  week or this month, what grew since the last scan, and what looks left over.
- **Worktrees and branches:** which are in use, which are fully merged or pushed, and which hold work
  found nowhere else. Squash merges are recognised.
- **Containers and processes:** what is running, stuck, or started from a folder that is gone.
- **Caches and disks:** package caches, virtual disks, and space Docker could release.
- **Search notes:** notes and memories kept by Claude Code, Codex, Serena and Obsidian.

| Leftovers from a scan | The review before anything is removed |
| --- | --- |
| ![A list of leftovers, each marked safe or check with a reason](docs/images/leftovers.png) | ![Five items with the exact command for each, and Cancel and Clean up buttons](docs/images/review.png) |

It opens as a terminal screen or a Mac window, and scans only when asked. It can also copy a brief
that asks a coding agent to review leftovers before you delete them.

## Install

You need a Mac with Apple Silicon and macOS 15 or later. There is no ready-made download yet, so you
build it yourself.

**1. Get Apple's command line tools**, if you do not have them:

```sh
xcode-select --install
```

**2. Get Blood 0.0.25**, the version tidy is built with. This checks the download, then unpacks it into
`~/blood-0.0.25`:

```sh
cd ~
curl -fLO https://github.com/anomalyco/blood/releases/download/v0.0.25/blood-0.0.25-macos-arm64.tar.gz
echo "d480f13c805a11a829297fd5dcc9cb0cef71fbcbbacae87725dd3edaabdbe566  blood-0.0.25-macos-arm64.tar.gz" | shasum -a 256 -c - &&
  mkdir -p blood-0.0.25 && tar -xzf blood-0.0.25-macos-arm64.tar.gz -C blood-0.0.25
export PATH="$HOME/blood-0.0.25:$PATH"
```

**3. Build tidy:**

```sh
git clone https://github.com/CryptoYogiLLC/tidy-mac.git
cd tidy-mac
blood pkg fetch   # downloads the libraries pinned in package.lock
sh make-app.sh    # builds ./tidy and Tidy.app
```

**4. Open it:**

```sh
open Tidy.app     # the window
./tidy            # or the terminal screen
```

You can drag `Tidy.app` into Applications. To remove tidy, delete the `tidy-mac` and `blood-0.0.25`
folders, the app, and the files listed under [Privacy](#privacy-and-untrusted-repositories).

macOS already has an unrelated `/usr/bin/tidy`, so use the full path or rename the program when you
put it on your `PATH`.

## Use it

Start with **Find space to free** on the Home page, or open **Folder sizes** and pick where to scan.
Click a row to see why it got its verdict. **Tick all safe** selects only the safe ones, and **Review
and clean up** shows the commands before anything happens. If you are unsure about an item, **Copy
brief** gives a coding agent what it needs to check it for you.

The terminal screen does the same with the keyboard or mouse:

![The terminal screen listing worktrees with safe, check and keep verdicts](docs/images/terminal.png)

tidy looks for your repositories in `~/Projects`, `~/Developer`, `~/Code` and similar folders. If yours
are elsewhere, start it with `./tidy --root DIR`, or `./tidy --window --root DIR` for the window.

### Without a screen

```sh
./tidy --scan ~            # sizes, recent growth and leftovers in one folder
./tidy --scan /            # the same for the whole disk
./tidy --summary --sizes   # repositories, containers and caches
./tidy --list safe         # worktrees that can go, with the command for each
./tidy --brief             # a review request to paste into a coding agent
./tidy --json              # everything, for scripts
```

## What it will and will not delete

Nothing is removed until you tick it, read the exact commands and confirm.

- Every worktree, branch, container and folder is looked at again just before it is removed, and
  left alone if it is in use or differs from what you reviewed.
- Folders and files only ever go to the Trash, so the space comes back when you empty it. Your main
  folders, app data, virtual disks and anything outside your home folder (except `/tmp`) are refused.
- A worktree is **safe** only when its commits are merged or pushed, it has no uncommitted or hidden
  edits, local settings, ignored files that no build makes again, or other repositories inside, and
  nothing has used it for three days.
- Git keeps its record of a worktree in the Trash, so dragging it back restores it. That works until
  the record is cleared, by you in tidy or by Git after about three months.
- A folder is refused while a Git repository inside it, however small, holds commits or stashes found
  nowhere else, or while macOS hides part of it from tidy.
- When several clones of one repository could go, one is kept.
- Branches are deleted for good, but the log keeps the command that brings each one back. Git
  discards the commits themselves some weeks later if nothing else uses them.
- Containers are removed without their volumes, but files changed inside a container go with it.
  Docker images and volumes are never touched.
- The npm and pnpm caches are cleared for good, with those tools' own commands.
- Each removal is logged with undo steps in `~/Library/Logs/tidy-cleanup.log`.

A fact that could not be read counts as a reason to check, never as a reason to delete. Still, this
is a young tool that deletes files, so keep backups.

## Privacy and untrusted repositories

tidy makes no network connections of its own. It reads with `git`, `docker`, `ps`, `lsof`, `df`,
`vm_stat` and `sysctl`, opens the folder chooser with `osascript`, and copies with `pbcopy`. Docker
may be remote if you have set up a remote context. Process arguments are not shown, because they can
hold secrets.

A repository's own settings can make Git run programs. tidy turns off its hooks and file monitor, and
does not inspect a repository that defines its own filters or merge drivers.

Three kinds of file stay on your Mac, readable only by you: the log above, the last brief
(`~/Library/Logs/tidy-brief.md`) and the sizes from each scan
(`~/Library/Application Support/tidy/`). They contain folder names.

## Limits

- A squash-merged branch counts as merged when merging it again would change nothing and it left no
  file behind. Earlier versions of a merged file are not compared.
- Build folders such as `dist` count as replaceable. tidy looks for settings and key files in them,
  not for notes someone put there.
- "Pushed" means pushed as of your last fetch. tidy does not ask the server.
- "In use" means a process has its current folder there, or a container was started from it or mounts
  a folder in it. A file open in an editor started elsewhere is not noticed.
- Files that share storage as APFS clones are counted in full, so sizes can overstate what a removal
  frees.
- macOS hides some folders, such as the Trash. Full Disk Access for your terminal or Tidy.app
  includes them.
- Blood is pre-alpha and changes between versions. This builds with the version in `package.blood`.

## How it is put together

`src/judge.blood`, `src/clean.blood` and `src/parse.blood` hold the rules. They declare no access to
the system, so the compiler rejects any attempt to add it. `src/probe.blood` looks at the machine and
`src/remove.blood` is the only code that removes anything; each allows a fixed list of commands.
`src/desk.blood` writes the brief and the saved scans. The terminal and the window share one state in
`src/screen.blood`.

```sh
blood check && blood lint && blood test
```

## Licence

[MIT](LICENSE)
