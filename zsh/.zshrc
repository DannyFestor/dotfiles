# Zsh interactive shell configuration
# Deterministic load order:
#   1. OS module (macos.zsh / linux.zsh)
#   2. path.zsh
#   3. languages.zsh
#   4. options.zsh (history, QoL, keybindings, completion + cached compinit)
#   5. tools.zsh (tool inits, init cache, lazy completions)
#   6. functions.zsh
#   7. aliases.zsh
#   8. Local/runtime includes (secrets.zsh, theme/current.sh)
#   9. Sheldon plugins (loaded last so zsh-syntax-highlighting wraps widgets cleanly)

zmodload zsh/datetime
zmodload -F zsh/stat b:zstat

_zsh_config_dir="${XDG_CONFIG_HOME:-$HOME/.config}/zsh"

# Cache static tool init output under ~/.cache/zsh and auto-rebuild when any
# watched binary or config file is newer than the cache file.
_zsh_cached_eval() {
  local name="$1"
  local watch_files="$2"
  shift 2

  local cache_dir="${XDG_CACHE_HOME:-$HOME/.cache}/zsh"
  local cache_file="$cache_dir/${name}.zsh"
  local rebuild=0
  local -a cache_mtime dep_mtime
  local dep

  if [[ ! -s "$cache_file" ]]; then
    rebuild=1
  elif ! zstat +mtime -A cache_mtime "$cache_file" 2>/dev/null; then
    rebuild=1
  else
    for dep in ${(s.:.)watch_files}; do
      if [[ -e "$dep" ]] && zstat +mtime -A dep_mtime "$dep" 2>/dev/null; then
        if (( dep_mtime[1] > cache_mtime[1] )); then
          rebuild=1
          break
        fi
      fi
    done
  fi

  if (( rebuild )); then
    [[ -d "$cache_dir" ]] || mkdir -p "$cache_dir"
    local tmp_file="${cache_file}.tmp.$$"
    if "$@" >| "$tmp_file" 2>/dev/null && [[ -s "$tmp_file" ]]; then
      mv -f "$tmp_file" "$cache_file"
      zcompile "$cache_file" 2>/dev/null
    else
      rm -f "$tmp_file"
      return 1
    fi
  fi

  source "$cache_file"
}

# 1. OS-specific setup
case "$OSTYPE" in
  darwin*) [[ -f "$_zsh_config_dir/macos.zsh" ]] && source "$_zsh_config_dir/macos.zsh" ;;
  linux*)  [[ -f "$_zsh_config_dir/linux.zsh" ]] && source "$_zsh_config_dir/linux.zsh" ;;
esac

# 2-7. Core modules
for _zsh_mod in path languages options tools functions aliases; do
  [[ -f "$_zsh_config_dir/${_zsh_mod}.zsh" ]] && source "$_zsh_config_dir/${_zsh_mod}.zsh"
done
unset _zsh_mod

# 8. Local/runtime includes
[[ -f "$_zsh_config_dir/secrets.zsh" ]] && source "$_zsh_config_dir/secrets.zsh"
[[ -f "${XDG_CONFIG_HOME:-$HOME/.config}/theme/current.sh" ]] && source "${XDG_CONFIG_HOME:-$HOME/.config}/theme/current.sh"

# 9. Zsh plugins via Sheldon (loaded last)
if (( $+commands[sheldon] )); then
  _zsh_sheldon_deps="$commands[sheldon]:${XDG_CONFIG_HOME:-$HOME/.config}/sheldon/plugins.toml:${XDG_DATA_HOME:-$HOME/.local/share}/sheldon/plugins.lock"
  _zsh_cached_eval sheldon "$_zsh_sheldon_deps" sheldon source
  unset _zsh_sheldon_deps
fi

unset _zsh_config_dir

# bun completions
[[ -s "$HOME/.bun/_bun" ]] && source "$HOME/.bun/_bun"
