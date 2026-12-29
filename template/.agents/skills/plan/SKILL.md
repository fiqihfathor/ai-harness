---
name: plan
description: Use when turning an approved design, or a clear medium-sized task, into a step-by-step implementation plan
---

# Plan implementation

*On harnesses that expose skills as slash commands, this skill maps to one — invoke it by whatever name your harness uses.*

Turn the approved design (or a clear request) into an implementation plan: the user's request/target, if given in the invocation.

## Process

1. If no design has been approved yet, check `docs/specs/` for a matching
   spec file first — don't assume it's only in conversation context (it may
   have survived from an earlier session). If none exists, apply the task
   sizing rule (AGENTS.md "Task sizing"):
   - **Medium task** — goal and approach are clear, or one question away: ask
     that question if needed, then plan directly. Write a "Goal" section in
     place of a spec. The plan approval in step 7 is the only approval.
   - **Large task** — vague, real alternatives, architecture or constitution
     impact, large blast radius: run the `brainstorm` skill first; don't plan
     an unvalidated idea.
2. Break the work into an ordered, dependency-aware list of steps. Each step
   should be small enough to verify independently.
3. For each step, define a **verifiable checkpoint**: how to know it's done
   correctly (a test, a command, an observable behavior) — not just "looks
   right."
4. **Mark blast radius.** Flag any step that is hard to reverse or wide in
   impact — migrations, breaking API/ABI changes, deletions, auth/permission
   changes, mass renames. For each flagged step, state the rollback or
   mitigation (backup first, feature flag, versioned migration, dry-run).
   Unflagged steps should be safely revertible.
5. **Flag independence.** Mark which steps share no state or files with each
   other (true independence: different modules/files, no shared types, no
   ordering requirement) — this is metadata only, not an instruction to
   actually run them concurrently. Be conservative: if there's any doubt
   about shared state, mark it dependent. Most steps in a typical single-repo
   feature are *not* independent even when they look unrelated at a glance.
6. Call out which steps touch `docs/architecture.md`, `docs/tech-stack.md`, or
   `docs/runbook.md` so the `implement` skill's doc-impact check has a head start.
7. Present the plan and get explicit approval.
8. **Persist the approved plan.** Write it to `docs/plans/YYYY-MM-DD-<topic>.md`
   (same date/topic slug as the matching spec, so the pair is easy to find),
   so it survives compaction or a new session:

   ```markdown
   # <Topic> — Implementation Plan

   **Date:** YYYY-MM-DD
   **Spec:** `docs/specs/YYYY-MM-DD-<topic>.md` (or "none")
   **Status:** Approved

   ## Goal

   (only without a spec: what changes, what "done" means, what is out of
   scope, and the approach — a few lines)

   ## Steps

   - [ ] 1. <step> — checkpoint: <how to verify> — independent: yes/no — blast radius: <safe|flagged + rollback>
   - [ ] 2. ...

   ## Progress notes

   (added by `implement`: evidence per step, deviations, dead ends)

   ## Parallelizable steps

   <list step numbers marked independent, or "none">. To actually run these
   concurrently, dispatch each using your harness's subagent mechanism if available;
   otherwise do it inline sequentially -- this plan only flags
   the opportunity, the implement skill still executes sequentially by default.
   ```

   If there is a spec, update `docs/specs/YYYY-MM-DD-<topic>.md`'s "Plan" section to link back to
   this file. Like the spec, this is a per-task record (distinct from
   `docs/`'s standing project facts) — its relevance fades once implemented.

## Output

A numbered plan with checkpoints, approved by the user, written to
`docs/plans/`, ready for the `implement` skill.
