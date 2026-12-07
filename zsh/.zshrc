zmodload zsh/datetime
zmodload -F zsh/stat b:zstat

# Initialize Zsh completion system (cached — rebuilds once per 24h)
autoload -Uz compinit
_zcompdump="${ZDOTDIR:-$HOME}/.zcompdump"
if [[ ! -f "$_zcompdump" ]] || (( EPOCHSECONDS - $(zstat +mtime "$_zcompdump") > 86400 )); then
  compinit
else
  compinit -C
fi
unset _zcompdump

# History
export SAVEHIST=32768
setopt HIST_EXPIRE_DUPS_FIRST
setopt HIST_IGNORE_DUPS
setopt HIST_IGNORE_SPACE
setopt HIST_SAVE_NO_DUPS

# Modular configs
[ -f "$HOME/.config/zsh/aliases.zsh" ] && source "$HOME/.config/zsh/aliases.zsh"
[ -f "$HOME/.config/zsh/services.zsh" ] && source "$HOME/.config/zsh/services.zsh"
[ -f "$HOME/.config/zsh/languages.zsh" ] && source "$HOME/.config/zsh/languages.zsh"
[ -f "$HOME/.config/zsh/secrets.zsh" ] && source "$HOME/.config/zsh/secrets.zsh"
[ -f "$HOME/.config/theme/current.sh" ] && source "$HOME/.config/theme/current.sh"

# PATH
export PATH="$HOME/.local/bin:$PATH"
export PATH="$HOME/.composer/vendor/bin:$PATH"
export PATH="$HOME/.local/share/npm/bin:$PATH"
[ -d "$HOME/bin" ] && export PATH="$HOME/bin:$PATH"
[ -d "$HOME/.config/phpmon/bin" ] && export PATH="$HOME/.config/phpmon/bin:$PATH"
[ -d "$HOME/Library/Application Support/JetBrains/Toolbox/scripts" ] && export PATH="$PATH:$HOME/Library/Application Support/JetBrains/Toolbox/scripts"
[ -d "$HOME/.opencode/bin" ] && export PATH="$HOME/.opencode/bin:$PATH"
[ -n "${BUN_INSTALL:-}" ] && [ -d "$BUN_INSTALL/bin" ] && export PATH="$BUN_INSTALL/bin:$PATH"
if [ -n "${PNPM_HOME:-}" ]; then
  case ":$PATH:" in
    *":$PNPM_HOME:"*) ;;
    *) export PATH="$PNPM_HOME:$PATH" ;;
  esac
fi

# Google Cloud SDK
[ -f "$HOME/.gcloud/google-cloud-sdk/path.zsh.inc" ] && source "$HOME/.gcloud/google-cloud-sdk/path.zsh.inc"
[ -f "$HOME/.gcloud/google-cloud-sdk/completion.zsh.inc" ] && source "$HOME/.gcloud/google-cloud-sdk/completion.zsh.inc"

# Bun completions
[ -s "$HOME/.bun/_bun" ] && source "$HOME/.bun/_bun"

# Vite+ bin (https://viteplus.dev)
[ -f "$HOME/.vite-plus/env" ] && . "$HOME/.vite-plus/env"

# Zsh plugins via Sheldon (loaded last so zsh-syntax-highlighting wraps widgets cleanly)
if command -v sheldon >/dev/null 2>&1; then
  eval "$(sheldon source)"
fi
