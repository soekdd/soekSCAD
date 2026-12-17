#!/bin/bash
set -euo pipefail
source "$(dirname "$0")/common.bash"

exec macos/partLoop.sh 32 32 single
