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
hl.gesture({
  fingers = 3,
  direction = "horizontal",
  action = "workspace"
})

hl.gesture({
	fingers = 3,
	direction = "up",
	action = function()
		hl.dispatch(hl.dsp.send_shortcut({ mods = "CTRL", key = "Tab", window = "activewindow" }))
	end,
})

hl.gesture({
	fingers = 3,
	direction = "down",
	action = function()
		hl.dispatch(hl.dsp.send_shortcut({ mods = "CTRL|SHIFT", key = "Tab", window = "activewindow" }))
	end,
})
