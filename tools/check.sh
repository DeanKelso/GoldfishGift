#!/bin/sh
# Runs every check: format, lint, the rules guard, then every headless test.
# What runs is set in tools/test_config.sh.
# Exits non-zero on the first failure, so a hook can block the commit or push.
#
# Usage: tools/check.sh           everything
#        tools/check.sh --quick   skips the tests (the pre-commit hook runs this)
# Set GODOT to your Godot binary if it isn't found automatically.
#
# The tests run through tools/run_tests.sh: four Godot processes at once, last
# run's failures first, stopping at the first failure.

set -eu

cd "$(dirname "$0")/.."

. tools/test_config.sh

quick=false
if [ "${1:-}" = "--quick" ]; then
	quick=true
fi

if [ "$USE_GDTOOLKIT" = true ]; then
	if ! command -v gdformat > /dev/null 2>&1; then
		echo "gdformat not found. Install with: pip install gdtoolkit" >&2
		echo "(or set USE_GDTOOLKIT=false in tools/test_config.sh)" >&2
		exit 1
	fi
	# addons/ is third-party code, so it isn't held to our style rules.
	gd_files="$(find . -name '*.gd' -not -path './addons/*' -not -path './.godot/*')"

	echo "== gdformat =="
	# shellcheck disable=SC2086 # word splitting is how the file list is passed
	gdformat --check $gd_files

	echo "== gdlint =="
	# Test files get looser limits from tests/gdlintrc. gdlint reads the config in
	# the folder it runs from, so tests are linted from inside tests/.
	code_files="$(echo "$gd_files" | grep -v '^\./tests/' || true)"
	test_files="$(cd tests && find . -name '*.gd')"
	# shellcheck disable=SC2086
	gdlint $code_files
	# shellcheck disable=SC2086
	(cd tests && gdlint $test_files)
fi

# The game rules must stay plain, testable and deterministic (Testing.md §3):
# no nodes, no frame callbacks, no real clock, no unseeded randomness.
# Nothing else would catch these, and each one quietly breaks tests or AFK maths.
if [ -n "$RULES_DIR" ]; then
	echo "== rules guard ($RULES_DIR) =="
	if [ ! -d "$RULES_DIR" ]; then
		echo "$RULES_DIR is missing, so the rules can't be checked. Was it moved?" >&2
		exit 1
	fi
	rules_pattern='extends +Node|func _(physics_)?process\(|Time\.get_|OS\.get_ticks|(^|[^.A-Za-z_])(randomize|randi|randf|randi_range|randf_range)\('
	if grep -rnE "$rules_pattern" "$RULES_DIR" --include='*.gd'; then
		echo "$RULES_DIR must not use nodes, _process, real time or global random." >&2
		echo "Use an injected sim clock and a seeded RandomNumberGenerator." >&2
		exit 1
	fi
fi

if [ "$quick" = true ]; then
	echo "Quick checks passed. Tests run on push, or with: sh tools/check.sh"
	exit 0
fi

echo "== tests =="
exec tools/run_tests.sh
