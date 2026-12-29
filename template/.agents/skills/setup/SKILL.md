---
name: setup
description: Interview the user about this project and generate project-specific docs (overview, tech stack, architecture, runbook, constitution, ADR) plus fill the context file's placeholders. Use once when adopting the harness in a project, or to refresh docs later.
---

# Set up project docs

Bootstrap the project's standing documentation. Run once per project, or rarely
to refresh.

## Rules

- **Existing docs are the source of truth.** Read everything in `docs/` first.
  For each file that has content, let the user decide: (a) keep as-is,
  (b) merge in missing sections, or (c) replace, only on explicit request and
  with a `<name>.bak` backup. Never overwrite without that decision.
- **Never fabricate project facts.** If the user doesn't know or skips a
  question, leave the `TODO` in place.

## Process

1. **Locate the templates.** They ship with the `init` skill, in
   `resources/templates/docs/`. Look for the `init` folder next to this skill
   first, then in `.agents/skills/`, then in your global skills directory. If
   it isn't installed, say so and write the docs without a skeleton. The set:
   `constitution.md`, `project-overview.md`, `tech-stack.md`, `architecture.md`,
   `dev-guide.md`, `runbook.md`, `adr/README.md`,
   `adr/0001-record-architecture-decisions.md`.

2. **Interview the user**, one question at a time (closely related, low-stakes
   questions can be batched). Take what you can from the repo first. Cover:
   - Project name, one-line purpose, primary users, scope / out-of-scope
   - Languages, frameworks, datastores, external services, deployment
   - Main components and how they connect, enough for the Mermaid diagrams
   - For each technology actually in use: conventions, recommended patterns,
     common commands, known footguns. Look up documentation rather than
     guessing.
   - How to run, build, and test locally; how to recover from common failures
   - Principles and non-negotiables
   - **Does this project follow TDD?** If yes, record it as a rule in
     `docs/constitution.md` ("All feature/bugfix work follows TDD — see the
     `tdd` skill"). `implement` checks for exactly this.
   - Decisions already made that deserve an ADR

3. **Write the docs to `docs/`**, following the templates' structure:
   - `tech-stack.md`: fill "Why this / alternatives rejected". If the reason is
     unknown, write "reason lost" rather than inventing one.
   - `architecture.md`: real Mermaid diagrams of what the user described.
   - `dev-guide.md`: one section per technology in use, no others.
   - Seed ADR: use the next free number at the repo's existing digit width
     (`init`'s `next-adr-number.sh` computes it).

4. **Update the context file** (`AGENTS.md`, and any other that has its own
   placeholders): project name, overview, and build/test/lint/run commands.
   Make its "Project docs" list match the files that exist, by their real names
   (e.g. `docs/ops.md` in place of `docs/runbook.md`). Leave the working
   principles as they are. If it was installed via `--merge`, edit only the
   harness block.

5. **Report** what was created and which `TODO`s remain.
