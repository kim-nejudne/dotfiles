-- Phosphor: a green monochrome CRT terminal. Loaded by hypr/hyprland.lua after
-- the Tokyo Night settings, so only what differs is here. Square, opaque, no
-- blur, shadow, glow or animations; gaps stay as they are.
local green = "rgb(33ff33)"
local dim = "rgb(1f991f)"
local black = "rgb(000c00)"

hl.config({
	general = {
		border_size = 2,
		col = {
			active_border = green,
			inactive_border = dim,
		},
	},

	decoration = {
		rounding = 0,
		shadow = { enabled = false },
		blur = { enabled = false },
		glow = { enabled = false },
		motion_blur = { enabled = false },
	},

	animations = {
		enabled = false,
	},

	group = {
		col = {
			border_active = green,
			border_inactive = dim,
		},
		groupbar = {
			font_family = "3270 Nerd Font",
			gradients = false,
			rounding = 0,
			col = {
				active = green,
				inactive = black,
			},
			text_color = black,
			text_color_inactive = green,
		},
	},

	misc = {
		background_color = black,
	},
})
