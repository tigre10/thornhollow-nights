#!/usr/bin/env bash
# Build the game: src/*.twee -> dist/game.html (and docs/index.html for GitHub Pages)
# Usage: ./build.sh
set -euo pipefail
cd "$(dirname "$0")"

if [ ! -x tools/tweego ] || [ ! -f tools/storyformats/sugarcube-2/format.js ]; then
	./setup-tools.sh
fi

mkdir -p dist docs
./tools/tweego -f sugarcube-2 -o dist/game.html src/*.twee
cp dist/game.html docs/index.html
touch docs/.nojekyll

echo "Built dist/game.html ($(wc -c < dist/game.html) bytes) and docs/index.html"
