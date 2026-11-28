-- Input
-- https://wiki.hypr.land/configuring/core/config-options/#input

hl.config({
    input = {
        -- Use multiple keyboard layouts and switch between them with Left Alt + Right Alt
        kb_layout  = "us,ru",
        kb_options  = "compose:caps,grp:shifts_toggle",

        -- Change speed of keyboard repeat
        repeat_rate = 35,
        repeat_delay = 200,

        -- Start with numlock on by default
        numlock_by_default = true,

        -- Increase sensitivity for mouse/trackpad (default: 0)
        sensitivity = -1,

        touchpad = {
            -- Use natural (inverse) scrolling
            -- natural_scroll = true,

            -- Use two-finger clicks for right-click instead of lower-right corner
            -- clickfinger_behavior = true,

            -- Control the speed of your scrolling
            scroll_factor = 0.4,
        },
    },
})

-- Per-device config
hl.device({
    name           = "apple-inc.-magic-trackpad",
    sensitivity    = 0,
    natural_scroll = true,
    scroll_factor  = 1,
})

hl.device({
    name           = "apple-inc.-magic-trackpad-1",
    sensitivity    = 0,
    natural_scroll = true,
    scroll_factor  = 1,
})

-- Enable touchpad gestures for changing workspaces
-- https://wiki.hyprland.org/configuring/core/gestures/
hl.gesture({
    fingers   = 3,
    direction = "left",
    action    = function()
        hl.dispatch(hl.dsp.exec_cmd("~/.config/hypr/scripts/switch-workspace-by-gesture.sh left"))
    end,
})

hl.gesture({
    fingers   = 3,
    direction = "right",
    action    = function()
        hl.dispatch(hl.dsp.exec_cmd("~/.config/hypr/scripts/switch-workspace-by-gesture.sh right"))
    end,
})