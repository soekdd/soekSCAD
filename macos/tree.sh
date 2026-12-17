#!/bin/bash
set -euo pipefail
source "$(dirname "$0")/common.bash"

mkdir -p output/kitchen/parts output/logs
openscad src/kitchen/_outputTree.scad -o output/kitchen/parts/tree.stl >output/logs/tree.log 2>&1
