#!/bin/sh
# Builds the web version and publishes it to GitHub Pages (gh-pages branch).
# Usage: sh tools/deploy.sh [--no-build]
# Live at: https://deankelso.github.io/GoldfishGift/
set -eu
cd "$(dirname "$0")/.."

[ "${1:-}" = "--no-build" ] || sh tools/export_web.sh

remote=$(git remote get-url origin)
stage=".godot/pages-stage"
rm -rf "$stage"
mkdir -p "$stage"
# Copy the build, minus Godot's editor .import files.
for f in export/web/*; do
  case "$f" in *.import) ;; *) cp "$f" "$stage/" ;; esac
done
touch "$stage/.nojekyll"   # serve files as-is

cd "$stage"
git init -q -b gh-pages
git add -A
git commit -q -m "deploy: $(date -u +%Y-%m-%dT%H:%MZ)"
git push -q -f "$remote" gh-pages
cd - > /dev/null
rm -rf "$stage"
echo "Deployed -> https://deankelso.github.io/GoldfishGift/ (live in ~1 min)"
