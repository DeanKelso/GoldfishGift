#!/bin/sh
# Builds the web version into export/web/ (open via tools/serve_web.sh).
set -eu
cd "$(dirname "$0")/.."
. tools/godot_bin.sh
mkdir -p export/web
"$godot_bin" --headless --export-release "Web" export/web/index.html > .godot/export.log 2>&1 || { tail -30 .godot/export.log; exit 1; }
grep -E "ERROR|WARNING" .godot/export.log | grep -vE "leaked|still in use" | head -20 || true
ls -la export/web | awk '{print $5, $9}'
