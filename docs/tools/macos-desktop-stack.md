# macOS Desktop Stack (AeroSpace + JankyBorders + SketchyBar)

Reversible, trial-friendly Omarchy-style tiling desktop stack for macOS with Catppuccin Macchiato (dark) and Latte (light) theme integration.

## Components

| Tool | Role | Config |
|------|------|--------|
| **AeroSpace** | Tiling window manager (`1`–`9` dynamic workspaces, zero animations) | `~/.config/aerospace/aerospace.toml` |
| **JankyBorders** | Active/inactive window borders (`borders`) | `~/.config/borders/bordersrc` |
| **SketchyBar** | Omarchy-style rounded-pill top bar | `~/.config/sketchybar/sketchybarrc` |
| **`macos-wm`** | Start/stop/status helper for the whole stack | `~/.local/bin/macos-wm` |
| **`theme-toggle`** | Switches CLI/TUI, SketchyBar, and JankyBorders between Macchiato & Latte | `~/.local/bin/theme-toggle` |

## Trial Lifecycle (Opt-In)

AeroSpace is configured with `start-at-login = false` so you can try the stack on demand and switch back to Rectangle at any time.

```bash
# Install packages and stow configs
./install --packages

# Start the entire stack (AeroSpace + SketchyBar + JankyBorders)
macos-wm start

# Check status and current theme
macos-wm status

# Stop everything cleanly to return to normal macOS / Rectangle
macos-wm stop

# Switch Catppuccin flavor live (reloads SketchyBar & JankyBorders if running)
theme-toggle dark
theme-toggle light
theme-toggle toggle
```

## AeroSpace Keybindings

All bindings use `Opt` (`Alt`) as the WM modifier and avoid `Cmd+1..9` browser/editor tab collisions, `Opt+Arrow` word navigation, and punctuation keys that differ between **JIS** (MacBook) and **ANSI** (external) keyboards (such as `=`/`-`).

### Main Mode

| Shortcut | Action |
|----------|--------|
| `Opt + 1..9` | Switch to workspace `1`–`9` |
| `Opt + Shift + 1..9` | Move focused window to workspace `1`–`9` and follow focus |
| `Opt + Tab` | Switch back to previous workspace |
| `Opt + M` | Focus next monitor |
| `Opt + Shift + M` | Move focused window to next monitor and follow focus |
| `Opt + Shift + Tab` | Move current workspace to next monitor |
| `Opt + H / J / K / L` | Focus window left / down / up / right |
| `Opt + Shift + H / J / K / L` | Move window left / down / up / right |
| `Opt + F` | Toggle fullscreen |
| `Opt + Shift + Space` | Toggle floating / tiling |
| `Opt + /` | Toggle tile orientation (horizontal / vertical) |
| `Opt + ,` | Toggle accordion layout |
| `Opt + Shift + S` | Enter **Service Mode** |

### Service Mode (`Opt + Shift + S`)

Uses letter-only keys so resizing and maintenance work identically on JIS and ANSI keyboards.

| Key | Action |
|-----|--------|
| `H` / `L` | Resize width `-50` / `+50` (stays in service mode) |
| `J` / `K` | Resize height `+50` / `-50` (stays in service mode) |
| `S` / `G` | Smart resize shrink (`-50`) / grow (`+50`) |
| `R` | Reload AeroSpace config and return to main mode |
| `F` | Flatten workspace tree and return to main mode |
| `B` | Balance window sizes and return to main mode |
| `Esc` | Exit service mode |

## SketchyBar Layout

- **Left:** Dynamic AeroSpace workspace pills (only populated and focused workspaces are shown; click to switch) + frontmost app name.
- **Center:** Media (Spotify / Apple Music, click to play/pause) + Weather (`wttr.in`, hourly, click to open forecast).
- **Right:** Mic mute toggle, Volume (click to mute), Bluetooth, Wi-Fi, Battery (red warning below 20%), Date (click opens Itsycal), 24-hour Clock.

## Optional: Auto-Hide Native macOS Menu Bar

SketchyBar runs with `topmost=off`, so you can hide the native macOS menu bar while keeping hover access when you move the pointer to the top edge:

- **System Settings → Control Center → Automatically hide and show the menu bar → Always** (or **Desktop & Dock → Menu bar** depending on macOS version).

This is intentionally kept manual rather than scripted in `macos/defaults.sh` during the trial.

If you also want native tray icons mirrored directly inside SketchyBar, see the [SketchyBar Menu Bar Aliases Guide](./sketchybar-aliases.md).
