#!/usr/bin/env bash
# input_source.sh — live keyboard layout / IME indicator (EN, JA, DE, etc.).

RAW="$(defaults read ~/Library/Preferences/com.apple.HIToolbox.plist AppleSelectedInputSources 2>/dev/null || true)"

LAYOUT="$(printf '%s\n' "$RAW" | awk -F'"' '/"KeyboardLayout Name"/ {print $4; exit}')"
INPUT_MODE="$(printf '%s\n' "$RAW" | awk -F'"' '/"Input Mode"/ {print $4; exit}')"

SOURCE="${INPUT_MODE:-$LAYOUT}"

case "$SOURCE" in
  *Japanese*|*Hiragana*|*Kotoeri*|*Romaji*) CODE="JA" ;;
  *Katakana*)                               CODE="ｶﾅ" ;;
  *German*|*Deutsch*)                       CODE="DE" ;;
  *French*)                                 CODE="FR" ;;
  *Korean*)                                 CODE="KO" ;;
  *Chinese*|*Pinyin*)                       CODE="ZH" ;;
  "U.S."|ABC|British*|Australian*|*English*) CODE="EN" ;;
  "")                                       CODE="EN" ;;
  *)
    CODE="$(printf '%s' "$SOURCE" | tr '[:lower:]' '[:upper:]' | cut -c1-2)"
    ;;
esac

sketchybar --set "$NAME" label="$CODE"
