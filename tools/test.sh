#!/bin/sh
# Runs only the test files named, all in one Godot launch, for checking a change
# while working. tools/check.sh still runs everything once per batch and on push.
#
# Usage: tools/test.sh test_merge_rules test_data_validator
#        tools/test.sh tests/unit/sim/test_merge_rules.gd
#        tools/test.sh      (no names: the tests that use what changed since main)
# A name is a test file's name, with or without .gd, found anywhere under tests/.
# Set GODOT to your Godot binary if it isn't found automatically.
#
# Each Godot launch costs seconds before any test runs, so one launch for every
# file beats a launch per file. It re-imports the project only when a script's
# class_name is missing from Godot's class cache, which happens after adding a
# new script file. Without that rescan the new class can't be found, but doing it
# every time wastes 20 to 40 seconds.

set -eu

cd "$(dirname "$0")/.."

# With no names, run the tests that use whatever changed since main.
if [ "$#" -eq 0 ]; then
	exec tools/run_tests.sh --changed
fi

. tools/godot_bin.sh
. tools/test_config.sh

# Turns each name into a res:// path, joined with commas for GUT.
paths=""
for name in "$@"; do
	file="$(basename "${name%.gd}").gd"
	found="$(find tests -name "$file" | head -n 1)"
	if [ -z "$found" ]; then
		echo "No test file called $file under tests/." >&2
		exit 1
	fi
	paths="${paths:+$paths,}res://$found"
done

# A script with a class_name the cache doesn't list means a new file since the
# last import.
cache=".godot/global_script_class_cache.cfg"
needs_import=false
if [ ! -f "$cache" ]; then
	needs_import=true
else
	known=".godot/known_classes.txt"
	grep -o '"res://[^"]*\.gd"' "$cache" | tr -d '"' > "$known"
	new_scripts="$(
		grep -rlE --include='*.gd' '^(@[a-z_]+ +)*class_name ' $CODE_DIRS 2>/dev/null \
			| sed 's|^|res://|' | grep -vxF -f "$known" || true
	)"
	if [ -n "$new_scripts" ]; then
		needs_import=true
		echo "New script files, so importing first:"
		echo "$new_scripts"
	fi
fi
if [ "$needs_import" = true ]; then
	"$godot_bin" --headless --import >/dev/null 2>&1 || true
fi

log=".godot/last_test_run.log"
status=0
# -gconfig= skips .gutconfig.json, which would add every test folder and run the
# whole suite. The pre-run script keeps tests away from the real logs and settings.
"$godot_bin" --headless -s addons/gut/gut_cmdln.gd -gconfig= \
	-gpre_run_script=res://tests/support/test_run_setup.gd \
	-gtest="$paths" -gdisable_colors -gexit > "$log" 2>&1 || status=$?

if grep -q -e "Parse Error" -e "Failed to load script" "$log"; then
	grep -A4 -e "Parse Error" -e "Failed to load script" "$log"
	echo "A script failed to compile, so its tests did not run. Full log: $log" >&2
	exit 1
fi

if [ "$status" -eq 0 ]; then
	sed -n '/^Totals$/,/^Time /p' "$log"
	echo "All passed. Full log: $log"
else
	sed -n '/^= Run Summary$/,$p' "$log"
	echo "Tests failed (exit $status). Full log: $log" >&2
fi

exit "$status"
