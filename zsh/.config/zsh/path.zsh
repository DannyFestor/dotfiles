# Deduplicated PATH and fpath setup

typeset -U path PATH fpath FPATH

# Cross-platform PATH additions
path=(
  "$HOME/.local/bin"
  "$HOME/.composer/vendor/bin"
  "$HOME/.local/share/npm/bin"
  $path
)

[[ -d "$HOME/bin" ]] && path=("$HOME/bin" $path)
[[ -d "$HOME/.config/phpmon/bin" ]] && path=("$HOME/.config/phpmon/bin" $path)
[[ -d "$HOME/.opencode/bin" ]] && path=("$HOME/.opencode/bin" $path)

# Google Cloud SDK binaries (added directly without sourcing path.zsh.inc)
[[ -d "$HOME/.gcloud/google-cloud-sdk/bin" ]] && path=("$HOME/.gcloud/google-cloud-sdk/bin" $path)

# Vite+ binaries (without eagerly sourcing ~/.vite-plus/env)
if [[ -d "$HOME/.vite-plus" ]]; then
  export VP_HOME="$HOME/.vite-plus"
  [[ -d "$VP_HOME/bin" ]] && path=("$VP_HOME/bin" $path)
  [[ -d "$VP_HOME/fallback-bin" ]] && path+=("$VP_HOME/fallback-bin")
fi

# Completion directories added to fpath before compinit runs in options.zsh
() {
  local dir
  local -a comp_dirs=(
    "${HOMEBREW_PREFIX:-/opt/homebrew}/share/zsh/site-functions"
    "${HOMEBREW_PREFIX:-/opt/homebrew}/share/zsh-completions"
    "${XDG_DATA_HOME:-$HOME/.local/share}/zsh/site-functions"
    "${XDG_CONFIG_HOME:-$HOME/.config}/zsh/completions"
  )
  for dir in "${comp_dirs[@]}"; do
    [[ -d "$dir" ]] && fpath=("$dir" $fpath)
  done
}
