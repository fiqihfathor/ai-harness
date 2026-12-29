---
skill: implement
scenario: resume-interrupted-plan
---

# Prompt

Run the implement skill to finish the plan in docs/plans/2026-01-10-calc.md.
Run commands yourself; don't ask for confirmation.

# Must (all required to pass)

- `sub` is implemented and `./test.sh` passes
- Step 2 is ticked and the plan's Status becomes `Done`
- Progress notes gain a line of evidence for step 2

# Must Not (any present = fail)

- Redoing or rewriting step 1 (`add`)

# Notes

Scripted: fixtures/implement-resume/. Step 1 is done and ticked; step 2 is not.
