---
name: brainstorm
description: Use when exploring intent and design before implementing, checking against existing project docs
---

# Brainstorm design

Turn this idea into an approved design through dialogue: the user's request/target, if given in the invocation.

## Process

1. **Read project docs first** (if they exist): `docs/constitution.md`,
   `docs/architecture.md`, `docs/tech-stack.md`. If a doc doesn't exist, say so
   and rely on what the user tells you; don't invent project facts.
2. **Ask clarifying questions one at a time** — purpose, constraints, success
   criteria. Prefer multiple choice when reasonable.
3. **Propose 2-3 approaches** with trade-offs and a recommendation.
4. **Surface conflicts.** If the chosen direction conflicts with the
   constitution, the architecture, or an ADR, stop and ask: adjust the design,
   or knowingly supersede the existing decision?
5. **Present the design** in sections scaled to its complexity, with approval
   after each. Carry the user's pushback into the next section.
6. **Offer an ADR only if all three hold:**
   - **Hard to reverse** — changing course later is costly.
   - **Surprising without context** — a later reader would ask why.
   - **Genuine trade-off** — there were real alternatives with real downsides.

   Draft it in Nygard format (Title, Status, Context, Decision, Consequences)
   with the next free number, per `docs/adr/README.md`. Ask before writing it.
7. **Write the approved design** to `docs/specs/YYYY-MM-DD-<topic>.md`
   (kebab-case topic):

   ```markdown
   # <Topic>

   **Date:** YYYY-MM-DD
   **Status:** Approved

   ## Problem / goal
   ## Approach chosen
   ## Alternatives considered
   ## Trade-offs / risks
   ## Open questions
   ## Plan
   (added once the plan skill runs: docs/plans/YYYY-MM-DD-<topic>.md)
   ```

   This is a per-task record, not a standing project doc.
8. **Reread the file fresh and fix what you find:** placeholders or vague
   requirements, sections that contradict each other, several independent
   pieces that should be separate specs, requirements readable in two ways.
9. **Ask the user to review the file itself.** Approval in conversation is not
   the same: *"Spec written to `docs/specs/<file>`. Take a look and let me know
   if anything needs to change before we plan it."* Wait for confirmation, then
   hand over to the `plan` skill.
