----------------
---- MONITORS ----
----------------

-- See https://wiki.hypr.land/Configuring/Monitors/

-- SET PRIMARY
hl.monitor({
	output = "DP-4",
	mode = "1920x1080@144.00",
	position = "0x0",
	scale = 1,
})

-- SET VERTICAL
hl.monitor({
	output = "DP-5",
	mode = "1920x1080@60.00",
	position = "-1080x-550",
	scale = 1,
	transform = 1,
})

-- SET TERCIARY
hl.monitor({
	output = "DP-6",
	mode = "1920x1080@60.00",
	position = "auto-right",
	scale = 1,
})

-- WORKSPACES TO MONITORS
hl.workspace_rule({
	workspace = "1",
	monitor = "DP-6",
	default = true,
})

hl.workspace_rule({
	workspace = "2",
	monitor = "DP-5",
	default = true,
})

hl.workspace_rule({
	workspace = "3",
	monitor = "DP-4",
	default = true,
})
