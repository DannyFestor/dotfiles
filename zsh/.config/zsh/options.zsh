# Zsh options, history, keybindings, and completion ergonomics

# History
export HISTSIZE=50000
export SAVEHIST=50000
export HISTFILE="${XDG_STATE_HOME:-$HOME/.local/state}/zsh/history"
[[ -d "${HISTFILE:h}" ]] || mkdir -p "${HISTFILE:h}"

setopt EXTENDED_HISTORY
setopt SHARE_HISTORY
setopt HIST_IGNORE_ALL_DUPS
setopt HIST_IGNORE_SPACE
setopt HIST_REDUCE_BLANKS
setopt HIST_VERIFY

# Shell QoL
setopt AUTO_CD
setopt AUTO_PUSHD
setopt PUSHD_IGNORE_DUPS
setopt PUSHD_SILENT
setopt INTERACTIVE_COMMENTS
setopt NO_BEEP

# Keybindings (explicit Emacs mode so $EDITOR=nvim does not trigger vi-mode)
bindkey -e

# Completion styling
zmodload -i zsh/complist
zstyle ':completion:*' matcher-list 'm:{a-zA-Z}={A-Za-z}' 'r:|[._-]=* r:|=*' 'l:|=* r:|=*'
zstyle ':completion:*' menu select
zstyle ':completion:*' list-colors "${(s.:.)LS_COLORS}"

() {
  local compcache="${XDG_CACHE_HOME:-$HOME/.cache}/zsh/zcompcache"
  [[ -d "$compcache" ]] || mkdir -p "$compcache"
  zstyle ':completion:*' use-cache on
  zstyle ':completion:*' cache-path "$compcache"
}

# Initialize completion system after fpath is populated (cached for 24h)
autoload -Uz compinit
() {
  local zcompdump="${XDG_CACHE_HOME:-$HOME/.cache}/zsh/zcompdump"
  [[ -d "${zcompdump:h}" ]] || mkdir -p "${zcompdump:h}"
  local -a mtime
  if [[ ! -f "$zcompdump" ]] || { zstat +mtime -A mtime "$zcompdump" 2>/dev/null && (( EPOCHSECONDS - mtime[1] > 86400 )); }; then
    compinit -d "$zcompdump"
    zcompile "$zcompdump" 2>/dev/null
  else
    compinit -C -d "$zcompdump"
  fi
}
