# Hyprland Configuration

Modular **Hyprland 0.57+** native Lua configuration by `pedronsadev`.

> **Note:** Hyprland 0.57 removed legacy `.conf` (`hyprlang`) support for the main compositor config. All compositor configuration now lives in `hyprland.lua` and `lua/`.

## Directory Structure

```text
~/.config/hypr/
├── hyprland.lua                # Main Lua configuration entry point
├── lua/
│   ├── variables.lua           # Application variables and modifiers (_G.*)
│   ├── colors.lua              # Centralized theme loader (~/.config/theme.lua)
│   ├── monitors.lua            # Monitor & workspace-to-monitor rules
│   ├── autostart.lua           # Startup processes (hl.on("hyprland.start", ...))
│   ├── environment.lua         # Environment variables (hl.env)
│   ├── visuals.lua             # Look & feel, layouts, curves, animations
│   ├── permissions.lua         # Portal / screencopy permissions
│   ├── keybinds/
│   │   ├── applications.lua    # App launchers, screenshot, clipboard, powermenu
│   │   ├── windows.lua         # Focus, movement, float, fullscreen, mouse drag
│   │   ├── workspaces.lua      # Workspaces 1-10, scratchpad, cycling
│   │   └── media.lua           # Volume, brightness, MPRIS playback
│   └── rules/
│       ├── input.lua           # Keyboard, mouse, touchpad, cursor settings
│       └── window-rules.lua    # Window rules (XWayland fixes, Unity dialogs, etc.)
├── scripts/
│   └── powermenu.sh            # Fuzzel-based power menu
└── utilities/
    ├── hypridle.conf           # Idle timeout & DPMS rules
    ├── hyprlock.conf           # Lock screen styling
    └── hyprpaper.conf          # Wallpaper configuration (v0.8+ block syntax)
```

## Key Bindings (`SUPER`)

### Applications
- `Super + Q` — Terminal (`alacritty`)
- `Super + E` — File Manager (`dolphin`)
- `Super + Space` — Application Launcher (`fuzzel`)
- `Super + B` — Web Browser (`firefox`)
- `Super + D` — Communications (`discord`)
- `Super + R` — Reload Waybar
- `Super + Shift + S` — Region Screenshot (`hyprshot`)
- `Super + A` / `Super + Shift + A` — Screen Annotation (`wayscriber` / freeze)
- `Super + Y` — Terminal File Manager (`yazi`)
- `Super + V` — Clipboard History (`cliphist` + `fuzzel`)
- `Super + Escape` / `Super + BackSpace` / `Super + Shift + E` — Power Menu
- `Super + C` — Close active window
- `Super + M` — Exit Hyprland (`hyprshutdown` / `hl.dsp.exit()`)

### Windows & Workspaces
- `Super + Return` — Fullscreen
- `Super + F` — Toggle floating
- `Super + P` — Pseudo-tile
- `Super + J` — Cycle master orientation
- `Super + Arrow Keys` — Move focus
- `Super + Shift + Arrow Keys` — Move window
- `Super + 1-9, 0` — Switch workspace 1-10
- `Super + Shift + 1-9, 0` — Move window to workspace 1-10
- `Super + W` / `Super + Shift + W` — Toggle / move to `magic` scratchpad
- `Super + Tab` — Switch to previous workspace
- `Super + Ctrl + Left/Right` — Relative workspace navigation

## Useful Commands (Hyprland 0.57+)

- `hyprctl reload` — Reload Lua configuration
- `hyprctl configerrors` — Show any configuration errors
- `hyprctl eval 'hl.config({ general = { border_size = 4 } })'` — Live-evaluate Lua config
- `hyprctl dispatch 'hl.dsp.window.float({ action = "toggle" })'` — Call a Lua dispatcher
- `hyprctl monitors` / `hyprctl activewindow` / `hyprctl clients` — Inspect state
