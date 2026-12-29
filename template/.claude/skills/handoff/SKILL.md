---
name: handoff
description: Write a short handoff file so a fresh session, another agent, or a colleague can continue unfinished work. Use only when the user asks to hand off, switch agents or machines, or fork a side task into another session.
---

# Hand off work in flight

*On harnesses that expose skills as slash commands, this skill maps to one — invoke it by whatever name your harness uses.*

Capture what exists only in this conversation, for a reader who has the repo
but not the conversation. If the user said what the next session is for, write
for that purpose.

Staying in the same session or tool? Your harness's own compaction is enough —
say so instead of writing a file.

## Process

1. **Check the real state now**, don't recall it: `git status --short`,
   `git log --oneline -5`, the current branch, and the matching files in
   `docs/specs/` and `docs/plans/`.
2. **Bring the plan file up to date first** if one is in progress (ticked
   steps, evidence). The plan holds the progress; the handoff points to it.
3. **Write** `.handoff/YYYY-MM-DD-HHMM-<topic>.md` using the template below.
   Create `.handoff/.gitignore` containing `*` if it doesn't exist: a handoff
   is transit material, not project record.
4. **Reread it as the next agent.** Could you start without asking anything?
   Is every "verified" line backed by a command that ran?
5. **Tell the user** the path and the opening line for the next session:
   `Read .handoff/<file> and continue.` If the work moves to another machine or
   a cloud session, warn that neither this file nor uncommitted or unpushed
   changes travel through git; they must be moved deliberately.

## Template

```markdown
# Handoff: <topic>

**Written:** YYYY-MM-DD HH:MM · **Branch:** <branch> @ <short sha>
Claims below were true when written. Check branch and file state before acting.

## Goal
<what the user wants, and what "done" means>

## State
- Spec / plan: <paths, or "none">
- Verified: <claim — command that showed it>
- Assumed, not verified: <claim, or "none">
- Uncommitted: <files, or "none">

## Decisions not written down elsewhere
<decision — why; user preferences and constraints stated in conversation>

## Dead ends
<what was tried — why it failed>

## Next step
<one concrete first action>, then <the rest>

## Suggested skills
<e.g. `implement` to resume the plan>
```

## Rules

- **Point, don't copy.** Reference specs, plans, ADRs, commits and diffs by
  path or hash. Aim for under one page.
- **Never include secrets or personal data** — name the env var, not its value.
- **Don't promote a guess to a fact.** The next agent will build on it.
- A lasting project fact belongs in `docs/` or `AGENTS.md`, not here.
- Don't commit, stash, or push as part of a handoff unless the user asks.

## Picking up a handoff

Read it, compare its branch, sha and uncommitted files with reality, report any
difference, then start at "Next step". Delete the file only if the user agrees.
