<div align="center">

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="docs/logo-dark.svg">
  <img src="docs/logo-light.svg" alt="" width="96" height="96">
</picture>

# BloodVault

[![Written in Blood](https://img.shields.io/badge/Written_in-Blood-a31d32?style=flat-square)](src/main.blood)

A native Windows app for folders of Markdown notes, written in [Blood](https://github.com/anomalyco/blood). It opens an Obsidian vault as it is: plain `.md` files, `[[wikilinks]]`, `#tags` and YAML frontmatter. One executable, no browser engine, no account.

![A note with its backlinks and tags](docs/vault.png)

</div>

## What it does

BloodVault reads every note in a folder into memory when it opens. Search, backlinks and tags come from that index, so they cover the whole vault from the first keystroke.

![Search over 5,000 notes](docs/search.png)

- Search by name, folder, text and `#tag` in one box. Each result shows the line that matched. The time under the list is measured on every keystroke.
- Backlinks for the open note, with the line that links to it. Click one to jump to that line.
- Reading view, plain text editor and a split view of both. `Ctrl+E` switches.
- Headings, lists, task boxes you can tick, quotes, code blocks, tables, links and frontmatter in the reading view.
- Tabs, back and forward history, find in note, and a tag list that filters the sidebar.
- Renaming a note rewrites the links that point to it. A link to a note that does not exist creates it.

![Split view](docs/editor.png)

Saving writes to a temporary file and swaps it in. If another program changed the note since you opened it, BloodVault asks before it writes. Line endings and the byte order mark stay as they were.

![Notes under a tag](docs/tags.png)

## Keys

| Key | Action |
| :--- | :--- |
| `Ctrl+K`, `Ctrl+P` | Search or jump to a note |
| `Ctrl+E` | Switch between reading and editing |
| `Ctrl+N`, `F2` | New note, rename note |
| `Ctrl+S` | Save |
| `Ctrl+F`, `F3`, `Shift+F3` | Find in note, next, previous |
| `Alt+Left`, `Alt+Right` | Back, forward |
| `Ctrl+Tab`, `Ctrl+W` | Next tab, close tab |
| `Ctrl+B`, `Ctrl+I` | Bold, italic |
| `Ctrl+\` | Show or hide the sidebar |
| `Ctrl+R`, `F5` | Read the folder again |
| `Ctrl+O` | Open another folder |

`Ctrl` with a click, or the middle button, opens a link or a result in a new tab.

## Download

Get `bloodvault.exe` from the [latest release](https://github.com/DevModee/BloodVault/releases/latest) and run it. There is no installer. It needs 64-bit Windows and the [Microsoft Visual C++ runtime](https://aka.ms/vs/17/release/vc_redist.x64.exe), which many PCs already have. The file is not signed, so SmartScreen may warn the first time. Its SHA-256 is in the release.

## Build

You need Blood 0.0.25, and Clang and LLD 22 for the native part of its UI package.

```sh
blood build -o dist/bloodvault.exe
dist/bloodvault.exe path/to/vault
```

Without a folder it opens the last one, or asks. Run the tests with `blood test src`.

## Measurements

BloodVault 0.1.0 and Obsidian 1.16.2 on the same 5,000 generated notes (10 MB). Ryzen 5 5600G with its integrated graphics, 16 GB, Windows 11 Pro 26200, Blood 0.0.25, December 28, 2026.

| | BloodVault | Obsidian |
| :--- | ---: | ---: |
| Size on disk | 2.9 MB | 406.4 MB |
| Start to first window, median of 5 | 116 ms | 744 ms |
| Start to the vault on screen, median of 5 | 294 ms | 1,106 ms |
| First index of 5,000 notes, median of 5 | 101 ms | 5,181 ms |
| Text search, median of 5 queries | 2.0 ms | 43.2 ms |
| Memory at rest, sum of working sets | 156 MB | 567 MB |
| Private memory at rest | 193 MB | 460 MB |
| Processes | 1 | 4 |

[Every sample](bench/results-0.1.0-2026-12-28.jsonl). To repeat it, close Obsidian, `pip install psutil pillow`, build, and run:

```sh
python bench/bench.py --out bench/results.jsonl
```

What the numbers mean:

- The [generator](bench/generate_vault.py) writes the same bytes every time. Both apps returned the same number of notes for each query.
- Obsidian ran with an empty profile and no plugins. Your vaults and settings are not touched.
- Starts are warm: one unrecorded start came first, so files were in the system cache and Obsidian had its own index saved. Its first index, without that cache, is the separate row.
- Obsidian indexes more than BloodVault does, such as headings and blocks, and it keeps the result for the next start. BloodVault reads everything again each time.
- The search row compares BloodVault's search function with Obsidian's search pane, from setting the query until the pane reports that it finished. Obsidian also collects every match inside each note. BloodVault's figure leaves out drawing the frame.
- BloodVault's search figure is from [12 later runs](bench/results-0.1.0-search-2026-12-28.jsonl) of the released code. The full run gave 1.8 ms, before a last change that picks a more useful line for each result.
- BloodVault keeps the text of every note in memory, plus a case-folded copy for searching.
- Radeon Anti-Lag was off. With it on, the AMD driver (31.0.21925.1001) keeps a thread of its own busy and any Direct3D 12 window made with Blood's `ui` uses a full core at rest. Turning Anti-Lag off in the AMD settings brings that to zero. Obsidian does not show this.

## What stays inside the folder

Every path goes through one function that refuses `..`, absolute paths, drive letters, alternate streams and device names. A `[[../../secret]]` link does nothing. Junctions and symbolic links are not followed. `node_modules` and every folder whose name starts with a dot, such as `.git` and `.obsidian`, are skipped.

Only `http` and `https` links open, in your browser. `javascript:`, `file:` and program paths are refused. BloodVault makes no network requests of its own. The only thing it writes outside the vault is the path of the last folder, in `%APPDATA%\BloodVault\last-vault.txt`.

## Limits of 0.1

- Not here yet: the graph view, plugins, sync, images and embeds, canvas files, block references, and deleting or moving notes from the sidebar.
- The editor shows Markdown as text with colors. There is no live preview while typing in it, the split view does that.
- Notes changed by other programs show up after `F5`. Saving checks the file on disk every time.
- Windows x64 only. The source has no Windows code of its own, but `ui` in Blood 0.0.25 needs Wayland, FreeType and `wgpu-native` headers from a Linux machine, so the cross build from Windows stops at `include directory /usr/include/freetype2 resolves outside package root`. A Linux build has not been tried.
- Blood itself is before 1.0 and calls its Windows UI experimental.

## License

[MIT](LICENSE)
