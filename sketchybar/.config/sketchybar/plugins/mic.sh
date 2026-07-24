#!/bin/sh
# mic.sh — track macOS input volume and toggle mute on click.
# $1 = "toggle" → flip mute state and return.
# $NAME = sketchybar item name.
STATE_FILE="${TMPDIR:-/tmp}/skb-mic-state"

if [ "$1" = "toggle" ]; then
  CUR=$(osascript -e 'input volume of (get volume settings)' 2>/dev/null)
  if [ "$CUR" = "0" ]; then
    SAVED=$(cat "$STATE_FILE" 2>/dev/null)
    osascript -e "set volume input volume ${SAVED:-100}"
  else
    echo "$CUR" > "$STATE_FILE"
    osascript -e 'set volume input volume 0'
  fi
  exit 0
fi

# Render branch — runs on update_freq tick
VOL=$(osascript -e 'input volume of (get volume settings)' 2>/dev/null)
if [ "$VOL" = "0" ]; then
  sketchybar --set "$NAME" icon="MIC MUTE"
else
  sketchybar --set "$NAME" icon="MIC"
fi