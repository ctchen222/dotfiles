---
name: webperf
description: Audit browser-facing performance with measurement-first verification. Use when the user invokes $webperf or asks about Lighthouse, Core Web Vitals, load time, or bundle performance.
---

# Web Performance

`$webperf` is the Codex alias for the upstream `webperf` lifecycle command.

1. Read and follow `agent-skills:performance-optimization`.
2. Read `~/.codex/commands/agent-skills/webperf/claude-command.md`.
3. Use measured runtime data when available; otherwise label source-only
   findings as potential impact.
4. For live browser measurement, use
   `agent-skills:browser-testing-with-devtools` or an available browser tool.
5. Report baseline, metric, evidence, recommendation, and post-change
   verification separately.
