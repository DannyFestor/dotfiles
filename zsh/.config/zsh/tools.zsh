# Cross-platform tool integrations, init caching, and lazy completions

# PNPM
export PNPM_HOME="${XDG_DATA_HOME:-$HOME/.local/share}/pnpm"
[[ -d "$PNPM_HOME/bin" ]] && path=("$PNPM_HOME/bin" $path)

# Mise (runtime version manager — static activate script cached; _mise_hook runs dynamically)
# mise bakes its own PATH into the script, so it runs with a placeholder PATH that becomes the live "$PATH".
export MISE_GO_SET_GOBIN=false
_zsh_mise_init() {
  local placeholder="${1:h}:/__zsh_live:path__"
  local live_path=\''"$PATH"'
  local script
  script="$(env -u MISE_SHELL -u __MISE_DIFF -u __MISE_SESSION -u __MISE_ORIG_PATH PATH="$placeholder" "$1" activate zsh)" || return 1
  script="${script//"$placeholder'"/$live_path}"
  [[ "$script" != *"$placeholder"* ]] || return 1
  print -r -- "$script"
}
if (( $+commands[mise] )); then
  _zsh_cached_eval mise "$commands[mise]" _zsh_mise_init "$commands[mise]"
elif [[ -x "$HOME/.local/bin/mise" ]]; then
  _zsh_cached_eval mise "$HOME/.local/bin/mise" _zsh_mise_init "$HOME/.local/bin/mise"
fi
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
