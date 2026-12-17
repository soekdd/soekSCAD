#!/bin/bash
set -euo pipefail
source "$(dirname "$0")/common.bash"

mkdir -p output/kitchen/boards output/logs
status=0
for board in {0..3}; do
    echo "Generating board $board"
    openscad src/kitchen/_outputFront.scad -D "material=$board" \
        -o "output/kitchen/boards/board$board.stl" >>output/logs/boards.log 2>&1 || status=1
done
exit "$status"
