#!/bin/bash
set -euo pipefail
pids=$(pgrep -i -x -u "$UID" openscad)
for pid in $pids; do
    renice 19 -p "$pid"
done
