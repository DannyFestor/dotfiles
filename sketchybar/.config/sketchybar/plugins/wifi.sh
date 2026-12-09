#!/usr/bin/env bash
# wifi.sh — display Wi-Fi connection status and SSID (when available).

CONFIG_DIR="${CONFIG_DIR:-${XDG_CONFIG_HOME:-$HOME/.config}/sketchybar}"
# shellcheck source=/dev/null
source "$CONFIG_DIR/colors.sh"

WIFI_DEV="$(networksetup -listallhardwareports 2>/dev/null | awk '/Wi-Fi|AirPort/{getline; print $2; exit}')"
WIFI_DEV="${WIFI_DEV:-en0}"

IP="$(ipconfig getifaddr "$WIFI_DEV" 2>/dev/null || true)"

if [ -z "$IP" ]; then
  sketchybar --set "$NAME" \
    icon="" \
    label="Off" \
    background.color="$SURFACE0" \
    icon.color="$SUBTEXT0" \
    label.color="$SUBTEXT0"
  exit 0
fi

SSID="$(ipconfig getsummary "$WIFI_DEV" 2>/dev/null | awk -F ' : ' '/^  SSID/{print $2; exit}' || true)"
if [ -z "$SSID" ] || [ "$SSID" = "<redacted>" ]; then
  RAW_NET="$(networksetup -getairportnetwork "$WIFI_DEV" 2>/dev/null || true)"
  case "$RAW_NET" in
    *"Current Wi-Fi Network:"*)
      SSID="${RAW_NET#*Current Wi-Fi Network: }"
      ;;
  esac
fi

if [ -z "$SSID" ] || [ "$SSID" = "<redacted>" ]; then
  LABEL="Wi-Fi"
else
  LABEL="$SSID"
fi

if [ "${#LABEL}" -gt 16 ]; then
  LABEL="${LABEL:0:15}…"
fi

sketchybar --set "$NAME" \
  icon="" \
  label="$LABEL" \
  background.color="$TEAL" \
  icon.color="$PILL_FG" \
  label.color="$PILL_FG"
