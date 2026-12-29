<p align="center"><img src="mac/AppIcon.png" width="160" alt="Find Any File icon"></p>

<h1 align="center">Find Any File, in Blood</h1>

A small macOS app, written in Blood, that finds files and folders on every local disk by name, date, size, kind, tag, content and more, and shows them as a folder tree. By default it looks everywhere, including hidden files and the contents of packages.

An independent reimplementation of the idea behind Thomas Tempelmann's [Find Any File](https://findanyfile.app). It isn't affiliated with that app and shares no code or assets with it. If you want the polished, supported original, get that one.

## How it works

There is no index: every search reads the disks. Workers walk all folders in parallel, twelve on the startup disk (one per processor) and six on each other volume, and test the cheapest rule first, so contents are read and scripts run only for items that pass everything else.

macOS keeps recently used folders in memory, and a walk is fast then: about 4 seconds for the 3 million items on the Mac this was written on. When folders have to come from disk, the app notices within seconds and switches to `searchfs(2)`, which reads an APFS volume's catalog in about 25 seconds. That works for searches by name with cheap rules added; content, script, depth, invisibles, package and Trash rules always walk.

A walk never downloads files from iCloud, follows links, crosses into another volume or changes when a file was last opened.

## Install

You need macOS 15 or later on Apple silicon.

1. Download `findanyfile.zip` from the [latest release](https://github.com/0xAHC/findanyfile/releases/latest), unzip it and move `findanyfile.app` to Applications.
2. Open it. The app isn't notarized by Apple, so macOS blocks it the first time: go to System Settings > Privacy & Security, scroll down and click **Open Anyway**.
3. In the app, click **Open Settings…** and give it Full Disk Access. Without it, results are partial.

After an update you may have to give Full Disk Access again.

## Build

You need macOS 15 or later on Apple silicon, the Xcode Command Line Tools and [Blood](https://github.com/anomalyco/blood) 0.0.25.

`./build.sh` makes `build/findanyfile.app`, signed ad hoc. `SIGN_ID="Developer ID…" ./build.sh` signs with another identity; an ad hoc build may lose its Full Disk Access grant each time it is rebuilt.

Then open `build/findanyfile.app` and use its **Open Settings…** button to give it Full Disk Access.

`mac/icon.sh` rebuilds the icon from `mac/AppIcon.icon`, which opens in Icon Composer. It needs Xcode.

`blood test` runs the tests. `blood run findanyfile.check.main -- [--in VOLUME] [--paths] RULE...` searches without a window, with rules such as `"Name Contains report"` and `"Size More 10 MB"`; the names are those in `rules.blood`.

## Rules

An item has to pass every rule. − and + remove and add one, and the same condition can be used several times. Empty rules are ignored.

- **contains** wants every word, in any order; **contains exactly** wants the text as typed; **contains words** wants whole words. The **any of** forms take a list separated by spaces.
- **matches pattern** knows `*`. **matches RegEx** finds the expression anywhere unless it has `^` or `$`.
- Upper and lower case and accents don't count in names, extensions, paths and folder names unless an option says so. In contents, accents count.
- Dates are `2026-12-28` or `2026-12-28 14:30`; spans are `3 hours`, `7 days`, `6 months`. Last opened is the file's access time.
- Sizes are `300`, `10 MB`, `1.5 GB` or `4 KiB`, and never match folders.
- File content looks into text of any kind, and into zip, Office, OpenDocument and EPUB files up to 128 MB. PDF text is not searched.
- A script gets one path as its argument: exit status 0 means a match, 1 means none, and anything else, or 10 seconds without an answer, is shown as a failure.

## Keys

| Key | Action |
| --- | --- |
| Return, Escape | Start, stop |
| ⌘F | First rule; Down goes from there to the results |
| Arrows | Move; Left and Right close and open a folder |
| Space | Quick Look; arrows keep working in it |
| ⌘R | Show in Finder |
| ⌫ | Hide the item or folder until Show All or quit |
| ⌘⌫ | Move to Trash |
| ⌥⌘⌫ | Delete immediately, after a confirmation |

Bold names are matches. Grey folders only lead to one, so they can be hidden but not trashed or deleted.

## Limits

- Network volumes and the Time Machine disk are skipped, and the window names them.
- Without Full Disk Access macOS hides some folders and asks about others. A search can wait for the answer.
- The window says how many folders could not be read.
- Quitting during a delete waits for that delete to finish.

## License

[MIT](LICENSE)
