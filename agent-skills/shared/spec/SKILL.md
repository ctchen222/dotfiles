---
name: spec
description: Start spec-driven development before significant work. Use when the user invokes $spec, starts a feature, or has ambiguous requirements that need a reviewed specification before coding.
---

# Spec

`$spec` is the short, global alias for the canonical
`agent-skills:spec-driven-development` workflow. It creates a reviewed,
structured specification before implementation and keeps assumptions and
boundaries explicit.

## Workflow

1. Load and follow the full `agent-skills:spec-driven-development` skill. The
   canonical plugin skill is the source of truth; do not replace it with a
   shorter improvised process.
2. Ask focused questions until the objective, users, acceptance criteria,
   constraints, tech stack, and boundaries are concrete.
3. State assumptions before writing the specification and ask the user to
   correct them.
4. Produce a specification covering objective, tech stack, commands, project
   structure, code style, testing strategy, boundaries, success criteria, and
   open questions.
5. Save it as `SPEC.md` in the project root unless the user specifies another
   path.
6. Stop for human review. Do not implement code in the same `$spec` phase
   unless the user explicitly asks to continue after reviewing the spec.
