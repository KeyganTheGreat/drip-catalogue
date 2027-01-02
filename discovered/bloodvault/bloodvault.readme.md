<div align="center">

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="docs/logo-dark.svg">
  <img src="docs/logo-light.svg" alt="" width="96" height="96">
</picture>

# BloodVault

[![Written in Blood](https://img.shields.io/badge/Written_in-Blood-a31d32?style=flat-square)](src/main.blood)
[![GitHub stars](https://img.shields.io/github/stars/DevModee/BloodVault?style=flat-square&label=Stars&color=a31d32)](https://github.com/DevModee/BloodVault/stargazers)

A native app for folders of Markdown notes, written in [Blood](https://github.com/anomalyco/blood). It opens an Obsidian vault as it is: plain `.md` and `.markdown` files, `[[wikilinks]]`, `#tags` and YAML frontmatter. One executable, no browser engine, no account.

![A note with its backlinks and tags](docs/vault.png)

If BloodVault is useful to you, consider [giving it a star on GitHub](https://github.com/DevModee/BloodVault) ⭐ It helps other people find it.

</div>

## What it does

BloodVault reads every note in a folder into memory when it opens. Search, backlinks and tags come from that index, so they cover the whole vault from the first keystroke.

![Search over 5,000 notes](docs/search.png)

- Search by name, folder, text and `#tag` in one box. Each result shows the line that matched. The time under the list is measured on every keystroke.
- Backlinks for the open note, with the line that links to it. Click one to jump to that line. Below them, the lines that name the note without a link, each with a button that links it.
- Obsidian [bases](#bases): tables, lists, cards and boards made from the properties of your notes.
- Scripts written for [DataviewJS](#dataviewjs), off until you allow them in a vault.
- Reading view, editor and a split view of both. `Ctrl+E` switches.
- Headings, lists, task boxes you can tick, quotes, callouts, code blocks, tables, links and frontmatter in the reading view. Drag to select text and copy it.
- Code blocks are colored for Rust, JavaScript, TypeScript, Python, shell, JSON, C, SQL, YAML, TOML, Swift, Kotlin, diff and Blood.
- Find and replace in the open note, one match or all of them.
- Runs the [Obsidian plugins](#obsidian-plugins) whose commands edit the open note.
- An optional [AI assistant](#ai-assistant) with your own key or a local model. It is off until you choose a provider, and it shows every change before writing it.
- `Ctrl+P` lists every command of the app with its key.
- Dark and light theme. **Settings** (`Ctrl+,` or the gear in the sidebar) has the theme, the folder, the AI, the scripts and the plugins.
- Tabs, back and forward history, a closed tab can be reopened, and a tag list that filters the sidebar.
- The tabs you left open in a vault are open when you come back to it, each at the line where you were reading.
- Renaming a note rewrites the links that point to it. Give the new name with folders to move it. A link to a note that does not exist creates it.
- Right-click a tag in the tag list to rename it in every note, with the tags nested in it.
- Deleting a note asks first and moves it to `.trash` inside the vault.
- What other programs change in the folder shows up when you come back to the window.

## Dataview

Open a note with a `dataview` block or type a query in `Ctrl+K`. In the palette, use the arrow keys or wheel to move through results and Enter to open a note. The checkbox writes back to the original task. The query itself is never saved by the palette.

![A table, tasks and links in a field journal](docs/dataview.png)

```dataview
TABLE owner AS Lead, stage AS Status, due AS Deadline
FROM #field AND -"Archive"
WHERE due AND due >= date(today)
SORT due ASC
LIMIT 10
```

![A query typed directly in the palette](docs/palette.png)

- `LIST`, `TABLE` and `TASK` read the saved index. Sources include nested tags, quoted folders, links to `[[Note]]`, `outgoing([[Note]])`, parentheses, `and`, `or` and `-`.
- Use flat frontmatter, `key:: value` or `[key:: value]`, comparisons, `contains`, ISO dates and `date(today)`. Task rows expose `text`, `line` and `completed`.
- Supported file fields include `name`, `link`, `path`, `folder`, `ext`, `size`, `day`, `ctime`, `cday`, `mtime`, `mday`, `tags`, `etags`, `aliases`, `inlinks` and `outlinks`.
- This is a subset of [Dataview](https://blacksmithgu.github.io/obsidian-dataview/queries/query-types/). Use clauses in the order above. Unsupported query syntax leaves the block visible with an explanation.

### DataviewJS

`dataviewjs` blocks stay as code until you press `Ctrl+P` and pick **Allow the DataviewJS scripts of this vault**. The choice is kept outside the vault, so a vault from someone else never arrives with its scripts allowed.

![A script that builds a table and a task list](docs/dataviewjs.png)

```dataviewjs
const books = dv.pages("#book").where(b => b.rating)
dv.header(3, `${books.length} books`)
dv.table(["Book", "Rating"], books.sort(b => b.rating, "desc").map(b => [b.file.link, b.rating]))
dv.taskList(books.file.tasks.where(t => !t.completed))
```

- A script reads the properties, tags, links and tasks of the saved notes and writes Markdown. It cannot read the body of a note, change one, or reach files or the network. Ticking a box of `dv.taskList` changes the note that has the task.
- It has `dv.pages`, `page`, `current`, `pagePaths`, `array`, `header`, `paragraph`, `span`, `el`, `list`, `table`, `taskList`, the `markdown` versions of the last three, `fileLink`, `sectionLink`, `date`, `duration`, `compare` and `equal`, and the array methods of Dataview. Dates have the everyday part of Luxon, such as `plus`, `diff`, `startOf` and `toFormat`.
- `document`, `app`, `moment`, `dv.container`, `dv.view`, `dv.io`, `dv.query` and inline `$=` scripts are not there. A script that uses one stays on screen as code with the reason.
- Scripts run again when a note is saved. One that takes more than two seconds or 64 MB is stopped and waits until its code changes.

## Bases

A `.base` file opens in a tab of its own, and `![[Books.base]]` or `![[Books.base#To read]]` shows it inside a note. A `base` code block works too. Click the name of a view to switch to it. **Split** shows the YAML next to the result.

![A base with four views](docs/bases.png)

- Table, list, cards and board views, with filters, formulas, sorting, groups, limits and the summaries in the footer.
- Formulas have the operators of Obsidian and most of its functions for text, numbers, dates, lists, links and files.
- A table that does not fit its pane shows each note as a block with every property.
- Cards and boards are drawn as text, one property under the other, without covers or drag and drop.
- Not supported: the map view, regular expressions, `html()`, `image()`, `icon()`, `random()` and `file.properties`. Only Markdown notes are listed, not attachments. A base that uses something BloodVault does not know shows what it is and no rows, so a wrong list never looks right.
- To create, rename or delete a `.base` file, use another program. BloodVault edits the ones that exist.


## Writing

The editor shows the note formatted while you type. Only the paragraph under the cursor shows its Markdown symbols, so you fix a link or a heading where you are.

![The formatted editor](docs/live.png)

Type `[[` and it offers the notes of the vault. `![[` offers pictures and notes. Notes are saved on their own a moment after you stop typing, when you switch tabs and when you close the window. The split view shows the source on one side and the result on the other.

![Split view](docs/editor.png)

Open `Ctrl+P` and choose **Outline of this note** to filter the headings in the current buffer. Links such as `[[Plan#Week#Monday]]`, `[[#Monday]]`, `[[Plan#^decision]]` and `[Monday](Plan.md#Monday)` jump to the requested section or block.

Use the copy button at the top right of a rendered `text` or code block to copy its contents. It keeps tabs and line breaks and leaves out the Markdown fences.

Reading view hides paired `%%comments%%` and trailing block IDs, highlights `==marked text==` and lists single-line footnote definitions below the note. Comments are still part of the Markdown file and searchable text. They are visible if you share the source.

Paste a clipboard PNG into the editor with `Ctrl+V` on desktops that support image clipboard access. BloodVault writes a new attachment and inserts its wiki link. It reads `attachmentFolderPath` from `.obsidian/app.json` and defaults to the vault root. Undo removes the link and leaves the file in place.

On Linux, BloodVault uses `wl-paste` (from `wl-clipboard`) on Wayland or `xclip` on X11 for PNG paste in notes and Canvas.

Select text in Edit or Split and pick **Move the selection to a new note** in `Ctrl+P`. The new note gets the text and a link stays in its place.

### Local recovery

Before replacing a note, BloodVault saves the previous bytes once per five-minute interval. Open `Ctrl+P`, choose **Recover a previous version of this note** and pick a time to open a separate copy. History is keyed by vault and note path. Moving a note starts a new history at the destination.

The files are plain Markdown in the user configuration directory under `BloodVault/recovery` (`%APPDATA%\BloodVault\recovery` on Windows). Opening the vault or browsing its history removes copies at least seven days old. If writing a recovery copy fails, the editor keeps the draft open. The 8 MiB note limit includes the byte order mark and line endings.

## Tasks, daily notes and templates

Open the month with the calendar icon or `Ctrl+Shift+D`. Dots mark existing daily notes. Click a date to open it or create it from the configured template. Today and `Ctrl+D` go straight to the current day. The calendar reads Daily Notes, daily overrides in Periodic Notes and Calendar's explicit first weekday. The fallback is Monday.

![The month view over existing daily notes](docs/calendar.png)

`Ctrl+Shift+L` lists every open task box of the vault, grouped by note. Tick one there or jump to its line. In the editor, `Ctrl+L` ticks or unticks the task under the cursor.

![Task list](docs/tasks.png)

`Ctrl+D` opens the note of today and makes it if it is not there. `Ctrl+Shift+I` inserts a template where the cursor is. Both use what the vault already has in `.obsidian` for daily notes and templates (folder, date format, template). Without that, the daily note goes in the root as `YYYY-MM-DD.md`, templates come from a folder called `Templates`, and `Templates/Daily.md` starts each day. `{{title}}`, `{{date}}`, `{{time}}` and `{{date:FORMAT}}` are filled in.

Templater's `templates_folder` takes precedence when configured. Daily notes and inserted templates understand `tp.file.title`, `tp.file.folder()`, `tp.file.folder(true)`, `tp.file.creation_date()`, a single `tp.file.cursor()`, and `tp.date.now`, `tomorrow` and `yesterday`. Use quoted Moment formats and a day offset, for example `<% tp.date.now("YYYY-MM-DD", -7) %>`. Single-unit ISO offsets in days, weeks, months and years work too. The date functions use the local clock. Core `{{date}}` uses the chosen journal day. Unsupported expressions, unavailable birth dates and scripts stay in the text.

## Kanban

A note with `kanban-plugin` in its frontmatter opens as a board in Read mode. Headings are columns. Drag a task to another position or click the box to change its status. Use Shift and the wheel to reach more columns. Edit or Split shows the Markdown, including long descriptions, the archive and the plugin settings.

![Moving fieldwork between columns](docs/kanban.png)

## Formulas, charts and diagrams

All of it is drawn by the app itself, with no web view.

![Formulas, highlighted code, a pie chart and a bar chart](docs/charts.png)

Formulas are written in TeX, between `$` in a line or between `$$` on their own: fractions, roots, powers, subscripts, sums, Greek letters and the usual signs. Matrices and other environments stay as code, and a price such as `$5` stays a price.

Mermaid `pie` and `xychart-beta` blocks become charts.

The same note in the light theme:

![The light theme](docs/light.png)

Mermaid flowcharts:

![A Mermaid flowchart](docs/mermaid.png)

`graph` and `flowchart` in the four directions, the common node shapes, solid, dotted and thick lines, and text on them. A flowchart with `subgraph`, and any other kind of diagram, stays on screen as code.

## Folders and note embeds

Use `Ctrl+Shift+N` or the New folder command to create a folder. Right-click a folder in the sidebar to rename, move or delete it. Deletion asks for confirmation and moves the entire folder to `.trash`. Moving a folder updates open tabs and rewrites resolved wiki and inline Markdown links. BloodVault skips code examples and reports any notes it could not update.

Put `![[Note]]` or `![[Note#Heading]]` on its own line to show a saved note or section. The title opens the source. Task boxes belong to that source. Only one level expands, so a reference back to the first note stays a link.

## JSON Canvas

BloodVault includes JSON Canvas support from [mikesmullin](https://github.com/DevModee/BloodVault/pull/2). Open a `.canvas` file in the sidebar to zoom, pan, move or resize nodes, delete a selection or paste a picture. Board edits are saved to the original file. After an external edit, refresh with `F5`. Reloading the external version clears that board's undo and redo history. If saving conflicts, use `Ctrl+S` to choose a version before closing.

## Graph and pictures

`Ctrl+G` draws the whole vault as a graph: one point for each note, one line for each link. Drag to move, use the wheel to zoom and click a point to open its note.

![Graph of 330 notes](docs/graph.png)

Pictures of the vault show in the reading view, written as `![[photo.png]]`, `![[photo.png|300]]` to set a width, or `![text](photo.png)`. PNG, JPEG, GIF (first frame), WebP and BMP. Click a picture to see it large. Pictures on the web are not downloaded.

![A note with a picture](docs/pictures.png)

Saving writes to a temporary file and swaps it in. If another program changed the note since you opened it, BloodVault does not overwrite it on its own: it asks which version to keep. Line endings and the byte order mark stay as they were.

![Notes under a tag](docs/tags.png)

## Obsidian plugins

The plugins found in `.obsidian/plugins` show in the `Ctrl+P` list. They are all off until you turn one on (type `turn` to find the switches), and then its commands show in the same list. A command rewrites the open note as one step, so `Ctrl+Z` takes it back.

This covers one kind of plugin: the ones whose commands edit the text of the note that is open. They run in [QuickJS](https://github.com/quickjs-ng/quickjs), a small JavaScript engine, with no access to files, the network or other programs. A plugin gets the note and its own `data.json`, and hands the note back. Panels, settings tabs, ribbon buttons, editor extensions and anything that reads other notes do not work.

So far the one tried with its real released code is [Sort and Permute lines](https://github.com/Vinzent03/obsidian-sort-and-permute-lines) 0.9.0.

## AI assistant

The assistant is off until you choose a provider in **Settings** inside the chat panel (`Ctrl+Shift+J`). It works with your own key from [bf16.ai](https://bf16.ai) or OpenAI, or with [Ollama](https://ollama.com) on your computer, which needs no key. With bf16.ai or OpenAI, what you send leaves your computer and goes to that service, and usage may be billed. With Ollama it stays on your computer.

![Changes proposed by the agent, waiting for review](docs/ai-review.png)

- **Ask** answers a question about your notes and lists its sources and every note it sent.
- **Agent** creates, edits, renames and moves notes. It works on a copy in memory and proposes the result. It cannot delete.
- **Edit the selection** (`Ctrl+Shift+E`): fix spelling, shorten, expand, translate or your own instruction.
- **AI: write a Dataview query** in `Ctrl+P` writes a query, runs it on your computer and shows the count and first rows before you insert it.
- **AI: suggest links** in `Ctrl+P` picks related notes on your computer, asks which deserve a link and proposes the ones you tick at the cursor.

![A Dataview query previewed before it is inserted](docs/ai-dataview.png)

Nothing is written until you accept it. The diff takes the place of the note, with accept and reject for each block, each note or all of them. A note that changed since the assistant read it is left alone. In an open note one `Ctrl+Z` takes an accepted change back, and **Undo batch** restores the last batch in the notes you have not touched since.

### What is sent, and when

A request is made only when you press Send, choose an action or press **Load models**.

| Feature | What leaves the app |
| :--- | :--- |
| Ask without vault access | Your question and the note or selection you attached |
| Ask with vault access | The above, plus the names of notes found by a search and the text of the notes the model reads |
| Agent | Your request, attachments, note names and the text of the notes it reads or searches for |
| Edit the selection | The selected text and the instruction |
| Dataview query | Your request and the date. With vault access, also the tags and property names of the vault. No note text |
| Suggest links | The open note (up to 8 KiB) and the path and first lines of up to 30 related notes |

Follow-up questions include the earlier conversation. The conversation is kept in memory only and goes away with **New chat**, another folder or quitting.

### Permission and exclusions

Each vault starts with **Only what I attach**. Agent and link suggestions need **Let the AI read this vault**. The choice is saved outside the vault. Notes with `ai: false` in their frontmatter, folders whose name starts with a dot and the folders you exclude are never searched, read, suggested or attached. Anything you type into a question or copy into another note is sent as you wrote it.

### Keys

**Paste key** saves the key from the clipboard in Windows Credential Manager or the macOS Keychain. Linux reads `BLOODVAULT_BF16_KEY` or `BLOODVAULT_OPENAI_KEY`. Keys are not written to the vault, to the settings or to recovery copies, and the app shows only their last four characters. The chosen provider and model are in `%APPDATA%\BloodVault\ai.json`.

### Limits of the assistant

- One request at a time. A busy service is asked once more, and only before any text arrived. Two minutes without data end the request, keeping what was received.
- Ask stops searching after 8 rounds. An agent run stops at 20 steps, 10 changed notes or 256 KiB, and what it proposed can still be reviewed.
- Attachments, selections and each note read are limited to 32 KiB.
- Answers can be wrong. A query that runs can still filter more or less than you asked, so read it and check the count.
- Ollama may cut a long request without saying so. Its default window is 4k tokens under 24 GB of video memory. Raise it in Ollama's settings or with `OLLAMA_CONTEXT_LENGTH`. A model without tool support works for attachments and selection edits, not for Agent or vault search. The Ollama path is tested against a stand-in server, not yet against Ollama itself.
- The default bf16.ai model, `deepseek/deepseek-v4.1-flash-uncensored`, is the one the features were tried with.

## Optional chat

The **Chat** mode of the same panel talks to Hermes or Grok. Open the speech bubble or press `Ctrl+Shift+J`. Pick Hermes or Grok, type a message and press Enter. **+ Note** attaches a snapshot of the active Markdown buffer, including unsaved edits. **+ Selection** attaches the selected text and its relative path. Remove the attachment with the cross before sending. Replies are formatted for reading, and nothing in them runs. Use **Copy** to paste one where you want it.

Set the variables for the process that starts BloodVault. Keep keys outside the vault.

- **Hermes** uses the [Hermes API server](https://github.com/NousResearch/hermes-agent/blob/main/apps/docs/content/en/user-guide/features/api-server.md). Enable the server on loopback and set `BLOODVAULT_HERMES_KEY` to its `API_SERVER_KEY`. The default port is 8642. Change it with `BLOODVAULT_HERMES_PORT`. The agent can use its own tools, access files and forward data to its model provider. Check its permissions before sending untrusted text.
- **Grok** uses the [xAI Responses API](https://docs.x.ai/developers/rest-api-reference/inference/responses) with `XAI_API_KEY` and `store: false`. Set `BLOODVAULT_GROK_MODEL` to override `grok-4.7`. API usage may incur charges. Grok Bot conversations and subscriptions do not carry over.

Each send includes that provider's previous messages and attachments. BloodVault keeps the two conversations in memory until you switch vaults or quit. **New chat** clears the selected conversation locally. **Stop waiting** discards the reply. It cannot undo a request or stop work already running on the server.

Attachments are limited to 32 KiB each. A chat holds up to 40 replies and each request can contain up to 128 KiB of JSON.

## Keys

| Key | Action |
| :--- | :--- |
| `Ctrl+O`, `Ctrl+K` | Find a note or run a Dataview query |
| `Ctrl+P` | Commands of the app and of your plugins |
| `Ctrl+T`, `Ctrl+Shift+T` | Open in a new tab, reopen the closed one |
| `Ctrl+Tab`, `Ctrl+1` to `Ctrl+9`, `Ctrl+W` | Next tab, pick a tab (9 is the last), close it |
| `Ctrl+E` | Switch between reading and editing |
| `Ctrl+L` | Tick or untick a task |
| `Ctrl+F`, `F3`, `Shift+F3` | Find in note, next, previous |
| `Ctrl+H` | Find and replace |
| `Ctrl+D`, `Ctrl+Shift+D` | Today, month calendar |
| `Ctrl+Shift+I` | Insert a template |
| `Ctrl+Shift+L` | Tasks of the vault |
| `Ctrl+Shift+J` | Show or hide chat and the AI assistant |
| `Ctrl+Shift+E` | Edit the selection with AI |
| `Ctrl+G` | Graph of the vault |
| `Ctrl+Shift+N` | New folder |
| `Ctrl+N`, `F2` | New note, rename or move note |
| `Ctrl+S` | Save |
| `Alt+Left`, `Alt+Right` | Back, forward |
| `Ctrl+B`, `Ctrl+I` | Bold, italic |
| `Ctrl+Z`, `Ctrl+Y` | Undo, redo |
| `Ctrl+A` | Select all |
| `Ctrl+X`, `Ctrl+C`, `Ctrl+V` | Cut, copy, paste |
| `Ctrl+\` | Show or hide the sidebar |
| `Ctrl+,` | Settings |
| `Ctrl+R`, `F5` | Read the folder again |
| `Ctrl+Shift+O` | Open another folder |

`Ctrl` with a click, or the middle button, opens a link or a result in a new tab. On a Mac, read `Cmd` for `Ctrl`.

## Download

On 64-bit Windows, download `bloodvault.exe` from the [latest release](https://github.com/DevModee/BloodVault/releases/latest) to run it directly, or use the [installer](#windows-installation-and-automatic-updates) for a Start menu shortcut. Both update automatically by default. The file is unsigned, so SmartScreen may warn the first time. Its SHA-256 is in the release.

The same release has builds for Linux (x86_64, glibc 2.38 or newer, Vulkan) and macOS (Apple Silicon, 15 or newer, not signed). They are experimental: CI builds them and they pass the tests, but nobody has used them by hand yet. Each one has a `README.txt` with how to run it. Linux also has an AppImage: make it executable and run it. It uses the graphics, font and network libraries of your system. On Linux the folder picker needs `xdg-desktop-portal` with a file chooser backend, and web links need `xdg-open`. Without a portal, give the folder on the command line.

### Portable Windows updates

Starting with 0.7.6, the portable executable checks GitHub for a stable update in the background when you close the app. It waits 24 hours after a successful check. Older portable copies need one manual download to get this feature.

Keep the executable in a writable folder. The updater uses Windows PowerShell, verifies the download's SHA-256 and product version, and replaces the executable in place. Your filename stays the same. The previous version is saved alongside it as `bloodvault.exe.previous`. If a check or download fails, the next exit retries. No scheduled task is created.

To disable checks, create an empty file named `bloodvault.exe.no-update` next to the executable. If you renamed it, append `.no-update` to its full filename. Delete that file to resume updates. You can also set `BLOODVAULT_NO_UPDATE=1` before launching. Command-line queries such as `--version` never check for updates.

### Windows installation and automatic updates

Download [Install-BloodVault.ps1](https://github.com/DevModee/BloodVault/releases/latest/download/Install-BloodVault.ps1) from the official release. Review the script and compare its SHA-256 with the release checksums. From that directory in PowerShell, run

```powershell
.\Install-BloodVault.ps1
```

The script installs the latest stable Windows build under `%LOCALAPPDATA%\Programs\BloodVault` and adds a Start menu shortcut for the current user. **Automatic updates are on by default.** If you installed an earlier version without updates, run the new installer once to enable them.

At sign-in and daily at noon, a scheduled task checks GitHub for the latest stable release. It verifies the executable's SHA-256 and version before replacing the old file, kept as `bloodvault.previous`. If the app is running, the task waits until the next check. It sends no notes or vault paths.

- `-NoAutoUpdate` skips scheduling or disables an existing update task. You can also disable **BloodVault Update** followed by your user SID in Task Scheduler. Reinstalling keeps a disabled task off. Use `-AutoUpdate` to turn it back on.
- `-Associate` registers the app for `.md` and `.markdown`. An existing Windows default may still take priority. To change it, choose BloodVault under **Settings > Apps > Default apps** for each extension.
- `-DefaultVault` pins a startup folder in `%APPDATA%\BloodVault\default-vault.txt`. Delete that settings file to resume opening the last folder.

### Opening a note

Pass a folder or a note path on the command line. Opening a note selects it inside the nearest folder containing `.obsidian`. For a loose file the app indexes its containing folder, including subfolders. A file argument takes precedence over the pinned folder.

In dark mode, vaults with the `aeros-editorial` snippet enabled in Obsidian use a native palette with amber accents, colored folder markers and heading styles. BloodVault does not execute CSS.

## Build

You need Blood 0.0.27, and Clang and LLD 22 for the UI package, the plugin engine and the native file creation time helper. Chat uses WinHTTP on Windows and libcurl on macOS and Linux. On Ubuntu, install `libcurl4-openssl-dev` and `libdbus-1-dev` to build.

```sh
blood build -o dist/bloodvault.exe
dist/bloodvault.exe path/to/vault
```

With no arguments it opens the pinned folder, the last folder or the folder picker. Run the tests with `blood test src`.

A program built that way needs the Visual C++ runtime and skips portable updates. The Windows release is built with `python tools/build_release.py`, which links that runtime in and embeds the portable updater.

## Measurements

BloodVault 0.7.0 and Obsidian 1.16.2 on 5,000 generated notes (10 MB). Ryzen 5 5600G, integrated graphics, 16 GB, Windows 11 build 26200, Blood 0.0.25, December 29, 2026. These are local measurements on a shared desktop.

| | BloodVault | Obsidian |
| :--- | ---: | ---: |
| Size on disk | 5.7 MB | 406.4 MB |
| First window, median of 5 | 127.1 ms | 733.3 ms |
| Vault on screen, median of 5 | 315.5 ms | 1,073.6 ms |
| First index, median of 5 | 105.5 ms | 4,698.3 ms |
| Text search, median of 5 queries | 2.7 ms | 20.7 ms |
| Working set at rest, median of 3 | 219.9 MB | 570.0 MB |
| Private memory at rest, median of 3 | 241.4 MB | 465.4 MB |
| Idle CPU, median of 3 (% of one core) | 0.00% | 0.00% |
| Processes | 1 | 4 |

[Raw measurements](bench/results-0.7.0-2026-12-29-radeon.jsonl). Each app got one warm-up launch. Indexing was measured separately with a fresh Obsidian profile. Obsidian indexes more kinds of data and keeps a cache. Size on disk counts its installed folder, excluding the separate profile update. Memory sums the app's processes after 15 seconds. Idle CPU measures the next four seconds. MB are decimal.

All five searches returned matching note counts. BloodVault times the search function. Obsidian times its search pane through completion, including collecting matches inside each note. These timings cover different amounts of work.

### Dataview on the same fixture

Each row shows the median of five in-process evaluations on BloodVault's loaded index. Times include parsing and building result rows and exclude drawing. Obsidian ran without community plugins, so these are single-app timings.

| Query | Rows | Median |
| :--- | ---: | ---: |
| `LIST FROM #garden` | 637 | 0.59 ms |
| `TABLE created FROM #garden OR #active WHERE created >= date(2021-01-01) SORT created DESC LIMIT 30` | 30 | 3.57 ms |
| `TASK WHERE !completed` | 10,211 | 11.36 ms |

[Dataview samples](bench/dataview-0.7.0.jsonl). To repeat the runs, close both apps, install `psutil` and `pillow` and build the executable. The comparison opens both apps on Windows. Leave the mouse and keyboard alone until it finishes.

```sh
python bench/generate_vault.py
dist/bloodvault.exe --bench bench/vault "dv:LIST FROM #garden" "dv:TABLE created FROM #garden OR #active WHERE created >= date(2021-01-01) SORT created DESC LIMIT 30" "dv:TASK WHERE !completed"
python bench/bench.py --out bench/results.jsonl
```

Before the fix, BloodVault used [90.62% of one core at idle](bench/results-0.7.0-2026-12-29.jsonl) on this PC. A separate trace pointed to a worker in the AMD display driver (`amdxc64.dll`, driver package 31.0.21925.1001). BloodVault now checks CPU use during the first quiet interval with that driver loaded. If it reaches 10% of a core, the window requests up to 160 redraws once, for at most three seconds. Hardware acceleration stays on. The table above includes this change.

## What stays inside the folder

File operations refuse parent segments, absolute paths, drive letters, alternate streams and device names. Relative links like `[note](../Note.md)` resolve against the index only when the destination is still inside the vault. A `[[../../secret]]` link does nothing. Junctions and symbolic links are not followed. `node_modules` and every folder whose name starts with a dot, such as `.git` and `.obsidian`, are skipped.

Only `http` and `https` links open, in your browser. `javascript:`, `file:` and program paths are refused. The editor contacts the network only for the [AI assistant](#ai-assistant) (bf16.ai, OpenAI or Ollama on `127.0.0.1:11434`, when you send a request or load the model list) and for a message in [optional chat](#optional-chat) (Grok, or Hermes on this computer). The assistant has no tools that reach the network, run programs or load plugins. The [portable](#portable-windows-updates) and [installed](#windows-installation-and-automatic-updates) Windows updaters contact GitHub separately unless disabled. Outside the vault the editor stores recovery copies, the path of the last folder, the theme, when to ask for a GitHub star, and the tabs open in each one with your place in each note, in `%APPDATA%\BloodVault`. The settings in `.obsidian` are read and never written, and which plugins you turned on, and whether scripts may run, is kept in `%APPDATA%\BloodVault` too. The AI provider, model and the permission and excluded folders of each vault are saved there as well.

## Limits

- Renaming a tag leaves code blocks, queries and bases as they are.
- Not here yet: sync and Mermaid diagrams other than flowcharts, pies and `xychart-beta`.
- Most Obsidian plugins do not run. Only commands that edit the open note do, and there is no browser inside.
- Search ignores accents on Latin letters, including Romanian, Czech and Vietnamese. Paths keep their accents.
- Formulas cover the everyday part of TeX, not all of it.
- Changes made by other programs are read when the window gets the focus back, or with `F5`. Saving checks the file on disk every time.
- Reading a large folder again and opening very large pictures happen on the window's thread, so it can pause for a moment.
- The graph draws up to a few thousand links one by one. In a larger vault it draws a sample of them, and all the links of the point under the pointer.
- Right-to-left text, such as Arabic and Hebrew, is drawn in the wrong order. This needs a change in the Blood UI library ([Windows](https://github.com/anomalyco/blood/issues/2076), [Linux](https://github.com/anomalyco/blood/issues/2487)).
- Windows x64 is the build in daily use. The Linux and macOS builds are experimental.
- Blood itself is before 1.0 and calls its Windows UI experimental.

## Sponsors

Inference supported by [bf16.ai](https://bf16.ai)

## Contributors

Thanks to [RazorCMV](https://github.com/RazorCMV) for testing BloodVault with multilingual notes and sharing steps to reproduce [editor and indexing bugs](https://github.com/DevModee/BloodVault/issues?q=is%3Aissue+author%3ARazorCMV).

[be9hop](https://github.com/be9hop) contributed [folder management, heading and block navigation, and note embeds](https://github.com/DevModee/BloodVault/pull/1). [mikesmullin](https://github.com/mikesmullin) contributed [JSON Canvas support](https://github.com/DevModee/BloodVault/pull/2).

See [everyone who has contributed code](https://github.com/DevModee/BloodVault/graphs/contributors) or [learn how to contribute](CONTRIBUTING.md).

## License

[MIT](LICENSE). The plugin engine is QuickJS-ng, also MIT, kept in [vendor/quickjs](vendor/quickjs) with its license.
