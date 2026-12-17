#!/bin/bash
set -euo pipefail
source "$(dirname "$0")/common.bash"

workers=8
last_part=33
batch_size=$((last_part / workers))
pids=()
for ((i=0; i<workers; i++)); do
    from=$((i * batch_size))
    to=$((from + batch_size - 1))
    if (( i == workers - 1 )); then to=$last_part; fi
    nice -n 19 macos/partLoop.sh "$from" "$to" parts &
    pids+=("$!")
done

status=0
for pid in "${pids[@]}"; do
    wait "$pid" || status=1
done
exit "$status"
