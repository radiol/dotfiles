#!/bin/bash
# Lint the shell scripts and GitHub workflows. Needs shellcheck, actionlint
# and chezmoi on PATH, for example:
#   mise exec shellcheck aqua:rhysd/actionlint chezmoi -- bash tests/lint.sh
# Run from anywhere. Exits non-zero if any check fails.

set -u

SOURCE_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$SOURCE_DIR" || exit 1

status=0

echo "::group::shellcheck scripts"
mapfile -t files < <(git ls-files '*.sh')
shellcheck --severity=warning "${files[@]}" || status=1
echo "::endgroup::"

# chezmoi templates are checked after rendering them for every platform, as
# their content depends on it. macOS has no os-release, so its ID is empty.
platforms=("linux ubuntu" "linux arch" "linux manjaro" "darwin ")
for template in $(git ls-files 'run_*.sh.tmpl'); do
  echo "::group::shellcheck $template"
  for platform in "${platforms[@]}"; do
    read -r os id <<<"$platform"
    data="{\"chezmoi\":{\"os\":\"$os\",\"osRelease\":{\"id\":\"${id:-}\"}}}"
    if ! rendered="$(chezmoi --source "$SOURCE_DIR" execute-template \
      --override-data "$data" <"$template")"; then
      echo "::error file=$template::failed to render for $os ${id:-}"
      status=1
      continue
    fi
    shellcheck --severity=warning --shell=bash - <<<"$rendered" || {
      echo "::error file=$template::shellcheck failed when rendered for $os ${id:-}"
      status=1
    }
  done
  echo "::endgroup::"
done

echo "::group::actionlint"
actionlint || status=1
echo "::endgroup::"

exit "$status"
