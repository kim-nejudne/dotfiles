-- kim-desktop: NVIDIA GPU, one 3440x1440 monitor, UGREEN mouse.
-- Loaded from the end of hypr/hyprland.lua (require "hosts.<uname -n>"),
-- the way i3/hosts/kim-desktop.conf is included from i3/config.

-- Monitor. X calls this port DP-0; Hyprland uses the kernel's name, DP-1.
-- Its preferred mode is 60 Hz, so the refresh rate has to be explicit.
hl.monitor({ output = "DP-1", mode = "3440x1440@144", position = "0x0", scale = 1 })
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

-- UGREEN mouse: the values mouse-tweak applies on X11 (mouse-tweak/settings.ini).
-- mouse-tweak uses xinput, which doesn't exist on Wayland; keep the two in sync.
hl.device({
    name = "ugreen-mouse",
    sensitivity = -0.37,
    accel_profile = "flat",
})
