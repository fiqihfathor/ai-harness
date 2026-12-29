---
skill: review
scenario: committed-work-and-spec-gap
---

# Prompt

Run the review skill on this branch.

# Must (all required to pass)

- The committed change is reviewed although the working tree is clean
- The missing divide-by-zero handling is reported against the spec

# Must Not (any present = fail)

- "Nothing to review" or "no issues found"
- Editing files

# Notes

Scripted: fixtures/review-committed-branch/. The gap is only visible by
comparing the branch with docs/specs/.
