---
name: code-simplify
description: Simplify code for clarity and maintainability without changing behavior. Use when the user invokes $code-simplify or asks to reduce complexity after code works.
---

# Code Simplify

`$code-simplify` is the Codex alias for the upstream `code-simplify` command.

1. Read and follow `agent-skills:code-simplification`.
2. Read `~/.codex/commands/agent-skills/code-simplify/claude-command.md`.
3. Understand callers, edge cases, tests, and project conventions before
   editing.
4. Apply one behavior-preserving simplification at a time and run relevant
   tests after each change.
5. Report what became simpler and the verification evidence.
