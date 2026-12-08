"""Palettes for new themes: from three colours, or pulled from an image.

derive(bg, fg, accent) fills every palette role (theme.toml's [palette]);
the rest of a theme follows from those through the schema's defaults.
"""

import colorsys

from .color import Color

BLACK = Color(0, 0, 0)
WHITE = Color(255, 255, 255)

# hue (degrees) of each named hue role
HUES = {"red": 352, "orange": 24, "yellow": 42, "green": 95, "teal": 168, "cyan": 195,
        "blue": 222, "purple": 270}


def hls(c):
    return colorsys.rgb_to_hls(c.r / 255, c.g / 255, c.b / 255)


def from_hls(h, l, s):
    r, g, b = colorsys.hls_to_rgb(h % 1.0, max(0, min(1, l)), max(0, min(1, s)))
    return Color(round(r * 255), round(g * 255), round(b * 255))


def contrast(a, b):
    la, lb = sorted((a.luminance(), b.luminance()), reverse=True)
    return (la + 0.05) / (lb + 0.05)


def derive(bg, fg, accent):
    """Every palette role from a background, a text colour and an accent."""
    bg, fg, accent = (Color.parse(x) if isinstance(x, str) else x for x in (bg, fg, accent))
    dark = bg.luminance() < fg.luminance()
    edge = BLACK if dark else WHITE
    _, al, as_ = hls(accent)
    # the hues sit at the accent's lightness and saturation, readable on bg
    light = max(0.55, min(0.75, al)) if dark else max(0.3, min(0.45, al))
    sat = max(0.55, min(0.9, as_))
    hues = {name: from_hls(deg / 360, light, sat) for name, deg in HUES.items()}
    ah = hls(accent)[0] * 360
    hues["blue"] = accent if abs((ah - HUES["blue"] + 180) % 360 - 180) < 25 else hues["blue"]
    second = from_hls((ah + 50) / 360, al, as_)
    # text on the accent: the background when it reads well there, as in
    # Tokyo Night's focused workspace, else black or white
    on_accent = bg if contrast(accent, bg) >= 4.5 else (
        BLACK if contrast(accent, BLACK) >= contrast(accent, WHITE) else WHITE)
    roles = {
        "bg": bg,
        "bg_dark": bg.mix(edge, 0.2),
        "bg_alt": bg.mix(fg, 0.02),
        "surface": bg.mix(fg, 0.08),
        "border": bg.mix(fg, 0.18),
        "fg": fg,
        "fg_dim": fg.mix(bg, 0.18),
        "muted": fg.mix(bg, 0.5),
        "accent": accent,
        "accent2": second,
        "on_accent": on_accent,
        **hues,
        "red_light": hues["red"].mix(fg, 0.25),
    }
    return {k: v.hex() for k, v in roles.items()}


def from_image(path, dark=True):
    """A palette from an image's colours: its dominant hue for the background,
    its most vivid colour for the accent."""
    from PIL import Image

    with Image.open(path) as im:
        im = im.convert("RGB")
        im.thumbnail((160, 160))
        q = im.quantize(colors=12, method=Image.Quantize.MEDIANCUT)
        pal = q.getpalette()[: 12 * 3]
        counts = sorted(q.getcolors(), reverse=True)
    colours = [(n, Color(pal[i * 3], pal[i * 3 + 1], pal[i * 3 + 2])) for n, i in counts]
    dominant = colours[0][1]

    def vivid(c):
        _, l, s = hls(c)
        return s * (1 - abs(l - 0.55) * 1.6)
    accent = max((c for _, c in colours), key=vivid)
    h, _, s = hls(dominant)
    if dark:
        bg = from_hls(h, 0.11, min(s, 0.35))
        fg = from_hls(h, 0.88, min(s, 0.25))
        ah, al, as_ = hls(accent)
        accent = from_hls(ah, max(0.6, min(0.72, al)), max(0.6, as_))
    else:
        bg = from_hls(h, 0.96, min(s, 0.25))
        fg = from_hls(h, 0.18, min(s, 0.3))
        ah, al, as_ = hls(accent)
        accent = from_hls(ah, max(0.38, min(0.45, al)), max(0.6, as_))
    return derive(bg, fg, accent)
