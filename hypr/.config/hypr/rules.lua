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
    workspace = "name:D silent",
})

hl.window_rule({
    name      = "v4android",
    match     = { class = "v4android" },
    workspace = "name:D silent",
})

hl.window_rule({
    name      = "org-qt-project-qml",
    match     = { class = "org.qt-project.qml" },
    workspace = "name:D silent",
    float     = true,
})

hl.window_rule({
    name      = "appQmlAppTemplate",
    match     = { class = "appQmlAppTemplate" },
    workspace = "name:D silent",
    float     = true,
})

-- Mattermost → workspace R (silent)
hl.window_rule({
    name      = "mattermost",
    match     = { class = "Mattermost.Desktop" },
    workspace = "name:R silent",
})

-- Helium → workspace S (silent)
hl.window_rule({
    name      = "helium",
    match     = { class = "helium" },
    workspace = "name:S silent",
})

-- ktalk → workspace G (silent)
hl.window_rule({
    name      = "ktalk",
    match     = { class = "ktalk" },
    workspace = "name:G silent",
})

-- FortiClient → workspace F (silent)
hl.window_rule({
    name      = "forticlient",
    match     = { class = "FortiClient" },
    workspace = "name:F silent",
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