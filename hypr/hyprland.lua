-- Hyprland config: the Wayland counterpart of i3/config, with the same keys.
-- Validate before reloading:  Hyprland --verify-config -c ~/.config/hypr/hyprland.lua
-- API reference: https://wiki.hypr.land and /usr/share/hypr/stubs/hl.meta.lua
-- (hypr/.luarc.json points lua-language-server at those stubs for Neovim).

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
-- The cursor (XCURSOR_THEME/SIZE) is part of the desktop theme: its
-- generated hyprland.lua, loaded at the end, sets it.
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

	-- gaps, borders and their colours come from the theme (THEME, below)
	general = {
		resize_on_border = true,
		layout = "dwindle",
	},

	-- rounding, opacity, shadow, blur, glow: the theme
	decoration = {
		blur = {
			new_optimizations = true,
			popups = true,
		},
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

	scrolling = {
		-- $mod+Shift+h/l stops at the first and last column instead of wrapping round
		wrap_swapcol = false,
	},

	group = {
		-- new windows join a focused tab group, like opening in an i3 tabbed container
		auto_group = true,
		-- tab bar colours and font: the theme
	},

	misc = {
		disable_hyprland_logo = true,
		force_default_wallpaper = 0,
		-- background_color (shows before the wallpaper loads): the theme
		key_press_enables_dpms = true,
		-- an app started from a terminal (mpv, imv, papers) takes the terminal's place
		-- until it closes; not from inside tmux, whose server is the app's parent
		enable_swallow = true,
		swallow_regex = "^(Alacritty|com\\.mitchellh\\.ghostty)$",
	},

	binds = {
		-- hjkl walks through tabs before leaving a group, like an i3 tabbed container
		movefocus_cycles_groupfirst = true,
		-- every wheel notch counts; the default drops those within 300 ms of the last
		-- and hands them to the app under the pointer
		scroll_event_delay = 0,
	},
})

------------------------------
-- KEY BINDS (same keys as i3/config)
------------------------------
-- Every bind has a description, "Category: text", which the $mod+/ popup
-- (scripts/keybinds) lists. Categories: Apps, Windows, Workspaces, Media,
-- System. Binds made in a loop share one description, so they show as one row.
-- Keys inside a submap get plain text, with no category.
exec(mod .. " + Return", "ghostty", { description = "Apps: terminal" })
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
-- On a scrolling workspace a plain move left/right stacks the window in the next
-- column, halving both, so columns swap places instead. Tab groups still use the
-- plain move, which joins or leaves the group; so does a fullscreen window, which
-- it leaves alone.
local function swaps_column(win, step)
	local column = win and not win.group and win.layout and win.layout.column
	if not column or (win.fullscreen or 0) ~= 0 then
		return false
	end
	for _, other in ipairs(hl.get_workspace_windows(win.workspace)) do
		local col = other.group and other.layout and other.layout.column
		if col and col.index == column.index + step then
			return false
		end
	end
	return true
end
for key, direction in pairs(directions) do
	hl.bind(mod .. " + " .. key, hl.dsp.focus({ direction = direction }), { description = "Windows: focus" })
	local move = hl.dsp.window.move({ direction = direction, group_aware = true })
	local step = ({ left = -1, right = 1 })[direction]
	hl.bind(mod .. " + SHIFT + " .. key, step and function()
		local win = hl.get_active_window()
		if not swaps_column(win, step) then
			hl.dispatch(move)
			return
		end
		hl.dispatch(hl.dsp.layout("swapcol " .. (step < 0 and "l" or "r")))
		-- swapcol leaves the pointer behind, over the other window; focusing brings it along
		hl.dispatch(hl.dsp.focus({ window = win }))
	end or move, { description = "Windows: move window" })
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

-- scratchpads: special workspaces shown over the current one; the same key hides
-- them again. Each starts its app the first time it's opened (WORKSPACES,
-- below). $mod+grave was i3's back_and_forth.
hl.bind(mod .. " + grave", hl.dsp.workspace.toggle_special("dropdown"), { description = "Apps: dropdown terminal" })
hl.bind(mod .. " + I", hl.dsp.workspace.toggle_special("claude"), { description = "Apps: Claude Code" })
hl.bind(mod .. " + T", hl.dsp.workspace.toggle_special("ticktick"), { description = "Apps: TickTick" })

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
	"hyprctl reload && swaync-client --reload-config && swaync-client --reload-css && pkill -SIGUSR2 -x waybar",
	{ description = "System: reload config, bar and notifications" }
)

-- No exit prompt: i3's $mod+Shift+x mode was removed after unexplained logouts
-- (2026-12-10). Logging out is the power menu's job ($mod+Shift+x; wlogout's e).
-- Each time the power menu opens, a line goes to ~/.local/state/hypr-exit.log,
-- so a logout that wasn't meant can be traced to it or ruled out.
hl.on("layer.opened", function(layer)
	if layer and layer.namespace == "logout_dialog" then
		local f = io.open(os.getenv("HOME") .. "/.local/state/hypr-exit.log", "a")
		if f then
			f:write(tostring(os.date("%F %T ")), "power menu opened\n")
			f:close()
		end
	end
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
	-- scrolling (workspace 1): every column back to half the screen, the width new
	-- ones open at. dwindle: ratio 1 is 50/50; only the focused window's split changes
	hl.bind("equal", function()
		local ws = hl.get_active_workspace()
		local scrolling = ws and ws.tiled_layout == "scrolling"
		hl.dispatch(hl.dsp.layout(scrolling and "colresize all 0.5" or "splitratio 1 exact"))
	end, { description = "even out windows" })
	hl.bind("Return", hl.dsp.submap("reset"), { description = "leave" })
	hl.bind("Escape", hl.dsp.submap("reset"), { description = "leave" })
end)

-- drag windows with $mod + mouse (i3 floating_modifier), right button resizes;
-- a tiled window dropped on another splits toward the cursor (precise_mouse_move)
hl.bind(mod .. " + mouse:272", hl.dsp.window.drag(), { mouse = true, description = "Windows: move window" })
hl.bind(mod .. " + mouse:273", hl.dsp.window.resize(), { mouse = true, description = "Windows: resize window" })

-- $mod + wheel walks the columns of a scrolling workspace: down goes right, up goes
-- left. It stops at the first and last column, where a plain focus would jump back.
for key, step in pairs({ mouse_down = 1, mouse_up = -1 }) do
	hl.bind(mod .. " + " .. key, function()
		local win = hl.get_active_window()
		local column = win and win.layout and win.layout.column
		if not win or not column then
			return
		end
		for _, other in ipairs(hl.get_workspace_windows(win.workspace)) do
			local col = other.layout and other.layout.column
			-- in a tab group, focus walks the tabs first
			if win.group or (col and col.index == column.index + step) then
				hl.dispatch(hl.dsp.focus({ direction = step > 0 and "right" or "left" }))
				return
			end
		end
	end, { description = "Windows: scroll through columns" })
end

-- apps
-- pick a Chrome profile by number (bin/chrome-profile)
exec(
	mod .. " + B",
	"~/.local/bin/chrome-profile -theme ~/.config/rofi/glass.rasi",
	{ description = "Apps: Chrome profile" }
)
exec(mod .. " + M", "thunar", { description = "Apps: file manager (Thunar)" })
exec(mod .. " + SHIFT + M", "ghostty -e yazi", { description = "Apps: file manager (yazi)" })

-- alt tab & alt shift tab (wraps around, like i3's focus wrapping)
hl.bind(mod .. " + Tab", hl.dsp.window.cycle_next(), { description = "Windows: next window" })
hl.bind(
	mod .. " + SHIFT + Tab",
	hl.dsp.window.cycle_next({ next = false }),
	{ description = "Windows: previous window" }
)

-- screenshot: select a region and copy it, or annotate it / the last one in satty
exec(mod .. " + P", scripts .. "/screenshot copy", { description = "Apps: screenshot region to clipboard" })
exec(mod .. " + S", scripts .. "/screenshot region", { description = "Apps: screenshot region and annotate" })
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

-- pause/resume the OBS work recording (scripts/obs-pause, via obs-websocket)
exec("Pause", scripts .. "/obs-pause", { description = "Media: pause / resume OBS recording" })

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
exec(mod .. " + SHIFT + X", scripts .. "/power-menu", { description = "System: power menu" })
-- the desktop theme: switch, edit and create themes (bin/theme-settings, themes/)
exec(mod .. " + SHIFT + T", "~/.local/bin/theme-settings", { description = "System: theme settings" })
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
		class = "^(org.pulseaudio.pavucontrol|nwg-look|waypaper|polkit-gnome-authentication-agent-1|snippets-edit|dotfiles.ThemeSettings)$",
	},
	float = true,
	center = true,
})
hl.window_rule({
	name = "theme-settings-size",
	match = { class = "^(dotfiles.ThemeSettings)$" },
	size = "1180 820",
})
hl.window_rule({
	name = "pavucontrol-size",
	match = { class = "^(org.pulseaudio.pavucontrol)$" },
	size = { "monitor_w*0.6", "monitor_h*0.6" },
})
hl.window_rule({
	name = "snippets-edit-size",
	match = { class = "^(snippets-edit)$" },
	size = { "monitor_w*0.7", "monitor_h*0.7" },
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
-- WORKSPACES
------------------------------
-- workspace 1 scrolls: full-height columns side by side, and a new window adds a
-- column instead of shrinking the others. Preselect ($mod+v/n) and flipping a
-- split are dwindle's, so they do nothing there.
hl.workspace_rule({ workspace = "1", layout = "scrolling" })

-- special workspaces ($mod+grave, $mod+i, $mod+t): each starts its app when opened
-- empty, and its window floats centred over the workspace underneath. They all
-- slide in from the top, overriding the theme's workspace slide ("slide top"
-- comes in from above and leaves downward: one style sets both directions).
local ticktick_class = "ticktick"
local scratchpads = {
	dropdown = {
		class = "^(dropdown)$",
		cmd = "alacritty --class dropdown -e tmux new-session -A -s dropdown",
	},
	claude = {
		class = "^(claude-code)$",
		-- through zsh: claude is in ~/.local/bin, which Hyprland's PATH lacks
		cmd = "alacritty --class claude-code --working-directory " .. os.getenv("HOME") .. " -e zsh -ic claude",
	},
	-- TickTick's desktop app (AUR ticktick); its Wayland class is lowercase, unlike
	-- the desktop file's StartupWMClass (TickTick)
	ticktick = {
		class = "^(" .. ticktick_class .. ")$",
		cmd = "ticktick",
	},
}
for name, pad in pairs(scratchpads) do
	hl.workspace_rule({ workspace = "special:" .. name, animation = "slide top" })
	hl.window_rule({
		name = "scratchpad-" .. name,
		match = { class = pad.class },
		workspace = "special:" .. name,
		float = true,
		center = true,
		size = { "monitor_w*0.6", "monitor_h*0.7" },
	})
end
-- TickTick starts at login (AUTOSTART) so the first $mod+t doesn't wait on it.
-- This rule sends that first window to its scratchpad without showing it, then
-- turns itself off, so a later relaunch from $mod+t shows and focuses as usual.
local ticktick_hidden = hl.window_rule({
	name = "scratchpad-ticktick-hidden",
	match = { class = scratchpads.ticktick.class },
	workspace = "special:ticktick silent",
	enabled = false,
})
hl.on("window.open", function(w)
	if w and w.class == ticktick_class then
		ticktick_hidden:set_enabled(false)
	end
end)
-- replaces the deprecated on_created_empty workspace rule; skipped while the login
-- launch is on its way, so it isn't started twice
hl.on("workspace.created", function(ws)
	local pad = ws and ws.special and scratchpads[(ws.name:gsub("^special:", ""))]
	if pad and ws.is_empty and not (pad == scratchpads.ticktick and ticktick_hidden:is_enabled()) then
		hl.exec_cmd(pad.cmd)
	end
end)

------------------------------
-- AUTOSTART
------------------------------
hl.on("hyprland.start", function()
	-- swaync first, so it owns the notification bus before dunst could be D-Bus activated
	hl.exec_cmd("swaync")
	hl.exec_cmd("waybar")
	hl.exec_cmd("swayosd-server")
	hl.exec_cmd("awww-daemon")
	-- the theme's wallpaper: the one waypaper last set, or a theme's solid colour;
	-- then a new Windows Spotlight photo once a day (hypr/scripts/daily-wallpaper;
	-- remove that line for a fixed wallpaper)
	hl.exec_cmd("sleep 1 && ~/.local/bin/theme --wallpaper")
	hl.exec_cmd("sleep 2 && " .. scripts .. "/daily-wallpaper --watch")
	hl.exec_cmd("wl-paste --type text --watch cliphist store")
	hl.exec_cmd("wl-paste --type image --watch cliphist store")
	hl.exec_cmd("/usr/lib/polkit-gnome/polkit-gnome-authentication-agent-1")
	hl.exec_cmd("hypridle")
	hl.exec_cmd("hyprsunset")
	ticktick_hidden:set_enabled(true)
	hl.exec_cmd(scratchpads.ticktick.cmd)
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
-- The look (colours, borders, gaps, rounding, shadow, blur, animations, tab
-- bar, cursor) is the desktop theme's: bin/theme generates
-- themes/<name>/hyprland.lua from its theme.toml and points
-- ~/.local/state/theme/current at the folder. host/ holds this machine's
-- overrides of it, when the theme has any ([host.<uname -n>] in theme.toml).
local theme_state = os.getenv("HOME") .. "/.local/state/theme/"
for _, layer in ipairs({ "current", "host" }) do
	local file = theme_state .. layer .. "/hyprland.lua"
	local handle = io.open(file)
	if handle then
		handle:close()
		dofile(file)
	end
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
