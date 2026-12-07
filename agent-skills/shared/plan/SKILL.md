---
name: plan
description: Break a reviewed specification into ordered, verifiable implementation tasks. Use when the user invokes $plan, has a SPEC.md, or needs dependency ordering before coding.
---

# Plan

`$plan` is the short, global alias for the canonical
`agent-skills:planning-and-task-breakdown` workflow. It produces a
dependency-ordered plan and an executable task checklist without modifying
implementation code.

## Workflow

1. Load and follow the full `agent-skills:planning-and-task-breakdown` skill.
   The canonical plugin skill is the source of truth.
2. Enter read-only planning mode. Read `SPEC.md` or the user's approved
   requirements and the relevant codebase sections.
3. Map dependencies and risks, then slice the work vertically into small
   tasks.
4. Give every task acceptance criteria, verification commands, dependencies,
   likely files, and a scope estimate.
5. Save the plan to `tasks/plan.md` and the checklist to `tasks/todo.md`,
   creating `tasks/` when needed.
6. Present the plan for human review. Do not implement code in the same
   `$plan` phase.
