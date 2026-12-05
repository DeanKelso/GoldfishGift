#!/bin/sh
# Runs tests fast: several Godot processes at once, the likeliest failures first,
# and everything stops at the first failure so it can be fixed and run again.
#
# Usage: tools/run_tests.sh                 every test file
#        tools/run_tests.sh --changed       only tests that use what changed since
#                                           main, committed or not
#        tools/run_tests.sh --changed=REF   the same, since REF
#        tools/run_tests.sh --files=LIST    only these changed files (one per line
#                                           in LIST), as the pre-push hook passes
# Set TEST_SHARDS (tools/test_config.sh) to choose how many processes (default 4), and GODOT for the
# binary if it isn't found automatically.
#
# tools/test_planner.gd decides what runs and in what order. Times and failures
# are kept in .godot, so the next run balances better and retries failures first.

set -eu

cd "$(dirname "$0")/.."

. tools/godot_bin.sh
. tools/test_config.sh
export TEST_RULES_DIR="$RULES_DIR" TEST_WHOLE_GAME_DIRS="$WHOLE_GAME_TESTS"

shards="$TEST_SHARDS"
work=".godot/test_run"
mkdir -p "$work"
rm -f "$work"/*

#region What changed
changed_option=""
case "${1:-}" in
	--changed | --changed=*)
		base="${1#--changed}"
		base="${base#=}"
		base="${base:-$MAIN_BRANCH}"
		{
			# --relative: the planner wants paths inside this Godot project only
			# (the repo root may be one folder up, see PROJECT_SUBDIR).
			git diff --name-only --relative "$(git merge-base "$base" HEAD)"
			git ls-files --others --exclude-standard
		} | sort -u > "$work/changed.txt"
		changed_option="--changed=res://$work/changed.txt"
		;;
	--files=*)
		cp "${1#--files=}" "$work/changed.txt"
		changed_option="--changed=res://$work/changed.txt"
		;;
	"") ;;
	*)
		echo "Unknown option $1. See the top of tools/run_tests.sh." >&2
		exit 1
		;;
esac
#endregion

#region Import if needed
# A script whose class_name isn't in Godot's cache is new, and tests can't find
# its class until Godot rescans the project.
cache=".godot/global_script_class_cache.cfg"
if [ ! -f "$cache" ]; then
	"$godot_bin" --headless --import > /dev/null 2>&1 || true
else
	grep -o '"res://[^"]*\.gd"' "$cache" | tr -d '"' > "$work/known.txt"
	new_scripts="$(
		grep -rlE --include='*.gd' '^(@[a-z_]+ +)*class_name ' $CODE_DIRS \
			2> /dev/null | sed 's|^|res://|' | grep -vxF -f "$work/known.txt" || true
	)"
	if [ -n "$new_scripts" ]; then
		echo "New script files, so importing first."
		"$godot_bin" --headless --import > /dev/null 2>&1 || true
	fi
fi
#endregion

#region Plan
# shellcheck disable=SC2086 # empty when every test runs
"$godot_bin" --headless -s tools/test_planner.gd -- $changed_option \
	--shards="$shards" --out="res://$work/plan.txt" > "$work/planner.log" 2>&1
if [ ! -s "$work/plan.txt" ]; then
	cat "$work/planner.log"
	echo "The test planner failed." >&2
	exit 1
fi
echo "Running $(grep '^reason' "$work/plan.txt" | cut -f2)."
if ! grep -q -e '^first' -e '^shard' "$work/plan.txt"; then
	echo "No tests to run."
	exit 0
fi
#endregion

#region Running
# Starts one Godot process on a comma-separated list of test files, in the
# background, with its own scratch folder.
start() {
	TEST_SHARD="$1" "$godot_bin" --headless -s addons/gut/gut_cmdln.gd -gconfig= \
		-gpre_run_script=res://tests/support/test_run_setup.gd -gtest="$2" \
		-gdisable_colors -gjunit_xml_file="res://$work/shard_$1.xml" -gexit \
		> "$work/shard_$1.log" 2>&1 &
	echo "$!" > "$work/shard_$1.pid"
	echo "$2" > "$work/shard_$1.list"
}

# Waits for every process started, checking their logs each second. The first
# failure stops all of them.
wait_all() {
	while :; do
		running=0
		for pid_file in "$work"/shard_*.pid; do
			[ -f "$pid_file" ] || continue
			if kill -0 "$(cat "$pid_file")" 2> /dev/null; then
				running=$((running + 1))
			fi
		done
		if grep -l -e '\[Failed\]' -e 'Parse Error' -e 'Failed to load script' \
			"$work"/shard_*.log > /dev/null 2>&1; then
			for pid_file in "$work"/shard_*.pid; do
				kill "$(cat "$pid_file")" 2> /dev/null || true
			done
			return 1
		fi
		[ "$running" -gt 0 ] || return 0
		sleep 1
	done
}

# GUT exits non-zero on a failure even when the log missed the words above.
any_exit_failed() {
	for log in "$work"/shard_*.log; do
		if ! grep -q -e '^All tests passed' -e 'All tests passed' "$log"; then
			return 0
		fi
	done
	return 1
}

# Godot itself very rarely crashes while starting up, before loading any test
# (seen once, right after an import). That isn't a test failure, so a process
# that died without running a single test is started again, once, and said so.
# A crash during a test still counts as a failure.
retry_crashed_starts() {
	for log in "$work"/shard_*.log; do
		name="$(basename "$log" .log)"
		name="${name#shard_}"
		[ -f "$work/shard_$name.list" ] || continue
		if grep -q 'All tests passed' "$log" || grep -q '^\* test_' "$log"; then
			continue
		fi
		echo "A Godot process ($name) crashed before running any test; running it again."
		start "$name" "$(cat "$work/shard_$name.list")"
		wait_all || return 1
	done
	return 0
}

failed=false
first="$(grep '^first' "$work/plan.txt" | cut -f2 || true)"
if [ -n "$first" ]; then
	echo "First, what failed last time: $(echo "$first" | tr ',' '\n' | sed 's|.*/||' | tr '\n' ' ')"
	start first "$first"
	wait_all || failed=true
fi
if [ "$failed" = false ]; then
	index=0
	grep '^shard' "$work/plan.txt" | cut -f2 > "$work/shards.txt"
	while read -r list; do
		index=$((index + 1))
		start "$index" "$list"
	done < "$work/shards.txt"
	if [ -n "$first" ]; then
		echo "Then the rest, in $index processes at once."
	else
		echo "In $index processes at once."
	fi
	wait_all || failed=true
fi
if [ "$failed" = false ] && ! retry_crashed_starts; then
	failed=true
fi
if [ "$failed" = false ] && any_exit_failed; then
	failed=true
fi
#endregion

#region Results
"$godot_bin" --headless -s tools/test_results.gd -- --dir="res://$work" > "$work/results.log" 2>&1 || true
sed -n '/^=== RESULTS/,$p' "$work/results.log" | sed '1d'
if [ "$failed" = true ]; then
	echo "Stopped at the first failure. Fix it and run again: failed files go first next time." >&2
	echo "Logs: $work/shard_*.log" >&2
	exit 1
fi
echo "All tests passed."
#endregion
