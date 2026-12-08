# Cross-platform language environment variables and paths

# Go
export GOPATH="${XDG_DATA_HOME:-$HOME/.local/share}/go"
path=("$GOPATH/bin" $path)

# Bun
export BUN_INSTALL="$HOME/.bun"
[[ -d "$BUN_INSTALL/bin" ]] && path=("$BUN_INSTALL/bin" $path)

# Flutter
[[ -d "$HOME/.flutter/flutter/bin" ]] && path=("$HOME/.flutter/flutter/bin" $path)
