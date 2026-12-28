# bdify

bdify compares two images pixel by pixel and writes a PNG that highlights the differences.
This Blood port of [jihchi/dify](https://github.com/jihchi/dify/tree/0e5f1fa546d7cd134cbb12cb019f337d36a3a053)
uses the native Blood [`image`](https://github.com/anomalyco/blood/tree/v0.0.19/pkg/image) package. It accepts PNG, JPEG, BMP, GIF,
WebP, QOI, and PPM input by file content, so the two inputs need not share a format.

Requires [Blood 0.0.19](https://github.com/anomalyco/blood/releases/tag/v0.0.19) and Clang 16 or newer. The first build fetches the locked image dependency.

```sh
blood build bdify.main -o bdify
./bdify before.png after.jpg -o diff.png
./bdify before.png after.png --alpha=0.2 --detect-anti-aliased --block-out=0,0,240,32
```

- **Threshold:** `-t` / `--threshold` sets how sensitive the YIQ comparison is, from
  `0` (most sensitive) to `1`. The default is `0.1`. Transparent pixels are compared
  on a deterministic background so hidden RGB alone does not count as a change.
- **Output:** `-o` / `--output` sets the output path (default `diff.png`). Differences
  are red. With `-d` / `--detect-anti-aliased`, anti-aliased differences are yellow and
  do not count. Unchanged pixels are transparent unless you choose a base image with
  `--copy-image=left` or `--copy-image=right`, or render grayscale with `--alpha=NUM`.
- **Masks:** Repeat `--block-out=X,Y,W,H` to skip changes in multiple rectangles.
  Coordinates are zero-based; as upstream, the far edges `X+W` and `Y+H` are inclusive.
  Masks only apply where both inputs have pixels.
- **Dimensions:** Sizes must match unless you set `-i` / `--ignore-dimensions`. With
  `-i`, the left image defines what is compared; pixels outside the right image count
  as differences. With a right-side base, the output canvas expands to fit both images.

The output is written only when there are counted differences or `--alpha` is set.
The exit status is the number of differences modulo 256, matching upstream on Unix.
Exactly 256 differences can therefore produce an exit status of 0 and still write a diff.
Usage and I/O errors return 1 and print a diagnostic.

The port preserves the comparison algorithm, not codec internals. PNG encoding can
produce different file bytes for the same pixels, and JPEG decoder rounding can change
which near-threshold pixels are counted. Input and output rasters are bounded by the
Blood image package's 67,108,864-pixel limit.

## Tests

```sh
blood test src/bdify_tests.blood
```

### End-to-end tests with the upstream images

The end-to-end runner launches the built `bdify` as a subprocess. It uses the original Dify
fixtures: tiger and water photographs, Cypress screenshots, and the transparent/opaque black
pair. All of the images are included in [`tests/fixtures`](tests/fixtures/); no separate
Dify checkout is needed. Run from the repository root:

```sh
blood build bdify.main -o bdify
blood build bdify_e2e.main -o bdify-e2e
./bdify-e2e ./bdify
```

The runner checks exit statuses, error messages, output paths, and decoded pixels in isolated
temporary directories. The water and Cypress diffs must match the upstream PNGs pixel for pixel.
JPEG cases check the exact decoded output of the locked Blood codec instead, because its rounding
can change pixels compared with Rust's JPEG decoder. No Rust or external image tools are needed.

See [`LICENSE.md`](LICENSE.md) for the upstream MIT notice.
