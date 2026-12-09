#!/usr/bin/env bash
# volume.sh — output volume pill + one-click audio output switcher popup.

export PATH="/opt/homebrew/bin:/usr/local/bin:$HOME/.local/share/mise/shims:$PATH"

CONFIG_DIR="${CONFIG_DIR:-${XDG_CONFIG_HOME:-$HOME/.config}/sketchybar}"
# shellcheck source=/dev/null
source "$CONFIG_DIR/colors.sh"

if [ "${SENDER:-}" = "mouse.exited.global" ]; then
  sketchybar --set volume popup.drawing=off
  exit 0
fi

get_output_device() {
  if command -v SwitchAudioSource >/dev/null 2>&1; then
    SwitchAudioSource -c -t output 2>/dev/null || true
  elif command -v jq >/dev/null 2>&1; then
    system_profiler SPAudioDataType -json 2>/dev/null \
      | jq -r '.SPAudioDataType[0]._items[] | select(.coreaudio_default_audio_output_device == "spaudio_yes") | ._name' 2>/dev/null \
      | head -n1
  fi
}

populate_device_popup() {
  local current="$1"
  local args=()
  local idx=0

  if command -v SwitchAudioSource >/dev/null 2>&1; then
    while IFS= read -r dev; do
      [ -z "$dev" ] && continue
      [ "$idx" -ge 6 ] && break
      if [ "$dev" = "$current" ]; then
        args+=(
          --set "volume.dev$idx"
            drawing=on
            icon=""
            icon.color="$GREEN"
            label="$dev"
            label.color="$GREEN"
            click_script="$CONFIG_DIR/plugins/volume.sh select \"$dev\""
        )
      else
        args+=(
          --set "volume.dev$idx"
            drawing=on
            icon=""
            icon.color="$SUBTEXT0"
            label="$dev"
            label.color="$TEXT"
            click_script="$CONFIG_DIR/plugins/volume.sh select \"$dev\""
        )
      fi
      idx=$((idx + 1))
    done < <(SwitchAudioSource -a -t output 2>/dev/null)
  fi

  while [ "$idx" -lt 6 ]; do
    args+=(--set "volume.dev$idx" drawing=off)
    idx=$((idx + 1))
  done

  sketchybar "${args[@]}"
}

if [ "${SENDER:-}" = "mouse.clicked" ]; then
  case "${1:-}" in
    select)
      shift
      TARGET="$*"
      if [ -n "$TARGET" ] && command -v SwitchAudioSource >/dev/null 2>&1; then
        SwitchAudioSource -t output -s "$TARGET" >/dev/null 2>&1 || true
      fi
      sketchybar --set volume popup.drawing=off
      ;;
    toggle_mute)
      osascript -e 'set volume output muted (not (output muted of (get volume settings)))' 2>/dev/null || true
      sketchybar --set volume popup.drawing=off
      ;;
    *)
      DEV="$(get_output_device)"
      populate_device_popup "$DEV"
      sketchybar --set volume popup.drawing=toggle
      exit 0
      ;;
  esac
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
    --set volume.mute drawing=off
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
    --set volume.mute drawing=on label="Unmute Output" click_script="$CONFIG_DIR/plugins/volume.sh toggle_mute"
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
  --set volume.mute drawing=on label="Mute Output" click_script="$CONFIG_DIR/plugins/volume.sh toggle_mute"
