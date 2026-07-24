#!/bin/sh
# media.sh — poll Spotify via AppleScript for now playing.
# Spotify's Mac app exposes a full AppleScript dictionary:
#   player state, name of current track, artist of current track.
# We don't rely on sketchybar's media_change event (which doesn't fire for Spotify on modern macOS).

# If no Spotify process, hide the label ("—")
if ! pgrep -x Spotify >/dev/null 2>&1; then
  sketchybar --set "$NAME" icon="" label="—"
  exit 0
fi

# Pull state, track, artist in one osascript call (fast — single IPC).
RESULT=$(osascript -e 'tell application "Spotify"
  set t to name of current track
  set a to artist of current track
  set s to player state
  return t & "|" & a & "|" & s
end tell' 2>/dev/null)

if [ -z "$RESULT" ]; then
  sketchybar --set "$NAME" icon="" label="—"
  exit 0
fi

IFS='|' read -r TITLE ARTIST STATE <<EOF
$RESULT
EOF

case "$STATE" in
  *playing*) ICON="" ;;
  *paused*)  ICON="" ;;
  *)          ICON="" ;;
esac

if [ -n "$ARTIST" ]; then
  LABEL="$TITLE — $ARTIST"
else
  LABEL="$TITLE"
fi

sketchybar --set "$NAME" icon="$ICON" label="$LABEL"