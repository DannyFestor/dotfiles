#!/usr/bin/env bash
# icon_map.sh — map macOS application names to Nerd Font icons.

app_icon() {
  case "$1" in
    Ghostty|WezTerm|Alacritty|Terminal|iTerm2|Kitty) printf '' ;;
    Firefox|Zen|LibreWolf)                           printf '' ;;
    Helium*|"Google Chrome"|Chromium|Brave*|Arc)     printf '' ;;
    Safari)                                          printf '' ;;
    Code|"Visual Studio Code"|Cursor|Zed|"T3 Code"*) printf '' ;;
    PhpStorm|WebStorm|IntelliJ*|DataGrip|GoLand)     printf '' ;;
    Spotify)                                         printf '' ;;
    Music|"Apple Music")                             printf '' ;;
    VLC|IINA|mpv)                                    printf '' ;;
    LINE|Messages|WhatsApp|Telegram|Signal)          printf '' ;;
    Slack)                                           printf '' ;;
    Discord)                                         printf '' ;;
    zoom.us|Zoom)                                    printf '' ;;
    Finder)                                          printf '' ;;
    Mail|Spark|Thunderbird)                          printf '' ;;
    Notes|Obsidian|Notion)                           printf '' ;;
    Calendar|Itsycal)                                printf '' ;;
    Preview|PDF*)                                    printf '' ;;
    "System Settings"|"System Preferences")          printf '' ;;
    TablePro|TablePlus|DBeaver|Harlequin)            printf '' ;;
    OrbStack|Docker|"Podman Desktop")                printf '' ;;
    "1Password"|"Proton Pass")                       printf '' ;;
    qBittorrent)                                     printf '' ;;
    *)                                               printf '' ;;
  esac
}
