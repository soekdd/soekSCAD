#!/bin/bash
set -euo pipefail
source "$(dirname "$0")/common.bash"

mkdir -p output/kitchen/parts
openscad src/kitchen/_outputKitchen.scad -o output/kitchen/parts/kitchen.stl
