#!/bin/bash
# Usage: sign-lists.sh <build-out-dir> <release-dir>
# Writes <release-dir>/index.json (catalogue apps and their builds) and discovered.json
# (the scout's not-reviewed finds), both with relative links, both signed, plus every archive
# and README they name. Needs drip-cat on PATH and DRIP_SIGNING_KEY in the environment.
set -euo pipefail
out=$1; rel=$2
mkdir -p "$rel"
key="$RUNNER_TEMP/drip-signing.key"
umask 077; printf '%s\n' "$DRIP_SIGNING_KEY" > "$key"; umask 022
trap 'rm -f "$key"' EXIT

serial=$(date +%s)
watch="$RUNNER_TEMP/latest.json"
curl -fsSL -m 60 https://blood-watch.kit-langton.workers.dev/data/latest.json -o "$watch" || echo '{}' > "$watch"
here=$(cd "$(dirname "$0")" && pwd)
drip-cat lists "$RUNNER_TEMP/lists.json"
drip-cat icons apps --out icons-cat && bash "$here/icons.sh" icons-cat
drip-cat index apps --out "$out" --serial "$serial" --base-url . --watch "$watch" --icons icons-cat --lists "$RUNNER_TEMP/lists.json"
cp "$out/index.json" "$rel/index.json"; cp "$out/icons.tar.gz" "$rel"/ 2>/dev/null || true
for d in "$out"/*/; do
  cp "$d"*.readme.md "$rel"/ 2>/dev/null || true
  cp "$d"*/*.tar.gz "$rel"/ 2>/dev/null || true
done
drip-cat sign "$rel/index.json" --key "$key"

if [ -d discovered/apps ] && [ -n "$(ls discovered/apps 2>/dev/null)" ]; then
  GH_TOKEN=${GH_TOKEN:-$GITHUB_TOKEN} bash "$here/found-list.sh" "$rel"
fi
ls -la "$rel" | tail -n +2 | wc -l | xargs echo "files in the release:"
