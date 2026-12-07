---@diagnostic disable: undefined-global
-------------------------------
---- WINDOWS AND WORKSPACES ----
-------------------------------

---@diagnostic disable-next-line: unused-local
local suppressMaximizeRule = hl.window_rule({
	name = "suppress-maximize-events",
	match = { class = ".*" },
	suppress_event = "maximize",
})

hl.window_rule({
	name = "floating-localsend",
	match = { class = "localsend" },
	float = true,
	center = true,
	size = { 1000, 800 },
})

hl.window_rule({
	name = "quick-access-stay-focused",
	match = { title = "^(Quick Access)$" },
	stay_focused = true,
})

hl.window_rule({
	name = "firefox-picture-in-picture",
	match = {
		class = "([fF]irefox|org.mozilla.firefox)",
		initial_title = "Picture[- ]in[- ][Pp]icture",
	},
	float = true,
	pin = true,
	keep_aspect_ratio = true,
	move = { "(monitor_w-window_w-40)", "(monitor_h*0.04)" },
})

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

-- Hyprland has no minimize state, so keep Steam's blank helper window on an
-- inactive special workspace instead.
hl.window_rule({
	name = "hide-blank-steam-helper",
	match = {
		class = "^steam_app_default$",
		title = "^$",
		xwayland = true,
		float = true,
		fullscreen = false,
		pin = false,
	},
	workspace = "special:steam-hidden silent",
	no_initial_focus = true,
})

hl.window_rule({
	name = "move-hyprland-run",
	match = { class = "hyprland-run" },
	move = "20 monitor_h-120",
	float = true,
})

hl.window_rule({
	name = "qbittorrent secondary float",
	match = {
		class = "org.qbittorrent.qBittorrent",
		title = "negative:^(.*qBittorrent.*|Remove torrent\\(s\\)|Download from URLs)$",
	},
	float = true,
	center = true,
	size = { 1000, 800 },
})

-- Relative sizing example (60% of monitor width, 70% of monitor height):
-- size = { "monitor_w * 0.6", "monitor_h * 0.7" }
