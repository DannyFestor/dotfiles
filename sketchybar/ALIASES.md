# macOS Menu Bar Aliases in SketchyBar

SketchyBar can mirror native macOS menu bar app icons (the tray icons in your system
menubar) into the bar itself. This lets you **hide the macOS menu bar entirely** while
keeping access to your tray apps — the closest thing to a true Hyprland/Omarchy setup
on macOS.

## How it works

Aliases work by taking a periodic screenshot of a macOS menu bar item and re-rendering
it inside a sketchybar item. Click events are forwarded, so menus still open when clicked.
Because it's a raster capture (not a vector icon), pill styling from sketchybar does NOT
apply to aliased items — they render exactly as they appear in the system menu bar.

## Requirements

- **Screen Recording permission** — sketchybar needs it to capture menu bar pixels.
  Grant it at: `System Settings → Privacy & Security → Screen Recording → sketchybar`
  (or press the prompt that appears when you first query/alias).

  After granting permission you **must restart sketchybar** for the change to take
  effect:

  ```bash
  brew services restart sketchybar
  # or
  sketchybar --reload
  ```

## Step 1 — Discover what's available

Query every item currently in your macOS menu bar. This prints the names (and, for
multi-widget apps, the `window_owner` + `window_name` pairs) you can alias:

```bash
sketchybar --query default_menu_items
```

You'll see output like:

```
"1Password"
"Bartender"
"Dropbox"
"GoogleDrive", "GoogleDriveItem"
"GoogleDrive", "GoogleDriveOverflow"
```

Single-widget apps appear by name alone, e.g. `1Password`.
Multi-widget apps appear as `"owner,widget_name"` pairs, e.g. `"GoogleDrive,GoogleDriveItem"`.

If you see `[!] Screen Recording Permissions not given`, grant the permission and restart.

## Step 2 — Add an alias to sketchybar

Add aliases in `sketchybarrc` (or a plugin script) just like any other item. They are
added with `--add alias` instead of `--add item`:

```bash
# Single-widget app — just the name
sketchybar --add alias "1Password" right

# Multi-widget app — "owner,widget_name"
sketchybar --add alias "GoogleDrive,GoogleDriveItem" right
```

Put these lines in your `sketchybarrc` where you want the aliases to appear. Position
(`left` / `center` / `right`) and the order in the config determine where they sit
in the bar.

## Step 3 — Style aliases like other items

Most pill styling **does not apply** (alias renders the captured pixels), but you can
still control spacing, padding, and click behavior like any item:

```bash
sketchybar --add alias "1Password" right \
           --set 1Password \
             padding_left=4 \
             padding_right=4 \
             alias.color=$(sketchybar --query bar | jq -r '.color')
```

- `alias.color` — tints the captured pixels (use the bar background color for
  "cut-out" style against a translucent bar).
- `padding_left` / `padding_right` — spacing around the alias, same as any item.

## Step 4 — (Optional) Hide the system menu bar

For full Omarchy / max screen real estate, autohide the native macOS menu bar:

`System Settings → Desktop & Dock → Menu bar → autohide`

Aliases remain visible in sketchybar while the native menubar is hidden. You keep
tray-app access without the system bar eating vertical space.

## Troubleshooting

| Symptom | Fix |
|---------|-----|
| `Screen Recording Permissions not given` | Grant permission, restart sketchybar |
| Alias shows blank after restart | Re-run `sketchybar --query default_menu_items` to verify the exact name |
| Click doesn't open the app menu | This happens when the alias position differs from the native one — try `align=right` and matching the native order |
| App not in query results but visible in menubar | Some apps (Bartender, Dozer, Hidden Bar) hide items — disable the hider, query again, then re-enable |
| Aliases flicker or lag | Each alias polls ~1/sec by default — too many aliases consume CPU. Limit to apps you actually need. |

## ItsyCal (calendar app) — fallback from custom date pill

We chose a custom date pill in the bar (`plugins/date.sh`) that runs
`open itsycal://` on click. If you ever want ItsyCal's own native widget
rendered inside the bar instead, alias it:

```bash
# Requires Screen Recording permission (System Settings → Privacy & Security)
# Discover the exact name first:
sketchybar --query default_menu_items | grep -i itsy
# → "Itsycal"  (or "ItsycalApp" — check the query output)

# Replace the custom date item with the alias:
sketchybar --add alias "Itsycal" right \
           --set Itsycal padding_left=4 padding_right=4
```

Note: aliased ItsyCal renders as captured pixels — pill background color and
Catppuccin Macchiato `icon.color` do NOT apply. The bar will show ItsyCal's
own widget exactly as it appears in the system menu bar. To revert, remove
the alias line and restore the `plugins/date.sh` item.

## Quick template

Drop this into `sketchybarrc` once you've queried the names you want:

```bash
# === macOS Menu Bar Aliases ===
# Requires Screen Recording permission (System Settings → Privacy & Security)
# Discover names:  sketchybar --query default_menu_items
# After granting permission, restart: brew services restart sketchybar
sketchybar --add alias "1Password" right \
           --set 1Password padding_left=3 padding_right=3
sketchybar --add alias "Bartender" right \
           --set Bartender padding_left=3 padding_right=3
```