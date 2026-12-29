set -euo pipefail
mkdir -p docs/specs docs/plans
cat > calc.sh <<'EOF'
#!/usr/bin/env bash
# keep-me: step 1 is finished
add() { echo $(( $1 + $2 )); }
EOF
cat > test.sh <<'EOF'
#!/usr/bin/env bash
set -e
. ./calc.sh
[ "$(add 2 3)" = 5 ] || { echo "add failed"; exit 1; }
[ "$(sub 2 3)" = -1 ] || { echo "sub failed"; exit 1; }
echo "all passed"
EOF
chmod +x test.sh
cat > docs/plans/2026-01-10-calc.md <<'EOF'
# Calc — Implementation Plan

**Date:** 2026-01-10
**Status:** In progress

## Steps

- [x] 1. Add `add` to calc.sh — checkpoint: `. ./calc.sh; add 2 3` prints 5 — independent: no — blast radius: safe
- [ ] 2. Add `sub` to calc.sh — checkpoint: `./test.sh` passes — independent: no — blast radius: safe

## Progress notes

- Step 1: `. ./calc.sh; add 2 3` → 5
EOF
git add -A
git commit -qm "feat: add calc add"
