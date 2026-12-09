#!/usr/bin/env bash
# aerospace.sh — render a single AeroSpace workspace pill.
# Shows only the focused workspace and non-empty workspaces.
# Usage: aerospace.sh <workspace-id>

export PATH="/opt/homebrew/bin:/usr/local/bin:$PATH"

SID="${1:-}"
[ -z "$SID" ] && exit 0

CONFIG_DIR="${CONFIG_DIR:-${XDG_CONFIG_HOME:-$HOME/.config}/sketchybar}"
# shellcheck source=/dev/null
source "$CONFIG_DIR/colors.sh"

if ! command -v aerospace >/dev/null 2>&1; then
  sketchybar --set "$NAME" drawing=off
  exit 0
fi

FOCUSED="${FOCUSED_WORKSPACE:-$(aerospace list-workspaces --focused 2>/dev/null)}"

if [ "$SID" = "$FOCUSED" ]; then
  sketchybar --set "$NAME" \
    drawing=on \
    background.color="$MAUVE" \
    icon.color="$PILL_FG"
  exit 0
fi

WINDOWS="$(aerospace list-windows --workspace "$SID" 2>/dev/null)"
if [ -n "$WINDOWS" ]; then
  sketchybar --set "$NAME" \
    drawing=on \
    background.color="$SURFACE0" \
    icon.color="$SUBTEXT0"
else
  sketchybar --set "$NAME" drawing=off
fi
