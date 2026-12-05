#!/bin/sh
# Finds the Godot binary for the other tools scripts. Sourced, not run: it sets
# $godot_bin or exits. Set the GODOT environment variable to override it.
#
# Headless runs need the *console* build on Windows, or nothing is printed.

if [ -n "${GODOT:-}" ]; then
	godot_bin="$GODOT"
elif [ -x "/c/Users/Dean/Desktop/1v1-Mebro_Godot/Godot/Godot_v4.7.1-stable_win64_console.exe" ]; then
	godot_bin="/c/Users/Dean/Desktop/1v1-Mebro_Godot/Godot/Godot_v4.7.1-stable_win64_console.exe"
elif command -v godot_console > /dev/null 2>&1; then
	godot_bin="godot_console"
elif command -v godot > /dev/null 2>&1; then
	godot_bin="godot"
else
	echo "Godot not found. Set the GODOT environment variable." >&2
	exit 1
fi
