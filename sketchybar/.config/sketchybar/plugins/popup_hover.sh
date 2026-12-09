#!/usr/bin/env bash
# popup_hover.sh — highlight clickable popup rows on hover.

CONFIG_DIR="${CONFIG_DIR:-${XDG_CONFIG_HOME:-$HOME/.config}/sketchybar}"
# shellcheck source=/dev/null
source "$CONFIG_DIR/colors.sh"

case "${SENDER:-}" in
  mouse.entered)
    sketchybar --set "$NAME" \
      background.drawing=on \
      background.color="$SURFACE0" \
      background.corner_radius=5
    ;;
  mouse.exited)
    sketchybar --set "$NAME" background.drawing=off
    ;;
esac
