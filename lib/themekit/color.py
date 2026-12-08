"""Colours: parse the formats the themed configs use, write each app's format.

A value in theme.toml is a colour expression:

    "#7aa2f7"  "#7aa2f7cc"  "rgba(31, 35, 53, 0.88)"  "transparent"
    "@accent"            a palette role (or "@section.field", another field)
    "@bg/0.88"           a reference with its alpha replaced
    "mix(@bg, @accent, 0.25)"   25 % of the way from the first to the second

`resolve` turns an expression into a Color; the generator formats it per app.
"""

import re
from dataclasses import dataclass


@dataclass(frozen=True)
class Color:
    r: int
    g: int
    b: int
    a: float = 1.0  # 0..1, kept as written so CSS output stays "0.88", not "0.882"

    # ---- parsing -------------------------------------------------------
    @classmethod
    def parse(cls, text):
        t = text.strip().lower()
        if t == "transparent":
            return cls(0, 0, 0, 0.0)
        m = re.fullmatch(r"#([0-9a-f]{3}|[0-9a-f]{6}|[0-9a-f]{8})", t)
        if m:
            h = m.group(1)
            if len(h) == 3:
                h = "".join(c * 2 for c in h)
            a = int(h[6:8], 16) / 255 if len(h) == 8 else 1.0
            return cls(int(h[0:2], 16), int(h[2:4], 16), int(h[4:6], 16), a)
        # Hyprland: rgb(7aa2f7), rgba(7aa2f7cc)
        m = re.fullmatch(r"rgba?\(([0-9a-f]{6}|[0-9a-f]{8})\)", t)
        if m:
            return cls.parse("#" + m.group(1))
        m = re.fullmatch(r"rgba?\(\s*(\d+)\s*,\s*(\d+)\s*,\s*(\d+)\s*(?:,\s*([\d.]+)\s*)?\)", t)
        if m:
            a = float(m.group(4)) if m.group(4) is not None else 1.0
            return cls(int(m.group(1)), int(m.group(2)), int(m.group(3)), a)
        raise ValueError(f"not a colour: {text!r}")

    # ---- transforms ----------------------------------------------------
    def with_alpha(self, a):
        return Color(self.r, self.g, self.b, a)

    def mix(self, other, t):
        def ch(x, y):
            return round(x + (y - x) * t)
        return Color(ch(self.r, other.r), ch(self.g, other.g), ch(self.b, other.b),
                     round(self.a + (other.a - self.a) * t, 3))

    @property
    def a8(self):
        return round(self.a * 255)

    def key(self):
        """Comparable identity: 8-bit channels, as every app ends up using."""
        return (self.r, self.g, self.b, self.a8)

    def luminance(self):
        def lin(c):
            c /= 255
            return c / 12.92 if c <= 0.04045 else ((c + 0.055) / 1.055) ** 2.4
        return 0.2126 * lin(self.r) + 0.7152 * lin(self.g) + 0.0722 * lin(self.b)

    # ---- output formats --------------------------------------------------
    @property
    def hex6(self):
        return f"#{self.r:02x}{self.g:02x}{self.b:02x}"

    @property
    def hex8(self):
        return f"{self.hex6}{self.a8:02x}"

    def hex(self):
        """#rrggbb, or #rrggbbaa when not opaque (theme.toml, Alacritty, tmux)."""
        return self.hex6 if self.a8 == 255 else self.hex8

    def css(self):
        if self.a8 == 255:
            return self.hex6
        return f"rgba({self.r}, {self.g}, {self.b}, {fmt_num(self.a)})"

    def css_rgb(self):
        """CSS rgb()/rgba() even when opaque (SwayNC's variables are written so)."""
        if self.a8 == 255:
            return f"rgb({self.r}, {self.g}, {self.b})"
        return f"rgba({self.r}, {self.g}, {self.b}, {fmt_num(self.a)})"

    def triple(self):
        return f"{self.r}, {self.g}, {self.b}"

    def hypr(self):
        """Hyprland and hyprlock: rgb(rrggbb) or rgba(rrggbbaa)."""
        return f"rgb({self.hex6[1:]})" if self.a8 == 255 else f"rgba({self.hex8[1:]})"


def fmt_num(x):
    """1.0 → "1", 0.880 → "0.88", 12.0 → "12"."""
    s = f"{x:.3f}".rstrip("0").rstrip(".")
    return s if s not in ("", "-0") else "0"


_REF = re.compile(r"@([a-z0-9_.]+)(?:/([\d.]+))?$")
_MIX = re.compile(r"mix\(\s*(.+?)\s*,\s*(.+?)\s*,\s*([\d.]+)\s*\)$")


def resolve(expr, lookup, _depth=0):
    """Colour expression → Color. `lookup(name)` returns another expression."""
    if _depth > 20:
        raise ValueError(f"colour reference loop at {expr!r}")
    e = expr.strip()
    m = _REF.match(e)
    if m:
        c = resolve(lookup(m.group(1)), lookup, _depth + 1)
        return c.with_alpha(float(m.group(2))) if m.group(2) else c
    m = _MIX.match(e)
    if m:
        a = resolve(m.group(1), lookup, _depth + 1)
        b = resolve(m.group(2), lookup, _depth + 1)
        return a.mix(b, float(m.group(3)))
    return Color.parse(e)
