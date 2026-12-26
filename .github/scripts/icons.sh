#!/bin/bash
# Usage: tools/icons.sh <dir>
# Turns every <id>.icon.<ext> that `drip-cat icons` downloaded into <id>.rgba: 64x64, 8-bit
# RGBA, centred on a transparent square. Needs ImageMagick (`convert`). Images that fail to
# convert are skipped; the app then shows its letter tile.
set -uo pipefail
dir=$1
ok=0; bad=0
im=convert; command -v magick >/dev/null && im=magick
command -v $im >/dev/null || { echo "icons: ImageMagick is not installed"; exit 0; }
for f in "$dir"/*.icon.*; do
  [ -e "$f" ] || continue
  base=$(basename "$f"); id=${base%%.icon.*}
  # SVG: render with rsvg-convert when available (ImageMagick often cannot).
  if [ "${f##*.}" = svg ] && command -v rsvg-convert >/dev/null; then
    timeout 20 rsvg-convert -w 128 -h 128 -a -f png -o "$dir/$id.svg.png" "$f" 2>/dev/null && f="$dir/$id.svg.png"
  fi
  if timeout 20 $im -limit memory 256MiB -limit time 15 -background none -density 300 "$f[0]" \
      -resize 64x64 -gravity center -extent 64x64 -depth 8 "rgba:$dir/$id.rgba" 2>/dev/null \
      && [ "$(stat -c %s "$dir/$id.rgba" 2>/dev/null || stat -f %z "$dir/$id.rgba")" = 16384 ]; then
    ok=$((ok + 1))
  else
    rm -f "$dir/$id.rgba"; bad=$((bad + 1))
  fi
done
echo "icons: $ok converted, $bad skipped"
