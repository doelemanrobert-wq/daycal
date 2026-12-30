#!/bin/bash
# Builds the Linux drawing program as linux/build/draw. Needs gcc, cairo, freetype2, harfbuzz and libjpeg-turbo.
set -euo pipefail
cd "$(dirname "$0")"
mkdir -p build
if [[ -x build/draw && -z $(find engine build.sh -newer build/draw -print -quit) ]]; then echo "linux/build/draw is up to date"; exit 0; fi
g++ -std=c++20 -O3 -Wall -Wextra engine/*.cpp -o build/draw $(pkg-config --cflags --libs cairo cairo-ft freetype2 harfbuzz libjpeg) -pthread
echo "linux/build/draw"
