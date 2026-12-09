#!/usr/bin/env bash
# media.sh — universal macOS Now Playing indicator via media-control.
# Works with YouTube (browsers), Spotify, Apple Music, VLC, Podcasts, etc.
# Zero AppleScript polling — never freezes when quitting apps.

export PATH="/opt/homebrew/bin:/usr/local/bin:$HOME/.local/share/mise/shims:$PATH"

if ! command -v media-control >/dev/null 2>&1 || ! command -v jq >/dev/null 2>&1; then
  sketchybar --set "$NAME" drawing=off
  exit 0
fi

if [ "${SENDER:-}" = "mouse.clicked" ]; then
  media-control toggle-play-pause >/dev/null 2>&1 || true
  sleep 0.1
fi

JSON="$(media-control get 2>/dev/null || true)"
if [ -z "$JSON" ] || [ "$JSON" = "null" ]; then
  sketchybar --set "$NAME" drawing=off
  exit 0
fi

TITLE="$(printf '%s' "$JSON" | jq -r '.title // empty' 2>/dev/null || true)"
ARTIST="$(printf '%s' "$JSON" | jq -r '.artist // empty' 2>/dev/null || true)"
PLAYING="$(printf '%s' "$JSON" | jq -r '.playing // false' 2>/dev/null || true)"

if [ -z "$TITLE" ]; then
  sketchybar --set "$NAME" drawing=off
  exit 0
fi

if [ "$PLAYING" = "true" ]; then
  ICON=""
else
  ICON=""
fi

if [ -n "$ARTIST" ]; then
  LABEL="$TITLE — $ARTIST"
else
  LABEL="$TITLE"
fi

if [ "${#LABEL}" -gt 38 ]; then
  LABEL="${LABEL:0:37}…"
fi

sketchybar --set "$NAME" drawing=on icon="$ICON" label="$LABEL"
