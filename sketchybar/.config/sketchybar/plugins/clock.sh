#!/usr/bin/env bash
# clock.sh — display 24-hour clock.

sketchybar --set "$NAME" label="$(date '+%H:%M')"
