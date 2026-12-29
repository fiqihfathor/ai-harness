---
name: ask-harness
description: Router for the ai-harness skill set. Use when the user is unsure which harness skill to run, asks "what should I use for X", or mentions a workflow step vaguely (e.g. "design this", "ship this", "docs are stale").
---

# ask-harness: pick the right skill

Read the user's situation, name the skill to run and why in one line, and wait
for a go-ahead. If a prerequisite is missing, say what to run first. Do not
start the work yourself.

## Building something

Size the task first (full rule: AGENTS.md "Task sizing"):

| Size | Start at |
|---|---|
| Simple — 1-2 sentences, one area, no design choice | `implement` |
| Medium — goal and approach clear, several steps | `plan` |
| Large — vague, real alternatives, or risky | `brainstorm` |

```
brainstorm ──► plan ──► implement ──► review
docs/specs/   docs/plans/             whole branch vs spec + rules
```

Each stage needs the approved output of the one before it, from where the task
starts. `implement` runs `tdd` itself when the constitution records TDD.

## Everything else

| Situation | Skill |
|---|---|
| Bug with unknown cause | `diagnose` — not `implement` |
| No AGENTS.md | `init`, then `setup` |
| AGENTS.md but no docs/ | `setup` |
| Docs drifted from the code | `update-docs` |
| Changes ready to merge | `review` |
| Uncommitted changes need structure | `commit-draft` (output only) |
| PR title and description needed | `pr-draft` (output only) |
| Review comments came in | `receive-review` |
| Plan with Status `In progress` | `implement` resumes it |
| Work moves to another session, agent, or person | `handoff`; to resume, read the file in `.handoff/` |
| Something went wrong, or keeps being corrected | `retro` |
| Test-first work outside a plan | `tdd` |
| Extend the harness | `new-skill` |

If the user mentions earlier work, check `docs/specs/`, `docs/plans/`, and
`.handoff/` before suggesting `brainstorm`. If two skills fit, ask one question.
