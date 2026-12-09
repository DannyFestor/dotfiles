#!/usr/bin/env bash
# bluetooth.sh — Bluetooth power state pill + connected devices popup.

export PATH="/opt/homebrew/bin:/usr/local/bin:$HOME/.local/share/mise/shims:$PATH"

CONFIG_DIR="${CONFIG_DIR:-${XDG_CONFIG_HOME:-$HOME/.config}/sketchybar}"
# shellcheck source=/dev/null
source "$CONFIG_DIR/colors.sh"

if [ "${SENDER:-}" = "mouse.exited.global" ]; then
  sketchybar --set bluetooth popup.drawing=off
  exit 0
fi

get_bt_power() {
  if command -v blueutil >/dev/null 2>&1; then
    blueutil -p 2>/dev/null || echo 0
  else
    local p
    p="$(defaults read /Library/Preferences/com.apple.Bluetooth ControllerPowerState 2>/dev/null || true)"
    if [ -n "$p" ]; then
      echo "$p"
    elif system_profiler SPBluetoothDataType 2>/dev/null | grep -q "State: On"; then
      echo 1
    else
      echo 0
    fi
  fi
}

POWER="$(get_bt_power)"

if [ "${SENDER:-}" = "mouse.clicked" ]; then
  if [ "$POWER" = "1" ]; then
    CONNECTED=""
    if command -v jq >/dev/null 2>&1; then
      CONNECTED="$(system_profiler SPBluetoothDataType -json 2>/dev/null \
        | jq -r '[.SPBluetoothDataType[0].device_connected[]? | keys[]] | join(", ")' 2>/dev/null || true)"
    fi
    [ -z "$CONNECTED" ] && CONNECTED="None"
    sketchybar \
      --set bluetooth.state label="Bluetooth: On" \
      --set bluetooth.devices label="Connected: $CONNECTED" \
      --set bluetooth popup.drawing=toggle
  else
    sketchybar \
      --set bluetooth.state label="Bluetooth: Off" \
      --set bluetooth.devices label="Connected: —" \
      --set bluetooth popup.drawing=toggle
  fi
  exit 0
fi

if [ "$POWER" = "1" ]; then
  sketchybar --set "$NAME" \
    icon="" \
    label="On" \
    background.color="$SAPPHIRE" \
    icon.color="$PILL_FG" \
    label.color="$PILL_FG"
else
  sketchybar --set "$NAME" \
    icon="" \
    label="Off" \
    background.color="$SURFACE0" \
    icon.color="$SUBTEXT0" \
    label.color="$SUBTEXT0"
fi
