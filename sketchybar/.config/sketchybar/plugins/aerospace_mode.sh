#!/usr/bin/env bash
# aerospace_mode.sh — AeroSpace mode badge + clickable shortcut cheat-sheet popup.

export PATH="/opt/homebrew/bin:/usr/local/bin:$PATH"

CONFIG_DIR="${CONFIG_DIR:-${XDG_CONFIG_HOME:-$HOME/.config}/sketchybar}"
# shellcheck source=/dev/null
source "$CONFIG_DIR/colors.sh"

MODE_FILE="/tmp/sketchybar_aerospace_mode"

get_mode() {
  if [ -n "${MODE:-}" ]; then
    echo "$MODE"
  elif [ -f "$MODE_FILE" ]; then
    tr -d '[:space:]' < "$MODE_FILE"
  else
    echo "main"
  fi
}

render_mode() {
  local mode="$1"
  printf '%s\n' "$mode" > "$MODE_FILE"

  if [ "$mode" = "service" ]; then
    sketchybar \
      --set aerospace_mode \
        icon="" \
        label="SERVICE" \
        label.drawing=on \
        background.color="$RED" \
        icon.color="$PILL_FG" \
        label.color="$PILL_FG" \
        popup.drawing=on \
      --set aerospace_mode.toggle \
        icon="" \
        label="Exit Service Mode  (Esc)" \
        icon.color="$RED" \
        label.color="$RED"
  else
    sketchybar \
      --set aerospace_mode \
        icon="" \
        label="" \
        label.drawing=off \
        background.color="$SURFACE0" \
        icon.color="$SUBTEXT0" \
        popup.drawing=off \
      --set aerospace_mode.toggle \
        icon="" \
        label="Enter Service Mode  (Opt+Shift+S)" \
        icon.color="$MAUVE" \
        label.color="$MAUVE"
  fi
}

if [ "${1:-}" = "toggle_mode" ]; then
  CUR="$(get_mode)"
  if [ "$CUR" = "service" ]; then
    aerospace mode main 2>/dev/null || true
    render_mode "main"
  else
    aerospace mode service 2>/dev/null || true
    render_mode "service"
  fi
  exit 0
fi

case "${SENDER:-}" in
  aerospace_mode_change)
    render_mode "$(get_mode)"
    ;;
  mouse.clicked)
    if [ "${BUTTON:-}" = "right" ]; then
      CUR="$(get_mode)"
      if [ "$CUR" = "service" ]; then
        aerospace mode main 2>/dev/null || true
        render_mode "main"
      else
        aerospace mode service 2>/dev/null || true
        render_mode "service"
      fi
    else
      sketchybar --set aerospace_mode popup.drawing=toggle
    fi
    ;;
  mouse.exited.global)
    # Keep popup open while actively in service mode; auto-close in main mode
    if [ "$(get_mode)" != "service" ]; then
      sketchybar --set aerospace_mode popup.drawing=off
    fi
    ;;
  *)
    render_mode "$(get_mode)"
    ;;
esac
