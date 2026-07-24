#!/bin/sh
# Recolor workspace pills based on which is active.
# FlashSpace's change event does not pass workspace info reliably, so re-query.
FLASHSPACE="/Applications/FlashSpace.app/Contents/Resources/flashspace"
ACTIVE=$($FLASHSPACE list-workspaces --with-display 2>/dev/null | head -1 | cut -d, -f1)
ACTIVE=${ACTIVE:-1}

# Walk every workspace.N item, set active vs inactive style
for i in $(seq 1 20); do
  NAME="workspace.$i"
  # Stop when the item no longer exists
  sketchybar --query "$NAME" >/dev/null 2>&1 || break
  if [ "$i" = "$ACTIVE" ]; then
    sketchybar --set "$NAME" background.color=0xffc6a0f6 icon.color=0xff1e2030
  else
    sketchybar --set "$NAME" background.color=0xff363a4f icon.color=0xffa5adc6
  fi
done