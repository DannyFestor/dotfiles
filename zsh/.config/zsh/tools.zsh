# Cross-platform tool integrations, init caching, and lazy completions

# PNPM
export PNPM_HOME="${XDG_DATA_HOME:-$HOME/.local/share}/pnpm"
[[ -d "$PNPM_HOME/bin" ]] && path=("$PNPM_HOME/bin" $path)

# Mise (runtime version manager — static activate script cached; _mise_hook runs dynamically)
# The cached script embeds the PATH at build time, so it also rebuilds when a PATH-editing file changes.
export MISE_GO_SET_GOBIN=false
_zsh_mise_init() {
  env -u MISE_SHELL -u __MISE_DIFF -u __MISE_SESSION -u __MISE_ORIG_PATH "$1" activate zsh
}
_zsh_mise_bin=""
if (( $+commands[mise] )); then
  _zsh_mise_bin="$commands[mise]"
elif [[ -x "$HOME/.local/bin/mise" ]]; then
  _zsh_mise_bin="$HOME/.local/bin/mise"
fi
if [[ -n "$_zsh_mise_bin" ]]; then
  _zsh_mise_watch="$_zsh_mise_bin"
  for _zsh_mise_mod in macos linux path languages tools; do
    _zsh_mise_watch+=":$_zsh_config_dir/${_zsh_mise_mod}.zsh"
  done
  _zsh_cached_eval mise "$_zsh_mise_watch" _zsh_mise_init "$_zsh_mise_bin"
fi
unset _zsh_mise_bin _zsh_mise_watch _zsh_mise_mod
unfunction _zsh_mise_init 2>/dev/null

# Atuin (shell history sync)
if (( $+commands[atuin] )); then
  _zsh_cached_eval atuin "$commands[atuin]" atuin init zsh
fi

# Starship prompt
if (( $+commands[starship] )); then
  _zsh_cached_eval starship "$commands[starship]" starship init zsh
fi

# Zoxide (better cd)
if (( $+commands[zoxide] )); then
  _zsh_cached_eval zoxide "$commands[zoxide]" zoxide init zsh
fi

# Lazy-loaded completions (0 ms startup cost; load on first tab-completion or invocation)
_zsh_lazy_compdef() {
  local name="$1"
  local script="$2"
  shift 2
  [[ -s "$script" ]] || return 0

  local loader="_lazy_load_${name}_completion"
  eval "
    ${loader}() {
      unfunction ${loader} 2>/dev/null
      source ${(q)script}
      if (( \$+_comps[\$service] )) && [[ \"\${_comps[\$service]}\" != ${loader} ]]; then
        \${=_comps[\$service]}
      fi
    }
  "
  compdef "$loader" "$@"
}

# Google Cloud SDK completions (gcloud / gsutil / bq)
_zsh_lazy_compdef gcloud "$HOME/.gcloud/google-cloud-sdk/completion.zsh.inc" gcloud gsutil bq

# Bun completions
_zsh_lazy_compdef bun "$HOME/.bun/_bun" bun

# Vite+ wrapper & completions (vp / vpr)
if [[ -f "$HOME/.vite-plus/env" ]]; then
  if (( ! $+functions[vp] )); then
    vp() {
      unfunction vp 2>/dev/null
      source "$HOME/.vite-plus/env"
      vp "$@"
    }
  fi
  _zsh_lazy_compdef vp "$HOME/.vite-plus/env" vp vpr
fi

unfunction _zsh_lazy_compdef 2>/dev/null
