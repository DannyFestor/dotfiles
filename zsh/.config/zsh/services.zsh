# Homebrew (macOS)
if [ -x /opt/homebrew/bin/brew ]; then
  eval "$(/opt/homebrew/bin/brew shellenv zsh)"
  export HOMEBREW_DOWNLOAD_CONCURRENCY=auto
fi

# Mise
if command -v mise >/dev/null 2>&1; then
  eval "$(mise activate zsh)"
elif [ -x "$HOME/.local/bin/mise" ]; then
  eval "$("$HOME/.local/bin/mise" activate zsh)"
fi
export MISE_GO_SET_GOBIN=false

# Atuin (shell history sync)
command -v atuin >/dev/null 2>&1 && eval "$(atuin init zsh)"

# Starship prompt
command -v starship >/dev/null 2>&1 && eval "$(starship init zsh)"

# Zoxide (better cd)
command -v zoxide >/dev/null 2>&1 && eval "$(zoxide init zsh)"

# PNPM
export PNPM_HOME="$HOME/.local/share/pnpm"
