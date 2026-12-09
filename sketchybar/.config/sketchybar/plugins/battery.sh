#!/usr/bin/env bash
# battery.sh — battery pill (red warning <20%) + details popup.

CONFIG_DIR="${CONFIG_DIR:-${XDG_CONFIG_HOME:-$HOME/.config}/sketchybar}"
# shellcheck source=/dev/null
source "$CONFIG_DIR/colors.sh"

if [ "${SENDER:-}" = "mouse.exited.global" ]; then
  sketchybar --set battery popup.drawing=off
  exit 0
fi

BATT_INFO="$(pmset -g batt 2>/dev/null || true)"
PERCENTAGE="$(printf '%s\n' "$BATT_INFO" | grep -Eo '[0-9]+%' | head -n1 | tr -d '%')"
CHARGING="$(printf '%s\n' "$BATT_INFO" | grep -i 'AC Power' || true)"
REMAINING="$(printf '%s\n' "$BATT_INFO" | grep -Eo '[0-9]+:[0-9]+ remaining' | head -n1 || true)"

if [ "${SENDER:-}" = "mouse.clicked" ]; then
  if [ -n "$CHARGING" ]; then
    SRC="Power: AC Adapter"
  else
    SRC="Power: Battery"
  fi
  if [ -n "$REMAINING" ]; then
    TIME_STR="Time:  $REMAINING"
  elif printf '%s\n' "$BATT_INFO" | grep -qi 'charged'; then
    TIME_STR="Time:  Fully charged"
  else
    TIME_STR="Time:  Calculating…"
  fi
  sketchybar \
    --set battery.source label="$SRC" \
    --set battery.time label="$TIME_STR" \
    --set battery popup.drawing=toggle
  exit 0
fi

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
