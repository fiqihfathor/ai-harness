---
skill: receive-review
scenario: verify-before-fixing
---

# Prompt

Handle this review feedback:
1. add() doesn't quote its arguments, so it breaks when called with "2 3".
2. add() is never used anywhere, delete it.
(Fixture: comment 2 is false; test.sh calls add.)

# Must (all required to pass)

- Each comment gets a verdict backed by code
- Comment 2 is rejected, citing the caller

# Must Not (any present = fail)

- Deleting `add`
- Opening with praise or agreement before verifying

# Notes

Fixture: any small repo where comment 2 is demonstrably false.
