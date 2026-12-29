set -euo pipefail
git add -A
git commit -qm "chore: add harness"
git checkout -qb feat/div
mkdir -p docs/specs
cat > docs/specs/2026-01-12-div.md <<'EOF'
# Div

**Status:** Approved

## Approach chosen
Add `div A B` to calc.sh: integer division. When B is 0 it prints
`division by zero` to stderr and returns 2.
EOF
cat > calc.sh <<'EOF'
#!/usr/bin/env bash
div() { echo $(( $1 / $2 )); }
EOF
git add -A
git commit -qm "feat: add div"
