#!/bin/sh
# Screenshot of the running game (opens a window briefly): .godot/snap.png
set -eu
cd "$(dirname "$0")/.."
. tools/godot_bin.sh
"$godot_bin" --path . --resolution 390x844 -s tools/snap.gd > .godot/snap.log 2>&1 || true
grep -E "SNAP|SCRIPT ERROR|ERROR:|Parse Error" .godot/snap.log | grep -vE "leaked|still in use" | head -30
