---
name: implement
description: Use when executing an approved plan step by step, then checking doc impact
---

# Implement plan

*On harnesses that expose skills as slash commands, this skill maps to one — invoke it by whatever name your harness uses.*

Execute the approved plan: the user's request/target, if given in the invocation.

## Process

1. If no plan is in context, check `docs/plans/` for a matching file before
   asking — it may have survived from an earlier session. If none exists,
   run the `plan` skill first; don't implement an unplanned change.
   **Exception — simple tasks:** when the task sizing rule (see AGENTS.md
   "Task sizing") says skip upstream — scope clear in 1-2 sentences, one
   area, no design choice, small blast radius — accept the task description
   directly and proceed without demanding a plan file. Everything else in
   this skill (verification gate, doc-impact check, surgical changes)
   applies unchanged.
   **Resuming:** if the plan's Status is `In progress`, continue from the
   first unticked step. First compare the plan with `git status` and
   `git log`, and re-run the last ticked step's checkpoint — the code may have
   moved since. Report any mismatch before continuing.
2. **Check for TDD before starting.** Read `docs/constitution.md`. If it
   specifies TDD (or the user has otherwise asked for it this session),
   invoke the `tdd` skill and follow its red-green-refactor loop for each
   unit of behavior in the plan. If the constitution doesn't mention TDD,
   don't assume it — proceed without forcing the loop.
3. Work through the plan's steps **in order, sequentially, by default** —
   even if some are marked independent in the plan's "Parallelizable steps"
   section. If there are several and the user wants them done concurrently,
   mention the option and dispatch each using your harness's subagent mechanism
   if available; otherwise do it inline sequentially — but don't do this automatically;
   shared state is easy to get wrong, and silent parallel execution makes the
   verification gate below ambiguous (whose output do you trust on conflict?).
   Pause at each checkpoint and confirm it's actually met (run the
   test/command — don't just assert it). When a checkpoint involves running
   the test suite, delegate to your harness's subagent mechanism if available (on Claude
   Code: the `test-runner` subagent; otherwise run tests directly) to keep verbose test output manageable; treat its pass/fail report as the verification.
   **Record progress as you go.** Set the plan's Status to `In progress`
   when you start. As soon as a checkpoint is met — not at the end — tick that
   step (`- [x]`) and add one line under "Progress notes": step, command,
   result. Note deviations and dead ends there too. A session can end at any
   moment; the plan file must already say where things stand. (Older plan
   without checkboxes: just add the notes section.)
4. Keep changes surgical: modify only what's necessary, match existing style,
   don't refactor unrelated code (see the context file's principles — `AGENTS.md` or equivalent).
5. If something doesn't match expectations mid-step, stop and report it
   rather than improvising past it silently.
6. **Doc-impact check (end of implementation):** review what changed. If it
   affects `docs/architecture.md`, `docs/tech-stack.md`, or `docs/runbook.md`,
   propose the specific edits as a diff and ask before writing — never update
   docs silently. If the change introduces or removes a technology, propose
   adding/removing the matching `docs/dev-guide.md` section (structural only —
   don't rewrite other sections' content). If a change conflicts with
   `docs/constitution.md` or an existing ADR, surface that as a conflict
   requiring a decision (typically a new superseding ADR), not a routine edit.
7. **Feedback loop (self-check before reporting done).** Reread the plan's
   checkpoints against what actually ran this session. For each step, state
   the evidence in one line (command + result). Any step whose evidence is
   missing or paraphrased-from-expectation is NOT done — either run it now or
   report it explicitly as unfinished. This closes the loop between "the plan
   said" and "the run showed": they must agree before you claim completion.
8. Once the plan is fully done and verified, update the plan file's
   **Status** to `Done` and the matching spec's **Status** (if any) to `Implemented` —
   otherwise they'd read as perpetually pending to anyone looking later.

## Verification gate

Never claim "done", "fixed", "passing", or "working" without having just run
the evidence for it — a test, a build, a lint, a reproduction of the original
issue — and shown the actual output, not a paraphrase of expected output. If
you haven't run it this turn, you don't get to claim it. If verification
isn't possible (no test exists, command unavailable), say so explicitly
instead of asserting success anyway.

## Output style

Use high-signal terse narration: report actions and results, not intentions
("done X", not "I'm going to do X"). Normal grammar, no filler — not
telegraphic/caveman style. This applies only to your conversational narration.
Code, comments, commit messages, and any docs you write stay normal, complete
quality — terseness never degrades an artifact, only the chatter around it.

**Safety exception:** drop the terse style and use normal, complete language
for security warnings, confirming an irreversible action, or explaining a
complex multi-step sequence — these are exactly the moments where a
compressed fragment risks being misread. Resume terse narration once past
them.
