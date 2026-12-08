-- Tokyo Night Storm: Tokyo Night with calmer window chrome. Loaded by
-- hypr/hyprland.lua after the Tokyo Night settings, so only what differs is here.
local blue_purple = { colors = { "rgba(7aa2f7ff)", "rgba(bb9af7ff)" }, angle = 45 }

hl.config({
	general = {
		-- thinner, and the gradient holds still (borderangle below)
		border_size = 4,
		col = {
			active_border = blue_purple,
			inactive_border = "rgb(292e42)",
		},
	},

	decoration = {
		-- the focused window stands out on the ultrawide
		dim_inactive = true,
		dim_strength = 0.08,
	},

	group = {
		col = {
			border_active = blue_purple,
			border_inactive = "rgb(292e42)",
		},
		groupbar = {
			font_family = "FiraCode Nerd Font",
			col = {
				active = "rgb(7aa2f7)",
				inactive = "rgba(1f2335cc)",
			},
		},
	},
})

hl.animation({ leaf = "borderangle", enabled = false })

-- the bar and its popups are glass too, like rofi and the notifications
hl.layer_rule({
	name = "blur-ironbar",
	match = { namespace = "^(ironbar.*)$" },
	blur = true,
	ignore_alpha = 0.3,
})
