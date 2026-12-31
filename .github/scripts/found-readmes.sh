#!/bin/bash
# Usage: found-readmes.sh <discovered-dir>
# Uploads changed READMEs of found apps to the `found-readmes` release. A manifest there
# (readmes.sha256) records what is uploaded, so unchanged files are skipped.
set -euo pipefail
dir=$1
tag=found-readmes
gh release view "$tag" >/dev/null 2>&1 || gh release create "$tag" --latest=false \
  --title "READMEs of programs found by the scout" --notes "Shown on Drip's app pages."
old="$RUNNER_TEMP/readmes-old.sha256"
gh release download "$tag" -p readmes.sha256 -O "$old" --clobber 2>/dev/null || : > "$old"
new="$RUNNER_TEMP/readmes.sha256"; : > "$new"
up=0
for f in "$dir"/*/*.readme.md; do
  [ -f "$f" ] || continue
  line="$(sha256sum < "$f" | cut -d' ' -f1)  $(basename "$f")"
  echo "$line" >> "$new"
  grep -qxF "$line" "$old" && continue
  for i in 1 2 3; do gh release upload "$tag" "$f" --clobber >/dev/null && break; sleep 5; done
  up=$((up + 1))
done
gh release upload "$tag" "$new" --clobber >/dev/null
echo "readmes: $up uploaded, $(wc -l < "$new") listed"
