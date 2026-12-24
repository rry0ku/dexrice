local config_dir = (os.getenv("HOME") or "") .. "/.config/hypr"
package.path = table.concat({
	config_dir .. "/?.lua",
	config_dir .. "/?/init.lua",
	package.path,
}, ";")

-- Clear cached modules so they re-execute on reload (ensures binds/rules re-register)
for _, mod in ipairs({
	"monitors",
	"inputs",
	"keybind",
	"windowrules",
	"animations",
	"hyprland-gui",
	"themes.theme",
	"dms.colors",
	"dms.layout",
	"dms.windowrules",
	"dms.binds",
	"dms.binds-user",
}) do
	package.loaded[mod] = nil
end

require("monitors")
require("startup")
require("inputs")
require("keybind")
require("windowrules")
require("themes.theme")

hl.config({
	dwindle = {
		preserve_split = true,
	},
	master = {
		new_status = "master",
	},
	misc = {
		vrr = 0,
		disable_hyprland_logo = true,
		disable_splash_rendering = true,
		force_default_wallpaper = 0,
		anr_missed_pings = 5,
		allow_session_lock_restore = true,
	},
	xwayland = {
		force_zero_scaling = true,
	},
	general = {
		snap = {
			enabled = true,
		},
	},
})

-- HyprMod managed settings
require("hyprland-gui")
require("animations")

-- DMS Include Configs
require("dms.colors")
require("dms.layout")
require("dms.windowrules")
require("dms.binds")
require("dms.binds-user")

-- Persistent layout overrides (survives DMS regenerating dms/layout.lua)
hl.config({
	general = {
		gaps_in = 2,
		gaps_out = 2,
	},
	decoration = {
		rounding = 0,
	},
})
