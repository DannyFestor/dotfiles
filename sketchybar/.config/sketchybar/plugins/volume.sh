#!/usr/bin/env bash
# volume.sh — output volume pill + audio device popup (handles USB audio interfaces).

export PATH="/opt/homebrew/bin:/usr/local/bin:$HOME/.local/share/mise/shims:$PATH"

CONFIG_DIR="${CONFIG_DIR:-${XDG_CONFIG_HOME:-$HOME/.config}/sketchybar}"
# shellcheck source=/dev/null
source "$CONFIG_DIR/colors.sh"

if [ "${SENDER:-}" = "mouse.exited.global" ]; then
  sketchybar --set volume popup.drawing=off
  exit 0
fi

get_output_device() {
  if command -v jq >/dev/null 2>&1; then
    system_profiler SPAudioDataType -json 2>/dev/null \
      | jq -r '.SPAudioDataType[0]._items[] | select(.coreaudio_default_audio_output_device == "spaudio_yes") | ._name' 2>/dev/null \
      | head -n1
  fi
}

if [ "${SENDER:-}" = "mouse.clicked" ]; then
  if [ "${1:-}" = "toggle_mute" ]; then
    osascript -e 'set volume output muted (not (output muted of (get volume settings)))' 2>/dev/null || true
    sketchybar --set volume popup.drawing=off
  else
    DEV="$(get_output_device)"
    [ -z "$DEV" ] && DEV="Unknown Output"
    sketchybar \
      --set volume.device label="Output: $DEV" \
      --set volume popup.drawing=toggle
    exit 0
  fi
fi

if [ "${SENDER:-}" = "volume_change" ] && [[ "${INFO:-}" =~ ^[0-9]+$ ]]; then
  VOLUME="$INFO"
else
  VOLUME="$(osascript -e 'output volume of (get volume settings)' 2>/dev/null || echo "missing value")"
fi
MUTED="$(osascript -e 'output muted of (get volume settings)' 2>/dev/null || echo "missing value")"

# Hardware audio interfaces (e.g. USB DAC/mixer) report "missing value"
if [ "$VOLUME" = "missing value" ] || ! [[ "$VOLUME" =~ ^[0-9]+$ ]]; then
  DEV="$(get_output_device)"
  SHORT="Ext"
  if [ -n "$DEV" ]; then
    # Use last token if short (e.g. "Yamaha AG03MK2" -> "AG03MK2"), else truncate
    LAST="${DEV##* }"
    if [ "${#LAST}" -le 10 ]; then
      SHORT="$LAST"
    else
      SHORT="${DEV:0:9}…"
    fi
  fi
  sketchybar \
    --set volume \
      icon="" \
      label="$SHORT" \
      background.color="$PEACH" \
      icon.color="$PILL_FG" \
      label.color="$PILL_FG" \
    --set volume.device label="Output: ${DEV:-External Interface}" \
    --set volume.mute label="Hardware volume (controlled on device)" click_script=""
  exit 0
fi

if [ "$MUTED" = "true" ] || [ "$VOLUME" -eq 0 ]; then
  sketchybar \
    --set volume \
      icon="" \
      label="Muted" \
      background.color="$SURFACE0" \
      icon.color="$SUBTEXT0" \
      label.color="$SUBTEXT0" \
    --set volume.mute label="Unmute Output" click_script="$CONFIG_DIR/plugins/volume.sh toggle_mute"
  exit 0
fi

if [ "$VOLUME" -ge 60 ]; then
  ICON=""
else
  ICON=""
fi

sketchybar \
  --set volume \
    icon="$ICON" \
    label="${VOLUME}%" \
    background.color="$PEACH" \
    icon.color="$PILL_FG" \
    label.color="$PILL_FG" \
  --set volume.mute label="Mute Output" click_script="$CONFIG_DIR/plugins/volume.sh toggle_mute"
