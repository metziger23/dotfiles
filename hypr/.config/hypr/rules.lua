-- Window rules
-- https://wiki.hypr.land/configuring/core/rules/

-- com.gabm.satty (annotated screenshot tool)
hl.window_rule({
    name   = "satty",
    match  = { class = "com.gabm.satty" },
    float  = true,
    center = true,
    -- Set this to your leftmost monitor id, otherwise you have to move your cursor
    -- to the leftmost monitor before executing com.gabm.satty
    monitor = "1",
})

-- 2GIS / v4android / Qt QML apps → workspace D (silent)
hl.window_rule({
    name      = "2gis",
    match     = { class = "2GIS" },
    workspace = "19 silent",
})

hl.window_rule({
    name      = "v4android",
    match     = { class = "v4android" },
    workspace = "19 silent",
})

hl.window_rule({
    name      = "org-qt-project-qml",
    match     = { class = "org.qt-project.qml" },
    workspace = "19 silent",
    float     = true,
})

hl.window_rule({
    name      = "appQmlAppTemplate",
    match     = { class = "appQmlAppTemplate" },
    workspace = "19 silent",
    float     = true,
})

-- Mattermost → workspace R (silent)
hl.window_rule({
    name      = "mattermost",
    match     = { class = "com.Mattermost.Desktop" },
    workspace = "2 silent",
})

-- Helium → workspace S (silent)
hl.window_rule({
    name      = "helium",
    match     = { class = "helium" },
    workspace = "3 silent",
})

-- ktalk → workspace G (silent)
hl.window_rule({
    name      = "ktalk",
    match     = { class = "ktalk" },
    workspace = "5 silent",
})

-- FortiClient → workspace F (silent)
hl.window_rule({
    name      = "forticlient",
    match     = { class = "FortiClient" },
    workspace = "8 silent",
})

-- Ignore maximize requests from all apps
hl.window_rule({
    name          = "suppress-maximize-events",
    match         = { class = ".*" },
    suppress_event = "maximize",
})

-- Fix some dragging issues with XWayland
hl.window_rule({
    name  = "fix-xwayland-drags",
    match = {
        class      = "^$",
        title      = "^$",
        xwayland   = true,
        float      = true,
        fullscreen = false,
        pin        = false,
    },
    no_focus = true,
})

hl.window_rule({
  name = "Bitwarden Chrome extension",
  match = {
    class = ".*nngceckbapebfimnlniiiahkandclblb.*",
  },
  no_screen_share = true,
  float = true,
  center = true,
  monitor = "1",
})
