#!/bin/bash
# Requires Xcode Command Line Tools and ImageMagick (brew install imagemagick).
# Optional output directory for comparing new views with the originals.
set -euo pipefail
root=$(cd "$(dirname "$0")/.." && pwd)
out=${1:-"$root/output/png"}
command -v magick >/dev/null || { echo "Install ImageMagick with brew install imagemagick" >&2; exit 1; }
mesh="$root/output/kitchen/parts/kitchen.stl"
[[ -s $mesh ]] || { echo "Run macos/kitchen.sh first" >&2; exit 1; }
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
clang++ -O3 -std=c++17 "$root/macos/kitchenPNG.cpp" -o "$tmp/render"
mkdir -p "$out"
"$tmp/render" "$mesh" "$tmp"
for i in {1..6}; do
    magick "$tmp/kitchen$i.ppm" -filter box -resize 50% -strip "PNG24:$tmp/kitchen$i.png"
done
mv "$tmp"/kitchen*.png "$out/"
