#!/bin/sh
# weather.sh — fetch icon emoji + temp from wttr.in hourly.
# Format: %c = weather emoji, %t = temperature like "+21°C".
# Runs at sketchybar runtime (curl works fine — opencode sandbox policy does not apply).

RAW=$(curl -s --max-time 5 "https://wttr.in/?format=%c|%t" 2>/dev/null)

if [ -z "$RAW" ] || [ ${#RAW} -gt 30 ]; then
  sketchybar --set "$NAME" icon="—" label="—°"
  exit 0
fi

# Split on '|' — first half is emoji, second is temp
ICON="${RAW%%|*}"
TEMP="${RAW##*|}"

# TEMP looks like "+21°C" — strip leading + and trailing C
TEMP="${TEMP#+}"
# Drop the trailing C (keep the ° marker) — POSIX: chop last char
TEMP="${TEMP%?}"

if [ -z "$ICON" ]; then
  ICON="—"
fi

sketchybar --set "$NAME" icon="$ICON" label="$TEMP"