#!/usr/bin/env bash
# Build independently playable, minified browser releases; never copy Douyin SDK or platform state.
set -eu
if [ "$#" -ne 2 ]; then
  echo 'Usage: bash scripts/import-playground.sh <hotpot H5 root> <twin-cats generated H5 root>' >&2; exit 2
fi
root=$(cd "$(dirname "$0")/.." && pwd)
hotpot=$(cd "$1" && pwd)
cats=$(cd "$2" && pwd)
for src in "$hotpot" "$cats"; do test -f "$src/main.js" && test -f "$src/index.html" || exit 2; done
esbuild="${ESBUILD_BIN:-$(find "$root/node_modules/.pnpm" -path '*/node_modules/esbuild/bin/esbuild' -type f | head -1)}"
test -x "$esbuild" || { echo 'Install dependencies with pnpm install first, or set ESBUILD_BIN.' >&2; exit 2; }
stage=$(mktemp -d)
trap 'rm -rf "$stage"' EXIT
for name in hotpot twin-cats; do
  src="$hotpot"; [ "$name" = hotpot ] || src="$cats"
  code="$stage/$name/code"; dest="$stage/$name/output"
  mkdir -p "$code/scenes" "$dest/assets"
  if [ "$name" = hotpot ]; then
    cp "$src"/{main,table,rules,pointer-coordinates,safe-layout}.js "$code/"
    cp "$src/scenes/"{feed,detail,batch}.js "$code/scenes/"
    mkdir -p "$dest/fonts" "$dest/detail/assets"
    cp "$src/fonts/"{NotoSansSC-Subset.ttf,OFL-NotoSansSC.txt} "$dest/fonts/"
    cp "$src/detail/assets/extra.webp" "$dest/detail/assets/"
    cp "$src/assets/"{pot.jpg,food.png,gold.mp3,drop.mp3,soft.mp3,pick.mp3,end.mp3,boil.mp3} "$dest/assets/"
  else
    cp "$src"/{main,board,cloud,puzzles,chapters}.js "$code/"
    cp "$src/scenes/"{feed,detail}.js "$code/scenes/"
    cp "$src/assets/"{garden.jpg,logo.png,cat0.png,cat1.png,bowl0.png,bowl1.png,rock.png,bush.png,snack.png,portal.png,back.mp3,fish.mp3,hop.mp3,win.mp3} "$dest/assets/"
    python3 - "$code/main.js" <<'PY'
import sys
from pathlib import Path
p = Path(sys.argv[1])
s = p.read_text()
s = s.replace("wantedScene === 'feed' ? safe.right : Math.min(safe.right, width - 44)", "safe.right")
s += "\n// Desktop browser controls.\nwindow.addEventListener('keydown', e => {\n  const directions = { ArrowUp: 0, ArrowRight: 1, ArrowDown: 2, ArrowLeft: 3 };\n  if (e.key in directions && wantedScene === 'detail' && !hidden && !game.won && game.chapter === null) {\n    e.preventDefault(); act('dir' + directions[e.key]);\n  }\n});\n"
p.write_text(s)
PY
  fi
  "$esbuild" "$code/main.js" --bundle --platform=browser --format=esm --target=es2022 --minify --legal-comments=none --inject:"$root/src/playground/web-host.js" --outfile="$dest/game.js"
  python3 - "$src/index.html" "$dest/index.html" <<'PY'
import sys
from pathlib import Path
s = Path(sys.argv[1]).read_text()
s = s.replace('<script src="douyin-interact-bridge-sdk.js"></script>', '').replace('src="main.js"', 'src="game.js"').replace(',maximum-scale=1,user-scalable=no', '')
assert 'douyin-interact-bridge-sdk.js' not in s and 'src="game.js"' in s
Path(sys.argv[2]).write_text(s)
PY
done
for name in hotpot twin-cats; do
  # Output folders contain only generated frontend artifacts. Source repositories remain untouched.
  mkdir -p "$root/public/play-assets/$name"
  rsync -a --delete "$stage/$name/output/" "$root/public/play-assets/$name/"
done
