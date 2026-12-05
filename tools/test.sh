#!/bin/sh
# Runs the quick test suite (all of tests/unit) in one headless Godot launch and
# prints only the summary, or only the failures.
#
# Usage: tools/test.sh                 (every test)
#        tools/test.sh test_slider_math (named files, with or without .gd)
# Set GODOT to your Godot console binary if it isn't found automatically.

set -eu
cd "$(dirname "$0")/.."
. tools/godot_bin.sh

paths=""
for name in "$@"; do
	file="$(basename "${name%.gd}").gd"
	found="$(find tests -name "$file" | head -n 1)"
	[ -z "$found" ] && { echo "No test file called $file under tests/." >&2; exit 1; }
	paths="${paths:+$paths,}res://$found"
done

# New class_name scripts need an import before Godot can find them.
if [ ! -f .godot/global_script_class_cache.cfg ] || \
	[ -n "$(find src tests -name '*.gd' -newer .godot/global_script_class_cache.cfg 2>/dev/null | head -n 1)" ]; then
	"$godot_bin" --headless --import >/dev/null 2>&1 || true
fi

log=".godot/last_test_run.log"
status=0
if [ -n "$paths" ]; then
	"$godot_bin" --headless -s addons/gut/gut_cmdln.gd -gconfig= -gtest="$paths" \
		-gdisable_colors -gexit > "$log" 2>&1 || status=$?
else
	"$godot_bin" --headless -s addons/gut/gut_cmdln.gd -gconfig= -gdir=res://tests/unit \
		-ginclude_subdirs -gprefix=test_ -gdisable_colors -gexit > "$log" 2>&1 || status=$?
fi

if grep -q -e "Parse Error" -e "Failed to load script" -e "SCRIPT ERROR" "$log"; then
	grep -B1 -A3 -e "Parse Error" -e "Failed to load script" -e "SCRIPT ERROR" "$log" | head -40
	[ "$status" -eq 0 ] && status=1
fi
if [ "$status" -eq 0 ]; then
	sed -n '/^Totals$/,/^Time /p' "$log"
	echo "All passed."
else
	sed -n '/^= Run Summary$/,$p' "$log" | head -80
	echo "Tests failed (exit $status). Full log: $log" >&2
fi
exit "$status"
