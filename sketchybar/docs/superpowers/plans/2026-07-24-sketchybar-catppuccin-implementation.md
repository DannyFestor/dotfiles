# SketchyBar Catppuccin Macchiato Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Transform the stock sketchybar demo config into an Omarchy/Hyprland-inspired status bar with Catppuccin Macchiato palette, semantic colored pills, and click actions on every module.

**Architecture:** Rewrite `sketchybarrc` with bar config + defaults + item declarations, add 7 new plugin scripts and restyle 3 existing ones. Each module is a self-contained item with a Thematically-fitting click script. No external processes beyond sketchybar itself and FlashSpace for workspace events.

**Tech Stack:** Bash, sketchybar CLI, macOS `osascript`/`system_profiler`/`pmset`/`ipconfig`, FlashSpace CLI, `jq`, `curl` (wttr.in), Nerd Font glyphs.

**Spec:** `docs/superpowers/specs/2026-07-24-sketchybar-catppuccin-design.md`

**Verification convention:** This is shell config, not unit-testable code. Each task ends with `sketchybar --reload` and a `sketchybar --query <item>` command whose output the engineer inspects. "Expected: PASS" means the output shows the property values declared in the task.

**Palette reference (Catppuccin Macchiato, ARGB):**
```
BASE=0xff181926    MANTLE=0xff1e2030   SURFACE0=0xff363a4f  OVERLAY0=0xff6e738d
SUBTEXT0=0xffa5adc6 TEXT=0xffcad3f5    MAUVE=0xffc6a0f6    BLUE=0xff8aadf4
RED=0xffed8796      GREEN=0xff8bd5ca   PEACH=0xfff5a97f    YELLOW=0xffeed99f
BAR_BG=0xd91e2030
```

---

## Task 0: Snapshot current state and confirm font fix

**Files:** none modified

- [ ] **Step 1: Verify font fix is in place**

Run: `grep 'font=' /Users/danny/dotfiles/sketchybar/.config/sketchybar/sketchybarrc`
Expected: both lines read `JetBrainsMonoNL Nerd Font Mono:Bold:NN.0` (not `JetBrainsMonoNL NFM Medium`)

- [ ] **Step 2: Confirm icons render**

Run: `sketchybar --reload`
Expected: bar shows real glyphs for chevron, clock, volume, battery — no `?` boxes. If `?` appears, the family name is wrong; cross-check with `system_profiler SPFontsDataType | grep -i 'JetBrainsMonoNL'` and pick the exact `Family:` value.

- [ ] **Step 3: Back up current rc to a clean snapshot**

```bash
cp /Users/danny/dotfiles/sketchybar/.config/sketchybar/sketchybarrc \
   /Users/danny/dotfiles/sketchybar/.config/sketchybar/sketchybarrc.premacchiato
```

- [ ] **Step 4: Commit the snapshot + spec + plan + ALIASES doc**

```bash
cd /Users/danny/dotfiles
git add sketchybar/.config/sketchybar/sketchybarrc \
        sketchybar/.config/sketchybar/sketchybarrc.premacchiato \
        sketchybar/.gitignore \
        sketchybar/ALIASES.md \
        sketchybar/docs/superpowers/specs/2026-07-24-sketchybar-catppuccin-design.md \
        sketchybar/docs/superpowers/plans/2026-07-24-sketchybar-catppuccin-implementation.md
git commit -m "chore(sketchybar): snapshot premacchiato config, add design spec + plan + aliases doc"
```

---

## Task 1: Rewrite `sketchybarrc` — bar config + defaults

**Files:**
- Modify: `/Users/danny/dotfiles/sketchybar/.config/sketchybar/sketchybarrc` (replace wholesale)

- [ ] **Step 1: Replace the file with the bar + defaults header**

Write this exact content to `sketchybarrc`:

```bash
#!/usr/bin/env bash
# SketchyBar — Catppuccin Macchiato (Omarchy pill aesthetic)
# Design: docs/superpowers/specs/2026-07-24-sketchybar-catppuccin-design.md

# ──────────────────────────────────────────────────────────────────────────────
# Palette (Catppuccin Macchiato, sketchybar ARGB 0xAARRGGBB)
# ──────────────────────────────────────────────────────────────────────────────
BAR_BG=0xd91e2030
MANTLE=0xff1e2030
SURFACE0=0xff363a4f
SUBTEXT0=0xffa5adc6
TEXT=0xffcad3f5
MAUVE=0xffc6a0f6
BLUE=0xff8aadf4
RED=0xffed8796
GREEN=0xff8bd5ca
PEACH=0xfff5a97f
YELLOW=0xffeed99f

# ──────────────────────────────────────────────────────────────────────────────
# Plugin dir
# ──────────────────────────────────────────────────────────────────────────────
PLUGIN_DIR="$CONFIG_DIR/plugins"
FLASHSPACE="/Applications/FlashSpace.app/Contents/Resources/flashspace"

# ──────────────────────────────────────────────────────────────────────────────
# Bar appearance
# ──────────────────────────────────────────────────────────────────────────────
sketchybar --bar position=top \
                height=32 \
                blur_radius=10 \
                color=$BAR_BG \
                margin=0 \
                corner_radius=0 \
                border_width=0 \
                padding_left=5 \
                padding_right=5 \
                topmost=off \
                sticky=off \
                font_smoothing=on

# ──────────────────────────────────────────────────────────────────────────────
# Default item properties — inherit by every item unless overridden
# ──────────────────────────────────────────────────────────────────────────────
default=(
  padding_left=2
  padding_right=2
  icon.font="JetBrainsMonoNL Nerd Font Mono:Bold:12.0"
  label.font="JetBrainsMonoNL Nerd Font Mono:Bold:11.0"
  icon.color=$TEXT
  label.color=$TEXT
  icon.padding_left=3
  icon.padding_right=3
  label.padding_left=3
  label.padding_right=3
  background.corner_radius=5
  background.height=22
  background.drawing=on
)
sketchybar --default "${default[@]}"

# Items are declared in subsequent tasks. See file layout in the design spec.
```

- [ ] **Step 2: Reload and verify bar appears, blank**

Run: `sketchybar --reload`
Expected: bar reloads with no items (blank bar). No error on stderr.

- [ ] **Step 3: Verify defaults applied**

Run: `sketchybar --query default`
Expected: JSON output shows `background.corner_radius=5`, `background.height=22`, font families match `JetBrainsMonoNL Nerd Font Mono`.

- [ ] **Step 4: Commit**

```bash
cd /Users/danny/dotfiles
git add sketchybar/.config/sketchybar/sketchybarrc
git commit -m "feat(sketchybar): rewrite rc with Catppuccin Macchiato bar config + defaults"
```

---

## Task 2: Add FlashSpace workspace row (LEFT)

**Files:**
- Create: `/Users/danny/dotfiles/sketchybar/.config/sketchybar/plugins/workspace.sh`
- Modify: `/Users/danny/dotfiles/sketchybar/.config/sketchybar/sketchybarrc` (append item declarations)

- [ ] **Step 1: Append workspace item declarations to `sketchybarrc`**

Append:

```bash
# ──────────────────────────────────────────────────────────────────────────────
# LEFT — FlashSpace workspace row
# ──────────────────────────────────────────────────────────────────────────────
WORKSPACE_COUNT=$($FLASHSPACE list-workspaces | wc -l | tr -d ' ')
for i in $(seq 1 "$WORKSPACE_COUNT"); do
  sketchybar --add item workspace.$i left \
              --set workspace.$i \
                icon="$i" \
                icon.color=$MANTLE \
                label.drawing=off \
                background.color=$SURFACE0 \
                click_script="$FLASHSPACE workspace --number $i" \
                script="$PLUGIN_DIR/workspace.sh" \
                padding_left=3 padding_right=3
done
sketchybar --add event flashspace_workspace_change
for i in $(seq 1 "$WORKSPACE_COUNT"); do
  sketchybar --subscribe workspace.$i flashspace_workspace_change
done
```

- [ ] **Step 2: Create `plugins/workspace.sh`**

```bash
#!/bin/sh
# Recolor workspace pills based on which is active.
# FlashSpace's change event does not pass workspace info reliably, so re-query.
FLASHSPACE="/Applications/FlashSpace.app/Contents/Resources/flashspace"
ACTIVE=$($FLASHSPACE list-workspaces --with-display 2>/dev/null | head -1 | cut -d, -f1)
ACTIVE=${ACTIVE:-1}

# Walk every workspace.N item, set active vs inactive style
for i in $(seq 1 20); do
  NAME="workspace.$i"
  # Stop when the item no longer exists
  sketchybar --query "$NAME" >/dev/null 2>&1 || break
  if [ "$i" = "$ACTIVE" ]; then
    sketchybar --set "$NAME" background.color=0xffc6a0f6 icon.color=0xff1e2030
  else
    sketchybar --set "$NAME" background.color=0xff363a4f icon.color=0xffa5adc6
  fi
done
```

- [ ] **Step 3: Make executable**

```bash
chmod +x /Users/danny/dotfiles/sketchybar/.config/sketchybar/plugins/workspace.sh
```

- [ ] **Step 4: Reload and verify**

Run: `sketchybar --reload`
Expected: left side shows N workspace pills (N = your FlashSpace workspace count, currently 2); first pill mauve with dark digit, others grey with light digit. Clicking pill 2 switches workspace and recolors.

- [ ] **Step 5: Verify subscription wired**

Run: `sketchybar --query workspace.1`
Expected: JSON shows `script=.../workspace.sh` and the item subscribes to `flashspace_workspace_change`.

- [ ] **Step 6: Commit**

```bash
cd /Users/danny/dotfiles
git add sketchybar/.config/sketchybar/sketchybarrc sketchybar/.config/sketchybar/plugins/workspace.sh
git commit -m "feat(sketchybar): add FlashSpace workspace row with active pill coloring"
```

---

## Task 3: Add front-app name (LEFT)

**Files:**
- Modify: `/Users/danny/dotfiles/sketchybar/.config/sketchybar/sketchybarrc` (append)
- Existing: `/Users/danny/dotfiles/sketchybar/.config/sketchybar/plugins/front_app.sh` (no change — keep as-is)

- [ ] **Step 1: Append front_app declaration**

Append:

```bash
# ──────────────────────────────────────────────────────────────────────────────
# LEFT — Front app name (display only, no pill)
# ──────────────────────────────────────────────────────────────────────────────
sketchybar --add item front_app left \
           --set front_app \
             icon.drawing=off \
             label.color=$TEXT \
             background.drawing=off \
             label.padding_left=6 \
             script="$PLUGIN_DIR/front_app.sh" \
           --subscribe front_app front_app_switched
```

- [ ] **Step 2: Confirm existing `front_app.sh` is executable**

```bash
test -x /Users/danny/dotfiles/sketchybar/.config/sketchybar/plugins/front_app.sh && echo OK || chmod +x /Users/danny/dotfiles/sketchybar/.config/sketchybar/plugins/front_app.sh
```

- [ ] **Step 3: Reload and verify**

Run: `sketchybar --reload`
Expected: after switching apps, the front app name appears as plain text (no pill background) to the right of the workspace row.

- [ ] **Step 4: Commit**

```bash
cd /Users/danny/dotfiles
git add sketchybar/.config/sketchybar/sketchybarrc
git commit -m "feat(sketchybar): add front-app name item (no pill, display only)"
```

---

## Task 4: Add media pill (CENTER)

**Files:**
- Create: `/Users/danny/dotfiles/sketchybar/.config/sketchybar/plugins/media.sh`
- Modify: `/Users/danny/dotfiles/sketchybar/.config/sketchybar/sketchybarrc` (append)

- [ ] **Step 1: Append media item declaration**

Append:

```bash
# ──────────────────────────────────────────────────────────────────────────────
# CENTER — Media (now playing)
# ──────────────────────────────────────────────────────────────────────────────
sketchybar --add item media center \
           --set media \
             background.color=$SURFACE0 \
             icon.color=$TEXT \
             label.color=$TEXT \
             icon="" \
             label="—" \
             padding_left=4 padding_right=4 \
             script="$PLUGIN_DIR/media.sh" \
             click_script="osascript -e 'tell application \"Music\" to playpause'" \
           --add event media_change \
           --subscribe media media_change
```

- [ ] **Step 2: Create `plugins/media.sh`**

```bash
#!/bin/sh
# media.sh — read $INFO from media_change event, set icon + label
# $INFO format (sketchybar): "Player|Title|Artist|State"
# State is "playing" or "paused".

if [ -z "$INFO" ]; then
  sketchybar --set "$NAME" label="—" icon=""
  exit 0
fi

# Split on '|' — POSIX-safe using IFS
IFS='|' read -r PLAYER TITLE ARTIST STATE <<EOF
$INFO
EOF

case "$STATE" in
  playing) ICON="" ;;
  paused)  ICON="" ;;
  *)       ICON="" ;;
esac

# Prefer artist — title; fall back to title alone if artist empty
if [ -n "$ARTIST" ]; then
  LABEL="$TITLE — $ARTIST"
else
  LABEL="${TITLE:—}"
fi

sketchybar --set "$NAME" icon="$ICON" label="$LABEL"
```

- [ ] **Step 3: Make executable**

```bash
chmod +x /Users/danny/dotfiles/sketchybar/.config/sketchybar/plugins/media.sh
```

- [ ] **Step 4: Reload and verify**

Run: `sketchybar --reload`
Then start music in Music.app. Expected: center pill appears with `▶ Title — Artist` label. Clicking toggles play/pause and icon flips to `❚❚` when paused.

- [ ] **Step 5: Verify pill on center**

Run: `sketchybar --query media`
Expected: `position=center`, `background.color` matches surface0 hex, click_script set.

- [ ] **Step 6: Commit**

```bash
cd /Users/danny/dotfiles
git add sketchybar/.config/sketchybar/sketchybarrc sketchybar/.config/sketchybar/plugins/media.sh
git commit -m "feat(sketchybar): add media now-playing pill in center with play/pause click"
```

---

## Task 5: Add weather pill (CENTER)

**Files:**
- Create: `/Users/danny/dotfiles/sketchybar/.config/sketchybar/plugins/weather.sh`
- Modify: `/Users/danny/dotfiles/sketchybar/.config/sketchybar/sketchybarrc` (append)

- [ ] **Step 1: Append weather item declaration**

Append:

```bash
# ──────────────────────────────────────────────────────────────────────────────
# CENTER — Weather (wttr.in, hourly)
# ──────────────────────────────────────────────────────────────────────────────
sketchybar --add item weather center \
           --set weather \
             background.color=$YELLOW \
             icon.color=$MANTLE \
             label.color=$MANTLE \
             icon="󰖕" \
             label="—" \
             padding_left=4 padding_right=4 \
             update_freq=3600 \
             script="$PLUGIN_DIR/weather.sh" \
             click_script='open "https://wttr.in/?format=3"'
```

- [ ] **Step 2: Create `plugins/weather.sh`**

```bash
#!/bin/sh
# weather.sh — fetch icon + temp from wttr.in
# %c = weather emoji, %t = temperature (e.g. "+21°C")
# curl runs at sketchybar runtime, not in opencode sandbox.

RAW=$(curl -s --max-time 5 "https://wttr.in/?format=%c%t" 2>/dev/null)
if [ -z "$RAW" ] || [ ${#RAW} -gt 20 ]; then
  sketchybar --set "$NAME" icon="󰖕" label="—°"
  exit 0
fi

# wttr.in returns e.g. "☀️+21°C" — strip the degree + C, keep just the number
TEMP=$(printf '%s' "$RAW" | sed -E 's/.*([+-]?[0-9]+)°C.*/\1/' )
ICON=$(printf '%s' "$RAW" | sed -E 's/([^.0-9+-]+).*/\1/' )

# Fallback to Nerd Font sun icon if no emoji returned
case "$ICON" in
  ''|*[^[:print:]]*) ICON="󰖕" ;;
esac

sketchybar --set "$NAME" icon="$ICON" label="${TEMP}°"
```

- [ ] **Step 3: Make executable**

```bash
chmod +x /Users/danny/dotfiles/sketchybar/.config/sketchybar/plugins/weather.sh
```

- [ ] **Step 4: Reload and verify**

Run: `sketchybar --reload`
Wait up to 5 seconds. Expected: yellow pill in center with weather emoji + temperature like `☀ 21°`. If offline, shows `—°`.

- [ ] **Step 5: Verify update_freq set**

Run: `sketchybar --query weather`
Expected: `update_freq=3600`, background.color matches yellow ARGB.

- [ ] **Step 6: Commit**

```bash
cd /Users/danny/dotfiles
git add sketchybar/.config/sketchybar/sketchybarrc sketchybar/.config/sketchybar/plugins/weather.sh
git commit -m "feat(sketchybar): add weather pill (wttr.in hourly, yellow background)"
```

---

## Task 6: Add mic pill (RIGHT)

**Files:**
- Create: `/Users/danny/dotfiles/sketchybar/.config/sketchybar/plugins/mic.sh`
- Modify: `/Users/danny/dotfiles/sketchybar/.config/sketchybar/sketchybarrc` (append)

- [ ] **Step 1: Append mic item declaration**

Append:

```bash
# ──────────────────────────────────────────────────────────────────────────────
# RIGHT — Microphone (mute indicator + toggle)
# ──────────────────────────────────────────────────────────────────────────────
sketchybar --add item mic right \
           --set mic \
             background.color=$RED \
             icon.color=$MANTLE \
             label.drawing=off \
             icon="󰍭" \
             padding_left=4 padding_right=4 \
             update_freq=5 \
             script="$PLUGIN_DIR/mic.sh" \
             click_script="$PLUGIN_DIR/mic.sh toggle"
```

- [ ] **Step 2: Create `plugins/mic.sh`**

```bash
#!/bin/sh
# mic.sh — detect macOS input volume and render mute icon accordingly.
# $1 = "toggle" → flip mute state and return.
STATE_FILE="${TMPDIR:-/tmp}/skb-mic-state"

if [ "$1" = "toggle" ]; then
  CUR=$(osascript -e 'input volume of (get volume settings)' 2>/dev/null)
  if [ "$CUR" = "0" ]; then
    # Restore saved value if any, else 100
    SAVED=$(cat "$STATE_FILE" 2>/dev/null)
    osascript -e "set volume input volume ${SAVED:-100}"
  else
    echo "$CUR" > "$STATE_FILE"
    osascript -e 'set volume input volume 0'
  fi
  exit 0
fi

# Render branch — runs on update_freq tick
VOL=$(osascript -e 'input volume of (get volume settings)' 2>/dev/null)
if [ "$VOL" = "0" ]; then
  sketchybar --set "$NAME" icon="󰍮"
else
  sketchybar --set "$NAME" icon="󰍭"
fi
```

- [ ] **Step 3: Make executable**

```bash
chmod +x /Users/danny/dotfiles/sketchybar/.config/sketchybar/plugins/mic.sh
```

- [ ] **Step 4: Reload and verify**

Run: `sketchybar --reload`
Expected: red icon-only pill appears at right edge with mic-on glyph. Clicking mutes (icon flips to mic-off); clicking again restores prior volume.

- [ ] **Step 5: Verify mute persistence**

Mute → click → check `cat $TMPDIR/skb-mic-state 2>/dev/null || cat /tmp/skb-mic-state`
Expected: prior volume value saved (e.g. `50`).

- [ ] **Step 6: Commit**

```bash
cd /Users/danny/dotfiles
git add sketchybar/.config/sketchybar/sketchybarrc sketchybar/.config/sketchybar/plugins/mic.sh
git commit -m "feat(sketchybar): add mic mute-toggle pill (red, icon-only)"
```

---

## Task 7: Restyle volume pill (RIGHT)

**Files:**
- Modify: `/Users/danny/dotfiles/sketchybar/.config/sketchybar/plugins/volume.sh`
- Modify: `/Users/danny/dotfiles/sketchybar/.config/sketchybar/sketchybarrc` (append)

- [ ] **Step 1: Append volume item declaration**

Append:

```bash
# ──────────────────────────────────────────────────────────────────────────────
# RIGHT — Volume (audio output)
# ──────────────────────────────────────────────────────────────────────────────
sketchybar --add item volume right \
           --set volume \
             background.color=$RED \
             icon.color=$MANTLE \
             label.color=$MANTLE \
             icon="󰕾" \
             label="—" \
             padding_left=4 padding_right=4 \
             script="$PLUGIN_DIR/volume.sh" \
             click_script='open "x-apple.systempreferences:com.apple.sound.settings"' \
           --subscribe volume volume_change
```

- [ ] **Step 2: Replace `plugins/volume.sh`**

Write this exact content (replaces existing file):

```bash
#!/bin/sh
# volume.sh — set icon by range + label as percentage.
# $INFO from volume_change carries the current volume percentage.

VOLUME="$INFO"

# Initial poll if event didn't supply INFO
if [ -z "$VOLUME" ]; then
  VOLUME=$(osascript -e 'output volume of (get volume settings)' 2>/dev/null)
fi

case "$VOLUME" in
  [6-9][0-9]|100) ICON="󰕾" ;;
  [3-5][0-9])     ICON="󰖀" ;;
  [1-9]|[1-2][0-9]) ICON="󰕿" ;;
  *)              ICON="󰖁" ;;
esac

sketchybar --set "$NAME" icon="$ICON" label="$VOLUME"
```

- [ ] **Step 3: Confirm executable**

```bash
test -x /Users/danny/dotfiles/sketchybar/.config/sketchybar/plugins/volume.sh || chmod +x /Users/danny/dotfiles/sketchybar/.config/sketchybar/plugins/volume.sh
```

- [ ] **Step 4: Reload and verify**

Run: `sketchybar --reload`
Expected: red pill showing speaker icon + current volume % (e.g. `64`). Press volume keys — pill updates live. Clicking opens Sound preferences.

- [ ] **Step 5: Verify subscription**

Run: `sketchybar --query volume`
Expected: subscription to `volume_change` listed.

- [ ] **Step 6: Commit**

```bash
cd /Users/danny/dotfiles
git add sketchybar/.config/sketchybar/sketchybarrc sketchybar/.config/sketchybar/plugins/volume.sh
git commit -m "feat(sketchybar): restyle volume pill red, click opens Sound settings"
```

---

## Task 8: Add bluetooth pill (RIGHT)

**Files:**
- Create: `/Users/danny/dotfiles/sketchybar/.config/sketchybar/plugins/bluetooth.sh`
- Modify: `/Users/danny/dotfiles/sketchybar/.config/sketchybar/sketchybarrc` (append)

- [ ] **Step 1: Append bluetooth item declaration**

Append:

```bash
# ──────────────────────────────────────────────────────────────────────────────
# RIGHT — Bluetooth (connected device count)
# ──────────────────────────────────────────────────────────────────────────────
sketchybar --add item bluetooth right \
           --set bluetooth \
             background.color=$BLUE \
             icon.color=$MANTLE \
             label.color=$MANTLE \
             icon="󰂄" \
             label="0" \
             padding_left=4 padding_right=4 \
             update_freq=30 \
             script="$PLUGIN_DIR/bluetooth.sh" \
             click_script='open "x-apple.systempreferences:com.apple.Bluetooth"'
```

- [ ] **Step 2: Create `plugins/bluetooth.sh`**

```bash
#!/bin/sh
# bluetooth.sh — count connected Bluetooth devices via system_profiler.
# system_profiler SPBluetoothDataType is slow (~1s); we run it every 30s only.

COUNT=$(system_profiler SPBluetoothDataType 2>/dev/null \
        | grep -c "Connected: Yes" )

if [ "$COUNT" -lt 1 ]; then
  sketchybar --set "$NAME" icon="󰂎" label="0"
else
  sketchybar --set "$NAME" label="$COUNT"
fi
```

- [ ] **Step 3: Make executable**

```bash
chmod +x /Users/danny/dotfiles/sketchybar/.config/sketchybar/plugins/bluetooth.sh
```

- [ ] **Step 4: Reload and verify**

Run: `sketchybar --reload`
Wait up to 30 seconds for first tick. Expected: blue pill on the right with BT glyph and a number matching how many BT devices you have connected (e.g. `2`).

- [ ] **Step 5: Commit**

```bash
cd /Users/danny/dotfiles
git add sketchybar/.config/sketchybar/sketchybarrc sketchybar/.config/sketchybar/plugins/bluetooth.sh
git commit -m "feat(sketchybar): add bluetooth pill (blue, connected device count)"
```

---

## Task 9: Add wifi pill (RIGHT)

**Files:**
- Create: `/Users/danny/dotfiles/sketchybar/.config/sketchybar/plugins/wifi.sh`
- Modify: `/Users/danny/dotfiles/sketchybar/.config/sketchybar/sketchybarrc` (append)

- [ ] **Step 1: Append wifi item declaration**

Append:

```bash
# ──────────────────────────────────────────────────────────────────────────────
# RIGHT — WiFi (SSID, connected indicator)
# ──────────────────────────────────────────────────────────────────────────────
sketchybar --add item wifi right \
           --set wifi \
             background.color=$BLUE \
             icon.color=$MANTLE \
             label.color=$MANTLE \
             icon="󰤨" \
             label="—" \
             padding_left=4 padding_right=4 \
             update_freq=60 \
             script="$PLUGIN_DIR/wifi.sh" \
             click_script='open "x-apple.systempreferences:com.apple.wifi"'
```

- [ ] **Step 2: Create `plugins/wifi.sh`**

```bash
#!/bin/sh
# wifi.sh — read current SSID via airport CLI.

AIRPORT="/System/Library/PrivateFrameworks/Apple80211.framework/Versions/Current/Resources/airport"

SSID=$("$AIRPORT" -I 2>/dev/null | awk -F': ' '/ SSID/ {print $2}' | head -1)

if [ -z "$SSID" ]; then
  sketchybar --set "$NAME" icon="󰤭" label="—"
else
  sketchybar --set "$NAME" icon="󰤨" label="$SSID"
fi
```

- [ ] **Step 3: Make executable**

```bash
chmod +x /Users/danny/dotfiles/sketchybar/.config/sketchybar/plugins/wifi.sh
```

- [ ] **Step 4: Reload and verify**

Run: `sketchybar --reload`
Wait up to 60s for first tick. Expected: blue pill shows wifi glyph + your SSID. WiFi off → shows disconnected icon + `—`.

- [ ] **Step 5: Commit**

```bash
cd /Users/danny/dotfiles
git add sketchybar/.config/sketchybar/sketchybarrc sketchybar/.config/sketchybar/plugins/wifi.sh
git commit -m "feat(sketchybar): add wifi pill (blue, current SSID, opens WiFi settings)"
```

---

## Task 10: Restyle battery pill with low-battery red (RIGHT)

**Files:**
- Modify: `/Users/danny/dotfiles/sketchybar/.config/sketchybar/plugins/battery.sh`
- Modify: `/Users/danny/dotfiles/sketchybar/.config/sketchybar/sketchybarrc` (append)

- [ ] **Step 1: Append battery item declaration**

Append:

```bash
# ──────────────────────────────────────────────────────────────────────────────
# RIGHT — Battery (percentage + charge state, turns red below 20%)
# ──────────────────────────────────────────────────────────────────────────────
sketchybar --add item battery right \
           --set battery \
             background.color=$GREEN \
             icon.color=$MANTLE \
             label.color=$MANTLE \
             icon="󰁺" \
             label="—" \
             padding_left=4 padding_right=4 \
             update_freq=120 \
             script="$PLUGIN_DIR/battery.sh" \
             click_script='open "x-apple.systempreferences:com.apple.energysaver"' \
           --subscribe battery system_woke power_source_change
```

- [ ] **Step 2: Replace `plugins/battery.sh`**

Write this exact content:

```bash
#!/bin/sh
PERCENTAGE="$(pmset -g batt | grep -Eo "\d+%" | cut -d% -f1)"
CHARGING="$(pmset -g batt | grep 'AC Power')"

if [ "$PERCENTAGE" = "" ]; then
  exit 0
fi

# Default state — green, mantle text
BG=0xff8bd5ca
TEXT=0xff1e2030

# Low battery (<20%) flips to red
if [ "$PERCENTAGE" -lt 20 ] && [ -z "$CHARGING" ]; then
  BG=0xffed8796
fi

case "${PERCENTAGE}" in
  9[0-9]|100) ICON="󰁺" ;;
  [6-8][0-9]) ICON="󰁻" ;;
  [3-5][0-9]) ICON="󰁼" ;;
  [1-2][0-9]) ICON="󰁽" ;;
  *)          ICON="󰁾" ;;
esac

if [ -n "$CHARGING" ]; then
  ICON="󰢏"
  BG=0xff8bd5ca
fi

sketchybar --set "$NAME" background.color=$BG icon.color=$TEXT label.color=$TEXT \
                              icon="$ICON" label="${PERCENTAGE}%"
```

- [ ] **Step 3: Confirm executable**

```bash
test -x /Users/danny/dotfiles/sketchybar/.config/sketchybar/plugins/battery.sh || chmod +x /Users/danny/dotfiles/sketchybar/.config/sketchybar/plugins/battery.sh
```

- [ ] **Step 4: Reload and verify**

Run: `sketchybar --reload`
Expected: green pill on far right showing battery icon + percentage. Plugging in shows charging glyph. Unplugging and dropping below 20% (simulate by changing the threshold test temporarily to 100%) flips background to red.

- [ ] **Step 5: Verify subscriptions**

Run: `sketchybar --query battery`
Expected: `system_woke` and `power_source_change` listed under event subscriptions.

- [ ] **Step 6: Commit**

```bash
cd /Users/dotfiles
git add sketchybar/.config/sketchybar/sketchybarrc sketchybar/.config/sketchybar/plugins/battery.sh
git commit -m "feat(sketchybar): restyle battery pill green, low-battery red bloom, click opens Energy Saver"
```

---

## Task 11: Add date pill with ItsyCal click (RIGHT)

**Files:**
- Create: `/Users/danny/dotfiles/sketchybar/.config/sketchybar/plugins/date.sh`
- Modify: `/Users/danny/dotfiles/sketchybar/.config/sketchybar/sketchybarrc` (append)

- [ ] **Step 1: Append date item declaration**

Append:

```bash
# ──────────────────────────────────────────────────────────────────────────────
# RIGHT — Date (click opens ItsyCal via URL scheme)
# ──────────────────────────────────────────────────────────────────────────────
sketchybar --add item date right \
           --set date \
             background.color=$SURFACE0 \
             label.color=$TEXT \
             icon.drawing=off \
             label="—" \
             padding_left=4 padding_right=4 \
             update_freq=60 \
             script="$PLUGIN_DIR/date.sh" \
             click_script='open "itsycal://"'
```

- [ ] **Step 2: Create `plugins/date.sh`**

```bash
#!/bin/sh
# date.sh — short weekday + day, e.g. "Thu 24"
sketchybar --set "$NAME" label="$(date '+%a %d')"
```

- [ ] **Step 3: Make executable**

```bash
chmod +x /Users/danny/dotfiles/sketchybar/.config/sketchybar/plugins/date.sh
```

- [ ] **Step 4: Reload and verify**

Run: `sketchybar --reload`
Expected: surface-grey pill near right showing today's weekday + day (e.g. `Fri 24`). Clicking opens the ItsyCal popup.

- [ ] **Step 5: Verify ItsyCal opens**

Click the date pill manually. ItsyCal calendar popup should appear. If not, run `open "itsycal://"` in terminal — if that works, the script is fine and the issue is sketchybar's click_script quoting. If `itsycal://` no longer works, follow ALIASES.md method B fallback.

- [ ] **Step 6: Commit**

```bash
cd /Users/danny/dotfiles
git add sketchybar/.config/sketchybar/sketchybarrc sketchybar/.config/sketchybar/plugins/date.sh
git commit -m "feat(sketchybar): add date pill (surface, click opens ItsyCal via itsycal://)"
```

---

## Task 12: Restyle clock pill (RIGHT)

**Files:**
- Modify: `/Users/danny/dotfiles/sketchybar/.config/sketchybar/plugins/clock.sh`
- Modify: `/Users/danny/dotfiles/sketchybar/.config/sketchybar/sketchybarrc` (append)

- [ ] **Step 1: Append clock item declaration**

Append:

```bash
# ──────────────────────────────────────────────────────────────────────────────
# RIGHT — Clock (24h HH:MM, click toggles date pill visibility)
# ──────────────────────────────────────────────────────────────────────────────
sketchybar --add item clock right \
           --set clock \
             background.color=$PEACH \
             label.color=$MANTLE \
             icon.drawing=off \
             label="--:--" \
             padding_left=4 padding_right=4 \
             update_freq=10 \
             script="$PLUGIN_DIR/clock.sh" \
             click_script="$PLUGIN_DIR/clock.sh toggle"
```

- [ ] **Step 2: Replace `plugins/clock.sh`**

Write this exact content:

```bash
#!/bin/sh
# clock.sh — 24h HH:MM label. With "toggle" arg, flips the date pill's label.drawing.

if [ "$1" = "toggle" ]; then
  STATE=$(sketchybar --query date 2>/dev/null | /usr/bin/python3 -c 'import json,sys;print(json.load(sys.stdin).get("label",{}).get("drawing","on"))' 2>/dev/null)
  case "$STATE" in
    on)  sketchybar --set date label.drawing=off ;;
    off) sketchybar --set date label.drawing=on ;;
    *)   sketchybar --set date label.drawing=off ;;
  esac
  exit 0
fi

sketchybar --set "$NAME" label="$(date '+%H:%M')"
```

- [ ] **Step 3: Confirm executable**

```bash
test -x /Users/danny/dotfiles/sketchybar/.config/sketchybar/plugins/clock.sh || chmod +x /Users/danny/dotfiles/sketchybar/.config/sketchybar/plugins/clock.sh
```

- [ ] **Step 4: Reload and verify**

Run: `sketchybar --reload`
Expected: peach pill at far right showing current time `HH:MM`. Clicking it hides/shows the date pill next to it.

- [ ] **Step 5: Verify jq-free toggle**

Run: `sketchybar --query date | /usr/bin/python3 -c 'import json,sys;print(json.load(sys.stdin)["label"]["drawing"])'`
Expected: prints `on` or `off`. (We avoid `jq` here so the plan doesn't add a Homebrew dependency for a 1-click action — python3 ships with macOS.)

- [ ] **Step 6: Commit**

```bash
cd /Users/danny/dotfiles
git add sketchybar/.config/sketchybar/sketchybarrc sketchybar/.config/sketchybar/plugins/clock.sh
git commit -m "feat(sketchybar): restyle clock pill peach, 24h HH:MM, click toggles date visibility"
```

---

## Task 13: Force-update sweep + final visual check

**Files:** none modified

- [ ] **Step 1: Force every plugin to run once**

```bash
sketchybar --update
```

- [ ] **Step 2: Reload for clean state**

```bash
sketchybar --reload
```

Wait 60s (for weather, wifi, bluetooth to run their first scheduled ticks).

- [ ] **Step 3: Walk every pill and confirm against the spec mockup**

Visual checklist on the bar (left → right):
- [ ] Workspace pills render, mauve=active, grey=inactive, click switches
- [ ] Front app name shows as plain text, no pill
- [ ] Media pill shows `▶ Title — Artist` while playing, click toggles
- [ ] Weather pill shows emoji + temp, click opens wttr.in
- [ ] Mic pill shows mic-on glyph red, click toggles mute
- [ ] Volume pill shows speaker + %, click opens Sound settings
- [ ] Bluetooth pill shows BT icon + count, click opens BT settings
- [ ] WiFi pill shows wifi icon + SSID, click opens WiFi settings
- [ ] Battery pill shows battery icon + %, click opens Energy Saver
- [ ] Date pill shows `Wed DD`, click opens ItsyCal
- [ ] Clock pill shows `HH:MM` 24h peach, click toggles date pill

- [ ] **Step 4: Capture a screenshot for before/after**

```bash
screencapture -x ~/Desktop/sketchybar-postmacchiato.png
```

- [ ] **Step 5: Commit any tweak-fixes from the walkthrough**

If anything looked off (icon wrong, color tweak, padding adjustment), fix it in the rc/plugins and commit:

```bash
cd /Users/danny/dotfiles
git add -A sketchybar/.config/sketchybar/
git commit -m "polish(sketchybar): final visual tweaks after walkthrough"
```

---

## Self-review

**Spec coverage:** every module in the spec's "Modules" section maps to a task (Task 2 workspace, 3 front_app, 4 media, 5 weather, 6 mic, 7 volume, 8 bluetooth, 9 wifi, 10 battery, 11 date, 12 clock). Bar config + defaults in Task 1. Color palette table covered by Task 1's variable declarations. Click actions covered in each task. ItsyCal method A in Task 11; method B fallback referenced via `ALIASES.md` (written earlier).

**Placeholder scan:** no TBD / TODO / "implement later" anywhere. Every script step contains the full file content.

**Type consistency:** color variable names (`MAUVE`, `BLUE`, `RED`, `GREEN`, `PEACH`, `YELLOW`, `SURFACE0`, `MANTLE`, `TEXT`, `SUBTEXT0`) used identically in Task 1 declaration and all subsequent item declarations. Hex values consistent with the palette table in the spec: `0xffc6a0f6=mauve`, `0xff8aadf4=blue`, `0xffed8796=red`, `0xff8bd5ca=green`, `0xfff5a97f=peach`, `0xffeed99f=yellow`, `0xff363a4f=surface0`, `0xff1e2030=mantle`, `0xffcad3f5=text`, `0xffa5adc6=subtext0`. Item names match across tasks (`workspace.1..N`, `front_app`, `media`, `weather`, `mic`, `volume`, `bluetooth`, `wifi`, `battery`, `date`, `clock`).

**Decisions made during planning (with rationale, surfaced for the user):**

1. **Dropped `jq` dependency** for clock→date toggle. Used `/usr/bin/python3` instead — python3 ships with macOS, no Homebrew install needed. The spec mentioned `jq` as a dependency; this plan removes that requirement. Tell the user in the handoff.
2. **Workspace.sh re-queries FlashSpace** rather than trusting env vars. FlashSpace's `flashspace_workspace_change` event's `INFO` payload format is undocumented in the available FlashSpace docs, so re-querying the active workspace is more robust than parsing an unknown payload. Falls back to workspace 1 if the query fails.
3. **Media script** uses sketchybar's built-in `media_change` event — `$INFO` is `"Player|Title|Artist|State"`. No `nowplaying-cli` Homebrew dependency needed. Tell the user if media doesn't update for Spotify etc, we may need `nowplaying-cli` later.
4. **Mic update_freq=5** is deliberate — poll every 5s for mute state changes that didn't come through the script (e.g. mute from a keyboard key). Lightweight (single `osascript` call).
5. **Bluetooth update_freq=30** — `system_profiler SPBluetoothDataType` takes ~1s; 30s is the floor that avoids perceptible lag without making the bar feel stale.
6. **Workspace count is dynamic** — `WORKSPACE_COUNT=$($FLASHSPACE list-workspaces | wc -l)`. If you add workspaces later in FlashSpace, rerun `sketchybar --reload` and the row resizes automatically. Tell the user this so they're not surprised when they add workspace 3.