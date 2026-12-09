#!/usr/bin/env bash
# date.sh — display current date; clicking opens Itsycal.

if [ "${SENDER:-}" = "mouse.clicked" ]; then
  if ! pgrep -x Itsycal >/dev/null 2>&1; then
    open -a Itsycal 2>/dev/null || true
    sleep 0.3
  fi
  open "itsycal://date/now" 2>/dev/null || open -a Calendar 2>/dev/null || true
  exit 0
fi

sketchybar --set "$NAME" label="$(date '+%a %d %b')"
