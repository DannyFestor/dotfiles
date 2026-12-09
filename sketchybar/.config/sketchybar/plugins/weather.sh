#!/usr/bin/env bash
# weather.sh — current weather pill + 3-day forecast popup via wttr.in.

export PATH="/opt/homebrew/bin:/usr/local/bin:$HOME/.local/share/mise/shims:$PATH"

if [ "${SENDER:-}" = "mouse.clicked" ]; then
  sketchybar --set weather popup.drawing=toggle
  exit 0
fi

if [ "${SENDER:-}" = "mouse.exited.global" ]; then
  sketchybar --set weather popup.drawing=off
  exit 0
fi

weather_icon() {
  local desc
  desc="$(printf '%s' "$1" | tr '[:upper:]' '[:lower:]')"
  case "$desc" in
    *thunder*|*storm*)       printf '' ;;
    *snow*|*sleet*|*blizz*)  printf '' ;;
    *rain*|*drizzle*|*show*) printf '' ;;
    *fog*|*mist*|*haze*)     printf '' ;;
    *overcast*|*cloud*)      printf '' ;;
    *clear*|*sun*)           printf '' ;;
    *)                       printf '' ;;
  esac
}

JSON="$(curl -fsS --max-time 8 "https://wttr.in/?format=j1" 2>/dev/null || true)"

if [ -z "$JSON" ] || ! command -v jq >/dev/null 2>&1; then
  sketchybar --set weather icon="—" label="—°"
  exit 0
fi

TEMP="$(printf '%s' "$JSON" | jq -r '.current_condition[0].temp_C // empty' 2>/dev/null || true)"
DESC="$(printf '%s' "$JSON" | jq -r '.current_condition[0].weatherDesc[0].value // empty' 2>/dev/null || true)"
AREA="$(printf '%s' "$JSON" | jq -r '.nearest_area[0].areaName[0].value // empty' 2>/dev/null || true)"

if [ -z "$TEMP" ]; then
  sketchybar --set weather icon="—" label="—°"
  exit 0
fi

CUR_ICON="$(weather_icon "$DESC")"

ARGS=(
  --set weather icon="$CUR_ICON" label="${TEMP}°"
  --set weather.header label="${AREA:-Weather} · ${DESC} (${TEMP}°C)"
)

for idx in 0 1 2; do
  DATE_STR="$(printf '%s' "$JSON" | jq -r ".weather[$idx].date // empty" 2>/dev/null || true)"
  MIN_C="$(printf '%s' "$JSON" | jq -r ".weather[$idx].mintempC // empty" 2>/dev/null || true)"
  MAX_C="$(printf '%s' "$JSON" | jq -r ".weather[$idx].maxtempC // empty" 2>/dev/null || true)"
  DAY_DESC="$(printf '%s' "$JSON" | jq -r ".weather[$idx].hourly[4].weatherDesc[0].value // .weather[$idx].hourly[0].weatherDesc[0].value // empty" 2>/dev/null || true)"
  DAY_ICON="$(weather_icon "$DAY_DESC")"

  case "$idx" in
    0) DAY_LABEL="Today" ;;
    1) DAY_LABEL="Tomorrow" ;;
    *) DAY_LABEL="${DATE_STR:-Day +2}" ;;
  esac

  ARGS+=(
    --set "weather.day$idx"
      icon="$DAY_ICON"
      label="$(printf '%-9s %s°–%s°  %s' "$DAY_LABEL" "$MIN_C" "$MAX_C" "$DAY_DESC")"
  )
done

sketchybar "${ARGS[@]}"
