#!/usr/bin/env bash
# clock.sh — 24-hour clock pill + World Clock popup.

if [ "${SENDER:-}" = "mouse.exited.global" ]; then
  sketchybar --set clock popup.drawing=off
  exit 0
fi

if [ "${SENDER:-}" = "mouse.clicked" ]; then
  JST="$(TZ='Asia/Tokyo' date '+%H:%M  (%a %d %b)')"
  CET="$(TZ='Europe/Berlin' date '+%H:%M  (%a %d %b)')"
  UTC="$(TZ='UTC' date '+%H:%M  (%a %d %b)')"
  PST="$(TZ='America/Los_Angeles' date '+%H:%M  (%a %d %b)')"
  sketchybar \
    --set clock.tz1 label="Tokyo    $JST" \
    --set clock.tz2 label="Berlin   $CET" \
    --set clock.tz3 label="UTC      $UTC" \
    --set clock.tz4 label="Pacific  $PST" \
    --set clock popup.drawing=toggle
  exit 0
fi

sketchybar --set "$NAME" label="$(date '+%H:%M')"
