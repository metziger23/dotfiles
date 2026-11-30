-- Keybindings
-- https://wiki.hypr.land/configuring/core/binds/

local terminal    = "kitty"
local menu        = "rofi -modi drun -show drun -show-icons"
local powermenu   = "~/.config/hypr/scripts/rofi-power-menu.sh"
local clipboard   = "rofi -modi clipboard:~/.config/rofi/cliphist-rofi-img -show clipboard -show-icons"

-------------------
-- Resize submap ---
-------------------

hl.bind("Super_L + r", hl.dsp.submap("resize"))

hl.define_submap("resize", function()
    hl.bind("Super_L + r", hl.dsp.submap("reset"))
    hl.bind("left",    hl.dsp.window.resize({ relative = true, x = -30, y = 0 }),  { repeating = true })
    hl.bind("down",    hl.dsp.window.resize({ relative = true, x = 0,   y = 30 }), { repeating = true })
    hl.bind("up",      hl.dsp.window.resize({ relative = true, x = 0,   y = -30 }), { repeating = true })
    hl.bind("right",   hl.dsp.window.resize({ relative = true, x = 30,  y = 0 }),  { repeating = true })
    hl.bind("n",       hl.dsp.window.resize({ relative = true, x = -30, y = 0 }),  { repeating = true })
    hl.bind("e",       hl.dsp.window.resize({ relative = true, x = 0,   y = 30 }), { repeating = true })
    hl.bind("i",       hl.dsp.window.resize({ relative = true, x = 0,   y = -30 }), { repeating = true })
    hl.bind("o",       hl.dsp.window.resize({ relative = true, x = 30,  y = 0 }),  { repeating = true })
    hl.bind("Return",  hl.dsp.submap("reset"))
    hl.bind("Escape",  hl.dsp.submap("reset"))
end)

----------------------------
-- General keybindings -----
----------------------------

hl.bind("Super_L + p", hl.dsp.exec_cmd("~/.config/hypr/scripts/change-default-audio-sink-rofi.sh"))
hl.bind("Super_L + v", hl.dsp.exec_cmd("~/.config/hypr/scripts/toggle-openfortivpn.sh"))
hl.bind("Super_L + q", hl.dsp.exec_cmd("rofi -show power-menu -modi power-menu:" .. powermenu))

hl.bind("SUPER + Return", hl.dsp.exec_cmd(terminal))
hl.bind("SUPER + space",  hl.dsp.exec_cmd(menu))
hl.bind("SUPER + Escape", hl.dsp.exec_cmd("rofi -show window -show-icons"))

-- binds = Super_L, x, exec, ~/Tools/scripts/record-screen.sh  -- FIXME:
hl.bind("Super_L + k", hl.dsp.exec_cmd("pkexec shutdown now"))
hl.bind("Super_L + t", hl.dsp.layout("togglesplit"))
hl.bind("Super_L + f", hl.dsp.window.fullscreen())
hl.bind("Super_L + c", hl.dsp.exec_cmd(clipboard))
hl.bind("Super_L + w", hl.dsp.window.close())
hl.bind("Super_L + z", hl.dsp.exec_cmd("pkill -SIGUSR1 wayscriber"))
hl.bind("Super_L + b", hl.dsp.exec_cmd("rofi-rbw"))
hl.bind("Super_L + g", hl.dsp.window.float({ action = "toggle" }))
hl.bind("Shift_L + Super_L + g", hl.dsp.exec_cmd("~/.config/hypr/scripts/cycle-floating-tiled.sh"))

-- Screenshots
hl.bind("Super_L + s",                  hl.dsp.exec_cmd("hyprshot --freeze -m region --clipboard-only"))
hl.bind("Super_L + Shift_L + s",       hl.dsp.exec_cmd("hyprshot --freeze -m region"))
hl.bind("Super_L + Control_L + s",     hl.dsp.exec_cmd("hyprshot --freeze -m window --clipboard-only"))
hl.bind("Super_L + Shift_L + Control_L + s", hl.dsp.exec_cmd("hyprshot --freeze -m window"))
hl.bind("Super_L + Alt_L + s",          hl.dsp.exec_cmd("hyprshot --freeze -m output --clipboard-only"))
hl.bind("Super_L + Alt_L + Shift_L + s", hl.dsp.exec_cmd("hyprshot --freeze -m output"))

-- Annotated Screenshots
hl.bind("Super_L + a",                       hl.dsp.exec_cmd("hyprshot --freeze -m region --clipboard-only --raw | satty --filename -"))
hl.bind("Super_L + Shift_L + a",            hl.dsp.exec_cmd("hyprshot --freeze -m region --raw | satty --filename -"))
hl.bind("Super_L + Control_L + a",          hl.dsp.exec_cmd("hyprshot --freeze -m window --clipboard-only --raw | satty --filename -"))
hl.bind("Super_L + Shift_L + Control_L + a", hl.dsp.exec_cmd("hyprshot --freeze -m window --raw | satty --filename -"))
hl.bind("Super_L + Alt_L + a",               hl.dsp.exec_cmd("hyprshot --freeze -m output --clipboard-only --raw | satty --filename -"))
hl.bind("Super_L + Alt_L + Shift_L + a",      hl.dsp.exec_cmd("hyprshot --freeze -m output --raw | satty --filename -"))

-- Scroll through existing workspaces with mainMod + scroll
hl.bind("SUPER + mouse_down", hl.dsp.focus({ workspace = "e+1" }))
hl.bind("SUPER + mouse_up",   hl.dsp.focus({ workspace = "e-1" }))

-- Move/resize windows with mainMod + LMB/RMB and dragging
hl.bind("SUPER + mouse:272", hl.dsp.window.drag(),   { mouse = true })
hl.bind("SUPER + mouse:273", hl.dsp.window.resize(), { mouse = true })

----------------------------
-- Multimedia keys ----------
----------------------------

-- Laptop multimedia keys for volume
hl.bind("XF86AudioRaiseVolume", hl.dsp.exec_cmd("wpctl set-volume -l 1 @DEFAULT_AUDIO_SINK@ 5%+"),  { locked = true, repeating = true })
hl.bind("XF86AudioLowerVolume", hl.dsp.exec_cmd("wpctl set-volume @DEFAULT_AUDIO_SINK@ 5%-"),        { locked = true, repeating = true })
hl.bind("XF86AudioMute",        hl.dsp.exec_cmd("wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle"),       { locked = true, repeating = true })
hl.bind("XF86AudioMicMute",     hl.dsp.exec_cmd("wpctl set-mute @DEFAULT_AUDIO_SOURCE@ toggle"),     { locked = true, repeating = true })

-- Requires playerctl
hl.bind("XF86AudioNext",  hl.dsp.exec_cmd("playerctl next"),       { locked = true })
hl.bind("XF86AudioPause", hl.dsp.exec_cmd("playerctl play-pause"), { locked = true })
hl.bind("XF86AudioPlay",  hl.dsp.exec_cmd("playerctl play-pause"), { locked = true })
hl.bind("XF86AudioPrev",  hl.dsp.exec_cmd("playerctl previous"),   { locked = true })

----------------------------
-- Focus & swap -------------
----------------------------

-- Move focus with Super_R + arrow keys
hl.bind("Super_R + left",  hl.dsp.focus({ direction = "left" }))
hl.bind("Super_R + right", hl.dsp.focus({ direction = "right" }))
hl.bind("Super_R + up",    hl.dsp.focus({ direction = "up" }))
hl.bind("Super_R + down",  hl.dsp.focus({ direction = "down" }))

-- Swap window with Super_R + Control + arrow keys
hl.bind("Super_R + Control_L + left",  hl.dsp.window.swap({ direction = "left" }))
hl.bind("Super_R + Control_L + right", hl.dsp.window.swap({ direction = "right" }))
hl.bind("Super_R + Control_L + up",    hl.dsp.window.swap({ direction = "up" }))
hl.bind("Super_R + Control_L + down",  hl.dsp.window.swap({ direction = "down" }))

-- Move focus with Super_R + neio
hl.bind("Super_R + N", hl.dsp.focus({ direction = "left" }))
hl.bind("Super_R + E", hl.dsp.focus({ direction = "down" }))
hl.bind("Super_R + I", hl.dsp.focus({ direction = "up" }))
hl.bind("Super_R + O", hl.dsp.focus({ direction = "right" }))

-- Swap window with Super_R + Control + neio
hl.bind("Super_R + Control_L + N", hl.dsp.window.swap({ direction = "left" }))
hl.bind("Super_R + Control_L + E", hl.dsp.window.swap({ direction = "down" }))
hl.bind("Super_R + Control_L + I", hl.dsp.window.swap({ direction = "up" }))
hl.bind("Super_R + Control_L + O", hl.dsp.window.swap({ direction = "right" }))

----------------------------
-- Workspace switching ------
----------------------------

-- Workspace key → workspace ID
local workspaces = {
    Q = "6",
    W = "7",
    F = "8",
    P = "9",
    B = "10",
    A = "1",
    R = "2",
    S = "3",
    T = "4",
    G = "5",

    Z = "16",
    X = "17",
    C = "18",
    D = "19",
    V = "20",

    J = "11",
    L = "12",
    U = "13",
    Y = "14",
    M = "15",

    K = "21",
    H = "22",
}

-- Switch to workspace with Super_R + letter
for key, workspace in pairs(workspaces) do
    hl.bind(
        "Super_R + " .. key,
        hl.dsp.focus({ workspace = workspace }),
        { description = "Switch to workspace " .. key }
    )
end

-- Move window to workspace with Super_R + Control_L + letter
for key, workspace in pairs(workspaces) do
    hl.bind(
        "Super_R + Control_L + " .. key,
        hl.dsp.window.move({ workspace = workspace }),
        { description = "Move window to workspace " .. key }
    )
end
