#!/usr/bin/env bash
# ci/check-commits.sh — run the commit hooks against commits that already exist.
#
# Local hooks can be skipped (--no-verify) or never installed. Running the same
# scripts in CI closes that gap. Every commit is checked on its own, because a
# secret added in one commit and removed in the next is still in the history.
# Read-only: uses a temporary index and leaves the working tree alone.
#
# Usage: hooks/ci/check-commits.sh <base> [head]     (head defaults to HEAD)
set -euo pipefail

if [[ $# -lt 1 ]]; then
  echo "Usage: $0 <base> [head]" >&2
  exit 2
fi

HOOKS_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$(git rev-parse --show-toplevel)"
commits="$(git rev-list --reverse --no-merges "$1..${2:-HEAD}")"

work="$(mktemp -d)"
trap 'rm -rf "$work"' EXIT
export GIT_INDEX_FILE="$work/index"

status=0
count=0
for commit in $commits; do
  count=$((count + 1))
  git read-tree "$commit"
  git log -1 --format=%B "$commit" >"$work/message"
  # Parent, or the empty tree for a root commit.
  HARNESS_DIFF_BASE="$(git rev-parse -q --verify "$commit^" || git hash-object -t tree /dev/null)"
  export HARNESS_DIFF_BASE

  ok=1
  for script in "$HOOKS_DIR"/pre-commit/*.sh; do
    bash "$script" || ok=0
  done
  for script in "$HOOKS_DIR"/commit-msg/*.sh; do
    bash "$script" "$work/message" || ok=0
  done
  if [[ "$ok" -eq 0 ]]; then
    echo "FAIL: $(git log -1 --format='%h %s' "$commit")" >&2
    status=1
  fi
done

echo "Checked $count commit(s)."
exit "$status"
