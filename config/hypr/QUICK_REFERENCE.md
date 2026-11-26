# Hyprland 0.57+ Lua Configuration — Quick Reference

## Common Commands

```bash
# Reload configuration
hyprctl reload

# Check for config errors
hyprctl configerrors

# Inspect monitors, workspaces, windows, keybinds
hyprctl monitors
hyprctl workspaces
hyprctl activewindow
hyprctl clients
hyprctl binds

# Evaluate Lua dynamically (replaces legacy `hyprctl keyword`)
hyprctl eval 'hl.config({ general = { border_size = 4 } })'
hyprctl eval 'hl.bind("SUPER + K", hl.dsp.exec_cmd("notify-send test"))'

# Dispatch using Hyprland 0.57+ Lua syntax
hyprctl dispatch 'hl.dsp.exec_cmd("alacritty")'
hyprctl dispatch 'hl.dsp.window.float({ action = "toggle" })'
hyprctl dispatch 'hl.dsp.window.move({ workspace = 1 })'
hyprctl dispatch 'hl.dsp.dpms({ action = "on" })'
hyprctl dispatch 'hl.dsp.exit()'
```

## File Locations

| Config | Location |
| :--- | :--- |
| Main Entry | `~/.config/hypr/hyprland.lua` |
| Variables | `~/.config/hypr/lua/variables.lua` |
| Monitors | `~/.config/hypr/lua/monitors.lua` |
| Autostart | `~/.config/hypr/lua/autostart.lua` |
| Visuals | `~/.config/hypr/lua/visuals.lua` |
| Input | `~/.config/hypr/lua/rules/input.lua` |
| Window Rules | `~/.config/hypr/lua/rules/window-rules.lua` |
| Keybinds | `~/.config/hypr/lua/keybinds/*.lua` |
| Wallpaper | `~/.config/hypr/utilities/hyprpaper.conf` |
| Lock Screen | `~/.config/hypr/utilities/hyprlock.conf` |
| Idle | `~/.config/hypr/utilities/hypridle.conf` |

## Common Lua Snippets

### Keybinding
```lua
hl.bind(_G.mainMod .. " + K", hl.dsp.exec_cmd("notify-send 'Hello'"))
hl.bind("XF86AudioRaiseVolume", hl.dsp.exec_cmd("wpctl set-volume -l 1.5 @DEFAULT_AUDIO_SINK@ 5%+"), {
	locked = true,
	repeating = true,
})
```

### Window Rule
```lua
hl.window_rule({
	name = "my-floating-app",
	match = { class = "^(MyApp)$" },
	float = true,
})
```

### LuaLS Type Stubs
Hyprland ships official LuaLS type annotations at `/usr/share/hypr/stubs/hl.meta.lua`.
