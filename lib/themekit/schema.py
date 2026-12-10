"""Every setting a theme.toml can hold: type, default, label and GUI page.

Keys are "section.name" and match theme.toml's tables ([palette] bg = …).
A default may be an expression: "@role" refers to a palette role or another
field ("@fonts.ui"), and colours also take "@bg/0.8" and "mix(@a, @b, 0.3)"
(color.py). A theme stores only the values that differ from these defaults,
plus its palette, so the defaults are written to suit any palette, not only
Tokyo Night; themes/tokyonight/theme.toml holds Tokyo Night's exceptions.

Advanced fields are the per-app colours and sizes; the GUI folds them under
each page's "Advanced" expander.
"""

from dataclasses import dataclass, field as dc_field


@dataclass
class Field:
    key: str
    type: str          # color gradient int float bool str font enum
    default: object
    label: str
    page: str
    group: str = ""
    advanced: bool = False
    choices: tuple = ()
    min: float = 0
    max: float = 100
    step: float = 1
    nullable: bool = False  # None = "not set": the app keeps its own default
    help: str = ""
    host_ok: bool = True    # may be overridden per machine


FIELDS: dict[str, Field] = {}
PAGES = ["Colours", "Window", "Animations", "Fonts & GTK", "Bar & Terminal", "Wallpaper"]


def F(key, type, default, label, page, group="", **kw):
    FIELDS[key] = Field(key, type, default, label, page, group, **kw)


def A(key, type, default, label, page, group="", **kw):
    F(key, type, default, label, page, group, advanced=True, **kw)


# ---------------------------------------------------------------- palette --
P = "Colours"
F("palette.bg", "color", "#1f2335", "Background", P, "Palette",
  help="Bars, notifications, popups")
F("palette.bg_dark", "color", "#1a1b26", "Darker background", P, "Palette")
F("palette.bg_alt", "color", "#222436", "Window background", P, "Palette",
  help="Terminal, rofi and GTK windows")
F("palette.surface", "color", "#292e42", "Surface", P, "Palette", help="Hover, cards, inactive borders")
F("palette.border", "color", "#364365", "Border", P, "Palette")
F("palette.fg", "color", "#c0caf5", "Text", P, "Palette")
F("palette.fg_dim", "color", "#a9b1d6", "Dim text", P, "Palette")
F("palette.muted", "color", "#565f89", "Muted text", P, "Palette")
F("palette.accent", "color", "#7aa2f7", "Accent", P, "Palette")
F("palette.accent2", "color", "#bb9af7", "Second accent", P, "Palette", help="Border gradient end")
F("palette.on_accent", "color", "#1f2335", "Text on accent", P, "Palette")
F("palette.red", "color", "#f7768e", "Red", P, "Hues")
F("palette.red_light", "color", "#ff899d", "Light red", P, "Hues")
F("palette.orange", "color", "#ff9e64", "Orange", P, "Hues")
F("palette.yellow", "color", "#e0af68", "Yellow", P, "Hues")
F("palette.green", "color", "#9ece6a", "Green", P, "Hues")
F("palette.teal", "color", "#73daca", "Teal", P, "Hues")
F("palette.cyan", "color", "#7dcfff", "Cyan", P, "Hues")
F("palette.blue", "color", "#7aa2f7", "Blue", P, "Hues")
F("palette.purple", "color", "#bb9af7", "Purple", P, "Hues")

# terminal colours (Alacritty; tmux and Neovim follow them through the theme)
T = "Terminal colours"
A("term.bg", "color", "@bg_alt", "Background", P, T)
A("term.fg", "color", "@fg", "Text", P, T)
A("term.cursor", "color", "@fg", "Cursor", P, T)
A("term.cursor_text", "color", "@bg_dark", "Text under cursor", P, T)
A("term.selection_bg", "color", None, "Selection", P, T, nullable=True)
A("term.selection_text", "color", None, "Selection text", P, T, nullable=True,
  help="A colour, or empty to keep each cell's own")
ANSI = ["black", "red", "green", "yellow", "blue", "magenta", "cyan", "white"]
_normal = {"black": "mix(@bg_dark, #000000, 0.3)", "red": "@red", "green": "@green",
           "yellow": "@yellow", "blue": "@blue", "magenta": "@purple", "cyan": "@cyan",
           "white": "@fg_dim"}
for name in ANSI:
    A(f"term.{name}", "color", _normal[name], name.capitalize(), P, T)
for name in ANSI:
    base = "@muted" if name == "black" else "@fg" if name == "white" else \
        f"mix(@term.{name}, #ffffff, 0.15)"
    A(f"term.bright_{name}", "color", base, f"Bright {name}", P, T)
A("term.color16", "color", "@orange", "Colour 16", P, T)
A("term.color17", "color", "mix(@red, #000000, 0.2)", "Colour 17", P, T)

# GTK named colours: GTK4's user CSS always, and the generated GTK3 theme
GTK_COLORS = {
    "accent_color": "@accent", "accent_bg_color": "@accent", "accent_fg_color": "@on_accent",
    "destructive_color": "@red", "destructive_bg_color": "@red", "destructive_fg_color": "@bg",
    "error_color": "@red", "error_bg_color": "@red", "error_fg_color": "@bg",
    "warning_color": "@yellow", "warning_bg_color": "@yellow", "warning_fg_color": "@bg",
    "success_color": "@green", "success_bg_color": "@green", "success_fg_color": "@bg",
    "window_bg_color": "@bg_alt", "window_fg_color": "@fg",
    "view_bg_color": "@bg", "view_fg_color": "@fg",
    "headerbar_bg_color": "@bg", "headerbar_fg_color": "@fg",
    "headerbar_border_color": "@border", "headerbar_backdrop_color": "@bg",
    "headerbar_shade_color": "rgba(0, 0, 0, 0.36)",
    "sidebar_bg_color": "@surface", "sidebar_fg_color": "@fg",
    "sidebar_backdrop_color": "@bg_alt", "sidebar_shade_color": "rgba(0, 0, 0, 0.36)",
    "secondary_sidebar_bg_color": "@bg_alt", "secondary_sidebar_fg_color": "@fg",
    "secondary_sidebar_backdrop_color": "@bg_alt",
    "card_bg_color": "@surface", "card_fg_color": "@fg", "card_shade_color": "rgba(0, 0, 0, 0.36)",
    "dialog_bg_color": "@surface", "dialog_fg_color": "@fg",
    "popover_bg_color": "@surface", "popover_fg_color": "@fg",
    "thumbnail_bg_color": "@surface", "thumbnail_fg_color": "@fg",
    "shade_color": "rgba(0, 0, 0, 0.36)", "scrollbar_outline_color": "@bg",
}
for name, default in GTK_COLORS.items():
    A(f"gtk_colors.{name}", "color", default, name.replace("_", " ").capitalize(), P,
      "GTK named colours", host_ok=False)

# ------------------------------------------------------------- window look --
W = "Window"
F("hypr.border_size", "int", 4, "Border width", W, "Border", max=12)
F("hypr.border_active", "gradient", {"colors": ["@accent", "@accent2"], "angle": 45},
  "Focused border", W, "Border")
F("hypr.border_inactive", "color", "@bg", "Unfocused border", W, "Border")
F("hypr.rounding", "int", 12, "Corner radius", W, "Shape", max=40)
A("hypr.rounding_power", "float", 2.0, "Corner curve", W, "Shape", min=1, max=10, step=0.1)
F("hypr.gaps_in", "int", 16, "Gap between windows", W, "Shape", max=80)
F("hypr.gaps_out", "int", 32, "Gap to screen edges", W, "Shape", max=120)
F("hypr.active_opacity", "float", 1.0, "Focused opacity", W, "Opacity", min=0.3, max=1, step=0.01)
F("hypr.inactive_opacity", "float", 1.0, "Unfocused opacity", W, "Opacity", min=0.3, max=1, step=0.01)
F("hypr.dim_inactive", "bool", False, "Dim unfocused windows", W, "Opacity")
F("hypr.dim_strength", "float", 0.05, "Dim strength", W, "Opacity", min=0, max=0.5, step=0.01)
F("hypr.shadow", "bool", True, "Shadow", W, "Shadow")
A("hypr.shadow_range", "int", 56, "Shadow size", W, "Shadow", max=200)
A("hypr.shadow_power", "int", 2, "Shadow falloff", W, "Shadow", min=1, max=4)
A("hypr.shadow_offset_x", "int", 0, "Shadow offset x", W, "Shadow", min=-100)
A("hypr.shadow_offset_y", "int", 20, "Shadow offset y", W, "Shadow", min=-100)
A("hypr.shadow_color", "color", "#0000008c", "Shadow colour", W, "Shadow")
A("hypr.shadow_color_inactive", "color", "#00000047", "Unfocused shadow colour", W, "Shadow")
F("hypr.blur", "bool", True, "Blur", W, "Blur", help="Behind translucent windows and menus")
F("hypr.blur_style", "enum", "normal", "Blur style", W, "Blur", choices=("normal", "acrylic"),
  help="Acrylic adds refraction and tint; it costs more GPU")
A("hypr.blur_size", "int", 8, "Blur size", W, "Blur", min=1, max=30)
A("hypr.blur_passes", "int", 3, "Blur passes", W, "Blur", min=1, max=6)
A("hypr.blur_vibrancy", "float", 0.17, "Blur vibrancy", W, "Blur", min=0, max=1, step=0.01)
F("hypr.glow", "bool", True, "Glow around the focused window", W, "Glow")
A("hypr.glow_range", "int", 10, "Glow size", W, "Glow", max=60)
A("hypr.glow_power", "int", 3, "Glow falloff", W, "Glow", min=1, max=4)
A("hypr.glow_color", "color", "@accent/0.333", "Glow colour", W, "Glow")
A("hypr.glow_color_inactive", "color", "transparent", "Unfocused glow colour", W, "Glow")
F("hypr.motion_blur", "bool", True, "Motion blur", W, "Glow")
A("hypr.background", "color", "@bg_dark", "Empty desktop colour", W, "Misc",
  help="Shows before the wallpaper loads")
G = "Tab groups"
A("hypr.groupbar_font", "font", "@fonts.ui", "Tab font", W, G)
A("hypr.groupbar_font_size", "int", 11, "Tab font size", W, G, min=6, max=30)
A("hypr.groupbar_height", "int", 20, "Tab height", W, G, min=8, max=60)
A("hypr.groupbar_gradients", "bool", True, "Filled tabs", W, G)
A("hypr.groupbar_rounding", "int", 6, "Tab corner radius", W, G, max=30)
A("hypr.groupbar_active", "color", "@accent", "Focused tab", W, G)
A("hypr.groupbar_inactive", "color", "@bg/0.8", "Other tabs", W, G)
A("hypr.groupbar_text", "color", "@on_accent", "Focused tab text", W, G)
A("hypr.groupbar_text_inactive", "color", "@fg", "Other tab text", W, G)

# -------------------------------------------------------------- animations --
N = "Animations"
F("anim.enabled", "bool", True, "Animations", N)
# curves and per-animation settings are tables, not fields (see DEFAULT_CURVES)
DEFAULT_CURVES = {
    "easeOutQuint": [0.23, 1, 0.32, 1],
    "overshot": [0.05, 0.9, 0.1, 1.05],
    "linear": [0, 0, 1, 1],
    "quick": [0.15, 0, 0.1, 1],
}
# leaf → (enabled, speed, curve, style)
DEFAULT_LEAVES = {
    "global": (True, 10, "default", ""),
    "windowsIn": (True, 4.5, "overshot", "popin 80%"),
    "windowsOut": (True, 2, "linear", "popin 80%"),
    "windowsMove": (True, 4.5, "easeOutQuint", ""),
    "border": (True, 5, "easeOutQuint", ""),
    "borderangle": (True, 100, "linear", "loop"),
    "fade": (True, 3, "quick", ""),
    "layersIn": (True, 3, "easeOutQuint", "fade"),
    "layersOut": (True, 1.5, "linear", "fade"),
    "workspaces": (True, 3.5, "easeOutQuint", "slidefade 20%"),
}
LEAF_HELP = {
    "global": "Everything not listed",
    "windowsIn": "Window opens", "windowsOut": "Window closes", "windowsMove": "Window moves",
    "border": "Border colour change", "borderangle": "Gradient border rotation",
    "fade": "Fades", "layersIn": "Menus and bars open", "layersOut": "Menus and bars close",
    "workspaces": "Workspace switch",
}
STYLES = {
    "windowsIn": ["", "popin 80%", "popin 90%", "slide", "gnomed"],
    "windowsOut": ["", "popin 80%", "popin 90%", "slide", "gnomed"],
    "borderangle": ["", "loop", "once"],
    "layersIn": ["", "fade", "slide", "popin 90%"],
    "layersOut": ["", "fade", "slide", "popin 90%"],
    "workspaces": ["", "slide", "slidefade 15%", "slidefade 20%", "slidevert", "fade"],
}

# ----------------------------------------------------------- fonts and GTK --
FG = "Fonts & GTK"
F("fonts.ui", "font", "FiraCode Nerd Font, Fira Code", "Interface font", FG, "Fonts",
  help="Bar, notifications, menus, lock screen. A list is fine: “Roboto, RobotoMono Nerd Font Propo”")
F("fonts.mono", "font", "FiraCode Nerd Font Mono", "Monospace font", FG, "Fonts")
F("gtk.font", "str", "Sans 10", "GTK font", FG, "GTK", help="Family and size, e.g. “Inter 10”")
F("gtk.theme", "str", "generated", "GTK3 theme", FG, "GTK",
  help="An installed theme, or “generated”: adw-gtk3-dark recoloured with the GTK named colours")
A("gtk.generated_name", "str", None, "Generated GTK3 theme's name", FG, "GTK", nullable=True,
  host_ok=False, help="Defaults to the theme's name without spaces")
F("gtk.gtk4", "str", "palette", "GTK4 colours", FG, "GTK",
  help="“palette” (the GTK named colours), or an installed theme whose gtk-4.0 CSS to use")
F("gtk.color_scheme", "enum", "prefer-dark", "Colour scheme", FG, "GTK",
  choices=("prefer-dark", "default", "prefer-light"))
F("gtk.icon_theme", "str", "Papirus-Dark", "Icon theme", FG, "Icons")
F("gtk.papirus_folders", "str", None, "Papirus folder colour", FG, "Icons", nullable=True,
  help="papirus-folders colour (asks for your password when it changes)")
F("cursor.theme", "str", "Vimix-cursors", "Cursor theme", FG, "Cursor")
F("cursor.size", "int", 48, "Cursor size", FG, "Cursor", min=16, max=128, step=8)
F("nvim.colorscheme", "str", "generated", "Neovim colorscheme", FG, "Neovim",
  help="An installed colorscheme, or “generated” (aether.nvim, from the palette and terminal colours)")

# ------------------------------------------------------------ bar & friends --
B = "Bar & Terminal"
I = "Bar"
F("ironbar.font", "font", "@fonts.ui", "Bar font", B, I)
F("ironbar.font_size", "int", 13, "Bar font size", B, I, min=8, max=30)
F("ironbar.bg", "color", "@bg", "Bar background", B, I)
F("ironbar.fg", "color", "@fg", "Bar text", B, I)
F("ironbar.radius", "int", 12, "Bar corner radius", B, I, max=30)
F("ironbar.blur", "bool", False, "Glass bar (blurred)", B, I)
F("ironbar.transitions", "bool", True, "Hover transitions", B, I)
A("ironbar.border_width", "int", 1, "Bar border width", B, I, max=6)
A("ironbar.border", "color", "@border", "Bar border", B, I)
A("ironbar.button_radius", "int", 8, "Button corner radius", B, I, max=30)
A("ironbar.hover", "color", "@accent/0.2", "Button hover", B, I)
A("ironbar.ws_fg", "color", None, "Workspace text", B, I, nullable=True)
A("ironbar.ws_focused_bg", "color", "@accent", "Focused workspace", B, I)
A("ironbar.ws_focused_fg", "color", "@on_accent", "Focused workspace text", B, I)
A("ironbar.ws_urgent_bg", "color", "@yellow", "Urgent workspace", B, I)
A("ironbar.ws_urgent_fg", "color", "@on_accent", "Urgent workspace text", B, I)
A("ironbar.mode_radius", "int", 8, "Mode indicator radius", B, I, max=30)
A("ironbar.mode_bg", "color", "@purple", "Mode indicator", B, I)
A("ironbar.mode_fg", "color", "@on_accent", "Mode indicator text", B, I)
BLOCKS = {  # block: (label, default colour)
    "network": ("Network", "@green"), "cpu": ("CPU", "@purple"), "memory": ("Memory", "@blue"),
    "disk": ("Disk", "@red_light"), "audio": ("Volume", "@teal"), "battery": ("Battery", "@fg"),
    "clock": ("Clock", "@yellow"),
}
for blk, (label, colour) in BLOCKS.items():
    A(f"ironbar.{blk}_icon", "color", colour, f"{label} icon", B, "Bar blocks")
    A(f"ironbar.{blk}", "color", f"@ironbar.{blk}_icon", f"{label} value", B, "Bar blocks")
A("ironbar.power", "color", "@red", "Power button", B, "Bar blocks")
A("ironbar.notifications", "enum", "count", "Unread notifications", B, "Bar blocks",
  choices=("count", "dot"))
A("ironbar.count_bg", "color", "@red", "Unread badge", B, "Bar blocks")
A("ironbar.count_fg", "color", "@on_accent", "Unread badge text", B, "Bar blocks")
A("ironbar.count_radius", "int", 999, "Unread badge radius", B, "Bar blocks", max=999)
A("ironbar.popup_bg", "color", "@ironbar.bg", "Popup background", B, "Bar popups")
A("ironbar.popup_fg", "color", "@ironbar.fg", "Popup text", B, "Bar popups")
A("ironbar.popup_border_width", "int", 1, "Popup border width", B, "Bar popups", max=6)
A("ironbar.popup_border", "color", "@ironbar.border", "Popup border", B, "Bar popups")
A("ironbar.popup_radius", "int", "@ironbar.radius", "Popup corner radius", B, "Bar popups", max=30)
A("ironbar.calendar_clock", "color", "@accent", "Calendar clock", B, "Bar popups")

R = "Menus (rofi)"
F("rofi.font", "font", None, "Menu font", B, R, nullable=True, help="Family and size, e.g. “Inter 12”")
F("rofi.bg", "color", "@bg_alt/0.82", "Menu background", B, R)
F("rofi.radius", "int", 12, "Menu corner radius", B, R, max=30)
A("rofi.border_width", "int", 0, "Menu border width", B, R, max=6)
A("rofi.border", "color", "@border", "Menu border", B, R)
A("rofi.selected", "color", "@accent", "Selected row", B, R)
A("rofi.selected_fg", "color", "@on_accent", "Selected row text", B, R)
A("rofi.fg", "color", "@accent", "Row text", B, R)
A("rofi.input", "color", "@rofi.fg", "Input text", B, R)
A("rofi.message", "color", "@fg", "Hint text", B, R)
A("rofi.inner_bg", "color", "@rofi.bg/0", "Input and list background", B, R)
A("rofi.bg_var", "color", "@rofi.inner_bg", "Background variable", B, R,
  help="rofi's @bg, used for the text of a selected active row")
A("rofi.inner_radius", "int", 6, "Input and list corner radius", B, R, max=30)
A("rofi.row_radius", "int", None, "Row corner radius", B, R, nullable=True, max=30)
A("rofi.row_padding", "int", 2, "Row padding", B, R, max=20)
A("rofi.list_font", "font", "@fonts.mono", "Shortcut list font", B, R)
A("rofi.list_fg", "color", "@fg", "Shortcut list text", B, R)
A("rofi.list_red", "color", "@red", "Shortcut list warning", B, R)
A("rofi.list_selected", "color", "@accent/0.22", "Shortcut list selected row", B, R)
for cat, colour in {"apps": "@blue", "windows": "@purple", "workspaces": "@green",
                    "media": "@yellow", "system": "@fg"}.items():
    A(f"rofi.cat_{cat}", "color", colour, f"Shortcuts: {cat}", B, R)
A("rofi.star", "color", "@yellow", "Launcher favourite star", B, R)

S = "Notifications"
F("swaync.font", "font", "@fonts.ui", "Notification font", B, S)
F("swaync.radius", "int", 12, "Corner radius", B, S, max=30)
A("swaync.cc_bg", "color", "@bg/0.78", "Panel background", B, S)
A("swaync.bg", "color", "@bg", "Notification background", B, S)
A("swaync.bg_alpha", "float", 0.85, "Notification opacity", B, S, min=0, max=1, step=0.01)
A("swaync.bg_darker", "color", "@bg_dark", "Darker background", B, S)
A("swaync.bg_hover", "color", "@surface", "Hover", B, S)
A("swaync.bg_focus", "color", "@accent/0.15", "Focus", B, S)
A("swaync.border", "color", "@accent/0.35", "Border", B, S)
A("swaync.border_width", "int", None, "Border width", B, S, nullable=True, max=6)
A("swaync.close_bg", "color", "@fg/0.1", "Close button", B, S)
A("swaync.close_hover", "color", "@red/0.6", "Close button hover", B, S)
A("swaync.fg", "color", "@fg", "Text", B, S)
A("swaync.fg_disabled", "color", "@muted", "Disabled text", B, S)
A("swaync.selected", "color", "@accent", "Selected", B, S)
A("swaync.critical", "color", "@red", "Critical frame", B, S)
A("swaync.critical_width", "int", 1, "Critical frame width", B, S, max=6)
A("swaync.font_size_body", "int", 13, "Body size", B, S, min=8, max=30)
A("swaync.font_size_summary", "int", 14, "Summary size", B, S, min=8, max=30)
A("swaync.shadow", "bool", True, "Shadow", B, S)
A("swaync.transitions", "bool", True, "Transitions", B, S)

O = "Volume popup"
F("swayosd.font", "font", None, "Popup font", B, O, nullable=True)
A("swayosd.radius", "int", 999, "Corner radius", B, O, max=999)
A("swayosd.bar_radius", "int", 999, "Bar corner radius", B, O, max=999)
A("swayosd.bg", "color", "@bg/0.8", "Background", B, O)
A("swayosd.border", "color", "@accent/0.35", "Border", B, O)
A("swayosd.border_width", "int", 1, "Border width", B, O, max=6)
A("swayosd.fg", "color", "@fg", "Text and icon", B, O)
A("swayosd.trough", "color", "@fg/0.2", "Bar background", B, O)
A("swayosd.progress", "color", "@accent", "Bar", B, O)

L = "Power menu"
F("wlogout.font", "font", "@fonts.ui", "Power menu font", B, L)
F("wlogout.icons", "enum", "default", "Icons", B, L, choices=("default", "line", "custom"),
  help="wlogout's own, line icons in the text colour, or images named below")
A("wlogout.icon_color", "color", "@fg", "Line icon colour", B, L)
for button in ("lock", "logout", "suspend", "reboot", "shutdown"):
    A(f"wlogout.icon_{button}", "str", None, f"{button.capitalize()} image", B, L, nullable=True)
A("wlogout.backdrop", "color", "@bg_dark/0.55", "Backdrop", B, L)
A("wlogout.radius", "int", 16, "Button corner radius", B, L, max=40)
A("wlogout.border_width", "int", 2, "Button border width", B, L, max=6)
A("wlogout.border", "color", "@accent/0.25", "Button border", B, L)
A("wlogout.bg", "color", "@bg/0.8", "Button background", B, L)
A("wlogout.fg", "color", "@fg", "Button text", B, L)
A("wlogout.font_size", "int", 16, "Button text size", B, L, min=8, max=40)
A("wlogout.icon_size", "int", 25, "Icon size (%)", B, L, min=5, max=80)
A("wlogout.transitions", "bool", True, "Transitions", B, L)
A("wlogout.focus_border", "color", "@accent", "Focused border", B, L)
A("wlogout.focus_bg", "color", "@accent/0.25", "Focused background", B, L)
A("wlogout.shutdown_fg", "color", None, "Shutdown text", B, L, nullable=True)
A("wlogout.shutdown_border", "color", "@red", "Shutdown focused border", B, L)
A("wlogout.shutdown_bg", "color", "@red/0.25", "Shutdown focused background", B, L)

K = "Lock screen"
F("hyprlock.font", "font", "@fonts.ui", "Lock screen font", B, K)
F("hyprlock.show_user", "bool", False, "Show user name", B, K)
A("hyprlock.fg", "color", "@fg", "Clock", B, K)
A("hyprlock.fg_dim", "color", "@fg_dim", "Date", B, K)
A("hyprlock.user", "color", "@fg_dim/0.8", "User name", B, K)
A("hyprlock.blur_passes", "int", 3, "Background blur passes", B, K, max=6)
A("hyprlock.brightness", "float", 0.7, "Background brightness", B, K, min=0, max=1, step=0.05)
A("hyprlock.rounding", "int", "@hypr.rounding", "Field corner radius", B, K, min=-1, max=40)
A("hyprlock.inner", "color", "@bg/0.8", "Field", B, K)
A("hyprlock.outer", "gradient", {"colors": ["@accent/0.933", "@accent2/0.933"], "angle": 45},
  "Field ring", B, K)
A("hyprlock.check", "color", "@yellow/0.933", "Checking", B, K)
A("hyprlock.fail", "color", "@red/0.933", "Wrong password", B, K)

TM = "Terminal"
F("term.font", "font", "@fonts.mono", "Terminal font", B, TM)
F("term.font_size", "float", 12.0, "Terminal font size", B, TM, min=6, max=30, step=0.5)
F("term.padding", "int", None, "Padding", B, TM, nullable=True, max=60)
F("term.opacity", "float", None, "Opacity", B, TM, nullable=True, min=0.3, max=1, step=0.01)
A("term.offset_y", "int", 4, "Extra line height", B, TM, min=-10, max=20)
A("tmux.status_bg", "color", "@bg_alt", "tmux status bar", B, TM)
A("tmux.status_fg", "color", "@accent", "tmux status text", B, TM)
A("tmux.popup_border", "color", "@accent", "tmux popup border", B, TM)
A("tmux.popup_lines", "enum", "rounded", "tmux popup border style", B, TM,
  choices=("rounded", "single", "double", "heavy", "simple"))

# --------------------------------------------------------------- wallpaper --
WP = "Wallpaper"
F("wallpaper.mode", "enum", "daily", "Wallpaper", WP, choices=("daily", "solid"),
  help="Bing's image of the day (daily-wallpaper), or one colour")
F("wallpaper.color", "color", "@bg_dark", "Colour", WP)

# --------------------------------------------------------------------- meta --
META = ("name", "notes")  # [theme] name = "Tokyo Night"; notes = free text
