---
name: implement
description: Use when executing an approved plan step by step, then checking doc impact
---

# Implement plan

Execute the approved plan: the user's request/target, if given in the invocation.

## Evidence rule

Never claim "done", "fixed", "passing", or "working" without having run the
evidence this turn — a test, a build, a lint, a reproduction — and shown the
actual output. If verification isn't possible, say so explicitly.

## Process

1. **Find the plan.** If none is in context, check `docs/plans/`.
   - **Status `In progress`** → resume at the first unticked step. First
     compare the plan with `git status` and `git log`, and re-run the last
     ticked step's checkpoint. Report any mismatch before continuing.
   - **No plan, simple task** (1-2 sentences, one area, no design choice,
     small blast radius) → proceed from the task description. Everything else
     here still applies.
   - **No plan, anything larger** → run the `plan` skill first.
2. **Check for TDD.** If `docs/constitution.md` specifies it, or the user asked
   for it, follow the `tdd` skill for each unit of behavior. Otherwise don't
   assume it.
3. **Work through the steps in order.** For each step:
   - Change only what's necessary, in the existing style.
   - Run its checkpoint. For a full test suite, use a subagent if available
     (Claude Code: `test-runner`) to keep the output out of this context.
   - Once it's met, and before starting the next step, tick it (`- [x]`) and
     add a line under "Progress notes": step, command, result. Note deviations
     and dead ends too. Set the plan's Status to `In progress` at the first
     step. The session can end at any moment; the file must say where things
     stand. (Older plan without checkboxes: just add the notes section.)
   - If something doesn't match expectations, stop and report it rather than
     improvising past it.

   Run steps marked independent in parallel only if the user asks.
4. **Check doc impact.** If the change affects `docs/architecture.md`,
   `docs/tech-stack.md`, or `docs/runbook.md`, or adds or removes a technology
   covered in `docs/dev-guide.md`, propose the edits as a diff and ask before
   writing. A conflict with `docs/constitution.md` or an ADR needs a decision
   (typically a superseding ADR), not a routine edit.
5. **Close out.** Compare every checkpoint with its recorded evidence. A step
   without evidence is not done: run it now or report it as unfinished. When
   all are met, set the plan's **Status** to `Done` and the spec's (if any) to
   `Implemented`.
