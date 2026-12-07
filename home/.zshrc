# zmodload zsh/zprof
# autoload -Uz compinit && compinit

# --- ENVIRONMENT & PATHS ---
eval "$(/opt/homebrew/bin/brew shellenv)"

export XDG_CONFIG_HOME="$HOME/.config"
export TERM=xterm
export PYTHONDONTWRITEBYTECODE=1
export GOOGLE_APPLICATION_CREDENTIALS="$HOME/.config/gcloud/application_default_credentials.json"

export PATH="/usr/local/opt/python/libexec/bin:$PATH"
export PATH="$HOME/.console-ninja/.bin:$PATH"

# --- ZINIT SETUP ---
ZINIT_HOME="${XDG_DATA_HOME:-${HOME}/.local/share}/zinit/zinit.git"
[ ! -d $ZINIT_HOME ] && mkdir -p "$(dirname $ZINIT_HOME)"
[ ! -d $ZINIT_HOME/.git ] && git clone https://github.com/zdharma-continuum/zinit.git "$ZINIT_HOME"
source "${ZINIT_HOME}/zinit.zsh"

# --- OH-MY-ZSH MIGRATION & LAZY LOAD ---
# Lazy-load NVM using the Oh My Zsh plugin snippet
export NVM_DIR="$HOME/.nvm"
zstyle ':omz:plugins:nvm' lazy yes
zinit snippet OMZP::nvm

# --- ZINIT TURBO MODE (BACKGROUND PLUGIN LOADING) ---
# 'wait lucid' delays loading until the prompt is active, speeding up boot
zinit wait lucid light-mode for \
  atinit"zicompinit; zicdreplay" \
  zsh-users/zsh-syntax-highlighting \
  zsh-users/zsh-completions \
  atload"_zsh_autosuggest_start" \
  zsh-users/zsh-autosuggestions \
  Aloxaf/fzf-tab \
  OMZP::fzf

# --- HISTORY ---
HISTSIZE=5000
HISTFILE=~/.zsh_history
SAVEHIST=$HISTSIZE
HISTDUP=erase
setopt appendhistory sharehistory hist_ignore_space hist_ignore_all_dups hist_save_no_dups hist_ignore_dups hist_find_no_dups

# --- KEYBINDINGS ---
bindkey -e
bindkey '^p' history-search-backward
bindkey '^n' history-search-forward

# --- COMPLETION STYLING ---
zstyle ':completion:*' matcher-list 'm:{a-z}={A-Za-z}'
zstyle ':completion:*' list-colors "${(s.:.)LS_COLORS}"
zstyle ':completion:*' menu select
zstyle ':fzf-tab:complete:cd:*' fzf-preview 'ls --color $realpath'
zstyle ':fzf-tab:complete:__zoxide_z:*' fzf-preview 'ls --color $realpath'

# --- FUNCTIONS ---
# dj-mvs() {
#   find . -path "*/migrations/*_seed.py" -not -path "*/venv/*" -exec sh -c '
#     for f do
#       mv "$f" "$(dirname "$(dirname "$f")")/"
#     done
#   ' sh {} +
# }

# dj-res() {
#   find . -maxdepth 2 -type f -name "*_seed.py" -not -path "*/venv/*" -exec sh -c '
#     for f do
#       app_dir="$(dirname "$f")"
#       mv "$f" "$app_dir/migrations/"
#     done
#   ' sh {} +
# }

# --- ALIASES ---
alias ls='ls -l --color'
alias ll='ls -la --color'
alias treea='tree -I ".git" -a .'
alias gam="$HOME/bin/gam7/gam"
alias please='sudo'
# alias dj-rmm='find . -path "*/migrations/*.py" -not -name "__init__.py" -not -path "*/venv/*" -not -name "*_seed.py" -delete'
# alias dj-rmkm='rm db.sqlite3;dj-mvs;dj-rmm;python manage.py makemigrations;dj-res;python manage.py migrate'

# --- SHELL INTEGRATIONS ---
if [ "$TERM_PROGRAM" != "Apple_Terminal" ]; then
  eval "$(oh-my-posh init zsh --config $HOME/.config/ohmyposh/catppuccin-macchiato-theme.omp.json)"
fi

# pnpm
export PNPM_HOME="/opt/homebrew/bin"
case ":$PATH:" in
  *":$PNPM_HOME/bin:"*) ;;
  *) export PATH="$PNPM_HOME/bin:$PATH" ;;
esac
# pnpm end

# Created by `pipx` on 2026-05-31 20:33:07
export PATH="$PATH:/Users/raulido/.local/bin"

eval "$(zoxide init --cmd cd zsh)"
# zprof

# Added by codebase-memory-mcp install
export PATH="/Users/raulido/.local/bin:$PATH"
export PATH="$PATH:$HOME/.pub-cache/bin"
eval "$(direnv hook zsh)"
