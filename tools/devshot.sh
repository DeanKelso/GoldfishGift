#!/bin/sh
# Devlog screenshots: runs a snap scenario and keeps its stills in
# docs/media/screenshots/YYYY-MM-DD_<name>[_<shot>].png (Documentation.md).
#
# Usage: sh tools/devshot.sh <scenario> <name> [WIDTHxHEIGHT]
#   e.g. sh tools/devshot.sh home needs-meters
set -eu
cd "$(dirname "$0")/.."
[ "$#" -ge 2 ] || { echo "Usage: sh tools/devshot.sh <scenario> <name> [WIDTHxHEIGHT]"; exit 1; }
scenario="$1"; name="$2"; day="$(date +%Y-%m-%d)"
rm -f .godot/snap/"$scenario"_*.png
sh tools/snap.sh "$scenario" ${3:-}
mkdir -p docs/media/screenshots
n=0
for f in .godot/snap/"$scenario"_*.png; do
	[ -e "$f" ] || continue
	shot="$(basename "$f" .png)"; shot="${shot#"$scenario"_}"
	out="docs/media/screenshots/${day}_${name}_${shot}.png"
	cp "$f" "$out"; echo "kept $out"; n=$((n + 1))
done
[ "$n" -gt 0 ] || { echo "No stills made." >&2; exit 1; }
