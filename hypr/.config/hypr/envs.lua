-- Environment variables
-- https://wiki.hypr.land/configuring/core/environment-variables/

hl.env("WAYSCRIBER_TRAY_FORCE_PIXMAP", "1")

-- Cursor size
hl.env("HYPRCURSOR_SIZE", "24")
hl.env("XCURSOR_THEME", "Adwaita")
hl.env("XCURSOR_SIZE", "24")

-- Force all apps to use Wayland
hl.env("GDK_SCALE", "2")
hl.env("GDK_BACKEND", "wayland,x11,*")
hl.env("QT_QPA_PLATFORM", "wayland;xcb")
hl.env("QT_STYLE_OVERRIDE", "kvantum")
hl.env("SDL_VIDEODRIVER", "wayland")
hl.env("MOZ_ENABLE_WAYLAND", "1")
hl.env("ELECTRON_OZONE_PLATFORM_HINT", "wayland")
hl.env("OZONE_PLATFORM", "wayland")
hl.env("XDG_SESSION_TYPE", "wayland")

-- Allow better support for screen sharing (Google Meet, Discord, etc)
hl.env("XDG_CURRENT_DESKTOP", "Hyprland")
hl.env("XDG_SESSION_DESKTOP", "Hyprland")

-- To make zenity not ugly
hl.env("GTK_THEME", "Adwaita:dark")

-- Don't show update on first launch
hl.config({
    ecosystem = {
        no_update_news = true,
    },
})