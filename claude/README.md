# Claude Code

`statusline-command.sh` draws the Claude Code status line as Tokyo Night
capsules: model, remaining 5-hour quota and remaining weekly quota, each with
its reset time. A quota turns yellow at 30% left and red at 10%.

Requires `jq`, a Nerd Font and a truecolor terminal. Reset times use the
BSD/macOS `date -r`.

## Install

Back up any existing script first, then link it from the repository root:

```sh
ln -s "$PWD/claude/statusline-command.sh" ~/.claude/statusline-command.sh
```

Add this to `~/.claude/settings.json`:

```json
"statusLine": {
  "type": "command",
  "command": "bash ~/.claude/statusline-command.sh"
}
```

`settings.json` itself is not tracked, because Claude Code rewrites it.

## Styles

Change the default value of `style` in the script: `line`, `clean`, `blocks`
(current) or `fill`.
