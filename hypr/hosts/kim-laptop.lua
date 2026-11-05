-- kim-laptop: AMD integrated graphics, built-in panel, battery, Wi-Fi, touchpad.
-- Loaded from the end of hypr/hyprland.lua (require "hosts.<uname -n>"),
-- the way i3/hosts/kim-laptop.conf is included from i3/config.

-- Built-in panel at its preferred mode; anything plugged in goes to the right.
hl.monitor({ output = "eDP-1", mode = "preferred", position = "0x0", scale = 1 })
hl.monitor({ output = "", mode = "preferred", position = "auto", scale = 1 })

-- Touchpad: the same settings as system/kim-laptop/etc/X11/xorg.conf.d/30-touchpad.conf,
-- which Hyprland ignores.
hl.config({
	input = {
		touchpad = {
			tap_to_click = true,
			tap_button_map = "lrm",
			disable_while_typing = true,
			clickfinger_behavior = true,
			natural_scroll = true,
		},
	},
})

-- Three-finger swipe left/right switches workspace (libinput-gestures does this under i3).
hl.gesture({ fingers = 3, direction = "horizontal", action = "workspace" })

-- Brightness keys, with a swayosd popup (i3 uses i3/scripts/brightness-osd).
hl.bind("XF86MonBrightnessUp", hl.dsp.exec_cmd("swayosd-client --brightness raise"), {
	locked = true,
	repeating = true,
	description = "Media: brightness up",
})
hl.bind("XF86MonBrightnessDown", hl.dsp.exec_cmd("swayosd-client --brightness lower"), {
	locked = true,
	repeating = true,
	description = "Media: brightness down",
})

-- Wi-Fi tray icon (NetworkManager). Locking on suspend is hypridle's job (hyprland.lua).
hl.on("hyprland.start", function()
	hl.exec_cmd("nm-applet")
end)
