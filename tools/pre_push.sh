#!/bin/sh
# The pre-push hook. Every push gets the quick checks (format, lint, rules guard).
# A push that changes only docs (or nothing inside this project) stops there; anything
# else runs the tests that use what changed (tools/run_tests.sh and its planner).
#
# tools/check.sh, which runs every test, is run once per batch of work before a
# playtest.
#
# Git passes the refs being pushed on stdin, and Git LFS needs them too, so they
# are read once here and handed on.

set -eu

cd "$(dirname "$0")/.."
. tools/test_config.sh

zero="0000000000000000000000000000000000000000"
refs="$(cat)"
changed=""
unknown=false
while read -r local_ref local_sha remote_ref remote_sha; do
	[ -n "${local_sha:-}" ] || continue
	# Deleting a branch pushes nothing to check.
	[ "$local_sha" != "$zero" ] || continue
	base="$remote_sha"
	if [ "$remote_sha" = "$zero" ]; then
		# A new branch: compare with where it left main.
		base="$(git merge-base "$local_sha" "origin/$MAIN_BRANCH" 2>/dev/null || true)"
	fi
	if [ -z "$base" ]; then
		unknown=true
	else
		changed="$changed
$(git diff --name-only --relative "$base" "$local_sha")"
	fi
done <<REFS
$refs
REFS

# Docs hold no code, and --relative already left out files outside this project.
# A push that changes no files, such as deleting a branch, has nothing to test. A branch whose
# starting point can't be found is tested in full, to be safe.
small=true
if [ "$unknown" = true ]; then
	small=false
fi
for file in $changed; do
	case "$file" in
		*.md) ;;
		*) small=false ;;
	esac
done

tools/check.sh --quick < /dev/null || exit 1
if [ "$small" = true ]; then
	echo "Only docs changed, so the quick checks are enough:"
	echo "$changed" | sed '/^$/d; s/^/  /'
elif [ "$unknown" = true ]; then
	tools/run_tests.sh < /dev/null || exit 1
else
	# Only the tests that use what changed. The planner runs them all when the
	# change reaches core code.
	mkdir -p .godot
	echo "$changed" | sed '/^$/d' | sort -u > .godot/push_changed.txt
	tools/run_tests.sh --files=.godot/push_changed.txt < /dev/null || exit 1
fi

if [ "$USE_LFS" = true ]; then
	command -v git-lfs >/dev/null 2>&1 || {
		echo >&2 "This repository uses Git LFS, but 'git-lfs' was not found on your path."
		exit 2
	}
	printf '%s\n' "$refs" | git lfs pre-push "$@"
fi
