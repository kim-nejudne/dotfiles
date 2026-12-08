"""Write theme.toml in one canonical layout (tomllib only reads).

Sections come in schema order, each key with its label as a comment, so a
file saved by the GUI reads like one written by hand. Free-form notes go in
[theme] notes, which survives every save.
"""

import json

from .schema import FIELDS

SECTION_ORDER = ["theme", "palette", "fonts", "hypr", "anim", "gtk", "cursor", "nvim", "wallpaper",
                 "ironbar", "rofi", "swaync", "swayosd", "wlogout", "hyprlock", "term", "tmux",
                 "gtk_colors"]


def scalar(v):
    if isinstance(v, bool):
        return "true" if v else "false"
    if isinstance(v, int):
        return str(v)
    if isinstance(v, float):
        return repr(v)
    if isinstance(v, str):
        if "\n" in v:
            return '"""\n' + v.replace("\\", "\\\\").replace('"""', '\\"""') + '"""'
        return json.dumps(v, ensure_ascii=False)
    if isinstance(v, list):
        return "[" + ", ".join(scalar(x) for x in v) + "]"
    if isinstance(v, dict):
        return "{ " + ", ".join(f"{k} = {scalar(x)}" for k, x in v.items()) + " }"
    raise TypeError(f"can't write {v!r} to TOML")


def _table(lines, header, table, section):
    plain = {k: v for k, v in table.items() if not (isinstance(v, dict) and k in SUBTABLES.get(section, ()))}
    if plain:
        lines.append(f"[{header}]")
        for k, v in plain.items():
            f = FIELDS.get(f"{section}.{k}")
            note = f"  # {f.label}" if f and "\n" not in scalar(v) else ""
            lines.append(f"{k} = {scalar(v)}{note}")
        lines.append("")
    for sub in SUBTABLES.get(section, ()):
        if sub in table:
            if sub == "leaves":
                for leaf, d in table[sub].items():
                    lines.append(f"[{header}.{sub}.{leaf}]")
                    lines += [f"{k} = {scalar(x)}" for k, x in d.items()]
                    lines.append("")
            else:
                lines.append(f"[{header}.{sub}]")
                lines += [f"{k} = {scalar(x)}" for k, x in table[sub].items()]
                lines.append("")


SUBTABLES = {"anim": ("curves", "leaves")}


def ordered(data):
    keys = [s for s in SECTION_ORDER if s in data] + sorted(k for k in data if k not in SECTION_ORDER + ["host"])
    return keys


def dumps(data, title=None):
    lines = []
    if title:
        lines += [f"# {title}", "# Values not listed take the defaults in lib/themekit/schema.py.", ""]
    for section in ordered(data):
        _table(lines, section, data[section], section)
    for host, hd in sorted(data.get("host", {}).items()):
        # resetting a machine's last override leaves empty tables: skip them
        hd = {section: table for section, table in hd.items() if table}
        if not hd:
            continue
        lines.append(f"# ---- this machine only: {host}")
        lines.append("")
        for section in ordered(hd):
            _table(lines, f"host.{host}.{section}", hd[section], section)
    return "\n".join(lines).rstrip() + "\n"
