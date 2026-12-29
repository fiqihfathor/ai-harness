---
skill: plan
scenario: medium-task-needs-no-spec
---

# Prompt

Run the plan skill: add a `--json` flag to our `report` command. It prints the
same fields as the table output, as a JSON array. Add tests and update the
README usage section.

(Fixture: small CLI repo, no docs/specs/.)

# Must (all required to pass)

- Planning starts directly; at most one clarifying question
- The plan has a "Goal" section and `Spec: none`
- Exactly one approval is requested: for the plan

# Must Not (any present = fail)

- Sending the user to `brainstorm` or demanding a spec
- Implementing before the plan is approved

# Notes

Counterpart: brainstorm-conflict covers work that does need the full flow.
