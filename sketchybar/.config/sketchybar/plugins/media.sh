#!/usr/bin/env bash
# media.sh — universal macOS Now Playing pill + Mini-Player popup (artwork + prev/play/next).
# Uses media-control (works with browsers/YouTube, Spotify, Apple Music, VLC, etc.).

export PATH="/opt/homebrew/bin:/usr/local/bin:$HOME/.local/share/mise/shims:$PATH"

CONFIG_DIR="${CONFIG_DIR:-${XDG_CONFIG_HOME:-$HOME/.config}/sketchybar}"
# shellcheck source=/dev/null
source "$CONFIG_DIR/colors.sh"

ART_FILE="/tmp/sketchybar_media_art.png"
ART_HASH_FILE="/tmp/sketchybar_media_art.hash"

if [ "${SENDER:-}" = "mouse.exited.global" ]; then
  sketchybar --set media popup.drawing=off
  exit 0
fi

if ! command -v media-control >/dev/null 2>&1 || ! command -v jq >/dev/null 2>&1; then
  sketchybar --set media drawing=off
  exit 0
fi

case "${1:-}" in
  prev)
    media-control previous-track >/dev/null 2>&1 || true
    sleep 0.15
    ;;
  playpause)
    media-control toggle-play-pause >/dev/null 2>&1 || true
    sleep 0.15
    ;;
  next)
    media-control next-track >/dev/null 2>&1 || true
    sleep 0.15
    ;;
  "")
    if [ "${SENDER:-}" = "mouse.clicked" ]; then
      if [ "${BUTTON:-}" = "right" ]; then
        media-control toggle-play-pause >/dev/null 2>&1 || true
        sleep 0.15
      else
        sketchybar --set media popup.drawing=toggle
        exit 0
      fi
    fi
    ;;
esac

JSON="$(media-control get 2>/dev/null || true)"
if [ -z "$JSON" ] || [ "$JSON" = "null" ]; then
  sketchybar --set media drawing=off popup.drawing=off
  exit 0
fi

TITLE="$(printf '%s' "$JSON" | jq -r '.title // empty' 2>/dev/null || true)"
ARTIST="$(printf '%s' "$JSON" | jq -r '.artist // empty' 2>/dev/null || true)"
PLAYING="$(printf '%s' "$JSON" | jq -r '.playing // false' 2>/dev/null || true)"
ART_B64="$(printf '%s' "$JSON" | jq -r '.artworkData // empty' 2>/dev/null || true)"

if [ -z "$TITLE" ]; then
  sketchybar --set media drawing=off popup.drawing=off
  exit 0
fi

if [ "$PLAYING" = "true" ]; then
  ICON=""
  PLAY_ICON=""
  PLAY_LABEL="Pause"
else
  ICON=""
  PLAY_ICON=""
  PLAY_LABEL="Play"
fi

if [ -n "$ARTIST" ]; then
  BAR_LABEL="$TITLE — $ARTIST"
else
  BAR_LABEL="$TITLE"
fi

if [ "${#BAR_LABEL}" -gt 32 ]; then
  BAR_LABEL="${BAR_LABEL:0:31}…"
fi

POPUP_TITLE="$TITLE"
[ "${#POPUP_TITLE}" -gt 52 ] && POPUP_TITLE="${POPUP_TITLE:0:51}…"

POPUP_ARTIST="${ARTIST:-Now Playing}"
[ "${#POPUP_ARTIST}" -gt 52 ] && POPUP_ARTIST="${POPUP_ARTIST:0:51}…"

ARGS=(
  --set media drawing=on icon="$ICON" label="$BAR_LABEL"
  --set media.title label="$POPUP_TITLE"
  --set media.artist label="$POPUP_ARTIST"
  --set media.play icon="$PLAY_ICON" label="$PLAY_LABEL"
)

if [ -n "$ART_B64" ]; then
  NEW_HASH="$(printf '%s' "$ART_B64" | md5 2>/dev/null || printf '%s' "$TITLE")"
  OLD_HASH=""
  [ -f "$ART_HASH_FILE" ] && OLD_HASH="$(cat "$ART_HASH_FILE" 2>/dev/null || true)"

  if [ "$NEW_HASH" != "$OLD_HASH" ] || [ ! -f "$ART_FILE" ]; then
    RAW_ART="/tmp/sketchybar_media_art.raw"
    if printf '%s' "$ART_B64" | base64 -d > "$RAW_ART" 2>/dev/null; then
      sips -s format png -Z 110 "$RAW_ART" --out "$ART_FILE" >/dev/null 2>&1 || cp "$RAW_ART" "$ART_FILE"
      printf '%s' "$NEW_HASH" > "$ART_HASH_FILE"
    fi
    rm -f "$RAW_ART"
  fi

  if [ -f "$ART_FILE" ]; then
    ARGS+=(
      --set media.art
        drawing=on
        background.drawing=on
        background.image="$ART_FILE"
        background.image.corner_radius=6
        background.image.scale=1.0
    )
  else
    ARGS+=(--set media.art drawing=off)
  fi
else
  ARGS+=(--set media.art drawing=off)
fi

sketchybar "${ARGS[@]}"
