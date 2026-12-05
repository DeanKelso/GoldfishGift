#!/bin/sh
# Installs the Git hooks. Run once after cloning: sh tools/install_hooks.sh
#
# pre-commit runs the quick checks (format, lint, rules guard) and, with
# PRE_COMMIT_TESTS=true, the tests that use what changed. pre-push runs the tests that use what changed, so nothing broken leaves
# this PC, unless the push only changes docs.
#
# This copies into .git/hooks rather than setting core.hooksPath, because changing
# that path would silently disable hooks Git LFS installed there. If the repo uses
# LFS (USE_LFS in tools/test_config.sh), the pre-push hook ends with its step.

set -eu

cd "$(dirname "$0")/.."
. tools/test_config.sh
hooks="$(git rev-parse --git-path hooks)"
into="$(git rev-parse --show-toplevel)"
sub="${PROJECT_SUBDIR:+/$PROJECT_SUBDIR}"

tests=""
if [ "$PRE_COMMIT_TESTS" = true ]; then
	tests=" && tools/run_tests.sh --changed"
fi
cat > "$hooks/pre-commit" <<HOOK
#!/bin/sh
cd "\$(git rev-parse --show-toplevel)$sub" && tools/check.sh --quick$tests
HOOK
chmod +x "$hooks/pre-commit"

cat > "$hooks/pre-push" <<HOOK
#!/bin/sh
cd "\$(git rev-parse --show-toplevel)$sub" && exec tools/pre_push.sh "\$@"
HOOK
chmod +x "$hooks/pre-push"

echo "Pre-commit and pre-push hooks installed in $into."
