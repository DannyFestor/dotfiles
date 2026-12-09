#!/usr/bin/env bash
# media.sh — display now-playing track from Spotify or Apple Music.
# Clicking toggles play/pause on the active player.

query_player() {
  local app="$1"
  pgrep -x "$app" >/dev/null 2>&1 || return 1
  osascript -e "tell application \"$app\"
    set s to player state as string
    if s is \"stopped\" then return \"\"
    set t to name of current track
    set a to artist of current track
    return t & \"|\" & a & \"|\" & s
  end tell" 2>/dev/null
}

toggle_player() {
  local app="$1"
  osascript -e "tell application \"$app\" to playpause" >/dev/null 2>&1 || true
}

SPOTIFY_RAW="$(query_player Spotify || true)"
MUSIC_RAW="$(query_player Music || true)"

ACTIVE_APP=""
RAW=""

case "$SPOTIFY_RAW" in
  *playing*) ACTIVE_APP="Spotify"; RAW="$SPOTIFY_RAW" ;;
esac

if [ -z "$ACTIVE_APP" ]; then
  case "$MUSIC_RAW" in
    *playing*) ACTIVE_APP="Music"; RAW="$MUSIC_RAW" ;;
  esac
fi

if [ -z "$ACTIVE_APP" ] && [ -n "$SPOTIFY_RAW" ]; then
  ACTIVE_APP="Spotify"
  RAW="$SPOTIFY_RAW"
elif [ -z "$ACTIVE_APP" ] && [ -n "$MUSIC_RAW" ]; then
  ACTIVE_APP="Music"
  RAW="$MUSIC_RAW"
fi

if [ "${SENDER:-}" = "mouse.clicked" ]; then
  if [ -n "$ACTIVE_APP" ]; then
    toggle_player "$ACTIVE_APP"
    RAW="$(query_player "$ACTIVE_APP" || true)"
  fi
fi

if [ -z "$RAW" ]; then
  sketchybar --set "$NAME" drawing=off
  exit 0
fi

IFS='|' read -r TITLE ARTIST STATE <<< "$RAW"

case "$STATE" in
  *playing*) ICON="" ;;
  *paused*)  ICON="" ;;
  *)         ICON="" ;;
esac

if [ -n "$ARTIST" ]; then
  LABEL="$TITLE — $ARTIST"
else
  LABEL="$TITLE"
fi

# Keep center pill compact
if [ "${#LABEL}" -gt 40 ]; then
  LABEL="${LABEL:0:39}…"
fi

sketchybar --set "$NAME" drawing=on icon="$ICON" label="$LABEL"
