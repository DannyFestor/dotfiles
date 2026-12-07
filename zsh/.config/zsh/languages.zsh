# Go
export GOPATH="$HOME/.local/share/go"
export PATH="$GOPATH/bin:$PATH"

# Bun
export BUN_INSTALL="$HOME/.bun"

# Flutter
[ -d "$HOME/.flutter/flutter/bin" ] && export PATH="$HOME/.flutter/flutter/bin:$PATH"

# Ruby (Homebrew on macOS)
[ -d /opt/homebrew/lib/ruby/gems/4.0.0/bin ] && export PATH="/opt/homebrew/lib/ruby/gems/4.0.0/bin:$PATH"
