#!/bin/sh
# Per-project settings for the test kit. Sourced by test.sh, run_tests.sh,
# check.sh, install_hooks.sh and pre_push.sh. Edit these for each project.

# Folders scanned for scripts with a class_name (a new one triggers a re-import).
CODE_DIRS="${CODE_DIRS:-src tests}"

# The plain game-rules folder (Testing.md §3). check.sh fails if it uses nodes,
# _process, real time or global random. Empty = no guard (small projects).
RULES_DIR="${RULES_DIR:-}"

# Test folders that play the whole game; they also run whenever RULES_DIR changes.
WHOLE_GAME_TESTS="${WHOLE_GAME_TESTS:-}"

# If the Git repository root is one folder above project.godot, name this folder
# (Blood Farmer: "game"). Empty = project.godot is at the repo root.
PROJECT_SUBDIR="${PROJECT_SUBDIR:-}"

# Branch that --changed compares against.
MAIN_BRANCH="${MAIN_BRANCH:-master}"

# true if the repo uses Git LFS (the pre-push hook then runs git lfs pre-push).
USE_LFS="${USE_LFS:-false}"

# true to run gdformat + gdlint in check.sh (pip install gdtoolkit).
USE_GDTOOLKIT="${USE_GDTOOLKIT:-false}"

# false (studio default, Dean 2026-12-05): pre-commit = format/lint/guard only;
# tests run on push. true: pre-commit also runs the tests that use what changed.
PRE_COMMIT_TESTS="${PRE_COMMIT_TESTS:-false}"

# How many Godot processes run_tests.sh starts at once.
TEST_SHARDS="${TEST_SHARDS:-4}"
