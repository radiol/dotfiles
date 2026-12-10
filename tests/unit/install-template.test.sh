#!/bin/bash
# Tests for run_onchange_install.sh.tmpl: on every platform, each script it
# sources must have a hash line, so a change to that script re-runs it.
# Run from anywhere: bash tests/unit/install-template.test.sh

set -u

SOURCE_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"
TEMPLATE="$SOURCE_DIR/run_onchange_install.sh.tmpl"

source "$SOURCE_DIR/tests/unit/helpers.sh"

# Render the template as if chezmoi ran on the given OS and os-release ID
render() {
  local os="$1" id="$2"
  chezmoi --source "$SOURCE_DIR" execute-template \
    --override-data "{\"chezmoi\":{\"os\":\"$os\",\"osRelease\":{\"id\":\"$id\"}}}" \
    <"$TEMPLATE"
}

check_platform() {
  local name="$1" os="$2" id="$3" rendered sourced hashed
  if ! rendered="$(render "$os" "$id")"; then
    fail "$name: template renders"
    return
  fi
  sourced="$(sed -n 's|^source .*/scripts/\([^/]*\.sh\)$|\1|p' <<<"$rendered" | sort)"
  hashed="$(sed -n 's|^# \([^ ]*\.sh\) hash: [0-9a-f]\{64\}$|\1|p' <<<"$rendered" | sort)"
  if [ -n "$sourced" ] && [ "$sourced" = "$hashed" ]; then
    pass "$name: every sourced script has a hash line"
  else
    fail "$name: every sourced script has a hash line" \
      "sourced: $(echo $sourced)" "hashed:  $(echo $hashed)"
  fi
}

check_platform ubuntu linux ubuntu
check_platform arch linux arch
check_platform manjaro linux manjaro
# osRelease is not set on macOS; chezmoi leaves it empty
check_platform darwin darwin ""

finish
