#!/usr/bin/env bash
# mic.sh — microphone pill + one-click audio input switcher popup.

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
  if command -v SwitchAudioSource >/dev/null 2>&1; then
    SwitchAudioSource -c -t input 2>/dev/null || true
  elif command -v jq >/dev/null 2>&1; then
    system_profiler SPAudioDataType -json 2>/dev/null \
      | jq -r '.SPAudioDataType[0]._items[] | select(.coreaudio_default_audio_input_device == "spaudio_yes") | ._name' 2>/dev/null \
      | head -n1
  fi
}

populate_input_popup() {
  local current="$1"
  local args=()
  local idx=0

  if command -v SwitchAudioSource >/dev/null 2>&1; then
    while IFS= read -r dev; do
      [ -z "$dev" ] && continue
      [ "$idx" -ge 6 ] && break
      if [ "$dev" = "$current" ]; then
        args+=(
          --set "mic.dev$idx"
            drawing=on
            icon=""
            icon.color="$GREEN"
            label="$dev"
            label.color="$GREEN"
            click_script="$CONFIG_DIR/plugins/mic.sh select \"$dev\""
        )
      else
        args+=(
          --set "mic.dev$idx"
            drawing=on
            icon=""
            icon.color="$SUBTEXT0"
            label="$dev"
            label.color="$TEXT"
            click_script="$CONFIG_DIR/plugins/mic.sh select \"$dev\""
        )
      fi
      idx=$((idx + 1))
    done < <(SwitchAudioSource -a -t input 2>/dev/null)
  fi

  while [ "$idx" -lt 6 ]; do
    args+=(--set "mic.dev$idx" drawing=off)
    idx=$((idx + 1))
  done

  sketchybar "${args[@]}"
}

get_input_vol() {
  osascript -e 'input volume of (get volume settings)' 2>/dev/null || echo "missing value"
}

case "${1:-}" in
  select)
    shift
    TARGET="$*"
    if [ -n "$TARGET" ] && command -v SwitchAudioSource >/dev/null 2>&1; then
      SwitchAudioSource -t input -s "$TARGET" >/dev/null 2>&1 || true
    fi
    sketchybar --set mic popup.drawing=off
    ;;
  toggle_mute)
    VOL="$(get_input_vol)"
    if [[ "$VOL" =~ ^[0-9]+$ ]]; then
      if [ "$VOL" -eq 0 ]; then
        RESTORE=75
        if [ -f "$STATE_FILE" ]; then
          SAVED="$(tr -d '[:space:]' < "$STATE_FILE")"
          [[ "$SAVED" =~ ^[1-9][0-9]*$ ]] && RESTORE="$SAVED"
        fi
        osascript -e "set volume input volume $RESTORE" 2>/dev/null || true
      else
        printf '%s\n' "$VOL" > "$STATE_FILE"
        osascript -e 'set volume input volume 0' 2>/dev/null || true
      fi
    fi
    sketchybar --set mic popup.drawing=off
    ;;
  "")
    if [ "${SENDER:-}" = "mouse.clicked" ]; then
      if [ "${BUTTON:-}" = "right" ]; then
        VOL="$(get_input_vol)"
        if [[ "$VOL" =~ ^[0-9]+$ ]]; then
          if [ "$VOL" -eq 0 ]; then
            RESTORE=75
            if [ -f "$STATE_FILE" ]; then
              SAVED="$(tr -d '[:space:]' < "$STATE_FILE")"
              [[ "$SAVED" =~ ^[1-9][0-9]*$ ]] && RESTORE="$SAVED"
            fi
            osascript -e "set volume input volume $RESTORE" 2>/dev/null || true
          else
            printf '%s\n' "$VOL" > "$STATE_FILE"
            osascript -e 'set volume input volume 0' 2>/dev/null || true
          fi
        fi
      else
        DEV="$(get_input_device)"
        populate_input_popup "$DEV"
        sketchybar --set mic popup.drawing=toggle
        exit 0
      fi
    fi
    ;;
esac

VOL="$(get_input_vol)"

# Hardware audio interfaces report "missing value" for macOS input gain
if [ "$VOL" = "missing value" ] || ! [[ "$VOL" =~ ^[0-9]+$ ]]; then
  sketchybar \
    --set mic \
      icon="" \
      background.color="$PINK" \
      icon.color="$PILL_FG" \
    --set mic.toggle drawing=off
  exit 0
fi

if [ "$VOL" -eq 0 ]; then
  sketchybar \
    --set mic \
      icon="" \
      background.color="$RED" \
      icon.color="$PILL_FG" \
    --set mic.toggle drawing=on label="Unmute Mic" click_script="$CONFIG_DIR/plugins/mic.sh toggle_mute"
else
  sketchybar \
    --set mic \
      icon="" \
      background.color="$PINK" \
      icon.color="$PILL_FG" \
    --set mic.toggle drawing=on label="Mute Mic" click_script="$CONFIG_DIR/plugins/mic.sh toggle_mute"
fi
