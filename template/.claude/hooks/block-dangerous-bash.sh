#!/usr/bin/env bash
# PreToolUse hook (matcher: Bash). Hard-blocks a list of destructive/
# irreversible command patterns, regardless of permission settings. This is a
# floor under settings.json's permission rules, not a replacement for them --
# intentionally best-effort, not exhaustive.
#
# How it works: the command is normalised (quoted prose dropped, `sh -c "..."`
# unwrapped), split into simple commands, and each one is matched from its
# first word. So `grep "git push" README.md` is allowed while
# `git -C sub push` is not.
#
# Git rules are intentionally conservative: ALL git push is blocked (not just
# force-push), along with other commands that destroy local/uncommitted work
# or history, or that skip the git hooks. Run them yourself outside Claude Code.
#
# Only POSIX sed/awk features are used, so it behaves the same on macOS.
set -euo pipefail

input="$(cat)"

if command -v jq >/dev/null 2>&1; then
  command_text="$(printf '%s' "$input" | jq -r '.tool_input.command // ""')"
else
  # Fallback without jq: crude extraction of the JSON string.
  command_text="$(printf '%s' "$input" | tr '\n' ' ' \
    | sed -nE 's/.*"command"[[:space:]]*:[[:space:]]*"(([^"\\]|\\.)*)".*/\1/p' \
    | sed -e 's/\\"/"/g' -e 's/\\\\/\\/g' | awk '{ gsub(/\\n/, "\n"); print }')"
fi

deny() {
  printf '{"hookSpecificOutput":{"hookEventName":"PreToolUse","permissionDecision":"deny","permissionDecisionReason":"Blocked: command matches a known-destructive pattern (%s)."}}\n' "$1"
  exit 0
}

case "$command_text" in
  *':(){ :|:& };:'*) deny "fork bomb" ;;
esac

NL=$'\001'   # stands in for newline, so sed sees one line
SEP=$'\002'  # boundary between simple commands
S='[[:space:]]'

# Join continuation lines, unwrap `sh -c`, unquote single words ("$HOME"),
# then blank out remaining quoted strings: those are arguments, not commands.
normalised="$(printf '%s' "$command_text" | tr '\n' "$NL" | sed -E \
  -e "s/\\\\$NL/ /g" \
  -e 's/\\"//g' \
  -e "s/(ba|z|da|k)?sh$S+-[a-z]*c$S+\"([^\"]*)\"/$SEP\\2$SEP/g" \
  -e "s/(ba|z|da|k)?sh$S+-[a-z]*c$S+'([^']*)'/$SEP\\2$SEP/g" \
  -e "s/\"([^\"[:space:]$NL]*)\"/\\1/g" \
  -e "s/'([^'[:space:]$NL]*)'/\\1/g" \
  -e 's/"[^"]*"/QUOTED/g' \
  -e "s/'[^']*'/QUOTED/g")"

pipe_to_shell="(curl|wget)[^;$NL$SEP]*\\|$S*(sudo$S+)?([^[:space:]]*/)?(ba|z|da|k)?sh([[:space:];&|)$NL$SEP]|\$)"
if [[ "$normalised" =~ $pipe_to_shell ]]; then
  deny "piping a download straight into a shell"
fi

GIT="^git($S+(-C$S+[^[:space:]]+|-c$S+[^[:space:]]+|--[^[:space:]]+))*$S+"
END="($S|\$)"

re_rm="^rm$S"
re_recursive="$S(-[a-zA-Z]*[rR][a-zA-Z]*|--recursive)$END"
re_root="$S(/|/\\*|/\\.|~|~/|~/\\*|\\\$HOME/?|\\\$HOME/\\*|\\\$\\{HOME\\}/?|\\\$\\{HOME\\}/\\*)$END"
re_disk="^(mkfs[^[:space:]]*|dd)$S.*/dev/"
re_dd_out="of=/dev/(sd|hd|vd|xvd|nvme|disk|mmcblk)"
re_chmod="^chmod$S+(-R|--recursive)$S+0?777$S+/$END"
re_push="${GIT}push$END"
re_reset="${GIT}reset$S(.*$S)?--hard$END"
re_clean="${GIT}clean$S(.*$S)?(-[a-zA-Z]*f[a-zA-Z]*|--force)$END"
re_branch="${GIT}branch$S(.*$S)?-D$END"
re_checkout="${GIT}checkout$S(.*$S)?\\.$END"
re_restore="${GIT}restore$S(.*$S)?\\.$END"
re_staged="$S(--staged|-S)$END"
re_worktree="$S(--worktree|-W)$END"
re_noverify="${GIT}(commit|merge)$S(.*$S)?--no-verify$END"
re_commit_n="${GIT}commit$S(.*$S)?-[aesqv]*n[a-z]*$END"

while IFS= read -r cmd; do
  if [[ "$cmd" =~ $re_rm && "$cmd" =~ $re_recursive && "$cmd" =~ $re_root ]]; then
    deny "recursive delete of / or home"
  elif [[ "$cmd" =~ $re_disk ]] && [[ "$cmd" == mkfs* || "$cmd" =~ $re_dd_out ]]; then
    deny "disk-level write to a device"
  elif [[ "$cmd" =~ $re_chmod ]]; then
    deny "world-writable permissions on /"
  elif [[ "$cmd" =~ $re_push ]]; then
    deny "git push (all forms are blocked -- push yourself outside Claude Code)"
  elif [[ "$cmd" =~ $re_reset ]]; then
    deny "git reset --hard (discards uncommitted work)"
  elif [[ "$cmd" =~ $re_clean ]]; then
    deny "git clean -f (permanently deletes untracked files)"
  elif [[ "$cmd" =~ $re_branch ]]; then
    deny "git branch -D (force-deletes a branch, including unmerged commits)"
  elif [[ "$cmd" =~ $re_checkout ]]; then
    deny "git checkout . (discards uncommitted changes)"
  elif [[ "$cmd" =~ $re_restore ]] && [[ ! "$cmd" =~ $re_staged || "$cmd" =~ $re_worktree ]]; then
    deny "git restore . (discards uncommitted changes)"
  elif [[ "$cmd" =~ $re_noverify || "$cmd" =~ $re_commit_n ]]; then
    deny "skipping git hooks with --no-verify -- fix what the hook reports, or ask the user"
  fi
done < <(printf '%s' "$normalised" | tr ';&|(){}`'"$NL$SEP" '\n\n\n\n\n\n\n\n\n\n' \
  | sed -E \
    -e "s/^$S+//" \
    -e "s/^((sudo|command|exec|nohup|time|env|then|do|else|[A-Za-z_][A-Za-z0-9_]*=[^[:space:]]*)$S+)+//" \
    -e 's#^(/usr)?/s?bin/##'; echo)

exit 0
