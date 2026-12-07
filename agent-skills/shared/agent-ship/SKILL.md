---
name: agent-ship
description: Prepare a change for release with the Agent Skills workflow. Use when the user invokes $agent-ship or asks whether a change is ready to deploy distinct from gstack ship.
---

# Agent Ship

`$agent-ship` is the Codex alias for the upstream `ship` lifecycle command.

1. Read and follow `agent-skills:shipping-and-launch`.
2. Read `~/.codex/commands/agent-skills/ship/claude-command.md`.
3. Review correctness, security, and test coverage before making a go/no-go
   recommendation.
4. Require explicit approval before deploys, destructive operations, or other
   irreversible actions.
5. Produce rollout, monitoring, and rollback evidence. If subagents are
   unavailable, run specialist checks sequentially and say so explicitly.
