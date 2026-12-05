#!/bin/sh
# Installs the git pre-commit hook that runs tools/test.sh.
cd "$(git rev-parse --show-toplevel)" && cp tools/pre-commit .git/hooks/pre-commit && chmod +x .git/hooks/pre-commit && echo "pre-commit hook installed"
