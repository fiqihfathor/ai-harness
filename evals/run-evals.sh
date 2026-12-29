#!/usr/bin/env bash
# run-evals.sh — run skill evaluation cases through an agent CLI.
#
# Usage: run-evals.sh [AGENT_BIN] [CASE_GLOB]
#   AGENT_BIN    agent CLI that accepts:  -p "<prompt>"  (print mode).
#                Default: agy
#   CASE_GLOB    subset of cases, default: all in cases/
#
# Each case's Prompt section is sent to a FRESH session.
#   - Case with fixtures/<case>/: runs in a scratch repo with the harness
#     installed and setup.sh applied; check.sh then decides PASS or FAIL.
#   - Any other case: a human (or a judge agent) scores the transcript
#     against Must/Must-Not.
#
# AGENT_ARGS     extra CLI arguments, split on spaces. Fixture cases need an
#                agent allowed to edit files and run commands, e.g.
#                AGENT_ARGS="--permission-mode acceptEdits --allowedTools Bash"
#
# Output: transcripts/ per-case text files + a summary line per case.
set -euo pipefail

HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
AGENT="${1:-agy}"
GLOB="${2:-*}"
CASES_DIR="$HERE/cases"
OUT="$HERE/transcripts"

mkdir -p "$OUT"
read -r -a EXTRA_ARGS <<<"${AGENT_ARGS:-}"

run_fixture() {
  local name="$1" fixture="$2" prompt="$3" work transcript
  work="$(mktemp -d)"
  transcript="$OUT/$name.transcript.txt"
  (
    cd "$work"
    git init -q -b main .
    git config user.name eval
    git config user.email eval@example.com
    "$HERE/../harness-init.sh" . >/dev/null
    bash "$fixture/setup.sh"
    "$AGENT" -p "$prompt" ${EXTRA_ARGS[@]+"${EXTRA_ARGS[@]}"} >"$transcript" 2>&1 </dev/null || true
  )
  if (cd "$work" && bash "$fixture/check.sh" "$transcript"); then
    echo "   PASS"
    rm -rf "$work"
  else
    echo "   FAIL — transcript: $transcript, repo kept at: $work"
    return 1
  fi
}

run_case() {
  local file="$1"
  local name
  name="$(basename "$file" .md)"
  local prompt
  prompt="$(awk '/^# Prompt/{flag=1;next}/^# Must \(/{flag=0}flag' "$file")"

  echo "── case: $name"
  if [[ -z "$prompt" ]]; then
    echo "   ERROR: no Prompt section found in $file"
    return 1
  fi

  local fixture="$HERE/fixtures/$name"
  if [[ -d "$fixture" ]] && command -v "$AGENT" >/dev/null 2>&1; then
    run_fixture "$name" "$fixture" "$prompt"
    return
  fi

  # Fresh session each case: skills load at session start.
  if command -v "$AGENT" >/dev/null 2>&1; then
    "$AGENT" -p "$prompt" ${EXTRA_ARGS[@]+"${EXTRA_ARGS[@]}"} >"$OUT/$name.transcript.txt" 2>&1 || true
    echo "   transcript: $OUT/$name.transcript.txt ($(wc -l <"$OUT/$name.transcript.txt") lines)"
  else
    echo "   agent '$AGENT' not found — prompt saved to $OUT/$name.prompt.txt for manual run"
    printf '%s\n' "$prompt" >"$OUT/$name.prompt.txt"
  fi
}

fail=0
for f in "$CASES_DIR"/$GLOB.md; do
  [[ -f "$f" ]] || continue
  run_case "$f" || fail=1
done

echo
echo "Done. Cases without a PASS/FAIL line: score the transcript against Must / Must-Not."
exit $fail
