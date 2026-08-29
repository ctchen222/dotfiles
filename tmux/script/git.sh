#!/bin/bash
# Show current git branch
# Use PWD as fallback when running from tmux
branch=$(git rev-parse --abbrev-ref HEAD 2>/dev/null)
if [[ -n "$branch" ]]; then
  echo "$branch"
fi
