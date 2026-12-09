#!/usr/bin/env bash
# github.sh — GitHub unread notifications badge + clickable notifications popup.

export PATH="/opt/homebrew/bin:/usr/local/bin:$HOME/.local/share/mise/shims:$PATH"

CONFIG_DIR="${CONFIG_DIR:-${XDG_CONFIG_HOME:-$HOME/.config}/sketchybar}"
# shellcheck source=/dev/null
source "$CONFIG_DIR/colors.sh"

CACHE_FILE="/tmp/sketchybar_gh_notifications.json"

if [ "${SENDER:-}" = "mouse.exited.global" ]; then
  sketchybar --set github popup.drawing=off
  exit 0
fi

if ! command -v gh >/dev/null 2>&1 || ! command -v jq >/dev/null 2>&1; then
  sketchybar --set github drawing=off
  exit 0
fi

if [ "${SENDER:-}" = "mouse.clicked" ]; then
  sketchybar --set github popup.drawing=toggle
  exit 0
fi

JSON="$(gh api notifications 2>/dev/null || true)"
if [ -z "$JSON" ] || ! printf '%s' "$JSON" | jq -e 'type == "array"' >/dev/null 2>&1; then
  sketchybar --set github \
    drawing=on \
    icon="" \
    label="—" \
    background.color="$SURFACE0" \
    icon.color="$SUBTEXT0" \
    label.color="$SUBTEXT0"
  exit 0
fi

printf '%s' "$JSON" > "$CACHE_FILE"
COUNT="$(printf '%s' "$JSON" | jq 'length' 2>/dev/null || echo 0)"

ARGS=()
if [ "$COUNT" -gt 0 ]; then
  ARGS+=(
    --set github
      drawing=on
      icon=""
      label="$COUNT"
      background.color="$MAUVE"
      icon.color="$PILL_FG"
      label.color="$PILL_FG"
  )
else
  ARGS+=(
    --set github
      drawing=on
      icon=""
      label="0"
      background.color="$SURFACE0"
      icon.color="$SUBTEXT0"
      label.color="$SUBTEXT0"
  )
fi

for idx in 0 1 2 3 4; do
  ITEM_TITLE="$(printf '%s' "$JSON" | jq -r ".[$idx].subject.title // empty" 2>/dev/null || true)"
  ITEM_REPO="$(printf '%s' "$JSON" | jq -r ".[$idx].repository.name // empty" 2>/dev/null || true)"
  API_URL="$(printf '%s' "$JSON" | jq -r ".[$idx].subject.url // empty" 2>/dev/null || true)"

  if [ -n "$ITEM_TITLE" ]; then
    # Convert GitHub API URL to browser URL cleanly
    WEB_URL="https://github.com/notifications"
    if [ -n "$API_URL" ]; then
      WEB_URL="$(printf '%s' "$API_URL" | sed -E 's#https://api\.github\.com/repos/#https://github.com/#; s#/pulls/#/pull/#')"
    fi
    TEXT_LABEL="[$ITEM_REPO] $ITEM_TITLE"
    if [ "${#TEXT_LABEL}" -gt 52 ]; then
      TEXT_LABEL="${TEXT_LABEL:0:51}…"
    fi
    ARGS+=(
      --set "github.item$idx"
        drawing=on
        label="$TEXT_LABEL"
        click_script="open '$WEB_URL'; sketchybar --set github popup.drawing=off"
    )
  else
    ARGS+=(--set "github.item$idx" drawing=off)
  fi
done

sketchybar "${ARGS[@]}"
