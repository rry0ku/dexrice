hl.config({
    animations = {
        enabled = true,
    },
})

-- Ryoku-inspired critically-damped springs & crisp easing curves
hl.curve("ryokuSpring",  { type = "spring", mass = 1, stiffness = 260, damping = 28 })
hl.curve("ryokuMove",    { type = "spring", mass = 1, stiffness = 220, damping = 26 })
hl.curve("easeOutExpo",  { type = "bezier", points = { {0.16, 1}, {0.3, 1} } })
hl.curve("easeOutQuint", { type = "bezier", points = { {0.22, 1}, {0.36, 1} } })
hl.curve("quickOut",     { type = "bezier", points = { {0.25, 1}, {0.5, 1} } })
hl.curve("almostLinear", { type = "bezier", points = { {0.5, 0.5}, {0.75, 1} } })
hl.curve("liner",        { type = "bezier", points = { {1, 1}, {1, 1} } })

-- Windows: critically-damped popin on open, fast dissolve on close, fluid spring reflow
hl.animation({ leaf = "windows",       enabled = true, speed = 4.5, spring = "ryokuSpring" })
hl.animation({ leaf = "windowsIn",     enabled = true, speed = 4.2, spring = "ryokuSpring", style = "popin 85%" })
hl.animation({ leaf = "windowsOut",    enabled = true, speed = 4.2, bezier = "easeOutExpo",  style = "popin 75%" })
hl.animation({ leaf = "windowsMove",   enabled = true, speed = 4.5, spring = "ryokuMove",   style = "slide" })

-- Fades: crisp entrance, snappy exit (no lingering ghost windows)
hl.animation({ leaf = "fade",          enabled = true, speed = 3.0, bezier = "quickOut" })
hl.animation({ leaf = "fadeIn",        enabled = true, speed = 2.2, bezier = "almostLinear" })
hl.animation({ leaf = "fadeOut",       enabled = true, speed = 3.5, bezier = "almostLinear" })

-- Layers (DMS popouts, launcher, notifications)
hl.animation({ leaf = "layers",        enabled = true, speed = 3.8, bezier = "easeOutExpo" })
hl.animation({ leaf = "layersIn",      enabled = true, speed = 3.6, bezier = "easeOutExpo", style = "fade" })
hl.animation({ leaf = "layersOut",     enabled = true, speed = 1.8, bezier = "quickOut",    style = "fade" })
hl.animation({ leaf = "fadeLayersIn",  enabled = true, speed = 2.0, bezier = "almostLinear" })
hl.animation({ leaf = "fadeLayersOut", enabled = true, speed = 1.4, bezier = "almostLinear" })

-- Workspaces, borders & live zoom
hl.animation({ leaf = "workspaces",    enabled = true, speed = 5.2, bezier = "easeOutQuint", style = "slidefade 20%" })
hl.animation({ leaf = "workspacesIn",  enabled = true, speed = 5.2, bezier = "easeOutQuint", style = "slidefade 20%" })
hl.animation({ leaf = "workspacesOut", enabled = true, speed = 5.2, bezier = "easeOutQuint", style = "slidefade 20%" })
hl.animation({ leaf = "border",        enabled = true, speed = 4.0, bezier = "easeOutExpo" })
hl.animation({ leaf = "borderangle",   enabled = true, speed = 30,  bezier = "liner",       style = "once" })
hl.animation({ leaf = "zoomFactor",    enabled = true, speed = 5.5, bezier = "easeOutExpo" })
