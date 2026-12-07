
# Setting PATH for Python 3.11
# The original version is saved in .zprofile.pysave
PATH="/Library/Frameworks/Python.framework/Versions/3.11/bin:${PATH}"
export PATH

# Added by OrbStack: command-line tools and integration
source ~/.orbstack/shell/init.zsh 2>/dev/null || :

eval "$(/opt/homebrew/bin/brew shellenv)"

# Added by Spectra
if [[ -z ${path[(r)$HOME/.local/bin]} ]]; then
  path=("$HOME/.local/bin" $path)
fi

# Prefer Homebrew ripgrep over Codex bundled rg, which can hang in this environment.
if [[ -x /opt/homebrew/bin/rg ]]; then
  rg() {
    command /opt/homebrew/bin/rg "$@"
  }
fi
