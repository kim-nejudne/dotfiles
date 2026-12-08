"""A theme: its theme.toml read, merged over the schema's defaults, resolved.

    t = Theme.load("vimix")              # values for this machine (uname -n)
    t = Theme.load("vimix", host=None)   # values without any host overrides
    t.color("ironbar.bg")  → Color
    t.value("hypr.rounding") → 6

theme.toml layout: one table per schema section ([palette], [hypr], …),
[theme] for the name and notes, [anim.curves] and [anim.leaves.<leaf>] for
animations, and [host.<uname -n>.<section>] for one machine's overrides.
"""

import copy
import os
import tomllib
from pathlib import Path

from .color import Color, resolve
from .schema import DEFAULT_CURVES, DEFAULT_LEAVES, FIELDS

REPO = Path(__file__).resolve().parents[2]
THEMES = REPO / "themes"


def hostname():
    return os.uname().nodename


def ref_key(name):
    """"@bg" names a palette role, "@ironbar.bg" any field."""
    return name if "." in name else f"palette.{name}"


class Theme:
    def __init__(self, theme_id, data, host=None):
        self.id = theme_id
        self.data = data            # the parsed theme.toml, as saved or as edited
        self.host = host

    # ---- loading ---------------------------------------------------------
    @classmethod
    def load(cls, theme_id, host="auto"):
        path = THEMES / theme_id / "theme.toml"
        with open(path, "rb") as f:
            data = tomllib.load(f)
        return cls(theme_id, data, hostname() if host == "auto" else host)

    @property
    def dir(self):
        return THEMES / self.id

    @property
    def name(self):
        return self.data.get("theme", {}).get("name", self.id)

    def copy(self):
        return Theme(self.id, copy.deepcopy(self.data), self.host)

    # ---- raw values ------------------------------------------------------
    def host_data(self):
        if not self.host:
            return {}
        return self.data.get("host", {}).get(self.host, {})

    def stored(self, key, host_layer=True):
        """The value theme.toml holds for key (host table first), or KeyError."""
        section, name = key.split(".", 1)
        if host_layer:
            h = self.host_data().get(section, {})
            if name in h:
                return h[name]
        return self.data.get(section, {})[name]

    def raw(self, key):
        try:
            return self.stored(key)
        except KeyError:
            return FIELDS[key].default

    def is_set(self, key, host_layer=False):
        try:
            self.stored(key, host_layer)
            return True
        except KeyError:
            return False

    # ---- resolved values -------------------------------------------------
    def value(self, key, _depth=0):
        f = FIELDS[key]
        v = self.raw(key)
        if v is None:
            return None
        if f.type == "color":
            return self.color(key)
        if f.type == "gradient":
            return self.gradient(key)
        if isinstance(v, str) and v.startswith("@") and _depth < 20:
            return self.value(ref_key(v[1:]), _depth + 1)
        return v

    def _lookup(self, name):
        key = ref_key(name)
        if key not in FIELDS:
            raise KeyError(f"{self.id}: unknown reference @{name}")
        v = self.raw(key)
        if v is None:
            raise ValueError(f"{self.id}: @{name} is not set")
        return v

    def color(self, key):
        v = self.raw(key)
        return None if v is None else resolve(v, self._lookup)

    def gradient(self, key):
        v = self.raw(key)
        if isinstance(v, str):  # a plain colour is a one-stop gradient
            return [resolve(v, self._lookup)], 0
        return [resolve(c, self._lookup) for c in v["colors"]], v.get("angle", 0)

    # ---- animations --------------------------------------------------------
    def curves(self):
        out = dict(DEFAULT_CURVES)
        out.update(self.data.get("anim", {}).get("curves", {}))
        out.update(self.host_data().get("anim", {}).get("curves", {}))
        return out

    def leaves(self):
        """leaf → dict(enabled, speed, curve, style)"""
        out = {}
        mine = self.data.get("anim", {}).get("leaves", {})
        host = self.host_data().get("anim", {}).get("leaves", {})
        for leaf, (enabled, speed, curve, style) in DEFAULT_LEAVES.items():
            d = {"enabled": enabled, "speed": speed, "curve": curve, "style": style}
            d.update(mine.get(leaf, {}))
            d.update(host.get(leaf, {}))
            out[leaf] = d
        return out

    # ---- editing (the GUI) -------------------------------------------------
    def set(self, key, value, host=False):
        """Store a value; None or the default removes the stored one.

        TOML has no null, so a nullable field is unset by removing it; no
        nullable field has a non-empty default, so nothing is lost."""
        section, name = key.split(".", 1)
        root = self.data.setdefault("host", {}).setdefault(self.host, {}) if host else self.data
        table = root.setdefault(section, {})
        if value is None or (value == FIELDS[key].default and not host):
            table.pop(name, None)
        else:
            table[name] = value
        if not table:
            root.pop(section, None)


def theme_ids():
    """Theme folder names, in themes/order then alphabetical."""
    found = sorted(p.parent.name for p in THEMES.glob("*/theme.toml"))
    order_file = THEMES / "order"
    order = order_file.read_text().split() if order_file.exists() else []
    return [t for t in order if t in found] + [t for t in found if t not in order]


def color_key(c: Color):
    return c.key() if c else None
