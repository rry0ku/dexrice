local scrPath = (os.getenv("HOME") or "") .. "/.config/hypr/Scripts"
local mainMod = "SUPER"
local TERMINAL = "kitty"
local EDITOR = "zed"
local EXPLORER = "luciole"
local BROWSER = scrPath .. "/browser-launcher.sh"
local BROWSER_PRIVATE = BROWSER .. " private"
local PRISM = scrPath .. "/prism-launcher.sh"
local DISCORD = scrPath .. "/discord-launcher.sh"

local KEY = {
	TERMINAL = ("%s + RETURN"):format(mainMod),
	EXPLORER = ("%s + E"):format(mainMod),
	EDITOR = ("%s + C"):format(mainMod),
	BROWSER = ("%s + B"):format(mainMod),
	BROWSER_PRIVATE = ("%s + SHIFT + B"):format(mainMod),
	LAUNCHER = ("%s + SPACE"):format(mainMod),
	SPOTLIGHT_BAR = "ALT + SPACE",
	LOCK = ("%s + L"):format(mainMod),
	LOCK_ALT = ("%s + ALT + L"):format(mainMod),
	SETTINGS = ("%s + T"):format(mainMod),
	SETTINGS_ALT = ("%s + comma"):format(mainMod),
	POWERMENU = ("%s + Escape"):format(mainMod),
	CHEATSHEET = ("%s + H"):format(mainMod),
	CHEATSHEET_ALT = ("%s + K"):format(mainMod),
	NOTIFICATIONS = ("%s + N"):format(mainMod),
	CONTROL_CENTER = ("%s + SHIFT + N"):format(mainMod),
	CLIPBOARD = ("%s + V"):format(mainMod),
	PROCESS_LIST = ("%s + M"):format(mainMod),
	PROCESS_LIST_ALT = ("%s + SHIFT + Escape"):format(mainMod),
	WALLPAPER = ("%s + Y"):format(mainMod),
	THEME_TOGGLE = ("%s + SHIFT + T"):format(mainMod),
	OVERVIEW = ("%s + tab"):format(mainMod),
	WORKSPACE_NEXT_MONITOR = ("%s + grave"):format(mainMod),
	STEAM = ("%s + S"):format(mainMod),
	VIDEO = ("%s + SHIFT + V"):format(mainMod),
	PRISM = ("%s + P"):format(mainMod),
	DISCORD = ("%s + D"):format(mainMod),

	CLOSE = ("%s + Q"):format(mainMod),
	FLOAT = ("%s + W"):format(mainMod),
	FULLSCREEN = ("%s + F"):format(mainMod),

	WORKSPACE_PREV_MONITOR = ("%s + SHIFT + grave"):format(mainMod),

	FOCUS_LEFT = ("%s + left"):format(mainMod),
	FOCUS_RIGHT = ("%s + right"):format(mainMod),
	FOCUS_UP = ("%s + up"):format(mainMod),
	FOCUS_DOWN = ("%s + down"):format(mainMod),

	RESIZE_RIGHT = ("%s + SHIFT + right"):format(mainMod),
	RESIZE_LEFT = ("%s + SHIFT + left"):format(mainMod),
	RESIZE_UP = ("%s + SHIFT + up"):format(mainMod),
	RESIZE_DOWN = ("%s + SHIFT + down"):format(mainMod),

	MOVE_SWAP_LEFT = ("%s + SHIFT + CTRL + left"):format(mainMod),
	MOVE_SWAP_RIGHT = ("%s + SHIFT + CTRL + right"):format(mainMod),
	MOVE_SWAP_UP = ("%s + SHIFT + CTRL + up"):format(mainMod),
	MOVE_SWAP_DOWN = ("%s + SHIFT + CTRL + down"):format(mainMod),

	SHOT_WINDOW = ("%s + PRINT"):format(mainMod),
	SHOT_ANNOTATE = ("%s + A"):format(mainMod),

	WORKSPACE_NEXT = ("%s + CTRL + right"):format(mainMod),
	WORKSPACE_PREV = ("%s + CTRL + left"):format(mainMod),
	WORKSPACE_EMPTY = ("%s + CTRL + down"):format(mainMod),

	MOVE_TO_NEXT_WORKSPACE = ("%s + CTRL + ALT + right"):format(mainMod),
	MOVE_TO_PREV_WORKSPACE = ("%s + CTRL + ALT + left"):format(mainMod),

	MOUSE_DRAG = ("%s + mouse:272"):format(mainMod),
	MOUSE_RESIZE = ("%s + mouse:273"):format(mainMod),
	RESIZE_MODE = ("%s + X"):format(mainMod),

	ZOOM_IN_MOUSE = ("%s + mouse_up"):format(mainMod),
	ZOOM_OUT_MOUSE = ("%s + mouse_down"):format(mainMod),
	ZOOM_BLOCK_LEFT = ("%s + mouse_left"):format(mainMod),
	ZOOM_BLOCK_RIGHT = ("%s + mouse_right"):format(mainMod),
	ZOOM_RESET_MOUSE = ("%s + mouse:274"):format(mainMod),
	ZOOM_IN_KEY = ("%s + equal"):format(mainMod),
	ZOOM_OUT_KEY = ("%s + minus"):format(mainMod),
	ZOOM_RESET_KEY = ("%s + CTRL + 0"):format(mainMod),
}

-- 1. Applications & DMS Shell Controls
hl.bind(KEY.TERMINAL, hl.dsp.exec_cmd(TERMINAL), { description = "Terminal" })
hl.bind(KEY.EXPLORER, hl.dsp.exec_cmd(EXPLORER), { description = "File manager" })
hl.bind(KEY.EDITOR, hl.dsp.exec_cmd(EDITOR), { description = "Code editor" })
hl.bind(KEY.BROWSER, hl.dsp.exec_cmd(BROWSER), { description = "Browser" })
hl.bind(KEY.BROWSER_PRIVATE, hl.dsp.exec_cmd(BROWSER_PRIVATE), { description = "Private browser" })
hl.bind(KEY.LAUNCHER, hl.dsp.exec_cmd("dms ipc call spotlight toggle"), { description = "Toggle launcher" })
hl.bind(
	KEY.SPOTLIGHT_BAR,
	hl.dsp.exec_cmd("dms ipc call spotlight-bar toggle"),
	{ description = "Toggle spotlight bar" }
)
hl.bind(KEY.LOCK, hl.dsp.exec_cmd("dms ipc call lock lock"), { description = "Lock screen" })
hl.bind(KEY.LOCK_ALT, hl.dsp.exec_cmd("dms ipc call lock lock"), { description = "Lock screen" })
hl.bind(KEY.SETTINGS, hl.dsp.exec_cmd("dms ipc call settings toggle"), { description = "Toggle settings" })
hl.bind(
	KEY.SETTINGS_ALT,
	hl.dsp.exec_cmd("dms ipc call settings focusOrToggle"),
	{ description = "Focus or toggle settings" }
)
hl.bind(KEY.POWERMENU, hl.dsp.exec_cmd("dms ipc call powermenu toggle"), { description = "Toggle power menu" })
hl.bind(
	KEY.CHEATSHEET,
	hl.dsp.exec_cmd("dms ipc call keybinds toggle hyprland"),
	{ description = "Toggle keybinds cheatsheet" }
)
hl.bind(
	KEY.CHEATSHEET_ALT,
	hl.dsp.exec_cmd("dms ipc call keybinds toggle hyprland"),
	{ description = "Toggle keybinds cheatsheet" }
)
hl.bind(
	KEY.NOTIFICATIONS,
	hl.dsp.exec_cmd("dms ipc call notifications toggle"),
	{ description = "Toggle notifications" }
)
hl.bind(
	KEY.CONTROL_CENTER,
	hl.dsp.exec_cmd("dms ipc call control-center toggle"),
	{ description = "Toggle control center" }
)
hl.bind(KEY.CLIPBOARD, hl.dsp.exec_cmd("dms ipc call clipboard toggle"), { description = "Toggle clipboard manager" })
hl.bind(
	KEY.PROCESS_LIST,
	hl.dsp.exec_cmd("dms ipc call processlist focusOrToggle"),
	{ description = "Toggle process list" }
)
hl.bind(
	KEY.PROCESS_LIST_ALT,
	hl.dsp.exec_cmd("dms ipc call processlist focusOrToggle"),
	{ description = "Toggle process list" }
)
hl.bind(KEY.WALLPAPER, hl.dsp.exec_cmd("dms ipc call dankdash wallpaper"), { description = "Browse wallpapers" })
hl.bind(KEY.THEME_TOGGLE, hl.dsp.exec_cmd("dms ipc call theme toggle"), { description = "Toggle light/dark theme" })
hl.bind(
	KEY.OVERVIEW,
	hl.dsp.exec_cmd("dms ipc call hypr toggleOverview"),
	{ description = "Toggle workspace overview" }
)
hl.bind(KEY.STEAM, hl.dsp.exec_cmd("steam"), { description = "Steam" })
hl.bind(
	KEY.VIDEO,
	hl.dsp.exec_cmd("mpv --player-operation-mode=pseudo-gui --force-window=immediate"),
	{ description = "Video player" }
)
hl.bind(KEY.PRISM, hl.dsp.exec_cmd(PRISM), { description = "Prism Launcher" })
hl.bind(KEY.DISCORD, hl.dsp.exec_cmd(DISCORD), { description = "Discord" })

-- 2. Window Management
hl.bind(KEY.CLOSE, hl.dsp.window.close(), { description = "Close window" })
hl.bind(KEY.FLOAT, function()
	local win = hl.get_active_window()
	if not win then
		return
	end
	local was_floating = win.floating
	hl.dispatch(hl.dsp.window.float({ action = "toggle" }))
	if not was_floating then
		local mon = hl.get_active_monitor()
		if mon then
			hl.dispatch(hl.dsp.window.resize({
				x = math.floor(mon.width * 0.58),
				y = math.floor(mon.height * 0.60),
				relative = false,
			}))
		end
		hl.dispatch(hl.dsp.window.center())
	end
end, { description = "Toggle floating" })
hl.bind(KEY.FULLSCREEN, hl.dsp.window.fullscreen(), { description = "Toggle fullscreen" })

-- 3. Window Navigation & Layout
hl.bind(
	KEY.WORKSPACE_NEXT_MONITOR,
	hl.dsp.exec_cmd(scrPath .. "/workspace.sh"),
	{ description = "Next workspace on monitor" }
)
hl.bind(
	KEY.WORKSPACE_PREV_MONITOR,
	hl.dsp.focus({ workspace = "m-1" }),
	{ description = "Previous workspace on monitor" }
)

hl.bind(KEY.FOCUS_LEFT, hl.dsp.focus({ direction = "left" }), { description = "Focus left" })
hl.bind(KEY.FOCUS_RIGHT, hl.dsp.focus({ direction = "right" }), { description = "Focus right" })
hl.bind(KEY.FOCUS_UP, hl.dsp.focus({ direction = "up" }), { description = "Focus up" })
hl.bind(KEY.FOCUS_DOWN, hl.dsp.focus({ direction = "down" }), { description = "Focus down" })

hl.bind("ALT + tab", hl.dsp.window.cycle_next(), { description = "Cycle windows" })

hl.bind(KEY.RESIZE_RIGHT, function()
	hl.exec_cmd("hyprctl dispatch resizeactive 30 0")
end, { description = "Resize window right" })
hl.bind(KEY.RESIZE_LEFT, function()
	hl.exec_cmd("hyprctl dispatch resizeactive -30 0")
end, { description = "Resize window left" })
hl.bind(KEY.RESIZE_UP, function()
	hl.exec_cmd("hyprctl dispatch resizeactive 0 -30")
end, { description = "Resize window up" })
hl.bind(KEY.RESIZE_DOWN, function()
	hl.exec_cmd("hyprctl dispatch resizeactive 0 30")
end, { description = "Resize window down" })

hl.bind(KEY.MOVE_SWAP_LEFT, function()
	hl.exec_cmd(
		"bash -c 'grep -q true <<< $(hyprctl activewindow -j | jq -r .floating) && hyprctl dispatch moveactive -30 0 || hyprctl dispatch movewindow l'"
	)
end, { description = "Move or swap window left" })
hl.bind(KEY.MOVE_SWAP_RIGHT, function()
	hl.exec_cmd(
		"bash -c 'grep -q true <<< $(hyprctl activewindow -j | jq -r .floating) && hyprctl dispatch moveactive 30 0 || hyprctl dispatch movewindow r'"
	)
end, { description = "Move or swap window right" })
hl.bind(KEY.MOVE_SWAP_UP, function()
	hl.exec_cmd(
		"bash -c 'grep -q true <<< $(hyprctl activewindow -j | jq -r .floating) && hyprctl dispatch moveactive 0 -30 || hyprctl dispatch movewindow u'"
	)
end, { description = "Move or swap window up" })
hl.bind(KEY.MOVE_SWAP_DOWN, function()
	hl.exec_cmd(
		"bash -c 'grep -q true <<< $(hyprctl activewindow -j | jq -r .floating) && hyprctl dispatch moveactive 0 30 || hyprctl dispatch movewindow d'"
	)
end, { description = "Move or swap window down" })

-- 4. Screenshots
hl.bind(
	KEY.SHOT_WINDOW,
	hl.dsp.exec_cmd("HYPRSHOT_DIR=~/Pictures/Screenshots hyprshot -m window"),
	{ description = "Screenshot window" }
)
hl.bind(
	"ALT + PRINT",
	hl.dsp.exec_cmd("HYPRSHOT_DIR=~/Pictures/Screenshots hyprshot -m output"),
	{ description = "Screenshot monitor" }
)
hl.bind(
	"SHIFT + PRINT",
	hl.dsp.exec_cmd("HYPRSHOT_DIR=~/Pictures/Screenshots hyprshot -m region"),
	{ description = "Screenshot region" }
)
hl.bind(
	KEY.SHOT_ANNOTATE,
	hl.dsp.exec_cmd(
		"grim -g \"$(slurp)\" - | satty --filename - --output-filename ~/Pictures/Screenshots/Screenshot-$(date '+%Y%m%d-%H:%M:%S').png"
	),
	{ description = "Annotate screenshot" }
)

-- 5. Workspace Switching
for i = 1, 9 do
	local focusKey = ("%s + %d"):format(mainMod, i)
	local moveKey = ("%s + SHIFT + %d"):format(mainMod, i)
	hl.bind(focusKey, hl.dsp.focus({ workspace = i }), { description = "Workspace " .. i })
	hl.bind(moveKey, hl.dsp.window.move({ workspace = i }), { description = "Move to workspace " .. i })
end
hl.bind(("%s + 0"):format(mainMod), hl.dsp.focus({ workspace = 10 }), { description = "Workspace 10" })
hl.bind(
	("%s + SHIFT + 0"):format(mainMod),
	hl.dsp.window.move({ workspace = 10 }),
	{ description = "Move to workspace 10" }
)

-- 6. Workspace Navigation
hl.bind(KEY.WORKSPACE_NEXT, hl.dsp.focus({ workspace = "r+1" }), { description = "Next workspace" })
hl.bind(KEY.WORKSPACE_PREV, hl.dsp.focus({ workspace = "r-1" }), { description = "Previous workspace" })
hl.bind(KEY.WORKSPACE_EMPTY, hl.dsp.focus({ workspace = "empty" }), { description = "Open empty workspace" })

-- 7. Move Window Across Workspaces
hl.bind(
	KEY.MOVE_TO_NEXT_WORKSPACE,
	hl.dsp.window.move({ workspace = "r+1" }),
	{ description = "Move to next workspace" }
)
hl.bind(
	KEY.MOVE_TO_PREV_WORKSPACE,
	hl.dsp.window.move({ workspace = "r-1" }),
	{ description = "Move to previous workspace" }
)

-- 8. Mouse Window Management
hl.bind(KEY.MOUSE_DRAG, hl.dsp.window.drag(), { mouse = true, description = "Drag window" })
hl.bind(KEY.MOUSE_RESIZE, hl.dsp.window.resize(), { mouse = true, description = "Resize window" })
hl.bind(KEY.RESIZE_MODE, hl.dsp.window.resize(), { description = "Resize mode" })

-- 10. Media & Audio
hl.bind(
	"XF86AudioPlay",
	hl.dsp.exec_cmd("dms ipc call mpris playPause"),
	{ locked = true, description = "Play or pause" }
)
hl.bind("XF86AudioNext", hl.dsp.exec_cmd("dms ipc call mpris next"), { locked = true, description = "Next track" })
hl.bind(
	"XF86AudioPrev",
	hl.dsp.exec_cmd("dms ipc call mpris previous"),
	{ locked = true, description = "Previous track" }
)
hl.bind(
	"XF86AudioRaiseVolume",
	hl.dsp.exec_cmd("dms ipc call audio increment 5 || wpctl set-volume -l 1.5 @DEFAULT_AUDIO_SINK@ 5%+"),
	{ locked = true, description = "Volume up" }
)
hl.bind(
	"XF86AudioLowerVolume",
	hl.dsp.exec_cmd("dms ipc call audio decrement 5 || wpctl set-volume @DEFAULT_AUDIO_SINK@ 5%-"),
	{ locked = true, description = "Volume down" }
)
hl.bind(
	"XF86AudioMute",
	hl.dsp.exec_cmd("dms ipc call audio mute || wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle"),
	{ locked = true, description = "Toggle mute" }
)
hl.bind(
	"XF86AudioMicMute",
	hl.dsp.exec_cmd("dms ipc call mic mute || wpctl set-mute @DEFAULT_AUDIO_SOURCE@ toggle"),
	{ locked = true, description = "Toggle microphone mute" }
)

-- 11. Brightness
hl.bind(
	"XF86MonBrightnessUp",
	hl.dsp.exec_cmd('dms ipc call brightness increment 5 "" || brightnessctl set 5%+'),
	{ locked = true, repeating = true, description = "Brightness up" }
)
hl.bind(
	"XF86MonBrightnessDown",
	hl.dsp.exec_cmd('dms ipc call brightness decrement 5 "" || brightnessctl set 5%-'),
	{ locked = true, repeating = true, description = "Brightness down" }
)

-- 12. Live Screen Zoom
local function change_zoom(delta)
	local current = hl.get_config("cursor.zoom_factor") or 1.0
	local target = math.max(1.0, math.min(5.0, current + delta))
	hl.config({ cursor = { zoom_factor = target } })
end

local zoom_cooling = false
local function scroll_zoom(delta)
	if zoom_cooling then
		return
	end
	zoom_cooling = true
	change_zoom(delta)
	hl.timer(function()
		zoom_cooling = false
	end, { timeout = 40, type = "oneshot" })
end

local function reset_zoom()
	hl.config({ cursor = { zoom_factor = 1.0 } })
end

hl.bind(KEY.ZOOM_IN_MOUSE, function()
	scroll_zoom(0.20)
end, { description = "Screen zoom in" })
hl.bind(KEY.ZOOM_OUT_MOUSE, function()
	scroll_zoom(-0.20)
end, { description = "Screen zoom out" })
hl.bind(KEY.ZOOM_BLOCK_LEFT, hl.dsp.no_op(), { description = "Block horizontal scroll while zooming" })
hl.bind(KEY.ZOOM_BLOCK_RIGHT, hl.dsp.no_op(), { description = "Block horizontal scroll while zooming" })
hl.bind(KEY.ZOOM_RESET_MOUSE, reset_zoom, { click = true, description = "Screen zoom reset" })
hl.bind(KEY.ZOOM_IN_KEY, function()
	change_zoom(0.25)
end, { repeating = true, description = "Screen zoom in" })
hl.bind(KEY.ZOOM_OUT_KEY, function()
	change_zoom(-0.25)
end, { repeating = true, description = "Screen zoom out" })
hl.bind(KEY.ZOOM_RESET_KEY, reset_zoom, { description = "Screen zoom reset" })

return true
