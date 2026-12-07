---
name: agent-review
description: Review current changes with the Agent Skills five-axis workflow. Use when the user invokes $agent-review or asks for a pre-merge review distinct from gstack review.
---

# Agent Review

`$agent-review` is the Codex alias for the upstream `review` lifecycle command.

1. Read and follow `agent-skills:code-review-and-quality`.
2. Read `~/.codex/commands/agent-skills/review/claude-command.md`.
3. Inspect the current diff across correctness, readability, architecture,
   security, and performance.
4. Use `agent-skills:security-and-hardening` and
   `agent-skills:performance-optimization` when relevant.
5. Report severity, file/line evidence, rationale, and fixes; do not silently
   modify code during a review-only request.
