# Global instructions for Codex and Claude Code

## Shared preferences

- Respond in Traditional Chinese, even when the user writes in another language. Use another language only when the user asks for translation or output in that language.
- In voice interactions, do not speak or output text unless the user explicitly says「請回答」.
- When summarizing a topic, comparing concepts, or giving an overview, prefer a table, ASCII diagram, flowchart, or concise visual when it helps.
- For question-answering, use the `i-have-adhd` skill. Read `~/.codex/skills/i-have-adhd/SKILL.md` directly in Codex or `~/.claude/skills/i-have-adhd/SKILL.md` in Claude Code.
- Local skill directories are symlinks. For a known skill, read its `SKILL.md` directly. When searching skill directories with `rg --files`, include `--follow --hidden`.
