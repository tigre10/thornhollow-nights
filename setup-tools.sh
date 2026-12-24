#!/usr/bin/env bash
# Downloads tweego + the SugarCube 2 story format into ./tools
# (tools/ is gitignored — run this once after cloning)
set -euo pipefail
cd "$(dirname "$0")"

TWEEGO_VER=2.1.1
SC_VER=2.37.3

mkdir -p tools

case "$(uname -s)" in
	Darwin) TWEEGO_PLATFORM=darwin-x64 ;;
	Linux)  TWEEGO_PLATFORM=linux-x64 ;;
	*) echo "Unsupported platform: $(uname -s) — edit TWEEGO_PLATFORM in setup-tools.sh" >&2; exit 1 ;;
esac

if [ ! -x tools/tweego ]; then
	echo "Downloading tweego ${TWEEGO_VER} (${TWEEGO_PLATFORM})..."
	curl -fsSL -o tools/tweego.zip \
		"https://github.com/tmedwards/tweego/releases/download/v${TWEEGO_VER}/tweego-${TWEEGO_VER}-${TWEEGO_PLATFORM}.zip"
	python3 -c "import zipfile; zipfile.ZipFile('tools/tweego.zip').extractall('tools')"
	chmod +x tools/tweego
fi

if [ ! -f tools/storyformats/sugarcube-2/format.js ] \
	|| ! grep -q "${SC_VER}" tools/storyformats/sugarcube-2/format.js; then
	echo "Downloading SugarCube ${SC_VER}..."
	curl -fsSL -o tools/sc.zip \
		"https://github.com/tmedwards/sugarcube-2/releases/download/v${SC_VER}/sugarcube-2.${SC_VER}-for-twine-2.1-local.zip"
	python3 -c "import zipfile; zipfile.ZipFile('tools/sc.zip').extractall('tools/storyformats')"
fi

./tools/tweego --list-formats | grep -q sugarcube-2 \
	&& echo "tools ready (tweego + SugarCube ${SC_VER})" \
	|| { echo "tweego cannot see the sugarcube-2 format" >&2; exit 1; }
