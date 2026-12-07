# OPENSPEC:START
# OpenSpec shell completions configuration
fpath=("/Users/ctchen/.oh-my-zsh/custom/completions" $fpath)
autoload -Uz compinit
compinit
# OPENSPEC:END

# Enable Powerlevel10k instant prompt. Should stay close to the top of ~/.zshrc.
# Initialization code that may require console input (password prompts, [y/n]
# confirmations, etc.) must go above this block; everything else may go below.

if [[ -r "${XDG_CACHE_HOME:-$HOME/.cache}/p10k-instant-prompt-${(%):-%n}.zsh" ]]; then
  source "${XDG_CACHE_HOME:-$HOME/.cache}/p10k-instant-prompt-${(%):-%n}.zsh"
fi


source /opt/homebrew/share/powerlevel10k/powerlevel10k.zsh-theme

# To customize prompt, run `p10k configure` or edit ~/.p10k.zsh.
[[ ! -f ~/.p10k.zsh ]] || source ~/.p10k.zsh
source /opt/homebrew/share/zsh-autosuggestions/zsh-autosuggestions.zsh
source /opt/homebrew/share/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh

alias gst="git status"
alias ga="git add"
alias gc="git commit"
alias gp="git push"
alias gpl="git pull"
alias gco="git checkout"
alias gl="git log"
alias lg="lazygit"
alias ld="lazydocker"
alias tm="tmux"
alias k="kubectl"
alias ag="agent-deck"
alias ll="ls -alF"
alias ccd="claude --allow-dangerously-skip-permissions"
alias cc="claude"
alias mp="multipass"

alias kff="kubectl --context furfriend-vps"

# ---- Zoxide (better cd) ----
eval "$(zoxide init zsh)"

export JAVA_HOME=$(/usr/libexec/java_home -v 21)
export PATH="$JAVA_HOME/bin:$PATH"

export PATH="$HOME/.local/bin:$PATH"

export PATH=$PATH:~/go/bin
export PYTHON=$(which python3)

export NVM_DIR=~/.nvm
[ -s "$NVM_DIR/nvm.sh" ] && \. "$NVM_DIR/nvm.sh"  # This loads nvm
[ -s "$NVM_DIR/bash_completion" ] && \. "$NVM_DIR/bash_completion"  # This loads nvm bash_completion

function y() {
	local tmp="$(mktemp -t "yazi-cwd.XXXXXX")" cwd
	yazi "$@" --cwd-file="$tmp"
	if cwd="$(command cat -- "$tmp")" && [ -n "$cwd" ] && [ "$cwd" != "$PWD" ]; then
		builtin cd -- "$cwd"
	fi
	rm -f -- "$tmp"
}

# Added by Windsurf
export PATH="/Users/ctchen/.codeium/windsurf/bin:$PATH"

export PATH="/Users/ctchen/.bun/bin:$PATH"

# alias code = "open $1 -a "\Visuail Studio Code\""
# alias cursor = "open $1 -a "\Cursor\""

# To customize prompt, run `p10k configure` or edit ~/.p10k.zsh.

# Turso
export PATH="$PATH:/Users/ctchen/.turso"

# The next line updates PATH for the Google Cloud SDK.
if [ -f '/Users/ctchen/Downloads/google-cloud-sdk/path.zsh.inc' ]; then . '/Users/ctchen/Downloads/google-cloud-sdk/path.zsh.inc'; fi

# The next line enables shell command completion for gcloud.
if [ -f '/Users/ctchen/Downloads/google-cloud-sdk/completion.zsh.inc' ]; then . '/Users/ctchen/Downloads/google-cloud-sdk/completion.zsh.inc'; fi

# Claude Code Templates - Global Agents
export PATH="/Users/ctchen/.claude-code-templates/bin:$PATH"

# ---- Option+Left/Right: 單詞間跳轉 ----
bindkey "^[[1;3D" backward-word    # Option+Left
bindkey "^[[1;3C" forward-word     # Option+Right
bindkey "^[b" backward-word        # Alt+B (備用)
bindkey "^[f" forward-word         # Alt+F (備用)

# ---- FZF 模糊搜尋整合 ----
source <(fzf --zsh)
export FZF_DEFAULT_OPTS="--height 40% --layout=reverse --border --info=inline"

# ---- Tab 補全增強：互動式選單 ----
zstyle ':completion:*' menu select                       # 啟用互動式選單
zstyle ':completion:*' list-colors "${(s.:.)LS_COLORS}"  # 補全項目上色
zstyle ':completion:*' matcher-list 'm:{a-zA-Z}={A-Za-z}' # 忽略大小寫
zstyle ':completion:*:descriptions' format '%F{yellow}-- %d --%f'  # 分類標題
zstyle ':completion:*:warnings' format '%F{red}-- no matches --%f' # 無結果提示

# ---- 工具補全 ----
command -v kubectl &>/dev/null && source <(kubectl completion zsh)
command -v docker &>/dev/null && source <(docker completion zsh 2>/dev/null)
command -v gh &>/dev/null && source <(gh completion -s zsh)

# ---- AI tmux notifications ----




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
