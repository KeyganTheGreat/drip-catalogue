# Stele

A Mac app for reading and writing Markdown. A stele (say *stee-lee*) was a slab of stone set up where
people passed, with words on it worth stopping for.

![A document in Stele](docs/reading.png)

Stele shows a Markdown file as a set page, and turns it into its source, at the same spot, when you
want to write. It is written in [Blood](https://blood-lang.org), a new systems language, with a small
Objective-C shim for the parts of being a Mac app that Blood's `ui` library doesn't cover.

![The same document being written](docs/writing.png)

## What it does

- **Reading.** GitHub's Markdown, with math, callouts, footnotes, wiki links, front matter and code
  in colour. An outline when the window is wide enough. Links to other Markdown files open in place,
  with Back and Forward.
- **Writing.** The source, lightly coloured, one key away. Lists carry themselves on, `Tab` nests
  them, a mark typed over a selection goes around it.
- **Living with other programs.** When a file changes on disk, the page updates around you: the words
  you were reading stay where they were, or if you were at the end you stay at the end. What is new
  is marked in the margin. If you have unsaved changes, both sides are joined line by line, and Stele
  asks only when both changed the same lines.
- **Keeping your words.** Nothing is written to your file until you save, except when you tick a
  task. Unsaved words are kept as drafts and come back when you open the file again.

It lays out the whole document at once, so the scroll bar is exact and any place can be jumped to.
For a 1.7 MB changelog, 30,000 lines on the page, that takes 8 ms to parse and 11 ms to lay out on an
M1 Pro, and each letter typed into it costs 15 ms. `src/tools/bench.blood` measures this, with a
stand-in for the system's text measuring, which the app asks once for each character of a font. The
app is 4.6 MB.

## Building

You need macOS 15 or later on Apple Silicon, [Blood](https://blood-lang.org) 0.0.22, and Xcode's
command line tools.

```sh
./build.sh             # makes build/Stele.app
./build.sh --install   # and puts it in /Applications as an app for Markdown files
```

If `blood` isn't on your `PATH`, give its place in `BLOOD=/path/to/blood`. The first build fetches
Blood's own packages, which `package.lock` pins.

## Using it

Open a file, drop one on the window, or press `⌘N`. The keys that matter most:

| Key | |
|:--|:--|
| `⌘E` | Read or write |
| `⌘S` | Save |
| `⌘F` | Find |
| `⌘K` | Go to a heading |
| `⌘P` | Go to another Markdown file in this folder |
| `⌘J` | Go to the next change made by someone else |
| `J` `K` `Space` | Move, while reading |

`⌘?` shows all of them.

## Limits

- VoiceOver can't read the page yet. The page is painted as one element, and says nothing about its
  contents to assistive technology.
- It runs only on macOS, and only on Apple Silicon.
- Blood is pre-alpha. A new version of it may well not build this one.
- Math covers the TeX that people put in notes, not all of LaTeX. A command Stele doesn't know is
  shown by name.
- Pictures on the web are not shown, because Stele never goes online by itself. Their description is
  shown instead.
- Mermaid diagrams are shown as code.
- Every key typed parses and lays out the whole file again, which starts to be felt in files of
  several megabytes.

## Reading the code

[docs/ARCHITECTURE.md](docs/ARCHITECTURE.md) is the tour: how a file becomes pixels, what must always
hold, and where to make a change. [docs/BLOOD.md](docs/BLOOD.md) is what building this taught about
Blood and its `ui` library, for anyone making an app with them.

Stele is under the [MIT licence](LICENSE).
