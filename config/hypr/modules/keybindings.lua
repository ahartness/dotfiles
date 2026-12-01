---@diagnostic disable: undefined-global
---------------------
---- KEYBINDINGS ----
---------------------

local programs = require("modules.programs")
local mainMod = "SUPER"
local shellIpc = "quickshell -c desktop-shell ipc call shell "

hl.bind(mainMod .. " + SPACE", hl.dsp.exec_cmd(shellIpc .. [[toggle omarchy.menu '{"menu":"root"}']]), { description = "Command menu" })
hl.bind(mainMod .. " + SHIFT + SPACE", hl.dsp.exec_cmd(shellIpc .. "apps"), { description = "Application launcher" })

hl.bind(mainMod .. " + CTRL + E", hl.dsp.exec_cmd(shellIpc .. "toggle omarchy.emojis '{}'"), { description = "Emoji picker" })
hl.bind(mainMod .. " + CTRL + V", hl.dsp.exec_cmd(shellIpc .. "clipboard"), { description = "Clipboard history" })
hl.bind(mainMod .. " + SHIFT + Q", hl.dsp.exec_cmd(shellIpc .. "session"))
hl.bind(mainMod .. " + ALT + L", hl.dsp.exec_cmd("swaylock"))

-- Program Launching
hl.bind(mainMod .. " + Return", hl.dsp.exec_cmd(programs.terminal))
hl.bind(mainMod .. " + SHIFT + Return", hl.dsp.exec_cmd(programs.browser))
hl.bind(mainMod .. " + E", hl.dsp.exec_cmd(programs.fileManager))
hl.bind(mainMod .. " + O", hl.dsp.exec_cmd(programs.notes))
hl.bind(mainMod .. " + M", hl.dsp.exec_cmd(programs.mail))
hl.bind(mainMod .. " + BACKSLASH", hl.dsp.exec_cmd(programs.passwords .. " --quick-access"))
hl.bind(mainMod .. " + SHIFT + BACKSLASH", hl.dsp.exec_cmd(programs.passwords .. " --toggle"))

hl.bind(mainMod .. " + Q", hl.dsp.window.close())

-- Removing Pseduo Bind, I never use this
-- hl.bind(mainMod .. " + P", hl.dsp.window.pseudo())
hl.bind(mainMod .. " + P", hl.dsp.window.float({ action = "toggle" }))

-- Simple maximize bind (known bug where this does not work on scrolling layout)
hl.bind(mainMod .. " + F", hl.dsp.window.fullscreen({ mode = "maximized", state = "toggle" }))

-- Workaround function for scrolling layout, revert to above is using dwindle
-- hl.bind(mainMod .. " + F", function()
-- 	hl.dispatch(hl.dsp.layout("colresize +conf"))
-- 	hl.dispatch(hl.dsp.layout("focus r"))
-- 	hl.dispatch(hl.dsp.layout("focus l"))
-- end, { description = "Toggle active window to maximized (scrolling)" })
hl.bind(mainMod .. " + SHIFT + F", hl.dsp.window.fullscreen({ mode = "fullscreen", action = "toggle" }))

hl.bind(mainMod .. " + SHIFT + M", hl.dsp.exit())

-- Open the editor only after a region was selected and captured successfully.
hl.bind(mainMod .. " + SHIFT + S", hl.dsp.exec_cmd([[
	region=$(slurp) || exit 0
	[ -n "$region" ] || exit 0
	image=$(mktemp) || exit 1
	trap 'rm -f "$image"' EXIT
	grim -g "$region" "$image" && swappy -f "$image"
]]), { description = "Edit a screenshot region" })

-- Require a modifier to avoid accidental region selection from Print alone.
hl.bind(mainMod .. " + PRINT", hl.dsp.exec_cmd([[
	region=$(slurp) || exit 0
	[ -n "$region" ] || exit 0
	image=$(mktemp) || exit 1
	trap 'rm -f "$image"' EXIT
	grim -g "$region" "$image" && wl-copy --type image/png < "$image"
]]), { description = "Copy a screenshot region to the clipboard" })

-- Window Management
hl.bind(mainMod .. " + H", hl.dsp.focus({ direction = "left" }))
hl.bind(mainMod .. " + L", hl.dsp.focus({ direction = "right" }))
hl.bind(mainMod .. " + K", hl.dsp.focus({ direction = "up" }))
hl.bind(mainMod .. " + J", hl.dsp.focus({ direction = "down" }))
hl.bind(mainMod .. " + SHIFT + H", hl.dsp.window.move({ direction = "left" }))
hl.bind(mainMod .. " + SHIFT + J", hl.dsp.window.move({ direction = "down" }))
hl.bind(mainMod .. " + SHIFT + K", hl.dsp.window.move({ direction = "up" }))
hl.bind(mainMod .. " + SHIFT + L", hl.dsp.window.move({ direction = "right" }))

-- Window Swapping
hl.bind(mainMod .. " + CTRL + H", hl.dsp.window.swap({ direction = "left" }))
hl.bind(mainMod .. " + CTRL + L", hl.dsp.window.swap({ direction = "right" }))

for i = 1, 10 do
	local key = i % 10
	hl.bind(mainMod .. " + " .. key, hl.dsp.focus({ workspace = i }))
	hl.bind(mainMod .. " + SHIFT + " .. key, hl.dsp.window.move({ workspace = i }))
end

-- Window Resizing
hl.bind(mainMod .. " + equal", hl.dsp.layout("colresize +0.1"), { repeating = true })
hl.bind(mainMod .. " + minus", hl.dsp.layout("colresize -0.1"), { repeating = true })
hl.bind(mainMod .. " + SHIFT + equal", hl.dsp.window.resize({ x = 0, y = 20, relative = true }), { repeating = true })
hl.bind(mainMod .. " + SHIFT + minus", hl.dsp.window.resize({ x = 0, y = -20, relative = true }), { repeating = true })

hl.bind(mainMod .. " + mouse:272", hl.dsp.window.drag(), { mouse = true })
hl.bind(mainMod .. " + mouse:273", hl.dsp.window.resize(), { mouse = true })

hl.bind(
	"XF86AudioRaiseVolume",
	hl.dsp.exec_cmd("wpctl set-volume -l 1 @DEFAULT_AUDIO_SINK@ 5%+"),
	{ locked = true, repeating = true }
)
hl.bind(
	"XF86AudioLowerVolume",
	hl.dsp.exec_cmd("wpctl set-volume @DEFAULT_AUDIO_SINK@ 5%-"),
	{ locked = true, repeating = true }
)
hl.bind(
	"XF86AudioMute",
	hl.dsp.exec_cmd("wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle"),
	{ locked = true, repeating = true }
)
hl.bind(
	"XF86AudioMicMute",
	hl.dsp.exec_cmd("wpctl set-mute @DEFAULT_AUDIO_SOURCE@ toggle"),
	{ locked = true, repeating = true }
)
hl.bind("XF86MonBrightnessUp", hl.dsp.exec_cmd("brightnessctl -e4 -n2 set 5%+"), { locked = true, repeating = true })
hl.bind("XF86MonBrightnessDown", hl.dsp.exec_cmd("brightnessctl -e4 -n2 set 5%-"), { locked = true, repeating = true })
hl.bind("XF86AudioNext", hl.dsp.exec_cmd("playerctl next"), { locked = true })
hl.bind("XF86AudioPause", hl.dsp.exec_cmd("playerctl play-pause"), { locked = true })
hl.bind("XF86AudioPlay", hl.dsp.exec_cmd("playerctl play-pause"), { locked = true })
hl.bind("XF86AudioPrev", hl.dsp.exec_cmd("playerctl previous"), { locked = true })
