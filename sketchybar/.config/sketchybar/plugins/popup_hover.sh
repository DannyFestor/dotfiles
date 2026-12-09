#!/bin/sh
# popup_hover.sh — ultra-lightweight hover highlight (zero file I/O, zero forks).
# Usage: popup_hover.sh <highlight_color>

case "${SENDER:-}" in
  mouse.entered)
    exec sketchybar --set "$NAME" \
      background.drawing=on \
      background.color="${1:-0xff363a4f}" \
      background.corner_radius=5
    ;;
  mouse.exited)
    exec sketchybar --set "$NAME" background.drawing=off
    ;;
esac
