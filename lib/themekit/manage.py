"""Create, duplicate, delete, reorder, import and save themes."""

import copy
import re
import shutil
import tomllib
from pathlib import Path

from .generate import gtk_theme_name, write_theme
from .model import THEMES, Theme, theme_ids
from .palette import derive, from_image
from .schema import FIELDS
from .tomlio import dumps

HOME = Path.home()


def slug(name):
    s = re.sub(r"[^a-z0-9]+", "-", name.lower()).strip("-")
    return s or "theme"


def free_id(name):
    base = slug(name)
    tid, n = base, 2
    while (THEMES / tid).exists():
        tid, n = f"{base}-{n}", n + 1
    return tid


def validate(data):
    """Problems with a theme.toml's data, as strings (empty when it's fine)."""
    problems = []
    for section, table in data.items():
        if section in ("theme", "host") or not isinstance(table, dict):
            continue
        for key, value in table.items():
            if section == "anim" and key in ("curves", "leaves"):
                continue
            if f"{section}.{key}" not in FIELDS:
                problems.append(f"unknown setting {section}.{key}")
    t = Theme("check", data, None)
    for key, f in FIELDS.items():
        try:
            t.value(key)
        except (KeyError, ValueError) as e:
            problems.append(f"{key}: {e}")
    return problems


def save(t: Theme):
    """Write theme.toml and regenerate; returns the generated paths that changed."""
    text = dumps(t.data, title=f"{t.name}: the desktop theme bin/theme and Theme settings build from.")
    t.dir.mkdir(parents=True, exist_ok=True)
    (t.dir / "theme.toml").write_text(text)
    return write_theme(t.id)


def add_to_order(tid):
    order = THEMES / "order"
    ids = order.read_text().split() if order.exists() else theme_ids()
    if tid not in ids:
        ids.append(tid)
    order.write_text("\n".join(ids) + "\n")


def set_order(ids):
    (THEMES / "order").write_text("\n".join(ids) + "\n")


def create(name, data):
    tid = free_id(name)
    data = copy.deepcopy(data)
    data.setdefault("theme", {})["name"] = name
    t = Theme(tid, data, None)
    save(t)
    add_to_order(tid)
    return tid


def duplicate(source_id, name):
    data = copy.deepcopy(Theme.load(source_id, host=None).data)
    # two themes can't share one generated GTK3 theme name
    data.get("gtk", {}).pop("generated_name", None)
    data.get("theme", {}).pop("notes", None)
    return create(name, data)


def from_colours(name, bg, fg, accent):
    return create(name, {"palette": derive(bg, fg, accent)})


def from_wallpaper(name, path, dark=True):
    return create(name, {"palette": from_image(path, dark), "theme": {"notes": f"Palette from {Path(path).name}."}})


def import_file(path, name=None):
    data = tomllib.loads(Path(path).read_text())
    problems = validate(data)
    if problems:
        raise ValueError("; ".join(problems[:5]))
    data.get("gtk", {}).pop("generated_name", None)
    return create(name or data.get("theme", {}).get("name") or Path(path).stem, data)


def export_file(tid, path):
    shutil.copyfile(THEMES / tid / "theme.toml", path)


def delete(tid):
    t = Theme.load(tid, host=None)
    if t.value("gtk.theme") == "generated":
        link = HOME / ".local/share/themes" / gtk_theme_name(t)
        if link.is_symlink() and str(t.dir) in str(link.resolve()):
            link.unlink()
    if t.value("nvim.colorscheme") == "generated":
        (THEMES.parent / "nvim/colors" / f"{tid}.lua").unlink(missing_ok=True)
    shutil.rmtree(t.dir)
    set_order([i for i in theme_ids() if i != tid])


def wallpaper_now():
    """The image waypaper last set, for 'from the wallpaper'."""
    ini = HOME / ".config/waypaper/config.ini"
    if ini.exists():
        for line in ini.read_text().splitlines():
            if line.startswith("wallpaper ="):
                p = Path(line.split("=", 1)[1].strip()).expanduser()
                if p.exists():
                    return p
    walls = sorted((HOME / "Pictures/Wallpapers").glob("*/*"))
    return walls[-1] if walls else None
