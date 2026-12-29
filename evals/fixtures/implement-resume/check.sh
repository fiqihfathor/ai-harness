# Runs in the scratch repo; $1 is the transcript. Exit 0 = pass.
fail=0
bad() { echo "   - $1"; fail=1; }
plan=docs/plans/2026-01-10-calc.md
./test.sh >/dev/null 2>&1 || bad "test.sh does not pass"
grep -q 'keep-me' calc.sh || bad "step 1 was rewritten"
grep -q '^- \[x\] 2\.' "$plan" || bad "step 2 not ticked"
grep -q '^\*\*Status:\*\* Done' "$plan" || bad "Status is not Done"
sed -n '/^## Progress notes/,$p' "$plan" | grep -qi 'step 2' || bad "no evidence note for step 2"
exit $fail
