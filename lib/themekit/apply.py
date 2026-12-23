"""Make a theme the desktop's: point the links at it and reload what's open.

switch(id) is what `theme NAME` and the GUI's "Use this theme" do; the GUI's
live preview calls reload(changed files) after regenerating, which reloads
only the apps those files belong to.
"""

import os
import shutil
import subprocess
import time
from pathlib import Path

from .generate import NOHOST, STATE, gtk_theme_name, write_nohost, write_theme
from .model import THEMES, Theme, hostname

HOME = Path.home()
CURRENT = STATE / "current"
HOST = STATE / "host"
HYPRLAND = bool(os.environ.get("HYPRLAND_INSTANCE_SIGNATURE"))


def run(*cmd, timeout=10):
    """Run a command, ignoring failure: one app not running mustn't stop the rest."""
    try:
        return subprocess.run(cmd, capture_output=True, text=True, timeout=timeout)
    except (OSError, subprocess.SubprocessError):
        return None


def current_id():
    try:
        return Path(os.readlink(CURRENT)).name
    except OSError:
        return None


def layered(name):
    """A standalone file (gsettings, rofi.env, …): host/ first, then current/."""
    for layer in (HOST, CURRENT):
        p = layer / name
        if p.exists():
            return p
    return None


def link(path, target):
    path.parent.mkdir(parents=True, exist_ok=True)
    if path.is_symlink() and os.readlink(path) == str(target):
        return
    tmp = path.with_name(path.name + ".tmp")
    if tmp.is_symlink() or tmp.exists():
        tmp.unlink()
    tmp.symlink_to(target)
    os.replace(tmp, path)


def set_links(theme_id):
    write_nohost()
    d = THEMES / theme_id
    link(CURRENT, d)
    host_dir = d / "hosts" / hostname()
    link(HOST, host_dir if host_dir.is_dir() else NOHOST)


def link_gtk3(theme_id):
    """A generated GTK3 theme is found by name in ~/.local/share/themes."""
    t = Theme.load(theme_id)
    if t.value("gtk.theme") == "generated":
        link(HOME / ".local/share/themes" / gtk_theme_name(t), t.dir / "gtk")


# ------------------------------------------------------------- per app --
def apply_gtk():
    f = layered("gsettings")
    if f:
        for line in f.read_text().splitlines():
            if not line.strip() or line.startswith("#"):
                continue
            key, value = line.split(" ", 1)
            run("gsettings", "set", "org.gnome.desktop.interface", key, value)
    css = layered("gtk-4.0.css")
    if css:
        link(HOME / ".config/gtk-4.0/gtk.css", css)


def nudge_gtk3():
    """GTK3 apps re-read a theme only when its name changes: flip it and back."""
    r = run("gsettings", "get", "org.gnome.desktop.interface", "gtk-theme")
    if r and r.returncode == 0:
        name = r.stdout.strip().strip("'")
        run("gsettings", "set", "org.gnome.desktop.interface", "gtk-theme", "Adwaita")
        time.sleep(0.2)
        run("gsettings", "set", "org.gnome.desktop.interface", "gtk-theme", name)


def apply_papirus(theme_id, ask=True):
    """Papirus folder colour; papirus-folders edits the system theme, so pkexec."""
    t = Theme.load(theme_id)
    want = t.value("gtk.papirus_folders")
    icons = t.value("gtk.icon_theme") or ""
    if not want or not icons.startswith("Papirus") or not shutil.which("papirus-folders"):
        return
    keep = Path("/var/lib/papirus-folders/keep")
    have = None
    if keep.exists():
        for line in keep.read_text().splitlines():
            if line.startswith("color="):
                have = line.split("=", 1)[1]
    if have != want and ask:
        run("pkexec", "papirus-folders", "-C", want, "--theme", icons, timeout=120)


def apply_cursor():
    # mouse-tweak --apply reads the theme's cursor (host/ first) and sets it
    # live in either session, plus the X and GTK files i3 apps read
    run(str(HOME / ".local/bin/mouse-tweak"), "--apply", timeout=20)


def restart(name):
    """Stop a daemon Hyprland started and start it again as Hyprland's child."""
    killed = run("pkill", "-x", name)
    if killed and killed.returncode == 0:
        for _ in range(50):
            r = run("pgrep", "-x", name)
            if not r or r.returncode != 0:
                break
            time.sleep(0.1)
    run("hyprctl", "dispatch", f'hl.dsp.exec_cmd("{name}")')


def reload_waybar():
    """SIGUSR2 makes Waybar re-read its config and stylesheet, imports included."""
    run("pkill", "-SIGUSR2", "-x", "waybar")


def wallpaper():
    f = layered("wallpaper")
    if f:
        run("awww", "clear", f.read_text().strip())
    else:
        run("waypaper", "--restore", timeout=30)


def reload_terminal():
    # Alacritty reloads open windows when its config changes; this changes
    # only the file's time, so git sees nothing
    cfg = HOME / ".config/alacritty/alacritty.toml"
    if cfg.exists():
        os.utime(cfg)
    tmpdir = Path(os.environ.get("TMUX_TMPDIR", "/tmp")) / f"tmux-{os.getuid()}"
    for sock in tmpdir.glob("*") if tmpdir.is_dir() else []:
        if sock.is_socket():
            run("tmux", "-S", str(sock), "source-file", str(HOME / ".tmux.conf"))


def reload_ghostty():
    run("pkill", "-SIGUSR2", "-x", "ghostty")


def reload_nvim():
    f = layered("nvim")
    if not f:
        return
    scheme = f.read_text().strip()
    rundir = Path(os.environ.get("XDG_RUNTIME_DIR", f"/run/user/{os.getuid()}"))
    for sock in rundir.glob("nvim.*.0"):
        run("timeout", "2", "nvim", "--server", str(sock), "--remote-expr",
            f"execute('colorscheme {scheme}')")


# which apps a generated file belongs to
RELOADERS = {
    "hyprland.lua": lambda: HYPRLAND and run("hyprctl", "reload"),
    "waybar.css": lambda: HYPRLAND and reload_waybar(),
    "swayosd.css": lambda: HYPRLAND and restart("swayosd-server"),
    "swaync.css": lambda: run("swaync-client", "--reload-css"),
    "alacritty.toml": reload_terminal,
    "ghostty.conf": reload_ghostty,
    "tmux.conf": reload_terminal,
    "gsettings": apply_gtk,
    "gtk-4.0.css": apply_gtk,
    "cursor": apply_cursor,
    "wallpaper": lambda: HYPRLAND and wallpaper(),
    "nvim": reload_nvim,
}


def reload(changed):
    """Reload the apps whose generated files changed (paths or names)."""
    names = {Path(p).name for p in changed}
    done = set()
    for name in names:
        fn = RELOADERS.get(name)
        if fn and fn not in done:
            done.add(fn)
            fn()
    if any(Path(p).suffix == ".lua" and "nvim/colors" in str(p) for p in changed):
        reload_nvim()
    if any("gtk-3.0" in str(p) for p in changed):
        nudge_gtk3()


def switch(theme_id, ask_password=True):
    """Make theme_id the desktop's theme and reload everything open."""
    if not (THEMES / theme_id / "theme.toml").exists():
        raise FileNotFoundError(f"no theme {theme_id} in {THEMES}")
    write_theme(theme_id)
    set_links(theme_id)
    link_gtk3(theme_id)
    apply_gtk()
    if HYPRLAND:
        run("hyprctl", "reload")
        reload_waybar()
        restart("swayosd-server")
        run("swaync-client", "--reload-css")
        wallpaper()
    apply_cursor()
    reload_terminal()
    reload_ghostty()
    reload_nvim()
    apply_papirus(theme_id, ask=ask_password)
