#!/usr/bin/env bash
# Rebuild the standalone browser edition without changing the original project.
set -eu
if [ "$#" -ne 1 ]; then
  echo 'Usage: bash scripts/import-fair-share.sh <一碗水端平 project root>' >&2
  exit 2
fi
root=$(cd "$(dirname "$0")/.." && pwd)
src=$(cd "$1" && pwd)
stage=$(mktemp -d)
trap 'rm -rf "$stage"' EXIT
mkdir -p "$stage/game/scenes" "$stage/game/audio" "$stage/game/fonts" "$stage/tools"
cp "$src/web.js" "$stage/"
cp "$src/game/"{art,cats,cut,engine,food,kitchen,layout,logo,music,pointer-coordinates,round,safe-layout,ui,world}.js "$stage/game/"
cp "$src/game/scenes/detail.js" "$stage/game/scenes/"
cp "$src/game/audio/"{cut,plate,tap,angry,happy,bgm}.mp3 "$stage/game/audio/"
cp "$src/game/fonts/"{MapleSubset.ttf,OFL.txt} "$stage/game/fonts/"
cp "$src/tools/build.mjs" "$stage/tools/"
ln -s "$src/node_modules" "$stage/node_modules"
(cd "$stage" && node tools/build.mjs)
mkdir -p "$root/public/play-assets/fair-share"
cp "$stage/一碗水端平.html" "$root/public/play-assets/fair-share/index.html"
# Preserve pinch zoom for the full-screen browser entry.
python3 - "$root/public/play-assets/fair-share/index.html" <<'PY'
import sys
from pathlib import Path
p=Path(sys.argv[1])
p.write_text(p.read_text().replace(', user-scalable=no',''))
PY
