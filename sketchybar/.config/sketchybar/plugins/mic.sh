#!/usr/bin/env bash
# mic.sh — microphone pill + input device popup (handles USB audio interfaces).

export PATH="/opt/homebrew/bin:/usr/local/bin:$HOME/.local/share/mise/shims:$PATH"

CONFIG_DIR="${CONFIG_DIR:-${XDG_CONFIG_HOME:-$HOME/.config}/sketchybar}"
# shellcheck source=/dev/null
source "$CONFIG_DIR/colors.sh"

STATE_FILE="/tmp/sketchybar_mic_prev_vol"

if [ "${SENDER:-}" = "mouse.exited.global" ]; then
  sketchybar --set mic popup.drawing=off
  exit 0
fi

get_input_device() {
  if command -v jq >/dev/null 2>&1; then
    system_profiler SPAudioDataType -json 2>/dev/null \
      | jq -r '.SPAudioDataType[0]._items[] | select(.coreaudio_default_audio_input_device == "spaudio_yes") | ._name' 2>/dev/null \
      | head -n1
  fi
}

get_input_vol() {
  osascript -e 'input volume of (get volume settings)' 2>/dev/null || echo "missing value"
}

VOL="$(get_input_vol)"

if [ "${SENDER:-}" = "mouse.clicked" ]; then
  if [ "${1:-}" = "toggle_mute" ] && [[ "$VOL" =~ ^[0-9]+$ ]]; then
    if [ "$VOL" -eq 0 ]; then
      RESTORE=75
      if [ -f "$STATE_FILE" ]; then
        SAVED="$(tr -d '[:space:]' < "$STATE_FILE")"
        [[ "$SAVED" =~ ^[1-9][0-9]*$ ]] && RESTORE="$SAVED"
      fi
      osascript -e "set volume input volume $RESTORE" 2>/dev/null || true
      VOL="$RESTORE"
    else
      printf '%s\n' "$VOL" > "$STATE_FILE"
      osascript -e 'set volume input volume 0' 2>/dev/null || true
      VOL=0
    fi
    sketchybar --set mic popup.drawing=off
  else
    DEV="$(get_input_device)"
    [ -z "$DEV" ] && DEV="Unknown Input"
    sketchybar \
      --set mic.device label="Input: $DEV" \
      --set mic popup.drawing=toggle
    exit 0
  fi
fi

# Hardware audio interfaces report "missing value" for macOS input gain
if [ "$VOL" = "missing value" ] || ! [[ "$VOL" =~ ^[0-9]+$ ]]; then
  DEV="$(get_input_device)"
  sketchybar \
    --set mic \
      icon="" \
      label="Ext" \
      background.color="$PINK" \
      icon.color="$PILL_FG" \
      label.color="$PILL_FG" \
    --set mic.device label="Input: ${DEV:-External Interface}" \
    --set mic.toggle label="Hardware gain (controlled on device)" click_script=""
  exit 0
fi

if [ "$VOL" -eq 0 ]; then
  sketchybar \
    --set mic \
      icon="" \
      label="Muted" \
      background.color="$RED" \
      icon.color="$PILL_FG" \
      label.color="$PILL_FG" \
    --set mic.toggle label="Unmute Mic" click_script="$CONFIG_DIR/plugins/mic.sh toggle_mute"
else
  sketchybar \
    --set mic \
      icon="" \
      label="${VOL}%" \
      background.color="$PINK" \
      icon.color="$PILL_FG" \
      label.color="$PILL_FG" \
    --set mic.toggle label="Mute Mic" click_script="$CONFIG_DIR/plugins/mic.sh toggle_mute"
fi
