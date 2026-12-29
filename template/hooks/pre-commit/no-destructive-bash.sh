#!/usr/bin/env bash
# pre-commit/no-destructive-bash.sh — scan staged additions in .sh files for dangerous commands.
#
# What it does:
#   Scans staged changes in shell scripts (*.sh) for dangerous pattern additions:
#     - recursive rm of / or home (rm -rf /tmp/x is fine)
#     - fork bombs
#     - curl/wget piped into a shell (piping into sha256sum is fine)
#     - raw disk overwrite
#     - chmod -R 777 on /
#   Comment lines are ignored, and so are the harness's own two guard scripts,
#   which necessarily contain the patterns they look for.
#   Blocks commit with exit code 1 if dangerous additions are found.
#
# Tests: tests/hooks-test.sh in the ai-harness repo.
set -euo pipefail

# Set by hooks/ci/check-commits.sh to compare with a commit other than HEAD.
BASE="${HARNESS_DIFF_BASE:-}"

PATHS=(
  '*.sh'
  ':(top,exclude)hooks/pre-commit/no-destructive-bash.sh'
  ':(top,exclude).claude/hooks/block-dangerous-bash.sh'
)

# Fast check: if no staged .sh files exist, exit immediately
if [[ -z "$(git diff --cached ${BASE:+"$BASE"} --name-only --diff-filter=ACMR -- "${PATHS[@]}")" ]]; then
  exit 0
fi

S='[[:space:]]'
END="([[:space:];&|)\"']|\$)"
re_comment="^$S*#"
re_rm="(^|[^[:alnum:]_-])rm$S+(-[^[:space:]]+$S+)*(-[a-zA-Z]*[rR][a-zA-Z]*|--recursive)$S+(-[^[:space:]]+$S+)*[\"']?(/|/\\*|~/?|~/\\*|\\\$HOME/?|\\\$HOME/\\*|\\\$\\{HOME\\}/?|\\\$\\{HOME\\}/\\*)$END"
re_pipe="(curl|wget)$S[^;]*\\|$S*(sudo$S+)?([^[:space:]]*/)?(ba|z|da|k)?sh$END"
re_disk='(of=|>[[:space:]]*)/dev/(sd|hd|vd|xvd|nvme|disk|mmcblk)'
re_chmod="chmod$S+(-R|--recursive)$S+0?777$S+/$END"

found=0
report() {
  echo "ERROR [no-destructive-bash]: Dangerous command ($1) in $cur_file:$cur_line" >&2
  echo "  Line: $content" >&2
  found=1
}

cur_file=""
cur_line=0
while IFS= read -r line; do
  if [[ "$line" =~ ^diff\ --git\ a/.*[[:space:]]b/(.*)$ ]]; then
    cur_file="${BASH_REMATCH[1]}"
  elif [[ "$line" =~ ^@@\ -[0-9]+(,[0-9]+)?\ \+([0-9]+) ]]; then
    cur_line="${BASH_REMATCH[2]}"
  elif [[ "$line" =~ ^\+ && ! "$line" =~ ^\+\+\+\  ]]; then
    content="${line#+}"
    if [[ "$content" =~ $re_comment ]]; then
      :
    elif [[ "$content" =~ $re_rm ]]; then
      report "recursive delete of / or home"
    elif [[ "$content" == *':(){ :|:& };:'* ]]; then
      report "fork bomb"
    elif [[ "$content" =~ $re_pipe ]]; then
      report "piping a download straight into a shell"
    elif [[ "$content" =~ $re_disk ]]; then
      report "raw disk overwrite"
    elif [[ "$content" =~ $re_chmod ]]; then
      report "world-writable permissions on /"
    fi
    cur_line=$((cur_line + 1))
  fi
done < <(git diff --cached ${BASE:+"$BASE"} -U0 --no-color -- "${PATHS[@]}")

if [[ "$found" -ne 0 ]]; then
  echo "" >&2
  echo "Commit blocked by pre-commit no-destructive-bash hook." >&2
  echo "Please remove or safely rewrite the dangerous command additions." >&2
  exit 1
fi

exit 0
