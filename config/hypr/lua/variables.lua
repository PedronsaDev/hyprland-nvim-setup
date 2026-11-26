-- ###################
-- ### VARIABLES ###
-- ###################

-- See https://wiki.hypr.land/Configuring/Keywords/

-- Set programs that you use
_G.terminal = "alacritty"
_G.fileManager = "dolphin"
_G.menu = "fuzzel"
_G.browser = "firefox"
_G.comms = "discord"
_G.reload_waybar = "pkill waybar; waybar &"

_G.printSc = "hyprshot -m region --clipboard-only"
_G.uFm = "yazi"
_G.powermenu = (os.getenv("HOME") or "") .. "/.config/hypr/scripts/powermenu.sh"
_G.wayscriber = (os.getenv("HOME") or "") .. "/.local/bin/wayscriber-toggle"
_G.mainMod = "SUPER"

