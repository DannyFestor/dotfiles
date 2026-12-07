# Terminals & Multiplexers

## `ghostty` — Primary GPU-accelerated terminal
Configured in `~/.config/ghostty/config` with automatic `Catppuccin Macchiato` / `Catppuccin Latte` OS theme switching.
```sh
ghostty +list-themes         # Browse built-in themes
ghostty +show-config         # Inspect resolved config
```

## `foot` — Omarchy 4.x default Wayland terminal
Configured in `~/.config/foot/foot.ini` with Catppuccin Macchiato & Latte palettes.

## `herdr` — AI agent workspace manager
Daily-driver terminal multiplexer for managing AI coding agents, workspaces, and notifications. Configured in `~/.config/herdr/config.toml` with Catppuccin auto-switching.
```sh
herdr                        # Launch or attach to persistent session
herdr status                 # Check local client & server status
herdr server reload-config   # Reload config.toml live
herdr update                 # Self-update herdr
```

## `tmux` — Terminal multiplexer (casual-user cheat sheet)
Configured in `~/.config/tmux/tmux.conf` with **prefix = `Ctrl+Space`** (or `Ctrl+b`), Catppuccin theme, `sesh` picker, and auto-saving sessions (`tmux-resurrect` + `tmux-continuum`).

| Action | Shortcut |
|---|---|
| Attach or create session | `t` (shell alias) |
| Fuzzy session / project picker (`sesh`) | `Prefix + T` |
| New window (tab) | `Prefix + c` |
| Switch window directly | `Option/Alt + 1..9` |
| Previous / next window | `Prefix + p` / `Prefix + n` |
| Last used window | `Prefix + Space` |
| Rename window / session | `Prefix + r` / `Prefix + R` |
| Close window / pane | `Prefix + k` / `Prefix + x` |
| Split horizontal / vertical | `Prefix + h` (or `\|`) / `Prefix + v` (or `-`) |
| Navigate panes (Vim style) | `Ctrl + Option/Alt + h/j/k/l` |
| Copy mode (scroll & yank) | `Prefix + [` then `v` to select, `y` to copy |
| Reload tmux config | `Prefix + q` |
| Install/update TPM plugins | `Prefix + I` / `Prefix + U` |

> **Session persistence:** `tmux-continuum` silently saves your open windows/directories every 15 minutes and restores them automatically if you close your terminal or reboot. Manual save/restore: `Prefix + Ctrl-s` / `Prefix + Ctrl-r`.

## `sesh` — Smart `tmux` session switcher
Combines running `tmux` sessions with your `zoxide` history so you can jump straight into any project as a tmux session (`Prefix + T` inside tmux).
```sh
sesh list                    # List active tmux sessions + zoxide dirs
sesh connect dotfiles        # Attach or create a session for ~/dotfiles
```

## `alacritty` & `wezterm` — Alternate terminals
Configs kept in dotfiles (`alacritty/`, `wezterm/`) for whenever you feel like switching terminals.
