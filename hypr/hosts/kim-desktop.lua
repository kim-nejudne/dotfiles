-- kim-desktop: NVIDIA GPU, one 3440x1440 monitor, UGREEN mouse.
-- Loaded from the end of hypr/hyprland.lua (require "hosts.<uname -n>"),
-- the way i3/hosts/kim-desktop.conf is included from i3/config.

-- Monitor. X calls this port DP-0; Hyprland uses the kernel's name, DP-1.
-- Its preferred mode is 60 Hz, so the refresh rate has to be explicit.
hl.monitor({ output = "DP-1", mode = "3440x1440@144", position = "0x0", scale = 1 })
-- Don't switch DP-1 to HDR/wide gamut when a fullscreen app (an HDR YouTube
-- video) asks for it: the output is 8-bit, so Hyprland only shows "wide color
-- gamut is enabled but the display is not in 10-bit mode". HDR content is
-- tone-mapped to SDR instead. To use HDR, set bitdepth = 10 on the monitor.
hl.config({ render = { cm_auto_hdr = 0 } })
-- anything else that gets plugged in: its preferred mode, to the right
hl.monitor({ output = "", mode = "preferred", position = "auto", scale = 1 })

-- Second monitor (portrait, right of DP-1), for when it's plugged back in.
-- Check its name with `hyprctl monitors` first; X called it DP-1.
-- hl.monitor({ output = "DP-2", mode = "1920x1080@144", position = "3440x0", scale = 1, transform = 1 })
-- hl.workspace_rule({ workspace = "10", monitor = "DP-2" })

-- NVIDIA: VA-API video decode (libva-nvidia-driver) and GLX for XWayland apps
hl.env("LIBVA_DRIVER_NAME", "nvidia")
hl.env("__GLX_VENDOR_LIBRARY_NAME", "nvidia")
hl.env("NVD_BACKEND", "direct")

-- The UGREEN mouse's speed and profile are applied by mouse-tweak (see
-- hyprland.lua), not here: Hyprland names it ugreen-mouse or ugreen-mouse-1
-- depending on the order its interfaces appear, which mouse-tweak looks up.

-- theme picker (bin/theme, themes/); desktop only
hl.bind(
	"SUPER + SHIFT + T",
	hl.dsp.exec_cmd("~/.local/bin/theme -theme ~/.config/rofi/glass.rasi"),
	{ description = "System: theme picker" }
)
