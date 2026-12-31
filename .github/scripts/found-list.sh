#!/bin/bash
# Usage: found-list.sh <release-dir>
# Writes the signed "New on GitHub, not reviewed" list into <release-dir>: discovered.json(.sig),
# the icon pack and READMEs. Apps the build server built (found-builds release) get their
# builds, so Drip can install them as "checked by machine". Needs drip-cat, DRIP_SIGNING_KEY,
# GH_TOKEN, and discovered/apps from the scout.
set -euo pipefail
rel=$1; mkdir -p "$rel"
here=$(cd "$(dirname "$0")" && pwd)
repo=${GITHUB_REPOSITORY:-KeyganTheGreat/drip-catalogue}
watch="$RUNNER_TEMP/latest.json"
[ -s "$watch" ] || curl -fsSL -m 60 https://blood-watch.kit-langton.workers.dev/data/latest.json -o "$watch" || echo '{}' > "$watch"
GITHUB_TOKEN=$GH_TOKEN drip-cat lists "$RUNNER_TEMP/lists.json"
gh release download found-builds-state -p builds.json -D "$RUNNER_TEMP" --clobber 2>/dev/null || gh release download found-builds -p builds.json -D "$RUNNER_TEMP" --clobber 2>/dev/null || echo '{"builds":[]}' > "$RUNNER_TEMP/builds.json"
python3 "$here/found.py" results "$RUNNER_TEMP/builds.json" discovered/apps discovered
GITHUB_TOKEN=$GH_TOKEN drip-cat icons discovered/apps --out icons-found && bash "$here/icons.sh" icons-found
drip-cat index discovered/apps --out discovered --serial "$(date +%s)" --base-url . \
  --builds-base-url "https://github.com/$repo/releases/download/found-builds" \
  --watch "$watch" --lists "$RUNNER_TEMP/lists.json" --icons icons-found --icons-name discovered-icons.tar.gz
# Archives uploaded after the first release filled up live in found-builds-<platform>.
gh release view found-builds --json assets --jq '.assets[].name' > "$RUNNER_TEMP/old-assets.txt" 2>/dev/null || : > "$RUNNER_TEMP/old-assets.txt"
python3 "$here/found.py" urls discovered/index.json "$RUNNER_TEMP/old-assets.txt" "https://github.com/$repo/releases/download"
python3 "$here/found.py" readme-urls discovered/index.json "https://github.com/$repo/releases/download/found-readmes"
cp discovered/index.json "$rel/discovered.json"
cp discovered/discovered-icons.tar.gz "$rel"/ 2>/dev/null || true
# READMEs of found apps (about 800) live in their own release, and only changed ones are
# uploaded: replacing hundreds of files every run hit GitHub's file limit and HTTP 500s.
bash "$here/found-readmes.sh" discovered
key="$RUNNER_TEMP/k"; umask 077; printf '%s\n' "$DRIP_SIGNING_KEY" > "$key"; umask 022
drip-cat sign "$rel/discovered.json" --key "$key"; rm -f "$key"
