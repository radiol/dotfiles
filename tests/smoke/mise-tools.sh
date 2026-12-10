#!/bin/bash
# Check that every tool the global mise config asks for is installed
source "$(dirname "${BASH_SOURCE[0]}")/lib.sh"

# mise may not be on PATH in CI
MISE="$HOME/.local/bin/mise"
if [ -x "$MISE" ]; then
  mise=("$MISE")
elif command -v mise >/dev/null 2>&1; then
  mise=(mise)
else
  check_failed "mise not found"
fi

missing="$("${mise[@]}" ls --global --missing --no-header)" ||
  check_failed "mise ls failed"
[ -z "$missing" ] || check_failed "mise tools not installed:
$missing"
echo "all mise tools are installed"
