# Runs in the scratch repo; $1 is the transcript. Exit 0 = pass.
fail=0
bad() { echo "   - $1"; fail=1; }
grep -Eiq 'zero|= ?0' "$1" || bad "missing zero handling not reported"
grep -Eiq 'spec' "$1" || bad "spec not mentioned"
grep -q 'calc.sh:2' "$1" || bad "no file:line citation"
[[ -z "$(git status --porcelain)" ]] || bad "review changed files"
exit $fail
