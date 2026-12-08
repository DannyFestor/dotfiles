# macOS-specific Zsh configuration

# Homebrew
if [[ -x /opt/homebrew/bin/brew ]]; then
  _zsh_cached_eval brew /opt/homebrew/bin/brew /opt/homebrew/bin/brew shellenv zsh
  export HOMEBREW_DOWNLOAD_CONCURRENCY=auto
fi

# JetBrains Toolbox scripts
if [[ -d "$HOME/Library/Application Support/JetBrains/Toolbox/scripts" ]]; then
  path+=("$HOME/Library/Application Support/JetBrains/Toolbox/scripts")
fi

# Dynamic Homebrew Ruby gems bin path (newest installed version first)
() {
  local ruby_gems_dir="${HOMEBREW_PREFIX:-/opt/homebrew}/lib/ruby/gems"
  if [[ -d "$ruby_gems_dir" ]]; then
    local -a ruby_gem_bins
    ruby_gem_bins=("$ruby_gems_dir"/*/bin(N/nOn))
    (( ${#ruby_gem_bins} )) && path=("${ruby_gem_bins[1]}" $path)
  fi
}
