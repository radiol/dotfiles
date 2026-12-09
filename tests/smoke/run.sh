#!/bin/bash
# Run all smoke checks in this directory. Runs every check even when one
# fails, and exits non-zero if any failed.
# Run from anywhere: bash tests/smoke/run.sh

set -u

failed=()
for check in "$(dirname "${BASH_SOURCE[0]}")"/*.sh; do
  name="$(basename "$check")"
  case "$name" in lib.sh | run.sh) continue ;; esac
  echo "::group::$name"
  bash "$check" || failed+=("$name")
  echo "::endgroup::"
done

if [ "${#failed[@]}" -gt 0 ]; then
  echo "::error::smoke checks failed: ${failed[*]}"
  exit 1
fi
echo "all smoke checks passed"
