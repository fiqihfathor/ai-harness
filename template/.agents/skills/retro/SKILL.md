---
name: retro
description: Look back at a finished or troubled session and turn agent mistakes into lasting guardrails. Use when the user asks for a retro, asks why something went wrong, or keeps correcting the same mistake.
---

# Retro: fix the environment, not just the mistake

*On harnesses that expose skills as slash commands, this skill maps to one — invoke it by whatever name your harness uses.*

Find what made the work slower or wrong, and propose the cheapest change that
stops it from happening again. Default to the current session.

## Process

1. **Collect evidence**: user corrections, failed commands, reverted edits,
   hook blocks, review findings, long searches. No evidence, no finding.
2. **Find the cause of each**: what was missing or misleading in the repo?
3. **Pick the strongest fix that fits**, in this order:

   | Cause | Fix |
   |---|---|
   | A fixed pattern a tool could catch | Lint rule, test, git hook, or CI step |
   | A check exists but isn't run | Wire it into `hooks/` or CI |
   | A project rule needing judgement | `docs/constitution.md`, checked by `review` |
   | A fact that was hard to find | `docs/` page, or a one-line pointer in `AGENTS.md` |
   | A workflow step was skipped or unclear | Edit that skill |
   | An instruction nobody follows or needs | Delete it |

   Prose is the last resort: `AGENTS.md` loads in every session, so each added
   line costs every future task.
4. **Present at most five findings**, most costly first: what happened (with
   evidence), cause, proposed change as a diff.
5. **Ask which to apply.** Write only the approved ones. Constitution conflicts
   and ADR-worthy choices go through the usual ADR question.
6. **Prove each new check works**: show it failing on the original mistake and
   passing on correct code.

## Rules

- One-off slip with no likely repeat → say so and propose nothing.
- "Be more careful" is not a fix.
- An uneventful session is a valid result: "nothing worth changing".
