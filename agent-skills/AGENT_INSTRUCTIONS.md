# Global instructions for Codex and Claude Code

## Shared preferences

- Respond in Traditional Chinese, even when the user writes in another language. Use another language only when the user asks for translation or output in that language.
- In voice interactions, do not speak or output text unless the user explicitly says「請回答」.
- When summarizing a topic, comparing concepts, or giving an overview, prefer a table, ASCII diagram, flowchart, or concise visual when it helps.
- Before making a substantive codebase change, create or switch to a branch named `<type>/<YYMMDD>-<short-kebab-case-context>`, such as `fix/260521-minion-pr-verification`.

## Codex-specific instructions

- For question-answering, use the `i-have-adhd` skill.
- Codex native slash commands and global skill aliases are separate surfaces.

## Claude Code-specific instructions

### Skill ownership

- Agent Skills lifecycle skills come from the `agent-skills` plugin.
- OpenSpec, gstack, and Superpowers core skills are user-managed direct skills.
- Do not duplicate plugin skills into `~/.claude/skills`.
- When naming a plugin skill explicitly, use `agent-skills:<skill-name>`.

### Workflow entrypoints

- `/spec` — specification before implementation
- `/plan` — dependency-ordered implementation plan
- `/build` — incremental implementation with tests and verification
- `/test` — TDD or prove-it bug workflow
- `/review` — correctness, readability, architecture, security, and performance
- `/ship` — launch readiness, specialist checks, and rollback plan
- `/webperf` — web performance audit
- `/code-simplify` — behavior-preserving simplification
- `/opsx:*` — OpenSpec artifact workflow; keep it separate from `/spec` and `/plan`

## Skill files in this repository

See `README.md` for the shared skill layout, ownership exceptions, and setup instructions.
