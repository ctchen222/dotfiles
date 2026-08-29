#!/bin/bash
# Show current kubernetes context
context=$(kubectl config current-context 2>/dev/null)
if [[ -n "$context" ]]; then
  # Shorten long context names
  echo "⎈ ${context##*/}"
fi
