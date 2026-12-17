#!/bin/bash
set -euo pipefail
source "$(dirname "$0")/common.bash"

mkdir -p output/stl
openscad --hardwarnings --export-format binstl src/lamp/Wicker.scad -o output/stl/wicker.stl
