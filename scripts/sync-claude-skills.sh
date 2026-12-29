#!/usr/bin/env bash
# sync-claude-skills.sh — generate template/.claude/skills/ from the portable
# skills, so Claude Code users always get the same logic as everyone else.
#
# Usage: scripts/sync-claude-skills.sh [--check]
#   (no args)  regenerate template/.claude/skills/
#   --check    change nothing; exit 1 if the two layers differ (used by CI)
#
# template/.agents/skills/ is the single source of truth. Never edit
# template/.claude/skills/ by hand.
#
# `init` is left out on purpose: a project that has .claude/skills/ is already
# initialised, and a skill of that name would shadow Claude Code's own /init.
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
SRC="$ROOT/template/.agents/skills"
DEST="$ROOT/template/.claude/skills"

case "${1:-}" in
  --check)
    if diff -r --exclude=init "$SRC" "$DEST"; then
      echo "Claude skills are in sync."
    else
      echo "Out of sync: run scripts/sync-claude-skills.sh and commit the result." >&2
      exit 1
    fi
    ;;
  "")
    rm -rf "$DEST"
    mkdir -p "$DEST"
    for dir in "$SRC"/*/; do
      name="$(basename "$dir")"
      [[ "$name" == "init" ]] || cp -R "${dir%/}" "$DEST/$name"
    done
    echo "Synced to $DEST"
    ;;
  *)
    echo "Usage: $0 [--check]" >&2
    exit 2
    ;;
esac
