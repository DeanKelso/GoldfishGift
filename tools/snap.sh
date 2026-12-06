#!/bin/sh
# Screenshots from a scenario (opens a game window for a few seconds).
#
# Usage: sh tools/snap.sh <scenario> [WIDTHxHEIGHT]
#        sh tools/snap.sh            (lists scenarios)
# Scenarios: tools/scenarios/<name>.gd   Stills: .godot/snap/<scenario>_<shot>.png
# Size defaults to the project's viewport size.
set -eu
cd "$(dirname "$0")/.."
. tools/godot_bin.sh

if [ "$#" -eq 0 ]; then
	echo "Scenarios:"
	for f in tools/scenarios/*.gd; do
		printf '  %-14s %s\n' "$(basename "$f" .gd)" "$(sed -n 's/^## //p' "$f" | head -n 1)"
	done
	exit 0
fi

w="$(sed -n 's/^window\/size\/viewport_width=//p' project.godot)"
h="$(sed -n 's/^window\/size\/viewport_height=//p' project.godot)"
size="${2:-${w:-1152}x${h:-648}}"
log=".godot/snap.log"
"$godot_bin" --path . --resolution "$size" -s res://tools/snap.gd -- "$1" > "$log" 2>&1 || true
grep -E "^SNAP|SCRIPT ERROR|Parse Error" "$log" | sed 's/^SNAP-LOG /  /; s/^SNAP-ERROR /ERROR: /; s/^SNAP /saved /'
