#!/bin/bash
# Check that every action in .github/workflows is pinned to a full commit
# SHA, and that the SHA is the commit of the release tag in its comment:
#   uses: actions/checkout@<40-hex SHA> # v7.0.1
# Run it on Dependabot's PRs to confirm the new SHA is the upstream release.
# Needs gh (GITHUB_TOKEN or gh auth login). Exits non-zero on any mismatch.
# It confirms the SHA matches the tag; it cannot tell whether the upstream
# release itself is safe, so still read its release notes.

set -u

SOURCE_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$SOURCE_DIR" || exit 1

status=0
pattern='uses:[[:space:]]*([^@[:space:]]+)@([^[:space:]]+)([[:space:]]*#[[:space:]]*([^[:space:]]+))?'

while IFS= read -r line; do
  file="${line%%:*}"
  rest="${line#*:}"
  lineno="${rest%%:*}"
  text="${rest#*:}"
  [[ "$text" =~ $pattern ]] || continue
  action="${BASH_REMATCH[1]}" ref="${BASH_REMATCH[2]}" tag="${BASH_REMATCH[4]}"
  where="$file:$lineno"

  # Local actions and Docker images are not tags on GitHub
  case "$action" in ./* | docker://*) continue ;; esac

  if [[ ! "$ref" =~ ^[0-9a-f]{40}$ ]]; then
    echo "::error file=$file,line=$lineno::$action@$ref is not pinned to a commit SHA"
    status=1
    continue
  fi
  if [ -z "$tag" ]; then
    echo "::error file=$file,line=$lineno::$action@$ref has no '# <tag>' comment"
    status=1
    continue
  fi

  # owner/repo/path -> owner/repo
  repo="$(cut -d/ -f1-2 <<<"$action")"
  if ! tag_sha="$(gh api "repos/$repo/commits/$tag" --jq .sha 2>/dev/null)"; then
    echo "::error file=$file,line=$lineno::tag $tag not found in $repo"
    status=1
  elif [ "$tag_sha" != "$ref" ]; then
    echo "::error file=$file,line=$lineno::$repo $tag is $tag_sha, but the workflow pins $ref"
    status=1
  else
    echo "ok: $where $repo $tag = $ref"
  fi
done < <(grep -n -E '^[[:space:]]*(-[[:space:]]*)?uses:' .github/workflows/*.yml /dev/null)

exit "$status"
