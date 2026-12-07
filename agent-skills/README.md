# Shared Claude Code and Codex skills

`shared/` contains portable copies of the skills shared by Claude Code and Codex.
The personal `~/.claude/skills` and `~/.codex/skills` directories can point to
this directory on a machine after cloning this repository.

`AGENT_INSTRUCTIONS.md` is the shared global instruction file. The personal
Codex and Claude Code instruction files can point to it as well:

```sh
ln -sfn "$(pwd)/agent-skills/AGENT_INSTRUCTIONS.md" "$HOME/.codex/AGENTS.md"
ln -sfn "$(pwd)/agent-skills/AGENT_INSTRUCTIONS.md" "$HOME/.claude/CLAUDE.md"
```

If either instruction path is a regular file, preserve or back it up before
replacing it with the symlink.

On macOS or Linux, from the root of this repository:

```sh
mkdir -p "$HOME/.claude" "$HOME/.codex"
ln -sfn "$(pwd)/agent-skills/shared" "$HOME/.claude/skills"
ln -sfn "$(pwd)/agent-skills/shared" "$HOME/.codex/skills"
```

These commands replace an existing `skills` symlink. If either path is an
actual directory, move or back it up before creating the symlink.

`pstack` is intentionally excluded because it is currently a symlink to a
separate local checkout. `verify-celery` is also excluded because it is a
project-specific skill tracked with Celery. Tool-provided `.system` skills are
not copied.

## Ghostty configuration

The managed Ghostty configuration is in `ghostty/config`. Link it on a machine
with Ghostty installed:

```sh
mkdir -p "$HOME/.config/ghostty"
ln -sfn "$(pwd)/ghostty/config" "$HOME/.config/ghostty/config"
```

If `~/.config/ghostty/config` is a regular file, back it up before replacing
it with the symlink.
