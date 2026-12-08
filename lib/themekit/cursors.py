"""Cursor themes on this machine: names, the sizes each ships, inheritance.

Moved here from bin/mouse-tweak when the desktop theme took over the cursor;
the Theme settings GUI uses them to list cursors and warn about sizes.
"""

import re
import struct
from pathlib import Path

HOME = Path.home()
ICON_DIRS = [
    Path("/usr/share/icons"),
    HOME / ".icons",
    HOME / ".local/share/icons",
]

CURSOR_SIZES = [16, 24, 32, 40, 48, 64, 72, 96, 128]


def list_cursor_themes():
    themes = set()
    for base in ICON_DIRS:
        if not base.is_dir():
            continue
        try:
            for entry in base.iterdir():
                if (entry / "cursors").is_dir():
                    themes.add(entry.name)
        except OSError:
            continue
    return sorted(themes, key=str.lower)


XCURSOR_IMAGE = 0xFFFD0002


def native_cursor_sizes(theme):
    """Sizes a cursor theme ships, read from its arrow cursor; [] if unknown.
    X11 shows the nearest of these; Hyprland scales to the exact size asked for,
    so a size the theme lacks looks bigger (or blurrier) there."""
    for base in ICON_DIRS:
        for cursor in ("left_ptr", "default"):
            try:
                data = (base / theme / "cursors" / cursor).read_bytes()
            except OSError:
                continue
            if data[:4] != b"Xcur":
                continue
            try:
                (ntoc,) = struct.unpack_from("<I", data, 12)
                toc = [struct.unpack_from("<III", data, 16 + i * 12) for i in range(ntoc)]
            except struct.error:
                return []
            return sorted({size for kind, size, _pos in toc if kind == XCURSOR_IMAGE})
    return []


def inherited_cursor_themes(theme):
    """Themes with cursors that `theme` inherits (its index.theme's Inherits=).
    Hyprland loads those alongside the theme, sorted by path, and keeps the
    first copy of each shape, so an inherited theme can win: the Vimix icon
    theme ships cursors but inherits Adwaita, and Hyprland showed Adwaita's."""
    for base in ICON_DIRS:
        try:
            text = (base / theme / "index.theme").read_text(errors="replace")
        except OSError:
            continue
        m = re.search(r"^\s*Inherits\s*=\s*(.*)$", text, re.M)
        names = [n.strip() for n in m.group(1).split(",")] if m else []
        return [n for n in names
                if n and n != theme and any((b / n / "cursors").is_dir() for b in ICON_DIRS)]
    return []
