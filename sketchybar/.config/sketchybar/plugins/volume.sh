#!/usr/bin/env bash
# volume.sh — output volume indicator; clicking toggles mute.

CONFIG_DIR="${CONFIG_DIR:-${XDG_CONFIG_HOME:-$HOME/.config}/sketchybar}"
# shellcheck source=/dev/null
source "$CONFIG_DIR/colors.sh"

if [ "${SENDER:-}" = "mouse.clicked" ]; then
  osascript -e 'set volume output muted (not (output muted of (get volume settings)))' 2>/dev/null || true
fi

if [ "${SENDER:-}" = "volume_change" ] && [[ "${INFO:-}" =~ ^[0-9]+$ ]]; then
  VOLUME="$INFO"
  MUTED="$(osascript -e 'output muted of (get volume settings)' 2>/dev/null || echo false)"
else
  VOLUME="$(osascript -e 'output volume of (get volume settings)' 2>/dev/null || echo 0)"
  MUTED="$(osascript -e 'output muted of (get volume settings)' 2>/dev/null || echo false)"
fi

if ! [[ "$VOLUME" =~ ^[0-9]+$ ]]; then
  VOLUME=0
fi

if [ "$MUTED" = "true" ] || [ "$VOLUME" -eq 0 ]; then
  sketchybar --set "$NAME" \
    icon="" \
    label="Muted" \
    background.color="$SURFACE0" \
    icon.color="$SUBTEXT0" \
    label.color="$SUBTEXT0"
  exit 0
fi

if [ "$VOLUME" -ge 60 ]; then
  ICON=""
elif [ "$VOLUME" -ge 1 ]; then
  ICON=""
else
  ICON=""
fi

sketchybar --set "$NAME" \
  icon="$ICON" \
  label="${VOLUME}%" \
  background.color="$PEACH" \
  icon.color="$PILL_FG" \
  label.color="$PILL_FG"
