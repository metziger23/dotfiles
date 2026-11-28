-- Autostart
-- https://wiki.hypr.land/configuring/core/autostart/

local ttyper = "kitty --class=kitty_ttyper --override font_size=32 -- ttyper --words 25 -l cpp"

hl.on("hyprland.start", function()
    hl.exec_cmd("systemctl --user start hyprpolkitagent")
    hl.exec_cmd("wl-paste --type text --watch cliphist store")  -- Stores only text data
    hl.exec_cmd("wl-paste --type image --watch cliphist store") -- Stores only image data
    hl.exec_cmd("hyprpaper")
    hl.exec_cmd("quickshell")
    -- hl.exec_cmd("waybar")
    hl.exec_cmd("dunst")

    hl.exec_cmd("telegram-desktop", { workspace = "name:A silent" })
    hl.exec_cmd("mattermost-desktop", { workspace = "name:R silent" })
    -- hl.exec_cmd("gtk-launch zen.desktop", { workspace = "name:S silent" })
    hl.exec_cmd("gtk-launch helium.desktop", { workspace = "name:S silent" })
    hl.exec_cmd("kitty", { workspace = "name:T silent" })
    hl.exec_cmd("ktalk", { workspace = "name:G silent" })
    hl.exec_cmd(ttyper, { workspace = "name:P silent" })
    hl.exec_cmd("gtk-launch forticlient", { workspace = "name:W silent" })
end)