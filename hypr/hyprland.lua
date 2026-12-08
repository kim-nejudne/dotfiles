-- Hyprland config: the Wayland counterpart of i3/config, with the same keys.
-- Validate before reloading:  Hyprland --verify-config -c ~/.config/hypr/hyprland.lua
-- API reference: https://wiki.hypr.land and /usr/share/hypr/stubs/hl.meta.lua
-- (hypr/.luarc.json points lua-language-server at those stubs for Neovim).

------------------------------
-- COLOURS (Tokyo Night, same palette as i3/config)
------------------------------
local blue = "rgb(7aa2f7)"
local bg = "rgb(1f2335)"
local fg = "rgb(c0caf5)"
local blue_purple = { colors = { "rgba(7aa2f7ff)", "rgba(bb9af7ff)" }, angle = 45 }

local mod = "SUPER"
local scripts = "~/.config/hypr/scripts"
-- rofi with a translucent overlay theme so the layer blur shows through
local menu = "rofi -theme ~/.config/rofi/glass.rasi"
-- swayosd replaces i3/scripts/volume-osd; 150 matches pamixer --allow-boost
local osd = "swayosd-client --max-volume 150"

-- bind a key to a shell command
local function exec(keys, cmd, opts)
	hl.bind(keys, hl.dsp.exec_cmd(cmd), opts)
end

------------------------------
-- ENVIRONMENT
------------------------------
-- Cursor theme and size come from mouse-tweak's settings, shared with i3; its
-- GUI changes them (run `mouse-tweak`, or "Mouse & Cursor" in rofi). This only
-- sets the environment apps start with; `mouse-tweak --apply` (autostart,
-- below) sets the rest.
local cursor_theme, cursor_size = "Vimix-cursors", "48"
local mouse_tweak_ini = io.open(os.getenv("HOME") .. "/.config/mouse-tweak/settings.ini")
if mouse_tweak_ini then
	local section
	for line in mouse_tweak_ini:lines() do
		section = line:match("^%s*%[(.-)%]%s*$") or section
		local key, value = line:match("^%s*([%w_]+)%s*=%s*(.-)%s*$")
		if section == "cursor" and key == "theme" then
			cursor_theme = value
		elseif section == "cursor" and key == "size" then
			cursor_size = value
		end
	end
	mouse_tweak_ini:close()
end
-- a theme can name its own cursor (bin/theme; mouse-tweak --apply reads it too)
local theme_dir = os.getenv("HOME") .. "/.local/state/theme/current"
local theme_cursor = io.open(theme_dir .. "/cursor")
if theme_cursor then
	cursor_theme = theme_cursor:read("l") or cursor_theme
	theme_cursor:close()
end
hl.env("XCURSOR_THEME", cursor_theme)
hl.env("XCURSOR_SIZE", cursor_size)
hl.env("HYPRCURSOR_SIZE", cursor_size)
-- Native Wayland for Electron (Slack, Discord) and Qt apps
hl.env("ELECTRON_OZONE_PLATFORM_HINT", "auto")
hl.env("QT_QPA_PLATFORM", "wayland;xcb")
hl.env("QT_WAYLAND_DISABLE_WINDOWDECORATION", "1")

------------------------------
-- INPUT AND LOOK
------------------------------
hl.config({
	input = {
		kb_layout = "us",
		-- Hyprland starts its own keyboard state, so GDM's NumLock doesn't carry over
		numlock_by_default = true,
		-- i3 default: focus follows the mouse
		follow_mouse = 1,
	},

	general = {
		-- gaps_in pads each side of a window, so windows sit 12 px apart as with
		-- i3's `gaps inner 12`; screen edges get 16 (i3's inner 12 + outer 4).
		gaps_in = 16,
		gaps_out = 32,

		-- i3 used `border pixel 8`; 3 suits the rounded, animated gradient.
		border_size = 4,
		col = {
			active_border = blue_purple,
			inactive_border = bg,
		},

		resize_on_border = true,
		layout = "dwindle",
	},

	decoration = {
		-- corner radius from picom.conf
		rounding = 12,
		rounding_power = 2,

		active_opacity = 1.0,
		inactive_opacity = 1.0,
		dim_inactive = false,
		dim_strength = 0.05,

		-- macOS style: a wide, soft, neutral shadow dropped below the window,
		-- deep on the focused window and faint on the rest
		shadow = {
			enabled = true,
			range = 56,
			render_power = 2,
			offset = { 0, 20 },
			color = "rgba(0000008c)",
			color_inactive = "rgba(00000047)",
		},

		-- roughly picom's dual_kawase at strength 12
		blur = {
			enabled = true,
			size = 8,
			passes = 3,
			vibrancy = 0.17,
			new_optimizations = true,
			popups = true,
		},

		-- soft blue halo around the focused window
		glow = {
			enabled = true,
			range = 10,
			render_power = 3,
			color = "rgba(7aa2f755)",
			color_inactive = "rgba(00000000)",
		},

		motion_blur = {
			enabled = true,
		},
	},

	animations = {
		enabled = true,
	},

	------------------------------
	-- LAYOUT: dwindle + tab groups (i3's split and tabbed containers)
	------------------------------
	dwindle = {
		-- $mod+e flips a split and it stays flipped, as in i3
		preserve_split = true,
		-- new windows open right/below the focused one, like i3's default split
		force_split = 2,
		-- $mod+drag drops a window on the target's edge nearest the cursor
		precise_mouse_move = true,
	},

	group = {
		-- new windows join a focused tab group, like opening in an i3 tabbed container
		auto_group = true,
		col = {
			border_active = blue_purple,
			border_inactive = bg,
		},

		groupbar = {
			font_family = "Fira Code",
			font_size = 11,
			height = 20,
			gradients = true,
			rounding = 6,
			-- focused tab: blue with dark text, like i3bar's focused workspace
			col = {
				active = blue,
				inactive = "rgba(1f2335cc)",
			},
			text_color = bg,
			text_color_inactive = fg,
		},
	},

	misc = {
		disable_hyprland_logo = true,
		force_default_wallpaper = 0,
		-- the letterbox colour of the old feh line; shows before the wallpaper loads
		background_color = "rgb(171718)",
		key_press_enables_dpms = true,
	},

	binds = {
		-- $mod+grave keeps toggling between the last two workspaces (i3 back_and_forth)
		allow_workspace_cycles = true,
		-- hjkl walks through tabs before leaving a group, like an i3 tabbed container
		movefocus_cycles_groupfirst = true,
	},
})

------------------------------
-- ANIMATIONS
------------------------------
hl.curve("easeOutQuint", { type = "bezier", points = { { 0.23, 1 }, { 0.32, 1 } } })
hl.curve("overshot", { type = "bezier", points = { { 0.05, 0.9 }, { 0.1, 1.05 } } })
hl.curve("linear", { type = "bezier", points = { { 0, 0 }, { 1, 1 } } })
hl.curve("quick", { type = "bezier", points = { { 0.15, 0 }, { 0.1, 1 } } })

hl.animation({ leaf = "global", enabled = true, speed = 10, bezier = "default" })
hl.animation({ leaf = "windowsIn", enabled = true, speed = 4.5, bezier = "overshot", style = "popin 80%" })
hl.animation({ leaf = "windowsOut", enabled = true, speed = 2, bezier = "linear", style = "popin 80%" })
hl.animation({ leaf = "windowsMove", enabled = true, speed = 4.5, bezier = "easeOutQuint" })
hl.animation({ leaf = "border", enabled = true, speed = 5, bezier = "easeOutQuint" })
-- slowly rotating gradient border
hl.animation({ leaf = "borderangle", enabled = true, speed = 100, bezier = "linear", style = "loop" })
hl.animation({ leaf = "fade", enabled = true, speed = 3, bezier = "quick" })
hl.animation({ leaf = "layersIn", enabled = true, speed = 3, bezier = "easeOutQuint", style = "fade" })
hl.animation({ leaf = "layersOut", enabled = true, speed = 1.5, bezier = "linear", style = "fade" })
hl.animation({ leaf = "workspaces", enabled = true, speed = 3.5, bezier = "easeOutQuint", style = "slidefade 20%" })

------------------------------
-- KEY BINDS (same keys as i3/config)
------------------------------
-- Every bind has a description, "Category: text", which the $mod+/ popup
-- (scripts/keybinds) lists. Categories: Apps, Windows, Workspaces, Media,
-- System. Binds made in a loop share one description, so they show as one row.
-- Keys inside a submap get plain text, with no category.
exec(mod .. " + Return", "alacritty", { description = "Apps: terminal" })
hl.bind(mod .. " + SHIFT + Q", hl.dsp.window.close(), { description = "Windows: close window" })

-- app launcher: starred favorites first, then most used (bin/launcher); Alt+P stars,
-- Alt+Up/Down reorders favorites. No sorting, so matches keep that order while typing.
exec(
	mod .. " + D",
	menu
		.. " -show apps -modi apps:$HOME/.local/bin/launcher -no-sort -matching normal"
		.. " -kb-custom-1 Alt+p -kb-custom-2 Alt+Up -kb-custom-3 Alt+Down",
	{ description = "Apps: app launcher" }
)
exec(mod .. " + SHIFT + D", menu .. " -show run", { description = "Apps: run command" })

-- change focus, and move the focused window (into and out of tab groups, like i3 containers)
local directions = {
	H = "left",
	J = "down",
	K = "up",
	L = "right",
	Left = "left",
	Down = "down",
	Up = "up",
	Right = "right",
}
for key, direction in pairs(directions) do
	hl.bind(mod .. " + " .. key, hl.dsp.focus({ direction = direction }), { description = "Windows: focus" })
	hl.bind(
		mod .. " + SHIFT + " .. key,
		hl.dsp.window.move({ direction = direction, group_aware = true }),
		{ description = "Windows: move window" }
	)
end

-- sanitize clipboard: strip ANSI escapes + control chars (fixes Slack paste freeze from terminals)
exec(mod .. " + SHIFT + V", scripts .. "/clipboard-sanitize", { description = "Apps: sanitize clipboard" })

-- snippets: pick text you often type by number and copy it (bin/snippets)
exec(mod .. " + G", "~/.local/bin/snippets -theme ~/.config/rofi/glass.rasi", { description = "Apps: snippets" })

-- shortcuts: list these binds, from their descriptions (scripts/keybinds); $mod+/ again closes it
exec(mod .. " + slash", scripts .. "/keybinds", { description = "System: show shortcuts" })

-- split h / split v: choose where the next window opens
hl.bind(mod .. " + V", hl.dsp.layout("preselect r"), { description = "Windows: next window opens right" })
hl.bind(mod .. " + N", hl.dsp.layout("preselect d"), { description = "Windows: next window opens below" })

hl.bind(mod .. " + F", hl.dsp.window.fullscreen(), { description = "Windows: fullscreen" })

-- layout tabbed
hl.bind(mod .. " + W", hl.dsp.group.toggle(), { description = "Windows: tabs on/off" })
-- layout toggle split: tabs go back to split windows, otherwise the split flips
hl.bind(mod .. " + E", function()
	local win = hl.get_active_window()
	if win and win.group then
		hl.dispatch(hl.dsp.group.toggle())
	else
		hl.dispatch(hl.dsp.layout("togglesplit"))
	end
end, { description = "Windows: tabs off, or flip split" })

-- toggle tiling / floating
hl.bind(
	mod .. " + SHIFT + space",
	hl.dsp.window.float({ action = "toggle" }),
	{ description = "Windows: float on/off" }
)
-- change focus between tiling / floating windows (i3's focus mode_toggle)
hl.bind(mod .. " + space", function()
	local win = hl.get_active_window()
	if win and win.floating then
		hl.dispatch(hl.dsp.window.cycle_next({ tiled = true }))
	else
		hl.dispatch(hl.dsp.window.cycle_next({ floating = true }))
	end
end, { description = "Windows: focus tiled / floating" })

-- switch to workspace / move the focused window there without following it, as in i3
for i = 1, 10 do
	local key = i % 10 -- workspace 10 is on 0
	hl.bind(mod .. " + " .. key, hl.dsp.focus({ workspace = i }), { description = "Workspaces: go to workspace" })
	hl.bind(
		mod .. " + SHIFT + " .. key,
		hl.dsp.window.move({ workspace = i, follow = false }),
		{ description = "Workspaces: send window to workspace (stay)" }
	)
end

-- toggle between current and previously focused workspace
hl.bind(
	mod .. " + grave",
	hl.dsp.focus({ workspace = "previous" }),
	{ description = "Workspaces: last used workspace" }
)

-- go to next or previous workspace
hl.bind(mod .. " + CTRL + L", hl.dsp.focus({ workspace = "e+1" }), { description = "Workspaces: next workspace" })
hl.bind(mod .. " + CTRL + H", hl.dsp.focus({ workspace = "e-1" }), { description = "Workspaces: previous workspace" })

-- move workspace to next monitor
hl.bind(
	mod .. " + CTRL + SHIFT + L",
	hl.dsp.workspace.move({ monitor = "r" }),
	{ description = "Workspaces: move to right monitor" }
)
hl.bind(
	mod .. " + CTRL + SHIFT + H",
	hl.dsp.workspace.move({ monitor = "l" }),
	{ description = "Workspaces: move to left monitor" }
)

-- reload the config / "restart": reload plus the bar and notification daemon
exec(mod .. " + SHIFT + C", "hyprctl reload", { description = "System: reload config" })
exec(
	mod .. " + SHIFT + R",
	"hyprctl reload && swaync-client --reload-config && swaync-client --reload-css && ironbar reload",
	{ description = "System: reload config, bar and notifications" }
)

-- exit, with the same prompt as i3 (ironbar shows it, like i3bar's mode indicator)
local exit_mode = "exit: [y]es, [n]o"
hl.bind(mod .. " + SHIFT + X", hl.dsp.submap(exit_mode), { description = "System: exit Hyprland…" })
hl.define_submap(exit_mode, function()
	hl.bind("Y", hl.dsp.exit(), { description = "exit Hyprland" })
	hl.bind("N", hl.dsp.submap("reset"), { description = "cancel" })
	hl.bind("Escape", hl.dsp.submap("reset"), { description = "cancel" })
end)

-- resize mode: h/j/k/l ~ i3's 5 ppt of the 3440x1440 screen, arrows 10 ppt
hl.bind(mod .. " + R", hl.dsp.submap("resize"), { description = "Windows: resize mode" })
hl.define_submap("resize", function()
	local steps = {
		H = { -172, 0 },
		J = { 0, 72 },
		K = { 0, -72 },
		L = { 172, 0 },
		Left = { -344, 0 },
		Down = { 0, 144 },
		Up = { 0, -144 },
		Right = { 344, 0 },
	}
	for key, step in pairs(steps) do
		hl.bind(
			key,
			hl.dsp.window.resize({ x = step[1], y = step[2], relative = true }),
			{ repeating = true, description = #key == 1 and "resize 5%" or "resize 10%" }
		)
	end
	-- ratio 1 is dwindle's 50/50; only the focused window's split changes
	hl.bind("equal", hl.dsp.layout("splitratio 1 exact"), { description = "even out split" })
	hl.bind("Return", hl.dsp.submap("reset"), { description = "leave" })
	hl.bind("Escape", hl.dsp.submap("reset"), { description = "leave" })
end)

-- drag windows with $mod + mouse (i3 floating_modifier), right button resizes;
-- a tiled window dropped on another splits toward the cursor (precise_mouse_move)
hl.bind(mod .. " + mouse:272", hl.dsp.window.drag(), { mouse = true, description = "Windows: move window" })
hl.bind(mod .. " + mouse:273", hl.dsp.window.resize(), { mouse = true, description = "Windows: resize window" })

-- apps
-- pick a Chrome profile by number (bin/chrome-profile)
exec(
	mod .. " + B",
	"~/.local/bin/chrome-profile -theme ~/.config/rofi/glass.rasi",
	{ description = "Apps: Chrome profile" }
)
exec(mod .. " + M", "thunar", { description = "Apps: file manager (Thunar)" })
exec(mod .. " + SHIFT + M", "alacritty -e yazi", { description = "Apps: file manager (yazi)" })

-- alt tab & alt shift tab (wraps around, like i3's focus wrapping)
hl.bind(mod .. " + Tab", hl.dsp.window.cycle_next(), { description = "Windows: next window" })
hl.bind(
	mod .. " + SHIFT + Tab",
	hl.dsp.window.cycle_next({ next = false }),
	{ description = "Windows: previous window" }
)

-- screenshot: select a region / reuse the last one, then annotate in satty
exec(mod .. " + P", scripts .. "/screenshot region", { description = "Apps: screenshot region" })
exec(mod .. " + SHIFT + P", scripts .. "/screenshot last", { description = "Apps: screenshot last region" })

-- volume: same keys and 2% step as i3, with a swayosd popup
exec("XF86AudioRaiseVolume", osd .. " --output-volume +2", {
	locked = true,
	repeating = true,
	description = "Media: volume up",
})
exec("XF86AudioLowerVolume", osd .. " --output-volume -2", {
	locked = true,
	repeating = true,
	description = "Media: volume down",
})
exec("XF86AudioMute", osd .. " --output-volume mute-toggle", { locked = true, description = "Media: mute" })
exec(mod .. " + equal", osd .. " --output-volume +2", { repeating = true, description = "Media: volume up" })
exec(mod .. " + minus", osd .. " --output-volume -2", { repeating = true, description = "Media: volume down" })
exec(
	mod .. " + SHIFT + equal",
	"pamixer --set-volume 100 && " .. osd .. " --output-volume +0",
	{ description = "Media: volume to 100%" }
)
exec(mod .. " + SHIFT + minus", osd .. " --output-volume mute-toggle", { description = "Media: mute" })

-- pick the audio output by number (bin/audio-out)
exec(mod .. " + A", "~/.local/bin/audio-out -theme ~/.config/rofi/glass.rasi", { description = "Media: audio output" })

-- media keys
local playerctl = "swayosd-client --playerctl "
exec("XF86AudioPlay", playerctl .. "play-pause", { locked = true, description = "Media: play / pause" })
exec("XF86AudioPause", playerctl .. "play-pause", { locked = true, description = "Media: play / pause" })
exec("XF86AudioNext", playerctl .. "next", { locked = true, description = "Media: next track" })
exec("XF86AudioPrev", playerctl .. "prev", { locked = true, description = "Media: previous track" })

-- notifications (SwayNC; same keys as the dunstctl ones in i3)
local swaync = "swaync-client --skip-wait "
exec(mod .. " + C", swaync .. "--hide-latest", { description = "System: dismiss notification" })
exec(mod .. " + CTRL + C", swaync .. "--hide-all", { description = "System: dismiss all notifications" })
exec(mod .. " + SHIFT + grave", swaync .. "--toggle-panel", { description = "System: notification panel" })
exec(mod .. " + CTRL + grave", swaync .. "--action 0", { description = "System: open notification" })

-- new in Hyprland: lock, monitor off, power menu, clipboard history, colour picker, wallpaper
exec(mod .. " + Escape", "loginctl lock-session", { description = "System: lock" })
-- any key wakes the monitor (key_press_enables_dpms), so wait for these to be released
exec(
	mod .. " + SHIFT + Escape",
	[[sleep 1 && hyprctl dispatch 'hl.dsp.dpms({ action = "off" })']],
	{ description = "System: monitor off" }
)
exec(mod .. " + SHIFT + E", "wlogout --buttons-per-row 5", { description = "System: power menu" })
-- pick the desktop theme by number (bin/theme, themes/)
exec(mod .. " + SHIFT + T", "~/.local/bin/theme -theme ~/.config/rofi/glass.rasi", { description = "System: theme picker" })
exec(
	mod .. " + CTRL + V",
	"cliphist list | " .. menu .. " -dmenu -p Clipboard | cliphist decode | wl-copy",
	{ description = "Apps: clipboard history" }
)
exec(mod .. " + CTRL + P", "hyprpicker --autocopy", { description = "Apps: colour picker" })
exec(mod .. " + SHIFT + W", "waypaper", { description = "Apps: wallpaper" })

------------------------------
-- WINDOW AND LAYER RULES
------------------------------
-- small tools and dialogs float, centred
hl.window_rule({
	name = "float-tools",
	match = {
		class = "^(org.pulseaudio.pavucontrol|nwg-look|waypaper|polkit-gnome-authentication-agent-1|snippets-edit)$",
	},
	float = true,
	center = true,
})
hl.window_rule({
	name = "pavucontrol-size",
	match = { class = "^(org.pulseaudio.pavucontrol)$" },
	size = "60% 60%",
})
hl.window_rule({
	name = "float-satty",
	match = { class = "^(com.gabm.satty)$" },
	float = true,
	center = true,
})
hl.window_rule({
	name = "float-file-dialogs",
	match = { title = "^(Open File|Open Files|Open Folder|Save File|Save As|File Upload)(.*)$" },
	float = true,
	center = true,
})
hl.window_rule({
	name = "pin-picture-in-picture",
	match = { title = "^(Picture.in.[Pp]icture)$" },
	float = true,
	pin = true,
})

-- tiling: ignore apps asking to be maximized (upstream default)
hl.window_rule({
	name = "suppress-maximize-events",
	match = { class = ".*" },
	suppress_event = "maximize",
})
-- XWayland drag-and-drop fix (upstream default)
hl.window_rule({
	name = "fix-xwayland-drags",
	match = { class = "^$", title = "^$", xwayland = true, float = true, fullscreen = false, pin = false },
	no_focus = true,
})

-- blur behind the launcher, notifications, OSD and power menu
hl.layer_rule({
	name = "blur-overlays",
	match = { namespace = "^(rofi|swaync-control-center|swaync-notification-window|swayosd|logout_dialog)$" },
	blur = true,
	ignore_alpha = 0.3,
})
hl.layer_rule({
	name = "rofi-popin",
	match = { namespace = "^(rofi)$" },
	animation = "popin 90%",
})

------------------------------
-- AUTOSTART
------------------------------
hl.on("hyprland.start", function()
	-- swaync first, so it owns the notification bus before dunst could be D-Bus activated
	hl.exec_cmd("swaync")
	hl.exec_cmd("ironbar")
	hl.exec_cmd("swayosd-server")
	hl.exec_cmd("awww-daemon")
	-- the theme's wallpaper: the one waypaper last set, or a theme's solid colour;
	-- then Bing's image of the day once it's new (hypr/scripts/daily-wallpaper;
	-- remove that line for a fixed wallpaper)
	hl.exec_cmd("sleep 1 && ~/.local/bin/theme --wallpaper")
	hl.exec_cmd("sleep 2 && " .. scripts .. "/daily-wallpaper --watch")
	hl.exec_cmd("wl-paste --type text --watch cliphist store")
	hl.exec_cmd("wl-paste --type image --watch cliphist store")
	hl.exec_cmd("/usr/lib/polkit-gnome/polkit-gnome-authentication-agent-1")
	hl.exec_cmd("hypridle")
	hl.exec_cmd("hyprsunset")
end)

-- Pointer speed, acceleration profile and cursor from mouse-tweak/settings.ini
-- (i3 runs the same command from exec_always). Again after a reload, because a
-- reload drops the device settings mouse-tweak sent.
local mouse_tweak_apply = "~/.local/bin/mouse-tweak --apply"
hl.on("hyprland.start", function()
	hl.exec_cmd(mouse_tweak_apply)
end)
hl.on("config.reloaded", function()
	hl.exec_cmd(mouse_tweak_apply)
end)

------------------------------
-- THEME
------------------------------
-- Everything above is Tokyo Night. bin/theme points ~/.local/state/theme/current
-- at themes/<name>/; a theme with a hyprland.lua overrides the look from there.
local theme_file = theme_dir .. "/hyprland.lua"
local theme_handle = io.open(theme_file)
if theme_handle then
	theme_handle:close()
	dofile(theme_file)
end

------------------------------
-- PER-MACHINE
------------------------------
-- Monitors, input devices and GPU env live in hypr/hosts/<uname -n>.lua, like
-- i3's `include hosts/`uname -n`.conf`. A machine without one gets a config error.
local hostname_file = assert(io.open("/proc/sys/kernel/hostname"))
local host = hostname_file:read("l")
hostname_file:close()
require("hosts." .. host)
