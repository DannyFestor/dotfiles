#!/usr/bin/env bash
# battery.sh — battery percentage & charging icon with red low-battery warning (<20%).

CONFIG_DIR="${CONFIG_DIR:-${XDG_CONFIG_HOME:-$HOME/.config}/sketchybar}"
# shellcheck source=/dev/null
source "$CONFIG_DIR/colors.sh"

BATT_INFO="$(pmset -g batt 2>/dev/null || true)"
PERCENTAGE="$(printf '%s\n' "$BATT_INFO" | grep -Eo '[0-9]+%' | head -n1 | tr -d '%')"
CHARGING="$(printf '%s\n' "$BATT_INFO" | grep -i 'AC Power' || true)"

if [ -z "$PERCENTAGE" ]; then
  sketchybar --set "$NAME" drawing=off
  exit 0
fi

case "$PERCENTAGE" in
  9[0-9]|100) ICON="" ;;
  [6-8][0-9]) ICON="" ;;
  [3-5][0-9]) ICON="" ;;
  [1-2][0-9]) ICON="" ;;
  *)          ICON="" ;;
esac

BG="$SURFACE0"
FG="$TEXT"

if [ -n "$CHARGING" ]; then
  ICON=""
  BG="$GREEN"
  FG="$PILL_FG"
elif [ "$PERCENTAGE" -lt 20 ]; then
  BG="$RED"
  FG="$PILL_FG"
fi

sketchybar --set "$NAME" \
  drawing=on \
  icon="$ICON" \
  label="${PERCENTAGE}%" \
  background.color="$BG" \
  icon.color="$FG" \
  label.color="$FG"
