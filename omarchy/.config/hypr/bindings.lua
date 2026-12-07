-- Omarchy 4.x Hyprland bindings — macOS-aligned shortcuts
-- Keeps physical modifiers as-is (SUPER = Win/Cmd, CTRL untouched for terminal sanity).
-- Omarchy already provides SUPER+C/V/X for universal copy/paste/cut.

-- Unbind Omarchy defaults that conflict with macOS muscle memory
hl.unbind("SUPER", "W")
hl.unbind("SUPER", "Q")

-- Window lifecycle (Cmd+Q quits window, Cmd+W closes tab)
o.bind("SUPER", "Q", "Close window", "killactive")
o.bind("SUPER", "W", "Close tab", "sendshortcut, CTRL, W,")

-- Window & app navigation
o.bind("SUPER", "TAB", "Cycle windows", "cyclenext")
o.bind("SUPER SHIFT", "TAB", "Cycle windows (reverse)", "cyclenext, prev")
o.bind("SUPER", "F", "Toggle fullscreen", "fullscreen, 0")
o.bind("SUPER", "M", "Toggle scratchpad / minimize", "movetoworkspacesilent, special:minimized")
o.bind("SUPER SHIFT", "M", "Show minimized windows", "togglespecialworkspace, minimized")

-- Spotlight-style app launcher (SUPER+Space)
o.bind("SUPER", "SPACE", "App launcher", "exec, omarchy-launch-walker")

-- macOS-style screenshots
o.bind("SUPER SHIFT", "3", "Screenshot (full screen)", "exec, omarchy-cmd-screenshot output")
o.bind("SUPER SHIFT", "4", "Screenshot (region)", "exec, omarchy-cmd-screenshot")
o.bind("SUPER SHIFT", "5", "Screen recording menu", "exec, omarchy-cmd-screenrecord")

-- Workspaces (SUPER+1..9 switch, SUPER+SHIFT+1..9 move)
for i = 1, 9 do
  o.bind("SUPER", tostring(i), "Workspace " .. i, "workspace, " .. i)
  o.bind("SUPER SHIFT", tostring(i), "Move to workspace " .. i, "movetoworkspace, " .. i)
end

-- Optional: if you ever switch to a Mac-layout keyboard on Linux and want
-- physical Alt and Super swapped, add this to ~/.config/hypr/input.lua:
--   input = { kb_options = "altwin:swap_lalt_lwin" }
