#!/usr/bin/env bash
# weather.sh — fetch weather icon + temperature from wttr.in hourly.

RAW="$(curl -fsS --max-time 5 "https://wttr.in/?format=%c|%t" 2>/dev/null || true)"

if [ -z "$RAW" ] || [ "${#RAW}" -gt 30 ]; then
  sketchybar --set "$NAME" icon="—" label="—°"
  exit 0
fi

ICON="${RAW%%|*}"
TEMP="${RAW##*|}"

# Strip whitespace, leading +, and trailing C (e.g. "+21°C" -> "21°")
ICON="$(printf '%s' "$ICON" | tr -d '[:space:]')"
TEMP="$(printf '%s' "$TEMP" | tr -d '[:space:]')"
TEMP="${TEMP#+}"
TEMP="${TEMP%C}"

[ -z "$ICON" ] && ICON="—"
[ -z "$TEMP" ] && TEMP="—°"

sketchybar --set "$NAME" icon="$ICON" label="$TEMP"
