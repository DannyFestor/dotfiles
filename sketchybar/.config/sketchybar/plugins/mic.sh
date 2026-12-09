#!/usr/bin/env bash
# mic.sh — microphone mute toggle and level indicator.

CONFIG_DIR="${CONFIG_DIR:-${XDG_CONFIG_HOME:-$HOME/.config}/sketchybar}"
# shellcheck source=/dev/null
source "$CONFIG_DIR/colors.sh"

STATE_FILE="/tmp/sketchybar_mic_prev_vol"

get_input_vol() {
  osascript -e 'input volume of (get volume settings)' 2>/dev/null || echo "missing value"
}

VOL="$(get_input_vol)"

# Handle Macs with no active input device
if [ "$VOL" = "missing value" ] || ! [[ "$VOL" =~ ^[0-9]+$ ]]; then
  sketchybar --set "$NAME" \
    icon="" \
    label="N/A" \
    background.color="$SURFACE0" \
    icon.color="$SUBTEXT0" \
    label.color="$SUBTEXT0"
  exit 0
fi

if [ "${SENDER:-}" = "mouse.clicked" ]; then
  if [ "$VOL" -eq 0 ]; then
    RESTORE=75
    if [ -f "$STATE_FILE" ]; then
      SAVED="$(tr -d '[:space:]' < "$STATE_FILE")"
      if [[ "$SAVED" =~ ^[1-9][0-9]*$ ]]; then
        RESTORE="$SAVED"
      fi
    fi
    osascript -e "set volume input volume $RESTORE" 2>/dev/null || true
    VOL="$RESTORE"
  else
    printf '%s\n' "$VOL" > "$STATE_FILE"
    osascript -e 'set volume input volume 0' 2>/dev/null || true
    VOL=0
  fi
fi

if [ "$VOL" -eq 0 ]; then
  sketchybar --set "$NAME" \
    icon="" \
    label="Muted" \
    background.color="$RED" \
    icon.color="$PILL_FG" \
    label.color="$PILL_FG"
else
  sketchybar --set "$NAME" \
    icon="" \
    label="${VOL}%" \
    background.color="$SURFACE0" \
    icon.color="$TEXT" \
    label.color="$TEXT"
fi
