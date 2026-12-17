# Shared by the macOS export scripts.
cd "$(dirname "${BASH_SOURCE[0]}")/.."
if ! command -v openscad >/dev/null; then
    export PATH="$PATH:/Applications/OpenSCAD.app/Contents/MacOS"
fi

export_parts() {
    local format=$1
    shift
    if [[ $# != 3 || ! $1 =~ ^[0-9]+$ || ! $2 =~ ^[0-9]+$ || -z $3 ]]; then
        echo "Usage: $0 FROM TO OUTPUT_SUBDIR" >&2
        return 2
    fi
    local from=$((10#$1)) to=$((10#$2)) dir="output/kitchen/$3"
    local part log_prefix=part status=0
    if (( from > to )); then
        echo "FROM must be <= TO" >&2
        return 2
    fi
    if [[ $format == stl ]]; then log_prefix=part_; fi
    mkdir -p "$dir" output/logs
    for ((part=from; part<=to; part++)); do
        echo "Generating part $part at $(date)"
        openscad src/kitchen/_outputPart.scad -D "partNo=$part" \
            -o "$dir/part$part.$format" >"output/logs/$log_prefix$part.log" 2>&1 || status=1
    done
    return "$status"
}
