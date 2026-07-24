#!/bin/sh
# workspace.sh — recolor a workspace pill based on whether it's the active one.
# $1 = this pill's workspace name (passed from sketchybarrc)
# $NAME = sketchybar item name (e.g. workspace.0)
# $WORKSPACE = active workspace NAME set by FlashSpace on flashspace_workspace_change events.
#              On the boot trigger this may be empty — fall back to querying FlashSpace.

THIS="$1"
FLASHSPACE="/Applications/FlashSpace.app/Contents/Resources/flashspace"

ACTIVE="${WORKSPACE:-$($FLASHSPACE list-workspaces --active 2>/dev/null)}"

if [ "$THIS" = "$ACTIVE" ]; then
  sketchybar --set "$NAME" background.color=0xffc6a0f6 icon.color=0xff1e2030
else
  sketchybar --set "$NAME" background.color=0xff363a4f icon.color=0xffa5adc6
fi