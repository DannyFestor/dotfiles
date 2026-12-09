#!/usr/bin/env bash
# badges.sh — macOS Dock unread notification badges (LINE, Mail, Messages, Slack, Discord, etc.).
# Only shown when at least one watched app has an unread badge; clicking opens a popup to jump to each app.

CONFIG_DIR="${CONFIG_DIR:-${XDG_CONFIG_HOME:-$HOME/.config}/sketchybar}"
# shellcheck source=/dev/null
source "$CONFIG_DIR/colors.sh"
# shellcheck source=/dev/null
source "$CONFIG_DIR/plugins/icon_map.sh"

if [ "${SENDER:-}" = "mouse.exited.global" ]; then
  sketchybar --set badges popup.drawing=off
  exit 0
fi

if [ "${SENDER:-}" = "mouse.clicked" ]; then
  sketchybar --set badges popup.drawing=toggle
  exit 0
fi

WATCHED_APPS=(
  "LINE"
  "Messages"
  "Mail"
  "Slack"
  "Discord"
  "WhatsApp"
  "Telegram"
  "Spark"
  "Signal"
)

ARGS=()
SUMMARY=""
IDX=0

for app in "${WATCHED_APPS[@]}"; do
  RAW="$(lsappinfo info -only StatusLabel "$app" 2>/dev/null || true)"
  BADGE="$(printf '%s\n' "$RAW" | sed -n 's/.*"label"="\([^"]*\)".*/\1/p' | head -n1)"

  if [ -n "$BADGE" ] && [ "$BADGE" != "0" ]; then
    ICON="$(app_icon "$app")"
    if [ -z "$SUMMARY" ]; then
      SUMMARY="$ICON $BADGE"
    else
      SUMMARY="$SUMMARY  $ICON $BADGE"
    fi

    if [ "$IDX" -lt 5 ]; then
      ARGS+=(
        --set "badges.item$IDX"
          drawing=on
          icon="$ICON"
          label="$app ($BADGE)"
          click_script="open -a \"$app\"; sketchybar --set badges popup.drawing=off"
      )
      IDX=$((IDX + 1))
    fi
  fi
done

while [ "$IDX" -lt 5 ]; do
  ARGS+=(--set "badges.item$IDX" drawing=off)
  IDX=$((IDX + 1))
done

if [ -n "$SUMMARY" ]; then
  ARGS+=(
    --set badges
      drawing=on
      icon.drawing=off
      label="$SUMMARY"
      background.color="$RED"
      label.color="$PILL_FG"
  )
else
  ARGS+=(--set badges drawing=off popup.drawing=off)
fi

sketchybar "${ARGS[@]}"
