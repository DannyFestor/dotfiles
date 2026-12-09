#!/usr/bin/env bash
# icon_map.sh — map macOS application names to Nerd Font icons (zero subshells).
# Sets APP_ICON variable directly; app_icon() wrapper kept for convenience.

resolve_app_icon() {
  case "$1" in
    Ghostty|WezTerm|Alacritty|Terminal|iTerm2|Kitty) APP_ICON='' ;;
    Firefox|Zen|LibreWolf)                           APP_ICON='' ;;
    Helium*|"Google Chrome"|Chromium|Brave*|Arc)     APP_ICON='' ;;
    Safari)                                          APP_ICON='' ;;
    Code|"Visual Studio Code"|Cursor|Zed|"T3 Code"*) APP_ICON='' ;;
    PhpStorm|WebStorm|IntelliJ*|DataGrip|GoLand)     APP_ICON='' ;;
    Spotify)                                         APP_ICON='' ;;
    Music|"Apple Music")                             APP_ICON='' ;;
    VLC|IINA|mpv)                                    APP_ICON='' ;;
    LINE|Messages|WhatsApp|Telegram|Signal)          APP_ICON='' ;;
    Slack)                                           APP_ICON='' ;;
    Discord)                                         APP_ICON='' ;;
    zoom.us|Zoom)                                    APP_ICON='' ;;
    Finder)                                          APP_ICON='' ;;
    Mail|Spark|Thunderbird)                          APP_ICON='' ;;
    Notes|Obsidian|Notion)                           APP_ICON='' ;;
    Calendar|Itsycal)                                APP_ICON='' ;;
    Preview|PDF*)                                    APP_ICON='' ;;
    "System Settings"|"System Preferences")          APP_ICON='' ;;
    TablePro|TablePlus|DBeaver|Harlequin)            APP_ICON='' ;;
    OrbStack|Docker|"Podman Desktop")                APP_ICON='' ;;
    "1Password"|"Proton Pass")                       APP_ICON='' ;;
    qBittorrent)                                     APP_ICON='' ;;
    *)                                               APP_ICON='' ;;
  esac
}

app_icon() {
  resolve_app_icon "$1"
  printf '%s' "$APP_ICON"
}
