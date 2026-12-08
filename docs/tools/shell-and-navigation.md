# Shell & Navigation

## `sheldon` — Zsh plugin manager
Fast Rust-based plugin manager configured declaratively in `~/.config/sheldon/plugins.toml`.
```sh
sheldon lock             # Download/resolve plugins from plugins.toml
sheldon lock --update    # Update all plugins to latest commits
sheldon source           # Print Zsh init script (cached in ~/.zshrc; reset with `zsh-clear-cache`)
```

## `starship` — Cross-shell prompt
Configured in `~/.config/starship.toml` with the Catppuccin Macchiato palette.
```sh
starship explain         # Show which modules ran and how long each took
starship timings         # Profile prompt latency
```

## `atuin` — Synced shell history
SQLite-backed shell history with encrypted cross-machine sync (`Ctrl+R` or `Up` arrow).
```sh
atuin search "docker"        # Search history from CLI
atuin search --cwd .         # History for current directory only
atuin sync                   # Force sync with Atuin server
atuin stats                  # Top commands you run most often
```

## `zoxide` — Smarter `cd`
Remembers your most-used directories (`zd` function in `functions.zsh`, aliased to `cd` in `aliases.zsh`).
```sh
cd dotfiles                  # Jump to ~/dotfiles from anywhere
cd foo bar                   # Jump to directory matching both "foo" and "bar"
zi                           # Interactive fuzzy jump using fzf
```

## `fzf` — Fuzzy finder
Interactive filter for anything piped into it.
```sh
fzf                          # Fuzzy-find a file in current tree
git branch | fzf | xargs git checkout
kill -9 $(ps aux | fzf | awk '{print $2}')
```

## `eza` — Modern `ls`
Aliased in `aliases.zsh`: `ls`, `lsa`, `lt` (2-level tree), `lta`.
```sh
eza -lh --git                # Long listing with git status
eza --tree --level=3         # 3-level directory tree
eza -lh --sort=modified      # Sort by last modified
```

## `fd` — Modern `find`
Respects `.gitignore` by default, much faster and simpler than `find`.
```sh
fd config                    # Find files/dirs matching "config"
fd -e php                    # Find all .php files
fd -H -I "\.env"             # Include hidden (-H) and gitignored (-I) files
fd -e log -x rm              # Execute `rm` on every matching .log file
fd -t d -d 2                 # Directories only (-t d), max depth 2 (-d 2)
```

## `ripgrep` (`rg`) — Ultra-fast recursive grep
Respects `.gitignore`, skips binaries, and searches regex patterns at lightning speed.
```sh
rg "TODO"                    # Search for "TODO" in current project
rg -i "password"             # Case-insensitive search
rg -t php "class User"       # Only search PHP files (-t go, -t ts, -t yaml...)
rg -g '*.blade.php' "csrf"   # Filter by glob pattern
rg -l "oldFunction"          # Print only matching filenames
rg -C 3 "panic"              # Show 3 lines of context before & after
rg --hidden --no-ignore foo  # Include dotfiles and gitignored files
```

## `bat` — Syntax-highlighted `cat`
Integrates with Git and follows `BAT_THEME` (managed by `theme-toggle`).
```sh
bat file.php                 # View file with line numbers & syntax highlighting
bat -p file.php              # Plain mode (no line numbers/borders, good for copy)
bat -r 40:80 file.go         # Show only lines 40 through 80
bat --list-themes            # List available syntax themes
```

## `yazi` — Modern terminal file manager
Blazing-fast Rust TUI file manager with image previews, Vim keybindings, and bulk rename.
```sh
yazi                         # Open in current directory
# Inside yazi:
#   j/k/h/l  navigate        Space   select multiple
#   y / x    copy / cut      p       paste
#   a        create file/dir r       rename (bulk rename if multiple selected)
#   /        search          z       jump with zoxide
#   q        quit
```

## `tealdeer` (`tldr`) — Fast community man pages
```sh
tldr tar                     # Quick practical examples for `tar`
tldr --update                # Refresh local cache
```

## `stow` — Symlink farm manager
Powers `./install` for linking dotfiles packages into `$HOME`.
```sh
stow -d ~/dotfiles -t ~ --restow git    # Re-link the git package
stow -d ~/dotfiles -t ~ -D git          # Unlink the git package
```

## `theme-toggle` — Dark/Light CLI switcher
Custom script in `~/.local/bin/theme-toggle` that flips `bat`, `delta`, `tmux`, and `btop` between **Catppuccin Macchiato** (dark) and **Catppuccin Latte** (light). *(Ghostty, Zed, Herdr, and Neovim switch automatically with OS appearance.)*
```sh
theme-toggle                 # Toggle between dark and light
theme-toggle light           # Switch to Catppuccin Latte
theme-toggle dark            # Switch to Catppuccin Macchiato
theme-toggle status          # Print current mode
```

## `pass-cli` & `with-secrets` — On-demand Proton Pass secret injection
Secrets are never exported globally into interactive shells or stored in plaintext on disk. `~/.config/zsh/secrets.env` tracks `KEY=pass://<vault>/<item>/<field>` references, and `~/.local/bin/with-secrets` caches resolved values in the OS keyring (macOS Keychain / Linux Secret Service) so launches are instant, offline-capable, and hand the real TTY directly to TUIs via `exec`.
```sh
pass-cli login                                    # Authenticate with Proton Pass
with-secrets --sync                               # Refresh OS keyring cache from Proton Pass
with-secrets -- env                               # Run a command with default secrets.env
with-secrets --env-file ./custom.env -- my-cmd    # Override the env reference map
```
