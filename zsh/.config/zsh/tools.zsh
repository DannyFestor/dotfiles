# Cross-platform tool integrations, init caching, and lazy completions

# PNPM
export PNPM_HOME="${XDG_DATA_HOME:-$HOME/.local/share}/pnpm"
[[ -d "$PNPM_HOME" ]] && path=("$PNPM_HOME" $path)

# Mise (runtime version manager — init script cached; hooks activate on first prompt/cd)
export MISE_GO_SET_GOBIN=false
_zsh_mise_init() {
  local mise_bin="$1"
  env -u MISE_SHELL -u __MISE_DIFF -u __MISE_SESSION -u __MISE_ORIG_PATH "$mise_bin" activate zsh \
    | sed '/^_mise_hook$/d'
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

# Google Cloud SDK completions (gcloud / gsutil / bq)
if [[ -f "$HOME/.gcloud/google-cloud-sdk/completion.zsh.inc" ]]; then
  _lazy_load_gcloud_completion() {
    unfunction _lazy_load_gcloud_completion 2>/dev/null
    source "$HOME/.gcloud/google-cloud-sdk/completion.zsh.inc"
    if (( $+_comps[$service] )); then
      ${=_comps[$service]}
    fi
  }
  compdef _lazy_load_gcloud_completion gcloud gsutil bq
fi

# Bun completions
if [[ -s "$HOME/.bun/_bun" ]]; then
  _lazy_load_bun_completion() {
    unfunction _lazy_load_bun_completion 2>/dev/null
    source "$HOME/.bun/_bun"
    if (( $+_comps[bun] )); then
      ${=_comps[bun]}
    fi
  }
  compdef _lazy_load_bun_completion bun
fi

# Vite+ wrapper & completions (vp / vpr)
if [[ -f "$HOME/.vite-plus/env" ]]; then
  if (( ! $+functions[vp] )); then
    vp() {
      unfunction vp 2>/dev/null
      source "$HOME/.vite-plus/env"
      vp "$@"
    }
  fi
  _lazy_load_vp_completion() {
    unfunction _lazy_load_vp_completion 2>/dev/null
    source "$HOME/.vite-plus/env"
    if (( $+_comps[$service] )); then
      ${=_comps[$service]}
    fi
  }
  compdef _lazy_load_vp_completion vp vpr
fi
