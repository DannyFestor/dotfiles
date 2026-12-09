#!/usr/bin/env bash
# bluetooth.sh — display macOS Bluetooth power state.

export PATH="/opt/homebrew/bin:/usr/local/bin:$PATH"

CONFIG_DIR="${CONFIG_DIR:-${XDG_CONFIG_HOME:-$HOME/.config}/sketchybar}"
# shellcheck source=/dev/null
source "$CONFIG_DIR/colors.sh"

POWER="0"
if command -v blueutil >/dev/null 2>&1; then
  POWER="$(blueutil -p 2>/dev/null || echo 0)"
else
  POWER="$(defaults read /Library/Preferences/com.apple.Bluetooth ControllerPowerState 2>/dev/null || echo "")"
  if [ -z "$POWER" ]; then
    if system_profiler SPBluetoothDataType 2>/dev/null | grep -q "State: On"; then
      POWER="1"
    else
      POWER="0"
    fi
  fi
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
