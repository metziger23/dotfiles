-- Autostart
-- https://wiki.hypr.land/configuring/core/autostart/

local ttyper = "kitty --class=kitty_ttyper --override font_size=32 -- ttyper --words 25 -l english1000"

hl.on("hyprland.start", function()
	hl.exec_cmd("systemctl --user start hyprpolkitagent")
	hl.exec_cmd("wl-paste --type text --watch cliphist store") -- Stores only text data
	hl.exec_cmd("wl-paste --type image --watch cliphist store") -- Stores only image data
	hl.exec_cmd("hyprpaper")
	hl.exec_cmd("quickshell")
	-- hl.exec_cmd("waybar")
	hl.exec_cmd("dunst")

	hl.exec_cmd("telegram-desktop", { workspace = "1 silent" })
	hl.exec_cmd("com.Mattermost.Desktop", { workspace = "2 silent" })
	-- hl.exec_cmd("gtk-launch zen.desktop", { workspace = "3 silent" })
	hl.exec_cmd("gtk-launch helium.desktop", { workspace = "3 silent" })
	hl.exec_cmd("kitty -- nvim -c Sv", { workspace = "4 silent" })
	hl.exec_cmd("ktalk", { workspace = "5 silent" })
	hl.exec_cmd(ttyper, { workspace = "9 silent" })
	hl.exec_cmd("gtk-launch forticlient", { workspace = "7 silent" })
end)
