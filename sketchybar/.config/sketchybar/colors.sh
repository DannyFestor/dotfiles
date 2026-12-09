#!/usr/bin/env bash
# Catppuccin palette for SketchyBar (ARGB 0xAARRGGBB).
# Reads ~/.config/theme/mode and defaults to dark (Macchiato).

THEME_STATE_FILE="${XDG_CONFIG_HOME:-$HOME/.config}/theme/mode"
THEME_MODE="dark"
if [[ -f "$THEME_STATE_FILE" ]]; then
  THEME_MODE="$(tr -d '[:space:]' < "$THEME_STATE_FILE")"
fi

if [[ "$THEME_MODE" == "light" ]]; then
  # Catppuccin Latte
  BAR_BG=0xd9e6e9ef
  MANTLE=0xffe6e9ef
  BASE=0xffeff1f5
  SURFACE0=0xffccd0da
  SURFACE1=0xffbcc0cc
  SUBTEXT0=0xff6c6f85
  TEXT=0xff4c4f69
  MAUVE=0xff8839ef
  BLUE=0xff1e66f5
  SAPPHIRE=0xff209fb5
  TEAL=0xff179299
  GREEN=0xff40a02b
  YELLOW=0xffdf8e1d
  PEACH=0xfffe640b
  RED=0xffd20f39
  LAVENDER=0xff7287fd
  PINK=0xffea76cb
  PILL_FG="$BASE"
else
  # Catppuccin Macchiato
  BAR_BG=0xd91e2030
  MANTLE=0xff1e2030
  BASE=0xff24273a
  SURFACE0=0xff363a4f
  SURFACE1=0xff494d64
  SUBTEXT0=0xffa5adcb
  TEXT=0xffcad3f5
  MAUVE=0xffc6a0f6
  BLUE=0xff8aadf4
  SAPPHIRE=0xff7dc4e4
  TEAL=0xff8bd5ca
  GREEN=0xffa6da95
  YELLOW=0xffeed49f
  PEACH=0xfff5a97f
  RED=0xffed8796
  LAVENDER=0xffb7bdf8
  PINK=0xfff5bde6
  PILL_FG="$MANTLE"
fi
