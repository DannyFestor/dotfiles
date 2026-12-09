#!/usr/bin/env bash
# vpn.sh — Tailscale + macOS VPN status pill with quick connect/disconnect popup.

export PATH="/opt/homebrew/bin:/usr/local/bin:$HOME/.local/share/mise/shims:$PATH"

CONFIG_DIR="${CONFIG_DIR:-${XDG_CONFIG_HOME:-$HOME/.config}/sketchybar}"
# shellcheck source=/dev/null
source "$CONFIG_DIR/colors.sh"

if [ "${SENDER:-}" = "mouse.exited.global" ]; then
  sketchybar --set vpn popup.drawing=off
  exit 0
fi

TS_BIN=""
if command -v tailscale >/dev/null 2>&1; then
  TS_BIN="tailscale"
elif [ -x "/Applications/Tailscale.app/Contents/MacOS/Tailscale" ]; then
  TS_BIN="/Applications/Tailscale.app/Contents/MacOS/Tailscale"
fi

TS_STATE="Unavailable"
TS_IP=""
TS_NET=""
if [ -n "$TS_BIN" ] && command -v jq >/dev/null 2>&1; then
  TS_JSON="$("$TS_BIN" status --json 2>/dev/null || true)"
  if [ -n "$TS_JSON" ]; then
    TS_STATE="$(printf '%s' "$TS_JSON" | jq -r '.BackendState // "Stopped"' 2>/dev/null || echo "Stopped")"
    TS_IP="$(printf '%s' "$TS_JSON" | jq -r '.Self.TailscaleIPs[0] // empty' 2>/dev/null || true)"
    TS_NET="$(printf '%s' "$TS_JSON" | jq -r '.CurrentTailnet.Name // empty' 2>/dev/null || true)"
  fi
fi

OTHER_VPN="$(scutil --nc list 2>/dev/null | awk -F'"' '/\(Connected\)/ {print $2; exit}' || true)"

if [ "${SENDER:-}" = "mouse.clicked" ]; then
  if [ "${1:-}" = "toggle_ts" ] && [ -n "$TS_BIN" ]; then
    if [ "$TS_STATE" = "Running" ]; then
      "$TS_BIN" down >/dev/null 2>&1 || true
      TS_STATE="Stopped"
    else
      "$TS_BIN" up >/dev/null 2>&1 || true
      TS_STATE="Running"
    fi
    sketchybar --set vpn popup.drawing=off
  else
    TS_LINE="Tailscale: $TS_STATE"
    [ -n "$TS_IP" ] && TS_LINE="Tailscale: $TS_STATE ($TS_IP)"
    if [ "$TS_STATE" = "Running" ]; then
      TOGGLE_LABEL="Disconnect Tailscale"
    else
      TOGGLE_LABEL="Connect Tailscale"
    fi
    sketchybar \
      --set vpn.tailscale label="$TS_LINE" \
      --set vpn.toggle label="$TOGGLE_LABEL" \
      --set vpn.other label="Other VPN: ${OTHER_VPN:-None}" \
      --set vpn popup.drawing=toggle
    exit 0
  fi
fi

if [ "$TS_STATE" = "Running" ]; then
  sketchybar --set vpn \
    icon="" \
    label="TS" \
    background.color="$GREEN" \
    icon.color="$PILL_FG" \
    label.color="$PILL_FG"
elif [ -n "$OTHER_VPN" ]; then
  sketchybar --set vpn \
    icon="" \
    label="VPN" \
    background.color="$GREEN" \
    icon.color="$PILL_FG" \
    label.color="$PILL_FG"
else
  sketchybar --set vpn \
    icon="" \
    label="VPN" \
    background.color="$SURFACE0" \
    icon.color="$SUBTEXT0" \
    label.color="$SUBTEXT0"
fi
