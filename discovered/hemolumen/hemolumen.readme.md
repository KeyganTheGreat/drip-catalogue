# Hemolumen

A fast RAW photo editor for the Mac, written in [Blood](https://github.com/anomalyco/blood).

Open a folder of thousands of RAW photos, flip through them without waiting, and grade the ones you
like. *Hemo* is blood, and a *lumen* is both a unit of light and the inside of a blood vessel.

![Editing a photo with the Chrome look](docs/edit.jpg)

## What it does

- **Fast RAW browsing.** Hemolumen loads nearby camera previews as you move, then develops the RAW
  when you stop.
- **Searchable library.** Return to a folder where you left off, search across drives, rate photos,
  collect a selection and compare two shots side by side. Save previews before unplugging a drive.
- **Recipes.** Import 3D `.cube` LUTs, save and share grades, star favourites and apply a grade
  to a selection or a whole shoot.
- **Color grading.** Light, white balance, RGB curves, an 8-color mixer and three grading wheels.
- **20 film looks** inspired by Fujifilm simulations, Kodak and CineStill. Compare them on a contact sheet, adjust
  the strength and add bloom, halation, grain or a vignette.
- **Crop and straighten**, freely or to a set shape.
- **Noise reduction** that measures how noisy each photo is, so a clean one is left alone.
- **Lens correction** for Sony and Canon: distortion, dark corners and color fringes, from the numbers
  the camera stores in the file.
- **Sharpening** that can leave skies and skin alone.
- **Local adjustments.** Paint a brush, drag a gradient or isolate a brightness range.
- **Culling and export.** Pick or reject, then export one photo, a selection or every pick
  as JPEG, 16-bit TIFF, 16-bit PNG or HEIF.
- **Works for agents too.** Use `hemolumen` to search, preview, grade and export.
- **Never writes to your photos.** Edits and masks live in your Application Support folder.

![The crop tool](docs/crop.jpg)

![The library](docs/library.jpg)

Noise at ISO 32,000, before and after, at full size:

![A crop of a hedge at ISO 32,000 with and without noise reduction](docs/noise.jpg)

A PowerShot G7 X Mark III photo as its lens drew it, and corrected:

![A river bank before and after lens correction](docs/lens.jpg)

## Build and run

You need an Apple silicon Mac with macOS 26, Blood 0.0.23 and [LibRaw](https://www.libraw.org).

```sh
brew install libraw
make run
```

Then click **Open** and choose a folder or a single photo.

| Key | Does |
|---|---|
| ← → | Previous and next photo |
| Return or E / Escape or G | Edit / library |
| C | Crop. Return finishes, Escape cancels |
| ⌘-click / Shift-click / ⌘A | Toggle a photo in the selection / select a range / select all shown |
| 1–5 / 0 | Rate the selection / clear its rating |
| B | Compare two photos. Use the arrows to change the candidate and Escape to finish |
| P / X | Pick / reject. **Picks** at the top shows only picks |
| Space, Z or double-click | Zoom to 1:1, then drag to look around |
| \ | Before and after |
| R | Rotate |
| ⌘C / ⌘V | Copy edits to another photo. Its crop stays as it is |
| ⌘Z / ⇧⌘Z | Undo / redo |
| M | Toggle local masks in Edit |
| ⌘E | Choose export settings for the selection. With no selection, export the current photo or all visible **Picks** |

Double-click a slider or color wheel to reset it.

## Browse a library

Open any folder. The grid appears while Hemolumen reads the camera, lens, date and ISO in the
background. **Folders** lists recent folders and their parent paths, including external drives.
**All photos** searches across folders you've opened. Opening a folder again scans it for new files
and returns to the last photo you were viewing there. Use **Refresh** after reconnecting a drive.

- Type a filename or part of a camera or lens name. Click **Search ›** to cycle through individual
  fields, or combine terms such as `camera:sony lens:35mm date:2018-03 iso>=400`. Missing camera
  tags remain blank. Click **Any rating** to raise the minimum rating, or **Clear** to reset filters.
- Select photos, open **Folders**, enter a collection name and click **Create**. Use **+** or **−**
  to add or remove the selection. Click the collection name to filter the current folder. Use
  **All photos** first to see members on different drives. Collections never move a file.
- **Compare** pins one photo on the left. The right photo takes your rating, pick or rejection.
  With three or more photos selected, the arrows step through just those candidates. **Swap**
  makes the candidate your new reference.
- **Save offline** queues a large preview for every photo shown by the current filters. Wait for
  **Previews ready offline** before unplugging the drive. Browsing also caches thumbnails and
  previews as time permits. You can search, rate, mark and compare saved previews offline.
  Editing and export require the original. Run **Save offline** again after changing grades.

The library lives under `~/Library/Application Support/Hemolumen` (or `HEMOLUMEN_HOME`).
Back up `library.json` for ratings, collections and paths, `edits.tsv` for edits and picks,
`presets.json` plus `lut-*.bin` for custom looks, and `masks-v1-*.json` for local edits. Paths in the library are absolute.
The `previews-v1` folder contains disposable JPEGs. Automatic caching pauses around 2 GiB.
**Save offline** can go beyond that limit. A background writer saves the catalogue and
edit history while you work. The app waits for pending saves when you switch folders or quit.
With the app closed, you can remove that folder to reclaim space. Offline previews then need
to be rebuilt from the originals.

## Masks

Open **Edit → Masks** or press **M**. Add up to eight layers. Paint directly on the
photo with **Brush** and use **Eraser** to remove strokes. Drag a **Linear** gradient
from full effect to clear, or drag **Radial** from the centre to the edge of its box.
**Luminosity** selects a range of brightness. Toggle **Overlay** to see the selection.
Adjust exposure, warmth and saturation, or change feather, opacity and inversion.
Each stroke or slider drag takes one undo step. **Done** closes the panel.

The editor stores masks in the original photo’s coordinates so they follow crops,
straightening and rotations. Applying a preset, pasting or grading a shoot keeps
each target’s own masks. Reset clears masks as well as global settings. Back up
the mask snapshots with the edit book. Older versions can still be referenced by undo.

## Export

Press **⌘E** for JPEG, TIFF, PNG or HEIF (.heic). Choose full resolution or a
long-edge limit. JPEG and HEIF use 8-bit output and adjustable quality. TIFF and PNG
use 16 bits per channel directly from the floating-point grade. The renderer works
towards sRGB. ColorSync converts this result to Display P3 or Adobe RGB on request.
Conversion preserves the appearance of the grade within its existing gamut.

**Camera EXIF** is off by default. Turn it on for available camera, lens, capture date
and exposure fields. GPS, camera serial numbers, maker notes and thumbnails are excluded.
The exporter writes a new file and adds a number to duplicate names.

## Film looks and recipes

The **Fujifilm** and **Kodak & CineStill** tabs switch film families. The second tab
includes interpretations of Portra 400, Gold 200, Ektar 100, 800T and 50D. Adjust
halation separately under **Film effects** for glowing night lights.


Open a photo and click **Recipes → Contact sheet**. Switch to **Film looks** to compare Natural
and the 20 looks with the same framing and other edits. The sheet develops the RAW once
per lens correction setting on each page. Use the arrow keys to page through six previews at a
time. Click one to apply it, or press Escape to keep the current grade. **Save page** writes a
numbered JPEG.

![Six film looks on one developed Sony RAW](docs/film.jpg)

In **Edit → Tone curve**, drag one of the five points up or down. **RGB** changes all channels
together. Red, Green and Blue fine-tune each channel after that. Double-click a point to return
it to the diagonal, or click **Reset** to straighten the active curve. Under **Film effects**,
**Bloom** spreads a soft glow around highlights and **Halation** adds a warm fringe to bright
edges. Both spread light before the tone curve, so bright highlights keep their influence.
Hemolumen uses Metal when available and falls back to the CPU automatically. Use **Grain**
for the amount and **Grain size** for the texture. Press Z to inspect it.

- **Save and compare.** Open **Recipes** from the library or editor, name the grade and click
  **Save**. Click ☆ to put a recipe first. **Favourites** filters both the list and the contact
  sheet. The first tile on the recipe sheet shows the current grade.
- **Import and share.** **Share** writes a portable `.hrecipe` file with the grade and any LUT it
  uses. The original image, its path, marks and framing stay private. **Import .cube or .hrecipe**
  adds the look and applies it to the open photo. Click **×** to remove it from the list. Existing
  edits keep working.
- **Grade a shoot.** Filter the library or select the photos you want, open **Recipes**, then
  choose a grade. Check the count under **Current grade**. **Apply** replaces the grades on the
  selection, or on **all shown** when there is no selection. Each photo keeps its crop, rotation,
  straightening, rating and marks. Wait for indexing to finish and reconnect offline originals first.
- **Undo a batch.** Press ⌘Z immediately or click **Undo batch**. The app remembers the last batch
  until you apply another, change folders or quit. Undo skips photos whose grades have since changed.

A standalone LUT replaces the film look and starts at 100% **Strength**. Hemolumen keeps its
own copy. Use a display RGB 3D cube with red varying fastest, 2–65 samples per axis and a file
size up to 24 MB. `DOMAIN_MIN` and `DOMAIN_MAX` are optional. The importer doesn't handle 1D
shapers or automatically convert from log.

### Matching Fujifilm JPEGs

Standard, Vivid, Soft, Chrome and Cinema were tuned against the camera JPEGs inside 18 CC0
Fujifilm RAFs from [raw.pixls.us](https://raw.pixls.us). The corresponding camera modes were
Provia, Velvia, Astia, Classic Chrome and Eterna. Seven more modes use matched
samples from Fujifilm’s [X-T50](https://www.fujifilm-x.com/global/products/cameras/x-t50/)
and [X-T30 III](https://www.fujifilm-x.com/global/products/cameras/x-t30-iii/) pages.
The X-T50 comparison supplies tone and chroma corrections. The second scene checks
the colour modes and contributes to the unfiltered Acros channel mix. The three
Acros filter variants share the measured tone curve and use hand-tuned channel mixes.

Run `python3 scripts/check-film.py` with NumPy and Pillow to repeat the relative
comparison. It downloads the checksum-verified JPEGs in the reference list and
estimates a common input by matching Standard to Provia. This measures differences
between simulations on the same scene. Absolute RAW colour requires paired originals.

The results are approximations. Camera settings, lighting and the RAW development pipeline
all affect the match.

To repeat the comparison, save the files listed in [check-fuji.py](scripts/check-fuji.py)
as `3069.RAF`, `3914.RAF` and so on in one folder. With Pillow 13 installed, run

```sh
python3 scripts/check-fuji.py /path/to/RAFs --app build/hemolumen
```

The script compares averaged RGB patches away from the borders and accounts for the two
Adobe RGB references. It fits corrections on 13 photos. The other five helped choose which
corrections to keep, so their scores measure tuning on these examples. The two Eterna
captures also show a similar scene. Use `--fit` with an uncalibrated build to see the suggested
chroma and tone adjustments. Vivid and Soft use only the chroma adjustment.

## For agents and scripts

The app is also a command. It lists, looks at, grades, culls and exports photos, with the window open or
closed. When it is open, you see each change as it is made, and ⌘Z undoes it.

```sh
make install-cli                                      # links `hemolumen` into ~/.local/bin
hemolumen sheet ~/Pictures/trip                       # 24 photos on one numbered JPEG
hemolumen render A.ARW exposure=0.4 look=chrome       # try settings without saving them
hemolumen set A.ARW exposure=0.4 look=chrome
hemolumen presets --save Summer A.ARW
hemolumen sheet A.ARW --recipes --json
hemolumen copy A.ARW B.ARW C.ARW
hemolumen undo
hemolumen export ~/Pictures/trip --picks --to ~/Desktop/trip
```

Every command takes `--json`. To teach an agent, give it [the skill](skills/hemolumen/SKILL.md):

```sh
npx skills add Daniyaalbeg/hemolumen
```

[docs/cli.md](docs/cli.md) has the details. The design follows
[Hex](https://github.com/anomalyco/hex)'s command: one that drives the open app, answers in JSON and has
fixed exit codes.

## Which cameras

Anything LibRaw can read. Blood decodes the most common Sony and Canon files itself, with exactly the
same sensor values and in a fraction of the time:

| | LibRaw | Blood, one core | Blood, all cores |
|---|---|---|---|
| Sony A7 III, compressed ARW | 62 ms | 30 ms | 5 ms |
| Canon 5D Mark III, CR2 | 244 ms | 89 ms | 90 ms |
| Canon 5DS, CR2 | 559 ms | 268 ms | 269 ms |
| Canon R6 Mark II, CR3 | 41 ms | 97 ms | 26 ms |
| Canon R5, CR3 | 72 ms | 179 ms | 48 ms |
| Canon R5 Mark II, C-RAW CR3 | 82 ms | 291 ms | 50 ms |

LibRaw reads CR3 on four cores at once, and the others on one. Over 49 CR3 files from 29 Canon models,
RAW and C-RAW, Blood took 23 ms on average and LibRaw 42.

That covers Sony's lossy compressed ARW and Canon's CR2 and CR3. Lossless and uncompressed ARW, the
oldest Sony DSLRs, reduced-size sRAW, a few PowerShots and files outside the native paths go through LibRaw. You can
switch decoders at the bottom of the edit panel.

For compatible uncompressed and losslessly compressed 14-bit Fuji X-Trans RAFs, Hemolumen reads
the sensor strips in parallel, develops a half-size preview and uses Metal for
full-size demosaicing. Other variants use LibRaw, as does full-size development
when Metal is unavailable. LibRaw provides camera metadata on both paths.

## Opening .raw files

Hemolumen opens supported camera `.raw` files through LibRaw. It also reads headerless images
with three 8-bit sRGB bytes per pixel in red, green, blue order and no padding between rows.
The limit for these images is 32 megapixels and 32,768 pixels per side.

For an exact size, put a plain text file named `image.size` beside `image.raw`. Write the width
and height in pixels on one line, for example `1320 396`, then click **Refresh**. Without that
file, Hemolumen estimates the dimensions when there is a clear match and labels them in **Edit**.
If the dimensions are ambiguous, add the size file. Other headerless pixel formats need conversion.

## How fast

In two runs of the packaged app with the persistent library, the first screen of thumbnails was
sharp in 179 ms with a fresh library and 83 ms on reopening. At 30 photos per second, the median
time to show a preview was 5.9 ms in both runs. The timing starts in the window loop. Metadata
indexing continues in the background. This test used 10,000 hard links to four RAW files on the
internal drive, so it benefits from repeated reads of the same data. An external SSD with unique
photos will have different timings.

The earlier measurements below predate the persistent library. They used 10,000 copies of six
files on the internal drive of an M4 Pro Mac with other work running.

| | |
|---|---|
| List 10,000 photos | 10 to 40 ms |
| First screen of sharp thumbnails | about 0.1 s |
| Flip to the next photo | 2 to 5 ms |
| Full RAW after you stop flipping | 0.3 to 0.4 s |
| Zoom to 1:1 | about 0.2 s |
| Move a color slider | 7 to 10 ms |
| Move the sharpening or straightening slider | about 15 ms |
| Move a noise slider at 1:1 | about 35 ms |

- **Flipping never waits for RAW.** Background threads decode the previews of the photos around you.
- **Color adjustments share one matrix, one curve and one color cube.** RGB curves and imported
  LUTs are folded into that cube. Glow effects add a separate pass only when enabled.
- **Noise reduction, sharpening and cropping are kept.** They run before color, so they aren't redone
  while you grade.

## Lens correction

**As shot** corrects what the camera corrected in its own JPEG, so nothing moves when the RAW replaces
the preview. **Full** corrects everything the file has numbers for. **Off** shows what the lens drew.

- Sony files have had them since about 2014, for lenses the camera knows. Most Sony bodies already even
  out dark corners in the RAW itself, so Hemolumen leaves those alone unless the camera's setting was
  off. The RX100 III doesn't, and its corners stay a little dark.
- Canon CR3 files have them, and so do CR2 files from some bodies since 2012, such as the 80D.
- For other cameras that straighten their JPEGs, such as Nikon's Z, Hemolumen works out the distortion
  by comparing the RAW with the JPEG.
- Older cameras and lenses the camera doesn't know aren't corrected, and there are no sliders to do it
  by hand yet.

Neither company documents these numbers. How they are read was checked by measuring the RAW against the
JPEG: over 107 sample files, the two are usually within 2 pixels of each other in a 6000-pixel photo,
and within about 6 near the edges.

## Benchmark your own drive

`make bench-drive PHOTOS="/Volumes/Archive/Shoot"` runs the editor tour against
a real folder. Use at least 121 readable photos for all 120 flips. It uses a temporary
home for the library, previews and edits. Only run it on a folder you can read locally.
`build/hemolumen --bench-native FILE.RAF` measures development in memory, excluding
storage, lens analysis and file encoding. Use `--raf-check` to compare the native
unpack with LibRaw, or `--bench` to time LibRaw.

## The code

See the [architecture guide](ARCHITECTURE.md) for the compiler layers, renderer, job scheduling,
persistence and tests. The app and CLI share a binary. Both use the same RAW development,
film simulation and export code.

`make check` needs the normal build tools and Python 3.11 or later. The full verification
suite also needs Pillow. Its first run downloads about 102 MiB of checksum-verified, public
domain RAW files from [raw.pixls.us](https://raw.pixls.us). It uses isolated libraries.

```sh
python3 -m venv /tmp/hemolumen-checks
/tmp/hemolumen-checks/bin/python -m pip install Pillow==13.0.0
make verify PYTHON=/tmp/hemolumen-checks/bin/python
```

Add `REQUIRE_METAL=1` to require real GPU execution or `RAW_FIXTURES=/path/to/folder` to
use a local copy of the files in [the manifest](tests/photos/sources.tsv). For a specific check,
use `make check-layers`, `make check-pictures`, `make check-window` or `make check-performance`.
These last three run the signed bundle. The performance check uses 10,000 hard links.

```sh
make check                                       # build, types, dependencies, lint, tests, agent guide
make check-live PHOTOS=FOLDER                    # commands against an open window
build/hemolumen --race FILE...                   # LibRaw against Blood, with every value compared
build/hemolumen --same FILE...                   # the same, from file to finished scene
build/hemolumen --chew FILE...                   # damaged copies of a file
build/hemolumen --crop FILE...                   # crops line up between preview and RAW
build/hemolumen --lens FILE...                   # what was corrected, and how far off the JPEG it still is
build/hemolumen --agree FILE...                  # half-size and full-size RAWs are framed and lit alike
build/hemolumen --noise FILE...                  # how noisy a photo is
build/hemolumen --tour FOLDER OUTPUT/live        # timings in a real window
build/hemolumen --tour FOLDER OUTPUT/pictures    # the screenshots above
build/hemolumen --try FOLDER OUTPUT/try          # real mouse and key events, checked
build/hemolumen --try FOLDER OUTPUT/library      # library and LUT checks, use a scratch HEMOLUMEN_HOME
build/hemolumen --try FOLDER OUTPUT/swap         # switch folders while they load
```

## Credits

RAW decoding for most cameras: [LibRaw](https://www.libraw.org). Blood's CR3 decoder was written from
Alexey Danilchenko's work in LibRaw and Laurent Clévy's [notes on CR3](https://github.com/lclevy/canon_cr3),
and reading the lens numbers builds on [ExifTool](https://exiftool.org) and
[darktable](https://www.darktable.org). The photos in the screenshots are
public domain samples from [raw.pixls.us](https://raw.pixls.us).

## License

[MIT](LICENSE) covers the project except for four files derived from LibRaw and covered by
[CDDL 1.0](LICENSES/CDDL-1.0.txt). The CR3 decoder is in [crx.blood](src/decode/crx.blood)
and [crx_lossy.blood](src/decode/crx_lossy.blood). [masked_border.h](native/masked_border.h)
finds the covered edge of a Canon sensor. [raf.c](native/raf.c) decodes lossless X-Trans strips. If you distribute changes to these files, share
their source under the same license.
