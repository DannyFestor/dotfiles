# Zsh shell functions

# zoxide wrapper (aliased to `cd` in aliases.zsh)
if (( $+commands[zoxide] )); then
  zd() {
    if (( $# == 0 )); then
      builtin cd ~ || return
    elif [[ -d $1 ]]; then
      builtin cd "$1" || return
    else
      if ! z "$@"; then
        echo "Error: Directory not found"
        return 1
      fi

      print "\U000F17A9 "
      pwd
    fi
  }
fi

# Manually invalidate Zsh init caches and completion dump
zsh-clear-cache() {
  local cache_dir="${XDG_CACHE_HOME:-$HOME/.cache}/zsh"
  rm -rf "$cache_dir" "${ZDOTDIR:-$HOME}"/.zcompdump*(N)
  print "Cleared Zsh cache ($cache_dir and .zcompdump*). Restart your shell to rebuild."
}

# OS- and ownership-aware tool updater (aliased to `update-tooling` in aliases.zsh)
up-all() {
  local start_all=$EPOCHSECONDS
  local has_omarchy=0
  (( $+commands[omarchy] )) && has_omarchy=1

  # Each entry is 4 elements: mode, bin, display name, command
  # Modes:
  #   system - OS/runtime manager step (handled explicitly)
  #   skip   - Always skip with reason in `cmd`
  #   self   - Self-updating binary (skip if missing or owned by mise /usr /opt/homebrew)
  #   global - Global package manager update (skip if missing or Omarchy lazy wrapper)
  local -a steps=()

  if (( has_omarchy )); then
    steps+=(
      "system" "omarchy" "Omarchy" "omarchy update"
      "skip"   "mise"    "Mise"    "managed by omarchy"
    )
  else
    if [[ "$OSTYPE" == darwin* ]]; then
      steps+=("system" "brew" "Homebrew" "brew update && brew upgrade --yes")
    fi
    steps+=("global" "mise" "Mise" "mise up --yes")
  fi

  steps+=(
    "self"   "vp"        "Vite+"              "vp upgrade"
    "self"   "composer"  "Composer"           "composer self-update --no-interaction"
    "self"   "mago"      "Mago"               "mago self-update --no-confirm"
    "self"   "rustup"    "Rustup"             "rustup upgrade"
    "self"   "bun"       "Bun"                "bun upgrade"
    "self"   "flutter"   "Flutter"            "flutter upgrade"
    "global" "composer"  "Composer (global)"  "composer global update --no-interaction"
    "global" "pnpm"      "pnpm (global)"      "pnpm -g update --latest"
    "global" "npm"       "npm (global)"       "npm -g update"
    "self"   "claude"    "Claude"             "claude upgrade"
    "self"   "opencode2" "Opencode2"          "opencode2 update"
    "self"   "pi"        "Pi"                 "pi update"
    "self"   "agy"       "Google Antigravity" "agy update"
    "self"   "agent"     "Cursor CLI"         "agent update"
    "self"   "copilot"   "Copilot"            "copilot update"
    "self"   "codex"     "GPT Codex"          "curl -fsSL https://chatgpt.com/codex/install.sh | sh"
    "global" "npx"       "Agent Skills"       "npx --yes skills update --global"
  )

  local i mode bin name cmd bin_path skip_reason start rc
  local total=$(( ${#steps[@]} / 4 ))
  local step_num=0

  for (( i = 1; i <= ${#steps[@]}; i += 4 )); do
    mode="${steps[i]}"
    bin="${steps[i+1]}"
    name="${steps[i+2]}"
    cmd="${steps[i+3]}"
    (( step_num++ ))
    skip_reason=""

    case "$mode" in
      skip)
        skip_reason="$cmd"
        ;;
      system)
        bin_path="$(whence -p "$bin" 2>/dev/null)"
        [[ -z "$bin_path" ]] && skip_reason="not installed"
        ;;
      self)
        bin_path="$(whence -p "$bin" 2>/dev/null)"
        if [[ -z "$bin_path" ]]; then
          skip_reason="not installed"
        else
          case "$bin_path" in
            */mise/command-wrappers/*) skip_reason="uninstalled Omarchy lazy wrapper" ;;
            */mise/*)                  skip_reason="managed by mise" ;;
            /usr/*)                    skip_reason="managed by system package manager" ;;
            /opt/homebrew/*)           skip_reason="managed by Homebrew" ;;
          esac
        fi
        ;;
      global)
        bin_path="$(whence -p "$bin" 2>/dev/null)"
        if [[ -z "$bin_path" ]]; then
          skip_reason="not installed"
        else
          case "$bin_path" in
            */mise/command-wrappers/*) skip_reason="uninstalled Omarchy lazy wrapper" ;;
          esac
        fi
        ;;
    esac

    if [[ -n "$skip_reason" ]]; then
      printf "\033[2m[%d/%d] ⊘ %s (skipped: %s)\033[0m\n" "$step_num" "$total" "$name" "$skip_reason"
      continue
    fi

    printf "\n\033[1;36m[%d/%d] %s\033[0m\n" "$step_num" "$total" "$name"
    start=$EPOCHSECONDS
    if eval "$cmd"; then
      printf "\033[1;32m✓ %s (%ds)\033[0m\n" "$name" "$(( EPOCHSECONDS - start ))"
    else
      rc=$?
      printf "\033[1;31m✗ %s failed (exit %d, %ds)\033[0m\n" "$name" "$rc" "$(( EPOCHSECONDS - start ))"
    fi
  done

  printf "\n========================\n\033[1;32m✓ %s (%ds)\033[0m\n" "Updated everything in" "$(( EPOCHSECONDS - start_all ))"
}
