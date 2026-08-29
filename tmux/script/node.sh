#!/bin/bash
# Show current node version (via nvm)
export NVM_DIR="$HOME/.nvm"
[ -s "$NVM_DIR/nvm.sh" ] && source "$NVM_DIR/nvm.sh"

version=$(node -v 2>/dev/null)
if [[ -n "$version" ]]; then
  echo " $version"
fi
