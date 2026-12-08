#!/usr/bin/env bash
# Idempotent macOS system preferences (defaults) configuration.
#
# Usage:
#   ./macos/defaults.sh            # Apply macOS defaults and restart affected services
#   ./macos/defaults.sh --dry-run  # Preview commands without making changes
#   ./macos/defaults.sh --help     # Show this help message
set -euo pipefail

DRY_RUN=false

usage() {
  cat <<'EOF'
Usage: ./macos/defaults.sh [options]

Apply curated macOS system preferences (Keyboard, Finder, Dock, Screenshots).

Options:
  --dry-run    Print planned commands without modifying preferences, files, or processes
  -h, --help   Show this help message
EOF
}

while [[ $# -gt 0 ]]; do
  case "$1" in
    --dry-run) DRY_RUN=true; shift ;;
    -h|--help) usage; exit 0 ;;
    *) echo "Unknown option: $1" >&2; usage >&2; exit 64 ;;
  esac
done

log()  { printf '\033[1;34m==>\033[0m %s\n' "$*"; }
warn() { printf '\033[1;33m[warn]\033[0m %s\n' "$*"; }
ok()   { printf '\033[1;32m[ok]\033[0m %s\n' "$*"; }

if [[ "$(uname -s)" != "Darwin" ]]; then
  warn "macos/defaults.sh is only supported on macOS (detected: $(uname -s)). Skipping."
  exit 0
fi

run_cmd() {
  if $DRY_RUN; then
    printf '[dry-run]'
    printf ' %q' "$@"
    printf '\n'
  else
    "$@"
  fi
}

restart_app() {
  local app="$1"
  if $DRY_RUN; then
    printf '[dry-run] killall %q\n' "$app"
  else
    killall "$app" >/dev/null 2>&1 || true
  fi
}

# Keyboard (NSGlobalDomain)
log "Configuring Keyboard defaults..."
run_cmd defaults write NSGlobalDomain KeyRepeat -int 2
run_cmd defaults write NSGlobalDomain InitialKeyRepeat -int 15
# Explicitly enforce press-and-hold so long-press accents/German umlauts (äöüß) keep working on EN/JP keyboards.
run_cmd defaults write NSGlobalDomain ApplePressAndHoldEnabled -bool true

# Finder (NSGlobalDomain & com.apple.finder)
log "Configuring Finder defaults..."
run_cmd defaults write NSGlobalDomain AppleShowAllExtensions -bool true
run_cmd defaults write com.apple.finder AppleShowAllFiles -bool true
run_cmd defaults write com.apple.finder ShowPathbar -bool true
run_cmd defaults write com.apple.finder ShowStatusBar -bool true
run_cmd defaults write com.apple.finder FXPreferredViewStyle -string "Nlsv"

# Dock (com.apple.dock)
log "Configuring Dock defaults..."
run_cmd defaults write com.apple.dock autohide -bool true
run_cmd defaults write com.apple.dock autohide-delay -float 0
run_cmd defaults write com.apple.dock autohide-time-modifier -float 0.2
run_cmd defaults write com.apple.dock show-recents -bool false
run_cmd defaults write com.apple.dock tilesize -int 34

# Screenshots (com.apple.screencapture)
log "Configuring Screenshot defaults..."
SCREENSHOTS_DIR="$HOME/Screenshots"
run_cmd mkdir -p "$SCREENSHOTS_DIR"
run_cmd defaults write com.apple.screencapture location -string "$SCREENSHOTS_DIR"
run_cmd defaults write com.apple.screencapture type -string "png"

# Restart affected services so changes take effect immediately
log "Restarting Finder, Dock, and SystemUIServer..."
for app in Finder Dock SystemUIServer; do
  restart_app "$app"
done

if $DRY_RUN; then
  ok "Dry run complete. No preferences, files, or processes were modified."
else
  ok "macOS defaults applied."
fi

cat <<'EOF'

Reminders:
  1. Drag ~/Screenshots into Finder's Favorites sidebar manually if not already added.
  2. Log out and back in for KeyRepeat / InitialKeyRepeat changes to take full effect.
EOF
