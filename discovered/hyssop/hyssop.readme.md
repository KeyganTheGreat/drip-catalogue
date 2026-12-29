<a href="https://hyssop.dev"><img src="docs/img/banner.png" width="1000" alt="Hyssop, a PDF reader for the Mac with real Vim motions. Its window shows a paper with one sentence selected."></a>

Hyssop is a keyboard-driven PDF reader for papers and textbooks. It goes through the text by word, sentence and paragraph, as Vim does, and keeps highlights and notes in the PDF itself. More about it, with pictures and all keys, is at **[hyssop.dev](https://hyssop.dev)**.

## Install

It needs a Mac with Apple silicon and macOS 15 or later.

> [!NOTE]
> The first release, 0.1, is on its way. Until it is out, the download and Homebrew find nothing, and Hyssop is [built from source](#build-from-source).

**Download**: get the `.dmg` from the [latest release](https://github.com/nathanhoulamy/hyssop/releases/latest), open it, and drag Hyssop into Applications.

**Homebrew**:

    brew install --cask nathanhoulamy/tap/hyssop

**The first start**: Hyssop is not notarised by Apple, so macOS says that it could not verify it. We close that message, open System Settings, go to Privacy & Security, and choose `Open Anyway` beside Hyssop. An update may ask for it again.

### Build from source

This takes Xcode's command line tools and [Blood](https://github.com/anomalyco/blood) 0.0.25. What is built on the same Mac starts without the message above.

    git clone https://github.com/nathanhoulamy/hyssop.git
    cd hyssop
    tools/install.sh

The last line builds the application and puts it into `/Applications`. To try it without installing:

    blood pkg fetch
    blood build reader.main -o build/hyssop
    build/hyssop FILE.pdf

## First steps

`Cmd-o` opens a file, and `gf` finds any PDF of this Mac by a few letters of its name. These keys go a long way, and `g?` shows all of them over the page:

| Keys | |
|---|---|
| `j` `k` `Ctrl-d` `Ctrl-u` `gg` `G` | scroll, half a page, the first page and the last |
| `w` `)` `}` | show the cursor and go on by word, sentence, paragraph; `b` `(` `{` go back |
| `/` `n` `N` | search as we type, the next match, the one before |
| `v` `y` | select, copy; `yis` copies the sentence we are in |
| `s` `a` | highlight, write a note |
| `f` `gd` `Ctrl-o` | follow a link or a reference by its letters, go to the one under the cursor, come back |
| `gO` | the table of contents |
| `:w` `:q` | save the highlights and notes, close the tab |

Most of it works with the mouse and the menus as well. All keys are in [docs/keys.md](docs/keys.md), and settings, themes and the command line in [docs/settings.md](docs/settings.md).

## Small and fast

Measured on 29 December 2026 on a MacBook Air with M4 and 16 GB, macOS 27.3, on its 60 Hz screen, all in one session:

| | Hyssop | Preview | Skim | Sioyek |
|---|---|---|---|---|
| Opening a paper, until its first page is sharp | 350 ms | 510 | 780 | 970 |
| Pictures a second, scrolling with the key held down | 60 | 30 | 30 | 30 |
| Memory with ten documents open | 190 MB | 840 | 600 | 2740 |
| Size of the application | 7 MB | in macOS | 22 | 68 |

For size alone: PDF Expert has 229 MB and Acrobat 2.6 GB.

These are medians of 10 starts, 3 films and 5 rounds with ten documents. The paper has 15 pages, and the application was closed before. The key repeats as quickly as macOS allows. With a trackpad all four come near 60, and Preview takes less processor time for the same scrolling.

Sioyek may do better than this: its build for the Mac is made for Intel and runs translated.

## Good to know

- **Our files**: nothing is written before `:w`, or before we answer Save when a document closes. Highlights and notes are standard annotations, so other readers show them. A crash while saving leaves the old file or the new one.
- **Signed, encrypted and damaged PDFs**: saving into a signed PDF makes other readers say that it was changed after signing, and a certified one, as many government documents are, loses its certificate, so Hyssop asks before the first save. `:w copy.pdf` keeps the original as it is. Encrypted and damaged PDFs can be read, as far as they open, but not saved into.
- **Privacy**: Hyssop has no account and sends nothing. Each PDF is read by a process of its own, in a sandbox that cannot write files, start programs or use the network.
- **Our own setup**: themes and keys are text files in `~/.config/hyssop`. An AI agent can write them for us, beginning with `hyssop guide`.
- **What it cannot do**: open a PDF that needs a password, fill in forms, sign, change the text or the order of the pages, or find text in a scan that has none.
- **To remove it**: delete the application, `~/.config/hyssop`, and the settings with `defaults delete org.hyssop.Hyssop`.
- **It is young**: a copy of what matters is a good idea, and [an issue](https://github.com/nathanhoulamy/hyssop/issues) is welcome when something is wrong.

## For developers

Hyssop is written in Blood, on the PDF engine [sanguina](https://github.com/rafadc/sanguina). [CONTRIBUTING.md](CONTRIBUTING.md) says how the code is organised and checked, and [AGENTS.md](AGENTS.md) is the short way in, for people and for agents.

MIT licence, see [LICENSE](LICENSE). What others have made is listed in [THIRD-PARTY-NOTICES.md](THIRD-PARTY-NOTICES.md).
