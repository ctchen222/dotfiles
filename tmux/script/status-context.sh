#!/usr/bin/env bash
set -u

pane_path="${1:-}"
if [[ ! -d "$pane_path" ]]; then
  exit 0
fi

pane_path="$(cd "$pane_path" 2>/dev/null && pwd -P)" || exit 0
search_root="$pane_path"
git_root="$(git -C "$pane_path" rev-parse --show-toplevel 2>/dev/null || true)"

if [[ -n "$git_root" && -d "$git_root" ]]; then
  canonical_git_root="$(cd "$git_root" 2>/dev/null && pwd -P)" || canonical_git_root=""
  if [[ -n "$canonical_git_root" ]]; then
    search_root="$canonical_git_root"
  fi
fi

has_node=0
has_kube=0
current="$pane_path"

while :; do
  if [[ -f "$current/package.json" ]]; then
    has_node=1
  fi

  for marker in Chart.yaml helmfile.yaml helmfile.yml kustomization.yaml; do
    if [[ -f "$current/$marker" ]]; then
      has_kube=1
      break
    fi
  done

  if ((has_kube == 0)); then
    for marker in k8s kubernetes helm charts deploy; do
      if [[ -d "$current/$marker" ]]; then
        has_kube=1
        break
      fi
    done
  fi

  if [[ "$current" == "$search_root" || "$search_root" == "$pane_path" ]]; then
    break
  fi

  parent="$(dirname "$current")"
  if [[ "$parent" == "$current" ]]; then
    break
  fi
  if [[ "$parent" != "$search_root" && "$parent" != "$search_root/"* ]]; then
    break
  fi
  current="$parent"
done

contexts=()
state_dir="${CLAUDE_WAIT_STATE_DIR:-/tmp/claude-wait}"
claude_count=0

if [[ -d "$state_dir" ]]; then
  for state_file in "$state_dir"/*; do
    [[ -f "$state_file" ]] || continue
    state_line="$(head -n 1 "$state_file" 2>/dev/null || true)"
    IFS='|' read -r session window pane project extra <<< "$state_line"
    if [[ -n "$session" && -n "$window" && -n "$pane" && -n "$project" ]]; then
      ((claude_count += 1))
    fi
  done
fi

if ((claude_count > 0)); then
  contexts+=("󰚩 $claude_count")
fi

if ((has_kube == 1)) && command -v kubectl >/dev/null 2>&1; then
  kube_context="$(kubectl config current-context 2>/dev/null || true)"
  if [[ -n "$kube_context" ]]; then
    contexts+=("⎈ ${kube_context##*/}")
  fi
fi

if ((has_node == 1)) && command -v node >/dev/null 2>&1; then
  node_version="$(node -v 2>/dev/null || true)"
  if [[ -n "$node_version" ]]; then
    contexts+=("󰎙 $node_version")
  fi
fi

if ((${#contexts[@]} > 0)); then
  output=""
  for context in "${contexts[@]}"; do
    if [[ -n "$output" ]]; then
      output+=" · "
    fi
    output+="$context"
  done
  printf '%s  ' "$output"
fi
