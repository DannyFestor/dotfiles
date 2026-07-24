#!/bin/sh
# media.sh — read $INFO from media_change event, set icon + label
# $INFO format from sketchybar media_change is undocumented in current docs.
# Best-known format: "Player|Title|Artist|State" where State is "playing" or "paused".
# If $INFO structure changes, this script degrades to showing whatever was passed.

if [ -z "$INFO" ]; then
  sketchybar --set "$NAME" label="—" icon=""
  exit 0
fi

# Split on '|' — POSIX IFS read
IFS='|' read -r PLAYER TITLE ARTIST STATE <<INNER
$INFO
INNER

case "$STATE" in
  playing) ICON="" ;;
  paused)  ICON="" ;;
  *)        ICON="" ;;
esac

# Prefer "Title — Artist"; fall back to title alone if artist empty
if [ -n "$ARTIST" ]; then
  LABEL="$TITLE — $ARTIST"
else
  LABEL="${TITLE:-}"
fi

sketchybar --set "$NAME" icon="$ICON" label="$LABEL"
