# Blood Office

A native desktop office suite written in the **[Blood](https://github.com/anomalyco/blood)** programming language — with three studios (**Writer**, **Calc**, **Slides**) in one GPU-accelerated window.

Built on Blood's own `ui` / `ui.app` / `ui.desktop` packages (Win32 + Direct3D 12 + DirectWrite on Windows). No Electron, no browser engine, no C# or Python runtime in the app. Document models, the spreadsheet formula engine, OpenXML codecs, CSV/Markdown support, and the PDF 1.4 writer are all pure Blood source files.

> **Language status:** Blood is pre-alpha (pinned to `0.0.22` in `package.blood`). This project tracks that specific compiler and package tag.

---

## Screenshots (rendered by Blood Office's native GPU pipeline)

| Writer | Calc |
|---|---|
| ![Blood Writer](docs/screenshots/writer.png) | ![Blood Calc](docs/screenshots/calc.png) |

| Slides Studio | Present Mode |
|---|---|
| ![Blood Slides](docs/screenshots/slides.png) | ![Blood Present](docs/screenshots/present.png) |

---

## What's included

### Writer (`src/model.blood`, `src/docx.blood`, `src/pdfout.blood`)
- Paragraph styles: Normal, Title, Subtitle, Heading 1–3, Quote, Code; alignment (left, center, right, justify); bold, italic, underline; font size; text color; bullet and numbered lists.
- Direct on-page editing (click any paragraph to edit in place), document outline navigator, Find Next / Replace All, word/character/page estimates.
- Import / export real **`.docx` (WordprocessingML)** via Blood's `zip` and `xml` packages, plus **Markdown** (`.md`), plain text (`.txt`), native JSON (`.bdoc`), and multi-page **PDF 1.4** export (Helvetica/Courier Type1 fonts, WinAnsi encoding, xref table, page numbers).

### Calc (`src/calc_model.blood`, `src/formula.blood`, `src/xlsx.blood`, `src/csvcodec.blood`)
- Multi-sheet workbooks, sheet tabs (add, rename, remove, switch), insert/delete rows, numeric/text range sort, AutoSum, bold, fills, alignment, number formats (`general`, `currency`, `percent`, `decimal`, `int`).
- Formula bar with live cell results; keyboard arrow navigation and click selection.
- Recursive-descent formula engine with cell refs (`A1`, `$B$2`), ranges (`A1:B10`), arithmetic (`+ - * /`), postfix percent (`%`), comparisons (`= <> < > <= >=`), string concatenation (`&`), and functions:
  `SUM`, `AVERAGE`/`AVG`, `MIN`, `MAX`, `COUNT`, `COUNTA`, `IF` (unselected branch errors suppressed), `AND`, `OR`, `NOT`, `ABS`, `SQRT`, `POWER`, `MOD`, `ROUND`, `INT`, `LEN`, `UPPER`, `LOWER`, `TRIM`, `CONCAT`/`CONCATENATE`, `LEFT`, `RIGHT`, `ISNUMBER`, `ISTEXT`, plus `#DIV/0!`, `#NAME?`, `#REF!`, `#CYCLE!`, `#NUM!` error handling and cycle-depth protection.
- Import / export real **`.xlsx` (SpreadsheetML)** with shared strings, formula cells with cached results, multi-sheet parts, and style roundtrip (`numFmt`, alignment, bold font); **CSV / TSV** (RFC 4180 quoting, multiline fields, BOM handling); native JSON (`.bsheet`).

### Slides (`src/slides_model.blood`, `src/pptx.blood`)
- Six layouts: Title Slide, Title + Content, Two Column, Section, Quote, Blank.
- Direct editing on a 16:9 widescreen canvas, speaker notes pane, slide thumbnails rail, insert/duplicate/delete/reorder slides, theme presets, and full-screen **Present** mode with keyboard navigation (`←` `→` `Enter` `Esc`).
- Import / export real **`.pptx` (PresentationML)** (slide master, blank layout, theme, 16:9 slide size, DrawingML text shapes and bullets, contrast-aware colors, solid backgrounds) and native JSON (`.bslides`).

### Shared shell (`src/gui.blood`, `src/app_state.blood`, `src/app_files.blood`, `src/cli.blood`)
- All three documents stay open simultaneously — switching Writer / Calc / Slides never discards work in the other studios.
- Separate undo/redo history per studio, native Win32 Open/Save file dialogs via `ui.desktop`, keyboard shortcuts (`Ctrl+S`, `Ctrl+Z`, `Ctrl+Y`), status bar, modal dialogs, and batch CLI conversion.

---

## Quick start

### Run the prebuilt Windows binary (Release asset)
Download `blood-office-windows-x86_64.zip` from the repository's **Releases** page, unzip, and run `blood-office.exe`. Requires Windows 10/11 x86-64 (D3D12-capable GPU or WARP software fallback — both supported).

### CLI options (Windows `.exe` or macOS/Linux binary)

```text
blood-office                         Launch GUI (1440x900 native window)
blood-office --tab calc              Open GUI on Writer / Calc / Slides tab
blood-office slides --present        Launch directly into slide show mode
blood-office --convert in out        Convert files by extension (see below)
blood-office --write-samples <dir>   Write sample .docx/.xlsx/.pptx/.pdf/.csv/.md/.bdoc/.bsheet/.bslides
blood-office --version
```

`--convert` supports converting Writer files among `docx`, `pdf`, `md`, `txt`, `bdoc`; Calc files among `xlsx`, `csv`, `tsv`, `bsheet`; and Slides files between `pptx` and `bslides` (chosen by input/output extensions).

---

## Building from source

Blood's package manager fetches `ui`, `ui.app`, `ui.desktop`, `zip`, and `xml` from the official `anomalyco/blood` repository at tag `v0.0.22` (`source: .Blood`, locked in `package.lock`). `pdf` is a test-only dependency used to verify exported PDFs.

### Windows — Visual Studio Build Tools installed (recommended standard flow)

Open an **x64 Native Tools Command Prompt for VS 2022** (with Clang 16+ and `lld-link.exe` — standalone LLVM 16+ on `PATH` works):

```bat
blood pkg lock
blood check
blood test
blood build office.main -o blood-office.exe
blood-office.exe
```

Note: on Windows, plain `blood test` runs native test executables. If your machine has standalone LLVM and the Windows 10/11 SDK **without** Visual Studio's MSVC CRT import libraries/headers, use the helper below instead. If building `ui.desktop` with full MSVC headers fails Blood's external-package pre-scan with an `__asm__` intrinsic-header error (`winnt.h` includes `<intrin.h>` which pulls inline-asm SIMD headers), prepend a directory with the shims from `build-support/win/include` (CRT header declarations plus an `intrin.h` shim that forwards to clang's own `immintrin.h`) via `-I` using `scripts/cc_include_shim.c` (`BLOOD_CC` wrapper). CI in `.github/workflows/windows.yml` runs `scripts/windows_toolchain.py build`, which puts the shim folder first on the include path (and supplies the CRT stubs, including `wmemchr`, that ucrt 26100's dllimport declarations expect).

### Windows — Standalone LLVM + Windows SDK (no Visual Studio CRT installed)

This repository includes a small, self-contained CRT bootstrap in `build-support/win/` (CRT header shims, `mainCRTStartup` that runs `.CRT$XCU` initializers, page-probing `__chkstk`, DLL-export import libraries built from system `msvcrt.dll`/`vcruntime140.dll`) and `scripts/windows_toolchain.py`:

```sh
python scripts/windows_toolchain.py setup     # builds clean CRT import/startup libs into .blood-win/crt-libs
python scripts/windows_toolchain.py check     # blood check --all-errors
python scripts/windows_toolchain.py test      # blood test --engine vm (all pure tests on Blood's VM engine)
python scripts/windows_toolchain.py build     # native office.main -> .blood-win/blood-office.exe (+ PE TLS fixup)
python scripts/windows_toolchain.py run -- --write-samples examples
```

Why the post-link TLS fixup? Blood's Windows runtime accesses thread-local variables with COFF `SECREL` offsets relative to the merged `.tls` section start. The minimal `crt_start.c` places anchors inside `.tls$` so `lld-link` emits valid `_tls_used` pointers and `.reloc` entries; `fix_pe_tls_bounds` then points `_tls_used.Start/EndAddressOfRawData` at the exact linked `.tls` section bounds (idempotent). `test` uses Blood's official `--engine vm` engine because `blood test` launches temporary test executables internally before post-link fixup can run.

PowerShell wrappers are also provided (`scripts/build-windows.ps1`, `scripts/test-windows.ps1`).

### macOS and Linux

Standard Blood flow (`blood pkg lock && blood test && blood build office.main -o blood-office`) using upstream `pkg/ui` requirements:
- **macOS 15+ Apple Silicon:** Xcode Command Line Tools 16.3+.
- **Linux x86-64:** Clang 19+, Vulkan driver, `wgpu-native` v29, and development packages for Wayland, XCB, xkbcommon, FreeType, HarfBuzz, and Fontconfig.
- Native file dialogs via `ui.desktop` are implemented on **macOS and Windows**; on Linux upstream `ui.desktop` returns `Unsupported` for dialogs, so use the **CLI `--convert` / `--write-samples`** commands on Linux.

---

## Testing and verification

Run the pure-Blood unit and roundtrip suite (22 tests, no native C link needed):

```sh
blood test --engine vm --all-reaching
```

What is verified in this repository:
1. **Blood unit & roundtrip tests** (`src/*_tests.blood`): document models, Markdown roundtrip, undo/redo and pure GUI state transitions, formula precedence/functions/cycles/formatting, CSV RFC 4180 quoting, JSON roundtrips, and `.docx`/`.xlsx`/`.pptx` encode→decode roundtrips.
2. **Independent PDF validation:** exported PDF is parsed by Blood's separate `pdf` package (`parse_doc`, `check_doc`, `collect_pages`, `extract_all_text`) and its text is asserted.
3. **Independent Microsoft OOXML library checks** (run during development against the native binary's `--write-samples` output): `python-docx` opens `sample.docx` (paragraphs, Title style, numbering XML), `openpyxl` opens `sample.xlsx` (formulas, `$#,##0.00` format, cached values `2650`/`6600`), and `python-pptx` opens `sample.pptx` (4 slides, `12192000×6858000` EMU size, slide texts).
4. **Native window lifecycle:** verified real Win32 window creation, rendering (`PrintWindow` capture), and clean exit (`0`) on `WM_CLOSE`, plus offscreen D3D12+DirectWrite renders for all screenshots in `docs/screenshots/`.

---

## Architecture

```text
src/
  main.blood           Entry point: CLI dispatch vs native GUI, capability layers
  cli.blood            --convert, --write-samples, --version, tab/present flags
  model.blood          Writer model + Markdown/plain text + hex color helpers
  calc_model.blood     Calc sheets/cells, A1 refs, props, sorting
  formula.blood        Recursive-descent formula parser/evaluator + formatters
  slides_model.blood   Deck/slide model + layout helpers
  opc.blood            ZIP part packaging + XML escaping/attributes/OPC metadata
  docx.blood           .docx OpenXML exporter & importer
  xlsx.blood           .xlsx OpenXML exporter & importer (SST, formulas, styles)
  csvcodec.blood       Pure-Blood RFC 4180 CSV parser & writer
  pptx.blood           .pptx OpenXML exporter & importer (DrawingML)
  pdfout.blood         Pure-Blood PDF 1.4 writer (pages, fonts, xref)
  nativejson.blood     Native .bdoc / .bsheet / .bslides JSON codecs (@derive(std.Json))
  app_state.blood      State, Msg, undo/redo stacks, pure update transitions
  app_files.blood      File dialogs (ui.desktop) and filesystem open/save
  gui_theme.blood      Design tokens, styles, ribbon button helpers
  gui_writer.blood     Writer ribbon, outline rail, A4 page canvas, inspector
  gui_calc.blood       Calc ribbon, formula bar, spreadsheet grid, sheet tabs
  gui_slides.blood     Slides ribbon, thumbnails, 16:9 canvas, inspector, Present
  gui.blood            App shell, modals, status bar, shortcuts, update loop
build-support/win/     Optional CRT bootstrap sources & header shims for minimal Windows hosts
scripts/               Windows toolchain/build/test helpers
examples/              Real sample files generated by Blood Office itself
```

Blood's `ui` retains widget state (focus, caret, scroll) by node key. Keyboard shortcuts use `ui.Mods { cmd: true }`, which Blood maps to **Ctrl** on Windows/Linux.

---

## Scope and limitations

Blood Office is a substantial native application, not a feature-complete Microsoft Office clone. Intentional boundaries of the current data models and codecs:
- **Writer:** formatting is modeled at paragraph granularity (one bold/italic/underline/color/size per paragraph, with line breaks and `<w:br/>` supported); complex Word tables, floating images, header/footer fields, footnotes, tracked changes, and embedded fonts are not round-tripped. Tables in external `.docx` files are imported as their cell paragraphs. Inline character-level run formatting inside one paragraph is flattened to paragraph-level on import.
- **Calc:** formulas evaluate per-cell on demand (with recursion depth guard); cross-sheet formula references (`Sheet2!A1`) and Excel defined names/pivot tables/charts/macros are not implemented. CSV export writes the active sheet's evaluated values. Column widths are fixed on screen.
- **Slides:** slide content is structured around text placeholders (title, subtitle, bullet body, speaker notes, background, accent) and DrawingML text boxes rather than free-form drag-and-drop shapes, embedded media, or animations.
- **Legacy formats:** binary `.doc`, `.xls`, `.ppt` are not supported. Password-protected/encrypted Office archives are refused cleanly by `pkg/zip`.
- Blood itself is pre-alpha; `ui` on Windows is experimental upstream and relies on D3D12/DirectWrite.

---

## License and credits

MIT License (see `LICENSE`).

Built for the [Blood](https://github.com/anomalyco/blood) language ecosystem (Blood itself is MIT-licensed, `anomalyco/blood`, compiler/package version `0.0.22`). Uses Blood's official `ui`, `ui.app`, `ui.desktop`, `zip`, `xml` (runtime) and `pdf` (test) packages fetched at `v0.0.22`.
