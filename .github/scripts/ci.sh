#!/usr/bin/env bash
# Same checks as the `ci` job in .github/workflows/ci.yml, for local use and
# for the Claude Code hooks in .claude/hooks/. Keep both in sync.
#
# Usage: ci.sh [install|quick|full]
# Exit codes: 0 ok, 1 a check failed, 2 bad usage.
set -uo pipefail

MODE="${1:-full}"
case "$MODE" in install|quick|full) ;; *) echo "usage: $0 [install|quick|full]" >&2; exit 2 ;; esac

cd "$(git rev-parse --show-toplevel 2>/dev/null || pwd)" || exit 1

if [[ $MODE == install ]]; then
  echo "ci.sh install: no dependencies"
  exit 0
fi

FAILED=()
run() {
  local name="$1"; shift
  echo "+ $*"
  "$@" || { echo "FAILED: $name" >&2; FAILED+=("$name"); }
}

run whitespace git diff --check "$(git hash-object -t tree /dev/null)" HEAD
run version python3 .github/scripts/version.py get

if [[ ${#FAILED[@]} -gt 0 ]]; then
  echo "ci.sh $MODE: FAILED: ${FAILED[*]}" >&2
  exit 1
fi
echo "ci.sh $MODE: ok"
