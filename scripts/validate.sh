#!/usr/bin/env bash
# Runs the packaging checks on this machine: plugin and skills, JSON files,
# shell scripts and the installer tests. Needs jq, python3 and shellcheck.
# scripts/lint.sh checks the docs themselves (markdownlint and links).
set -euo pipefail

cd "$(git rev-parse --show-toplevel)"

for tool in jq python3 shellcheck; do
  command -v "$tool" >/dev/null 2>&1 || { echo "validate: $tool is not installed" >&2; exit 1; }
done

step() { printf '\n== %s\n' "$1"; }

step "plugin and skills"
./scripts/check-plugin.sh

step "JSON"
git ls-files -z '*.json' | xargs -0 -n1 jq empty

step "shellcheck"
git ls-files -z '*.sh' | xargs -0 shellcheck

step "installer tests"
bash tests/install.test.sh

printf '\nvalidate: all checks passed\n'
