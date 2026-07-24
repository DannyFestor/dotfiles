# SketchyBar Catppuccin Macchiato — Design Spec

**Date:** 2026-07-24
**Status:** Approved
**Author:** Danny (brainstormed with AI)

## Goal

Transform the stock sketchybar demo config into an Omarchy / Hyprland-inspired status bar
using the Catppuccin Macchiato palette. The bar should look like the promotional
screenshots — colored pill modules, semantic accents, click actions on every module —
while staying fast and maintainable.

## Out of scope (later phases)

- FlashSpace workspace config (the user has 2 workspaces, more to be set up later)
- Tiling (AeroSpace), borders (JankyBorders), focus highlighting (AutoRaise)
- macOS menu bar aliasing (doc already at `~/dotfiles/sketchybar/ALIASES.md`)
- ItsyCal native alias (method B fallback documented in `ALIASES.md`)

The bar is designed to accomodate these later — module positions and click actions
already match the eventual end state.

## Aesthetic direction

Omarchy / Hyprland bold. Each module sits inside a rounded "pill" with a colored
background. Color encodes module category (semantic palette, see below). Modules are
flush — no separators, no dots — and grouped only by alignment into left / center /
right.

## Bar configuration

| Property | Value |
|---|---|
| Position | top |
| Height | 32px |
| Color (bar background) | `0xd91e2030` — rgba(30, 32, 48, 0.85) |
| Blur | `blur_radius=10` |
| Border | none |
| Font family | `JetBrainsMonoNL Nerd Font Mono` (installed, no-ligatures, mono) |
| Icon font weight / size | bold / 12.0 |
| Label font weight / size | bold / 11.0 |
| Color (icon default) | `0xffcad3f5` — Macchiato text |
| Color (label default) | `0xffcad3f5` — Macchiato text |
| Padding (default left/right) | 5px on bar; 1-2px per pill |
| Pill geometry | `corner_radius=5` `height=22` |

## Catppuccin Macchiato palette (ARGB sketchybar format)

| Token | Hex | ARGB (sketchybar) | Semantic role |
|---|---|---|---|
| Base | `#181926` | `0xff181926` | dark text on bright pills |
| Mantle | `#1e2030` | `0xff1e2030` | text on accent pills |
| Surface0 | `#363a4f` | `0xff363a4f` | default pill background |
| Overlay0 | `#6e738d` | `0xff6e738d` | muted inactive text |
| Subtext0 | `#a5adc6` | `0xffa5adc6` | surface pill text |
| Text | `#cad3f5` | `0xffcad3f5` | plain text / label |
| Mauve | `#c6a0f6` | `0xffc6a0f6` | active workspace accent |
| Blue | `#8aadf4` | `0xff8aadf4` | connectivity (wifi, bluetooth) |
| Red | `#ed8796` | `0xffed8796` | audio (mic, volume) |
| Green | `#8bd5ca` | `0xff8bd5ca` | power (battery) |
| Peach | `#f5a97f` | `0xfff5a97f` | time (clock) |
| Yellow | `#eed99f` | `0xffeed99f` | external (weather) |

Sketchybar uses `0xAARRGGBB`. Where a pill background is semi-transparent we lower alpha
(0xd9 = 85% from above).

## Module layout

```
┌─────────────────┬─────────────────┬──────────────────────────────────────────────┐
│ LEFT            │ CENTER          │ RIGHT                                        │
│ flashspace  app│ media  weather  │ mic  vol  bt  wifi  batt  date  clock         │
└─────────────────┴─────────────────┴──────────────────────────────────────────────┘
```

No separator items between groups — pill padding provides the rhythm.

## Modules

### LEFT — FlashSpace workspace row

For each FlashSpace workspace (via `flashspace list-workspaces --with-display`):

- **item name:** `workspace.N`
- **background:** `#c6a0f6` (mauve) if active, else `#363a4f` (surface0)
- **text color:** `#1e2030` (mantle) on mauve, else `#a5adc6` (subtext0) on surface0
- **label:** plain number (assigned by FlashSpace) — no workspace name shown
- **click_script:** switch to that workspace via FlashSpace CLI
- **subscribe:** custom event `flashspace_workspace_change`
- **update:** plugin script calls
  `/Applications/FlashSpace.app/Contents/Resources/flashspace workspace --number N`
  on click and updates colors on workspace change event

Plugin: `plugins/workspace.sh` — re-renders colors based on `$WORKSPACE` and `$ACTIVE`
env vars FlashSpace passes.

### LEFT — Front app name (display only)

- **item name:** `front_app`
- **icon.drawing:** off
- **label:** `$INFO` (current app name) from `front_app_switched` event
- **color:** `#cad3f5` (text) · no pill background
- **click:** none
- **subscribe:** `front_app_switched`

Plugin: `plugins/front_app.sh` (already exists, keep as-is).

### CENTER — Media (now playing)

- **item name:** `media`
- **background:** `#363a4f` (surface0) · text `#cad3f5`
- **label:** `"▶ Title — Artist"` while playing, `"❚❚ Title"` when paused
- **click_script:** toggle play/pause (via `osascript -e 'tell application "Music" to playpause'`
  or whatever current media source is — fall back to `osascript` send key 16)
- **subscribe:** `media_change` event
- **update:** plugin reads current media via
  `/Applications/FlashSpace.app/Contents/Resources/flashspace` not applicable;
  use `nowplaying-cli` via Homebrew, or
  `osascript -e 'tell application "System Events" to get name of first process whose frontmost is true'`

> **Implementation note:** sketchybar ships a `media_change` event. Plugin should read
> `$INFO` for artist/title/state. If `nowplaying-cli` isn't installed, document it
> as a Homebrew dependency in the install script.

Plugin: `plugins/media.sh` (new).

### CENTER — Weather

- **item name:** `weather`
- **background:** `#eed99f` (yellow) · text `#1e2030` (mantle)
- **label:** `"☀ 21°"` — icon + temperature, no city
- **icon:** Nerd Font weather glyph depending on wttr.in weather code > glyph map
- **click_script:** `open "https://wttr.in/?format=3"` (full forecast in browser)
- **update_freq:** 3600 seconds (hourly)
- **fallback:** if wttr.in unreachable, label becomes `"-°` (em-dash + degree).

Plugin: `plugins/weather.sh` (new) — `curl "https://wttr.in/?format=%c%t"` (blocked
tool policy does not apply to script execution at runtime — only to opencode's
sandbox). Parse output into icon + temp.

### RIGHT — Microphone

- **item name:** `mic`
- **background:** `#ed8796` (red) · text `#1e2030`
- **label.drawing:** off (icon-only pill)
- **icon:** `󰍭` when unmuted, `󰍮` when muted (Nerd Font mic-on/mic-off glyphs)
- **click_script:** toggle input mute via `osascript -e 'set volume input volume 0'`
  or restore to 100 — store/restore state in a tmp file
- **update_freq:** 1 — polls macOS mic state via
  `system_profiler SPAudioDataType | grep -A3 "Input"` or
  `ioreg -c AppleBuiltInMicDevice`

Plugin: `plugins/mic.sh` (new).

### RIGHT — Volume

- **item name:** `volume`
- **background:** `#ed8796` (red) · text `#1e2030`
- **icon:** dynamic — `󰕾` 67-100 · `󰖀` 33-66 · `󰕿` 1-32 · `󰖁` 0 (Nerd Font)
- **label:** `"NN"`
- **click_script:** `open "x-apple.systempreferences:com.apple.sound.settings"`
- **subscribe:** `volume_change` event — `$INFO` carries current volume percentage
- **fallback:** init on boot from `osascript -e 'output volume of (get volume settings)'`

Plugin: `plugins/volume.sh` (already exists, restyle + add click_script).

### RIGHT — Bluetooth

- **item name:** `bluetooth`
- **background:** `#8aadf4` (blue) · text `#1e2030`
- **label:** connected device count, e.g. `"2"`
- **icon:** Nerd Font bluetooth glyph `󰂄` (on), faded `󰂎` (off)
- **click_script:** `open "x-apple.systempreferences:com.apple.Bluetooth"`
- **update_freq:** 30 — polls connected device count via
  `system_profiler SPBluetoothDataType` (parse Connected: rows)

Plugin: `plugins/bluetooth.sh` (new).

### RIGHT — WiFi

- **item name:** `wifi`
- **background:** `#8aadf4` (blue) · text `#1e2030`
- **label:** current SSID
- **icon:** `󰤨` connected, `󰤭` disconnected (Nerd Font wifi glyphs)
- **click_script:** `open "x-apple.systempreferences:com.apple.wifi"`
- **subscribe:** `wifi_change` event (when supported)
- **fallback:** `update_freq=60` polling via `ipconfig getifaddr en0` +
  `/System/Library/PrivateFrameworks/Apple80211.framework/Versions/Current/Resources/airport -I`
  to get SSID

Plugin: `plugins/wifi.sh` (new).

### RIGHT — Battery

- **item name:** `battery`
- **background:** `#8bd5ca` (green) · text `#1e2030`
- **icon:** dynamic — `󰁺` 90-100 · `󰁻` 60-89 · `󰁼` 30-59 · `󰁽` 10-29 · `󰁾` 0-9 (Nerd Font)
- **label:** percentage
- **click_script:** `open "x-apple.systempreferences:com.apple.energysaver"`
- **subscribe:** `system_woke`, `power_source_change`
- **fallback:** `update_freq=120`
- **charging:** icon `󰢏` when AC power detected (keep current behavior)
- **notes:** when low (<20%) — switch background from green to `#ed8796` (red) for at-a-glance warning state

Plugin: `plugins/battery.sh` (already exists, restyle + add low-battery red bloom).

### RIGHT — Date (ItsyCal)

- **item name:** `date`
- **background:** `#363a4f` (surface0) · text `#cad3f5` (text)
- **label:** `Thu 24` (Weekday + day, no year)
- **icon.drawing:** off
- **click_script:** `open "itsycal://"`
- **update_freq:** 60 seconds (changes once a day at most, 60s is fine)

Plugin: `plugins/date.sh` (new) —
`sketchybar --set "$NAME" label="$(date '+%a %d')"`.

Fallback (already documented in `ALIASES.md`): alias ItsyCal directly for native widget
rendering if `open itsycal://` proves unreliable.

### RIGHT — Clock

- **item name:** `clock`
- **background:** `#f5a97f` (peach) · text `#1e2030` (mantle)
- **label:** `14:32` (24h, no seconds)
- **icon.drawing:** off (clock is plenty legible)
  — alternatively, `󰥔` glyph for symmetry with pill aesthetic
- **click_script:** toggle date pill visibility —
  `sketchybar --set date label.drawing=$(sketchybar --query date | jq -r '."label.drawing"')` toggled
- **update_freq:** 10 — matches current config (sketchybar's `update_freq` floors at 1s)
- **format:** `date '+%H:%M'`

Plugin: `plugins/clock.sh` (already exists, restyle + add click_script).

## File layout

```
.config/sketchybar/
├── sketchybarrc              # RESTYLE: bar config, defaults, all item declarations
├── sketchybarrc.bak          # original backup (already exists)
└── plugins/
    ├── front_app.sh          # existING — unchanged
    ├── battery.sh            # RESTYLE — accent colors, click action, low-battery warning
    ├── clock.sh              # RESTYLE — date format, click-action toggles date visibility
    ├── volume.sh             # RESTYLE — accent color, click action
    ├── workspace.sh          # NEW — FlashSpace-aware workspace color script
    ├── media.sh              # NEW — reads media_change events
    ├── weather.sh            # NEW — wttr.in fetcher
    ├── mic.sh                # NEW — mic-mute toggle via osascript
    ├── bluetooth.sh          # NEW — system_profiler Bluetooth parser
    ├── wifi.sh               # NEW — airport / ipconfig SSID reader
    └── date.sh               # NEW — open itsycal:// on click
```

## Implementation order (single PR / sequence)

The writing-plans skill will expand this into a detailed plan; this is the rough skeleton:

1. Rewrite `sketchybarrc` — bar config, default render properties, all item declarations
2. Update existing plugins (`battery.sh`, `clock.sh`, `volume.sh`) for new palette + click scripts
3. Add new plugins in dependency order: `workspace.sh` → `date.sh` → `weather.sh` →
   `media.sh` → `mic.sh` → `bluetooth.sh` → `wifi.sh`
4. Reload (`sketchybar --reload`) and walk the user through what they see
5. Iterate on visual issues (icon fonts, spacing, color values) per user feedback

## Dependencies / tools required at runtime

- `jq` (for click-script toggle of date visibility — check Homebrew install)
- `osascript` — built-in
- `system_profiler` — built-in
- `pmset` — built-in
- FlashSpace (`/Applications/FlashSpace.app/Contents/Resources/flashspace`) — installed
- ItsyCal at `/Applications/ItsyCal.app` (already running) — optional, only needed for
  date click action; itsy URL scheme is case-insensitive
- optional: `nowplaying-cli` (Homebrew) for richer media; document fallback if absent
- `curl` — built-in; weather script uses `wttr.in` at runtime (opencode tool policy
  blocks curl only inside the opencode sandbox, not at sketchybar runtime)

## Success criteria

- [ ] All icon glyphs render (no question marks) with `JetBrainsMonoNL Nerd Font Mono`
- [ ] Bar matches the final-design mockup visually
- [ ] Click on each pill triggers its documented action
- [ ] No module animates or updates the bar after the user ceases interaction unless
      an event arrives or its `update_freq` ticks
- [ ] Plugin scripts exit <100ms on average (avoid blocking sketchybar's renderer thread)
- [ ] `sketchybar --reload` brings everything up cleanly from a cold start

## Open questions for implementation phase

- Whether the front-app label needs truncation for very long names (e.g. "IntelliJ IDEA Ultimate")
- Whether mic mute toggle should store previous vol in `/tmp/skb-mic-prev` or use
  `defaults` — decision defer to implementation
- Media script: confirm whether `music_app` only captures Apple Music or includes
  Spotify / podcast players (depends on what `media_change` event passes)
- Whether to subscribe to `space_change` event for color refresh or rely on FlashSpace's
  custom `flashspace_workspace_change` event