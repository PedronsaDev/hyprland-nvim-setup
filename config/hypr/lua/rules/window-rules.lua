------------------------------
--- WINDOWS AND WORKSPACES ---
------------------------------

-- See https://wiki.hypr.land/configuring/core/rules/ for more

-- Ignore maximize requests from all apps.
hl.window_rule({
	name = "suppress-maximize-events",
	match = { class = ".*" },
	suppress_event = "maximize",
})

-- Fix some dragging issues with XWayland
hl.window_rule({
	name = "fix-xwayland-drags",
	match = {
		class = "^$",
		title = "^$",
		xwayland = true,
		float = true,
		fullscreen = false,
		pin = false,
	},
	no_focus = true,
})

-- Hyprland-run windowrule
hl.window_rule({
	name = "move-hyprland-run",
	match = { class = "hyprland-run" },
	move = "20 monitor_h-120",
	float = true,
})

-- Unity Hub
hl.window_rule({
	name = "unity-hub",
	match = { class = "^(unityhub)$" },
	float = true,
})

-- Unity Editor floating dialogs and progress popups
hl.window_rule({
	name = "unity-dialogs",
	match = {
		class = "^(Unity)$",
		title = "^(Hold On.*|Importing.*|Progress.*|Color|Preferences|Project Settings|Package Manager|Build Settings|Open Project)$",
	},
	float = true,
})

-- Unity Editor popups and subwindows
hl.window_rule({
	name = "unity-subwindows",
	match = {
		class = "^(Unity)$",
		title = "^(UnityEditor\\..*)$",
	},
	float = true,
})

-- Special workspace inset (replaces deprecated master.special_scale_factor)
hl.workspace_rule({
	workspace = "s[true]",
	gaps_out = 40,
})
