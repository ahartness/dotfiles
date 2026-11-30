---@diagnostic disable: undefined-global

hl.on("hyprland.start", function()
	hl.exec_cmd("quickshell -n -c desktop-shell")
end)
