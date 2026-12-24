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

# keep the local build's media in sync with docs/media (Pages serves docs/media)
if [ -d docs/media ]; then
	rm -rf dist/media
	cp -r docs/media dist/media
fi

echo "Built dist/game.html ($(wc -c < dist/game.html) bytes) and docs/index.html"
