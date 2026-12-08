-- Vimix: the flat Material look of the Vimix-dark-doder GTK theme. Loaded by
-- hypr/hyprland.lua after the Tokyo Night settings, so only what differs is
-- here. Thin solid blue border, small corners, no blur, glow or motion blur;
-- quicker animations on Material's emphasized curve.
local blue = "rgb(4285f4)"
local surface = "rgb(333539)"

hl.config({
	general = {
		border_size = 2,
		col = {
			active_border = blue,
			inactive_border = surface,
		},
	},

	decoration = {
		rounding = 6,
		-- the focused window stands out on the ultrawide, as in Storm
		dim_inactive = true,
		dim_strength = 0.08,
		shadow = { color = "rgba(000000aa)" },
		blur = { enabled = false },
		glow = { enabled = false },
		motion_blur = { enabled = false },
	},

	group = {
		col = {
			border_active = blue,
			border_inactive = surface,
		},
		groupbar = {
			font_family = "Roboto",
			gradients = false,
			col = {
				active = blue,
				inactive = surface,
			},
		},
	},
})

-- Material's emphasized easing; about a third faster than the base speeds
hl.curve("emphasized", { type = "bezier", points = { { 0.2, 0 }, { 0, 1 } } })

hl.animation({ leaf = "global", enabled = true, speed = 7, bezier = "emphasized" })
hl.animation({ leaf = "windowsIn", enabled = true, speed = 3, bezier = "emphasized", style = "popin 90%" })
hl.animation({ leaf = "windowsOut", enabled = true, speed = 1.5, bezier = "emphasized", style = "popin 90%" })
hl.animation({ leaf = "windowsMove", enabled = true, speed = 3, bezier = "emphasized" })
hl.animation({ leaf = "border", enabled = true, speed = 3, bezier = "emphasized" })
hl.animation({ leaf = "borderangle", enabled = false })
hl.animation({ leaf = "fade", enabled = true, speed = 2, bezier = "emphasized" })
hl.animation({ leaf = "layersIn", enabled = true, speed = 2, bezier = "emphasized", style = "fade" })
hl.animation({ leaf = "layersOut", enabled = true, speed = 1, bezier = "emphasized", style = "fade" })
hl.animation({ leaf = "workspaces", enabled = true, speed = 2.5, bezier = "emphasized", style = "slidefade 15%" })
