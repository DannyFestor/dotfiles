#!/usr/bin/env bash
# wifi.sh — Wi-Fi pill + network details popup.

CONFIG_DIR="${CONFIG_DIR:-${XDG_CONFIG_HOME:-$HOME/.config}/sketchybar}"
# shellcheck source=/dev/null
source "$CONFIG_DIR/colors.sh"

if [ "${SENDER:-}" = "mouse.exited.global" ]; then
  sketchybar --set wifi popup.drawing=off
  exit 0
fi

WIFI_DEV="$(networksetup -listallhardwareports 2>/dev/null | awk '/Wi-Fi|AirPort/{getline; print $2; exit}')"
WIFI_DEV="${WIFI_DEV:-en0}"
IP="$(ipconfig getifaddr "$WIFI_DEV" 2>/dev/null || true)"

SSID=""
if [ -n "$IP" ]; then
  SSID="$(ipconfig getsummary "$WIFI_DEV" 2>/dev/null | awk -F ' : ' '/^  SSID/{print $2; exit}' || true)"
  if [ -z "$SSID" ] || [ "$SSID" = "<redacted>" ]; then
    RAW_NET="$(networksetup -getairportnetwork "$WIFI_DEV" 2>/dev/null || true)"
    case "$RAW_NET" in
      *"Current Wi-Fi Network:"*) SSID="${RAW_NET#*Current Wi-Fi Network: }" ;;
    esac
  fi
fi

if [ "${SENDER:-}" = "mouse.clicked" ]; then
  if [ -z "$IP" ]; then
    sketchybar \
      --set wifi.ssid label="Status: Disconnected ($WIFI_DEV)" \
      --set wifi.ip label="IP:     —" \
      --set wifi popup.drawing=toggle
  else
    DISP_SSID="${SSID:-Connected}"
    [ "$DISP_SSID" = "<redacted>" ] && DISP_SSID="Connected (macOS private)"
    sketchybar \
      --set wifi.ssid label="SSID:   $DISP_SSID" \
      --set wifi.ip label="IP:     $IP ($WIFI_DEV)" \
      --set wifi popup.drawing=toggle
  fi
  exit 0
fi

if [ -z "$IP" ]; then
  sketchybar --set "$NAME" \
    icon="" \
    label="Off" \
    background.color="$SURFACE0" \
    icon.color="$SUBTEXT0" \
    label.color="$SUBTEXT0"
  exit 0
fi

if [ -z "$SSID" ] || [ "$SSID" = "<redacted>" ]; then
  LABEL="Wi-Fi"
else
  LABEL="$SSID"
fi

if [ "${#LABEL}" -gt 14 ]; then
  LABEL="${LABEL:0:13}…"
fi

sketchybar --set "$NAME" \
  icon="" \
  label="$LABEL" \
  background.color="$TEAL" \
  icon.color="$PILL_FG" \
  label.color="$PILL_FG"
