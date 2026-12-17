#!/bin/bash
set -euo pipefail
source "$(dirname "$0")/common.bash"

export_parts stl "$@"
