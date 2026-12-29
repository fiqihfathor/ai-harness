---
name: review
description: Use when reviewing the current branch or git diff for bugs, spec and constitution compliance, security issues, and simplifications
---

# Review diff

*On harnesses that expose skills as slash commands, this skill maps to one — invoke it by whatever name your harness uses.*

## Scope

Review what the user named (a commit, range, branch, or PR). Otherwise review
everything this branch would merge — not only what is uncommitted:

```sh
base=$(git symbolic-ref -q --short refs/remotes/origin/HEAD \
  || git rev-parse -q --verify --abbrev-ref main \
  || git rev-parse -q --verify --abbrev-ref master)
git diff "$(git merge-base HEAD "$base")"   # committed + staged + unstaged
git ls-files --others --exclude-standard    # untracked: read these too
```

On the base branch itself this shows only local changes. If the project merges
into another branch (e.g. `dev`), use that as `base`. State the range you
reviewed. If it is empty, say there is nothing to review — that is not "no
issues found".

## What to report

- Correctness bugs
- Security issues
- **Spec compliance:** find the matching file in `docs/specs/` and
  `docs/plans/` (by topic or branch name). Report what was asked for but is
  missing, what was built but not asked for, and what differs. If a
  plan has no spec, use its "Goal" section. If there is neither, say so in one line and move on.
- **Constitution compliance:** check the diff against `docs/constitution.md`
  (if present) — a change that is bug-free but breaks a stated project rule
  is a finding, not a style nit. Conflicts with an ADR count too.
- Simplification / efficiency opportunities

Cite `file:line`. Don't restate the code back to the user.

## Verification gate

Don't claim "no issues found" without having actually traced through the
diff — a blanket pass is only valid if you looked. If you propose a fix,
don't claim it's correct without verifying it (run it, or explain exactly why
you're confident without running it). Never assert a bug is "fixed" because a
fix was applied — only because it was checked.

## Feedback loop

For findings you report as CRITICAL or security-relevant: after the user (or
author) applies a fix, re-review the fixed diff before it merges — the fix is
not confirmed resolved until the re-review passes. A finding that was fixed
and re-broken by its own fix is a real pattern; closing the loop catches it.

## Output style

Use high-signal terse narration: findings only, no preamble, no restating
what you're about to do. Normal grammar, not telegraphic/caveman style. This
applies to your narration only — if you propose a fix, write it out fully and
clearly.

**Safety exception:** drop the terse style for security findings — explain
the vulnerability and its impact in full, normal language. A compressed
fragment is the wrong place to risk being misread about a security issue.
