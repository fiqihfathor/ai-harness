---
name: review
description: Use when reviewing the current branch or git diff for bugs, spec and constitution compliance, security issues, and simplifications
---

# Review diff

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

## Evidence rule

- "No issues found" is only valid after tracing through the whole diff.
- Don't call a proposed fix correct, or a bug fixed, without checking it.
- After a CRITICAL or security finding is fixed, re-review the fixed diff
  before it merges.

Report findings only, most severe first. Explain security findings in full: the
vulnerability and its impact.
