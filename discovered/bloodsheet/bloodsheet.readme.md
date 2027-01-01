# Bloodsheet

An engine for Excel workbooks (`.xlsx`), written in [Blood](https://github.com/anomalyco/blood). It is a port of
[`@betteroffice/xlsx`](https://github.com/openooxml/betteroffice) 0.8.1 with the same features and
the same API: it opens workbooks, calculates their formulas, draws them, changes them, alone or
together with others, and saves them.

| Part | State |
| --- | --- |
| Cells, shared strings, formulas' text, cached results | done, checked against the original |
| Number formats | done, checked against the original (English only) |
| Styles, themes, palettes, merges, names, conditional formats, frozen panes, filters | read, checked against the original |
| Links, tables, column and row sizes | read, checked against the original |
| The API's reading calls: cells, selections, searches, layout, status | done, checked against the original |
| The API's editing calls: typing, changes in batches, filling, moving, formats and copies of them, undo | done, checked against the original |
| Batches of guarded edits, looked at first or made in one go, with receipts | done, checked against the original |
| Suggested changes, drawn into their cells until somebody accepts or rejects them | done, checked against the original |
| Charts: titles, series, moving, resizing, following rows and columns, saving | done, checked against the original |
| Calculating formulas | done, checked against the original |
| Typing into cells, styles, number formats, sizes, hiding, merges, links, names, frozen panes, new and moved sheets, undo | done, checked against the original |
| Inserting and deleting rows and columns, deleting and renaming sheets, table headers | done, checked against the original |
| Filters, conditional formats, new tables, filling and moving ranges | done, checked against the original |
| Saving without losing anything the engine doesn't know | done for everything that can be changed |
| Drawing sheets: cells, borders, tables, formatted text, links | done, checked against the original |
| Drawing conditional formats | done, checked against the original (no data bars and icons, as there) |
| Drawing charts of all kinds with their shapes, and pictures | done, checked against the original |
| Drawing ranges for printing and for pictures, with the limits of the original | done, checked against the original |
| Exports as structured data and as Markdown | done, checked against the original |
| Recovery checkpoints, copies of open workbooks, numbers and dates of other countries | done, checked against the original |
| Fonts of font packs | done, all of the original's packs come out byte for byte |
| Font preflight: which fonts a workbook needs before it is opened | done, as a WebAssembly module of its own |
| Working together on one workbook, over updates that Yjs and the original understand | done, every byte checked against the original |
| Shared documents that earlier releases of the original wrote | done, tried with those of 0.0.8 to 0.8.0 |
| WebAssembly build with the original's JavaScript calls | works, checked with the original's own tests |
| The JavaScript package around it | done: the original's own TypeScript around this engine, see [below](#the-package) |

Not ported is what the original has in its Rust code but not in its package: dividing sheets into
printed pages with their headers and footers, and drawing PNG files without a browser.

## Installing

```sh
npm install @33b3ziz/bloodsheet
pnpm add @33b3ziz/bloodsheet     # with pnpm
```

It runs in browsers and in Node 20 or later, and brings its own types.

An app that already uses `@betteroffice/xlsx` can keep its imports. This installs Bloodsheet under
the original's name, with the API of its version 0.8.1:

```sh
npm install @betteroffice/xlsx@npm:@33b3ziz/bloodsheet
npm install @betteroffice/xlsx@0.8.1     # to go back
```

### Using it

In Node:

```js
import { readFile, writeFile } from 'node:fs/promises'
import { initWasm, openWorkbook } from '@33b3ziz/bloodsheet'

await initWasm()
const book = openWorkbook(new Uint8Array(await readFile('book.xlsx')))
book.editCell(0, 9, 2, '=SUM(C1:C9)') // first sheet, row 10, column C: all counted from 0
await writeFile('changed.xlsx', book.save())
book.dispose()
```

In a browser, drawing the top of the active sheet into `<canvas id="sheet"></canvas>`:

```js
import { initWasm, openWorkbook, paintDisplayList } from '@33b3ziz/bloodsheet'

await initWasm()
const file = await fetch('/book.xlsx')
const book = openWorkbook(new Uint8Array(await file.arrayBuffer()))

const canvas = document.querySelector('#sheet')
const ratio = window.devicePixelRatio || 1
canvas.width = 800 * ratio
canvas.height = 600 * ratio
canvas.style.width = '800px'
canvas.style.height = '600px'
paintDisplayList(canvas.getContext('2d'), book.displayList({ x: 0, y: 0, width: 800, height: 600 }), ratio)
```

Vite 8 needs no settings for this. The engine is a file of 5.8 MB, or 2.1 MB with gzip, so let your
server compress `.wasm` files. Everything else is as in the
[original's guide](https://github.com/openooxml/betteroffice/tree/main/packages/xlsx#readme).

### Making the package yourself

You need [Blood](https://github.com/anomalyco/blood) 0.0.30, Node with npm, git, a clang that knows
wasm32, and `wasm-ld`. On a Mac, Homebrew has the last two:

```sh
brew install llvm lld
export PATH="$(brew --prefix llvm)/bin:$(brew --prefix lld)/bin:$PATH"
```

Then, in this folder:

```sh
blood build bloodsheet_web --target wasm32-unknown-unknown --emit cdylib --release -o build/bloodsheet.wasm
blood build bloodsheet_preflight --target wasm32-unknown-unknown --emit cdylib --release -o build/preflight.wasm
node npm/build.mjs
npm pack ./build/package --pack-destination build   # makes a file that npm install takes
```

To release it, raise `VERSION` in `npm/build.mjs`, make the package again, and run
`npm publish ./build/package`.

### If it doesn't work

| What you see | What to do |
| --- | --- |
| `could not start wasm-ld` | Install `lld`, or set `BLOOD_WASM_LD` to where `wasm-ld` is |
| `blood check` refuses `package.lock` | Look at `blood --version`: the lock file belongs to 0.0.30 |
| `Build … first, as README.md tells` | Make both `.wasm` files before running `npm/build.mjs` |

## Building

```sh
blood check
blood lint
blood test src/engine_tests.blood
blood test src/calc_tests.blood
blood test src/spill_tests.blood
blood test src/limit_tests.blood
blood test src/picks_tests.blood
blood test src/edit_tests.blood
blood test src/looks_tests.blood
blood test src/drawing_tests.blood
blood test src/rule_tests.blood
blood test src/chart_tests.blood
blood test src/export_tests.blood
blood test src/batch_tests.blood
blood test src/proposal_tests.blood
blood test src/request_tests.blood
blood test src/checkpoint_tests.blood
blood test src/folding_tests.blood
blood test src/following_tests.blood
blood test src/font_tests.blood
blood test src/name_tests.blood
blood test src/moving_tests.blood
blood test src/preflight_tests.blood
blood test src/share_tests.blood
blood test src/together_tests.blood
blood test src/hearing_tests.blood
blood test src/older_tests.blood
blood test src/save_tests.blood
blood test src/subtotal_tests.blood
blood test src/many_moves_tests.blood
blood build src/main.blood -o build/bloodsheet --release

# For browsers and Node, next to web/engine.js. This takes a clang that knows wasm32, and wasm-ld.
blood build bloodsheet_web --target wasm32-unknown-unknown --emit cdylib --release -o build/bloodsheet.wasm
# The font preflight, next to preflight/preflight.js
blood build bloodsheet_preflight --target wasm32-unknown-unknown --emit cdylib --release -o build/preflight.wasm

build/bloodsheet calculate book.xlsx  # works out all formulas, and prints the cells as JSON
build/bloodsheet cells book.xlsx      # keeps the results in the file, unless some are missing
build/bloodsheet looks book.xlsx      # styles, merges, names and so on, as JSON
build/bloodsheet edit book.xlsx steps.json changed.xlsx
build/bloodsheet api book.xlsx calls.json   # answers the original's JSON calls
```

## The package

`npm/build.mjs` makes the package, which can take the place of `@betteroffice/xlsx`. It fetches the
original's TypeScript in the state this engine is checked against, puts both WebAssembly modules
into it, and builds it as the original does, in `build/package`. [Installing](#installing) tells how
to use it.

## Checking against the original

The scripts in `parity/` open the same files with both engines and compare the answers. They need a
folder with the original installed:

```sh
npm install --prefix /tmp/reference @betteroffice/xlsx@0.8.1
export REFERENCE=/tmp/reference

node parity/formats.mjs build/bloodsheet 42 900
node parity/random-books.mjs /tmp/books 1 100 && node parity/cells.mjs build/bloodsheet /tmp/books/*.xlsx
node parity/random-looks.mjs /tmp/looks 1 100 && node parity/looks.mjs build/bloodsheet /tmp/looks/*.xlsx
node parity/missing-results.mjs /tmp/missing && node parity/cells.mjs build/bloodsheet /tmp/missing/*.xlsx

node parity/locales.mjs build/bloodsheet 1 2500 /tmp/books/book-1-1.xlsx
node parity/fonts.mjs THEIRS.js THEIRS.wasm build/bloodsheet.wasm 1 1000 FONT_PACK...
node parity/preflight.mjs THEIRS.js THEIRS.wasm build/preflight.wasm 1 50 /tmp/books/*.xlsx  # also changed and damaged

# Formulas by themselves, then in whole workbooks
node parity/formulas.mjs build/bloodsheet all 1 6000
node parity/random-calculations.mjs /tmp/sums 1 100
RECALCULATE=all node parity/cells.mjs build/bloodsheet /tmp/sums/*.xlsx

# Random changes, saved and opened again
node parity/edits.mjs build/bloodsheet 1 15 /tmp/books/*.xlsx
TABLES=0 node parity/random-calculations.mjs /tmp/plain 1 50
STRUCTURE=6 node parity/edits.mjs build/bloodsheet 1 6 /tmp/plain/*.xlsx

# The calls of the API
node parity/calls.mjs build/bloodsheet 1 100 /tmp/books/*.xlsx
EDITS=0.5 node parity/calls.mjs build/bloodsheet 1 40 /tmp/books/*.xlsx  # half of them change something

# Formulas about the date while nobody says what day it is, package against package
node parity/clock.mjs build/package/dist $REFERENCE/node_modules/@betteroffice/xlsx/dist 1 25 /tmp/books/*.xlsx

# Exports made straight from files, and Markdown made from exports
node parity/exports.mjs build/bloodsheet 1 30 /tmp/books/*.xlsx

# What sheets look like
node parity/drawings.mjs build/bloodsheet 1 6 /tmp/looks/*.xlsx
node parity/random-rules.mjs /tmp/rules 1 100 && node parity/drawings.mjs build/bloodsheet 1 3 /tmp/rules/*.xlsx
node parity/random-charts.mjs /tmp/charts 1 100 && node parity/drawings.mjs build/bloodsheet 1 3 /tmp/charts/*.xlsx
node parity/named-shapes.mjs build/bloodsheet /tmp/shapes rightArrow star5 cloudCallout

# Several people at once: random changes and updates, answers and bytes compared. GENERATED is the
# folder with the original's WebAssembly bindings, as its own build makes them.
cp web/engine.js build/bloodsheet.wasm /tmp/ours
GENERATED=THEIRS WASM=bloodsheet.wasm node parity/shared.mjs /tmp/ours 1 25 /tmp/books/*.xlsx

# Documents of an earlier release, installed anywhere with npm
GENERATED=THEIRS WASM=bloodsheet.wasm node parity/older.mjs /tmp/ours OLD/node_modules/@betteroffice/xlsx/dist /tmp/books/*.xlsx

# How long both take: this program against the original, then package against package, with memory
node parity/speed.mjs build/bloodsheet /tmp/speed 20000
node parity/benchmark.mjs build/package/dist $REFERENCE/node_modules/@betteroffice/xlsx/dist /tmp/speed/*.xlsx
```

### Where it differs on purpose

- Formulas wait for cells that OFFSET and INDIRECT turn out to need. The original uses what those
  held before. `bloodsheet recalculate` does the same as the original.
- The original stops after reading 10 million cells and answers `#NUM!` from there on. This engine
  stops after a billion, and doesn't count what it remembers.
- Both stop a single formula after about a million reads. The original counts a whole range each time
  a value is looked up in it, so that `SUMPRODUCT(1/COUNTIF(C1:C2000,C1:C2000))` comes to `#NUM!`.
  This engine counts the range once and then only what an index leaves to be read.
- Places past 4,294,967,295 are out of reach here. The original starts over at 0 there, so that
  `INDEX(A1:C3,4294967297,1)` gives it the first row.
- RAND and the like draw other numbers.
- Shared workbooks don't collect one more unused style in the shared document each time a plain cell
  is read, as they do in the original. Everyone still sees the same.
- When a workbook takes over a shared document, results under an array formula that has no room
  (`#SPILL!`) stay hidden, as they were when it was opened. The original shows what the file had
  there, and counts with it.
- Conditional formats with TODAY are drawn from the start, not only after the first change.
- Formulas keep the spaces and quotes people typed when their references move. The original writes
  them anew.
- More can be filled and moved. The original refuses to when anything it can't adjust is on the
  sheet, such as a drop-down list or a defined name, even if that isn't affected.
- Conditional formats and page breaks move along with rows and columns. The original leaves them
  where they were. It also refuses to insert or delete rows when any formula names a table, `A1#`
  or a range across sheets, and loses array formulas when a deletion is taken back.
- The font preflight refuses XML that isn't well-formed. The original lets some of it pass.
- Pictures return to their place when the deletion of their columns is taken back. The original
  leaves them where the deletion put them.

## License

Apache License 2.0, like the original. See [LICENSE](LICENSE) and [NOTICE](NOTICE).
