#!/usr/bin/env bash
# aerospace_workspaces.sh — single batched update for all AeroSpace workspaces 1..9.
# Replaces per-item scripts to avoid process-queue lag on fast workspace switches.

export PATH="/opt/homebrew/bin:/usr/local/bin:$PATH"

CONFIG_DIR="${CONFIG_DIR:-${XDG_CONFIG_HOME:-$HOME/.config}/sketchybar}"
# shellcheck source=/dev/null
source "$CONFIG_DIR/colors.sh"
# shellcheck source=/dev/null
source "$CONFIG_DIR/plugins/icon_map.sh"

if ! command -v aerospace >/dev/null 2>&1; then
  exit 0
fi

# Always read live focused workspace so queued events never render stale state
FOCUSED="$(aerospace list-workspaces --focused 2>/dev/null || true)"
[ -z "$FOCUSED" ] && FOCUSED="${FOCUSED_WORKSPACE:-}"

# Single IPC call for every window across all workspaces
WINDOWS_RAW="$(aerospace list-windows --all --format '%{workspace}|%{app-name}' 2>/dev/null || true)"

# Build space-separated deduplicated icon strips per workspace (1..9)
# Using bash 3.2-compatible indexed arrays (macOS /bin/bash is 3.2)
WS_ICONS=("" "" "" "" "" "" "" "" "" "")
WS_HAS_WIN=(0 0 0 0 0 0 0 0 0 0)

while IFS='|' read -r ws app; do
  case "$ws" in
    [1-9])
      WS_HAS_WIN[$ws]=1
      resolve_app_icon "$app"
      current="${WS_ICONS[$ws]}"
      case " $current " in
        *" $APP_ICON "*) ;; # already included
        *)
          if [ -z "$current" ]; then
            WS_ICONS[$ws]="$APP_ICON"
          else
            WS_ICONS[$ws]="$current $APP_ICON"
          fi
          ;;
      esac
      ;;
  esac
done <<< "$WINDOWS_RAW"

ARGS=()
for sid in 1 2 3 4 5 6 7 8 9; do
  icons="${WS_ICONS[$sid]}"
  has_win="${WS_HAS_WIN[$sid]}"

  if [ "$sid" = "$FOCUSED" ]; then
    if [ -n "$icons" ]; then
      ARGS+=(
        --set "aerospace.$sid"
          drawing=on
          background.color="$MAUVE"
          icon.color="$PILL_FG"
          label="$icons"
          label.color="$PILL_FG"
          label.drawing=on
      )
    else
      ARGS+=(
        --set "aerospace.$sid"
          drawing=on
          background.color="$MAUVE"
          icon.color="$PILL_FG"
          label=""
          label.drawing=off
      )
    fi
  elif [ "$has_win" -eq 1 ]; then
    ARGS+=(
      --set "aerospace.$sid"
        drawing=on
        background.color="$SURFACE0"
        icon.color="$SUBTEXT0"
        label="$icons"
        label.color="$TEXT"
        label.drawing=on
    )
  else
    ARGS+=(--set "aerospace.$sid" drawing=off)
  fi
done

sketchybar "${ARGS[@]}"
