-- Monitors
-- https://wiki.hyprland.org/configuring/core/monitors/
-- List current monitors and resolutions possible: hyprctl monitors
-- You must relaunch Hyprland after changing any envs (use Super+Esc, then Relaunch)

hl.monitor({
    output   = "DP-1",
    mode     = "preferred",
    position = "0x0",
    scale    = "2",
})

hl.monitor({
    output   = "HDMI-A-1",
    mode     = "1920x1200",
    position = "480x1080",
    scale    = "2",
})

hl.config({
    xwayland = {
        force_zero_scaling = true,
        -- use_nearest_neighbor = true,
    },
})