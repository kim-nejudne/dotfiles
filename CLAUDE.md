# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## What this is

Personal dotfiles for Arch Linux + i3 (X11), kept identical across two machines: **kim-desktop** (AMD CPU, NVIDIA GPU, one 3440x1440 monitor on DP-0) and **kim-laptop** (AMD integrated graphics, battery, Wi-Fi via NetworkManager). Everything is configuration: there is no application, build step or test suite. Config files are symlinked into place, so editing a file here changes the live config directly.

Tools: i3, i3blocks, Alacritty, zsh (oh-my-zsh), Neovim, GDM as the display manager. Package managers are `pacman` and `yay` (AUR).

Both machines also have a **Hyprland** session next to i3 (picked in GDM), with the same keybindings, Waybar in place of i3blocks and SwayNC in place of dunst. A machine gets it when a `hypr/hosts/<host>.lua` exists.

**Per-machine differences are keyed on `uname -n`, not `hostname`**: the `hostname` binary comes from `inetutils`, which isn't installed on either machine. A machine named `<host>` needs `packages/<host>.txt` and `i3/hosts/<host>.conf`, and can have `system/<host>/` and `x11/<host>.Xresources`. Prefer making things detect the hardware over adding per-host files (the i3blocks network and battery blocks do this).

## Deployment

- **`setup.sh`** brings a machine in line with the repo, and is safe to re-run: every step checks first and only changes what differs. `./setup.sh --dry-run` prints what it would do and runs no sudo. Steps, in order:
  1. `pacman.conf` tweaks
  2. yay bootstrap
  3. `yay -S --needed` from `packages/common.txt` + `packages/<host>.txt`, then marks every listed package as explicitly installed
  4. `/etc` files from `system/common/` + `system/<host>/` (then `systemctl daemon-reload` when a file under `/etc/systemd` changed)
  5. services and groups
  6. zsh login shell and the hBlock `/etc/hosts` blocklist
  7. theme files regenerated from `theme.toml` when stale, the symlink script, then the GDM login screen's mouse speed (from `mouse-tweak/settings.ini`) and cursor (from the desktop theme)
  8. oh-my-zsh, tmux plugins, Volta (`packages/volta.txt`), and the claude and bun installers
  9. Neovim's first launch, run headlessly: plugins at the versions in `lazy-lock.json` (`Lazy! restore`, never `sync`), treesitter parsers and Mason tools
  10. repo clones from `repos.txt`, then `~/Documents/claude-skills/install.sh`, which links the Claude Code skills and autopilots

  Service lists are at the top of the script. Run as any user other than `PERSONAL_USER` (`kim`), it skips the `docker` and `libvirt` groups and step 10.
- **`setup-work-user.sh <user>`** (run as kim, same `--dry-run`) adds the work login: it moves this repo to `/opt/dotfiles` (group `dotfiles`, group-write ACLs, `core.sharedRepository=group`, a system `safe.directory`), leaves `~/Documents/dotfiles` as a link to it (so every existing link still resolves), creates the user (zsh, `wheel` + `dotfiles`, `~/.cache` subvolume), lets `wheel` use sudo (`/etc/sudoers.d/10-wheel`) and links its `~/Documents/dotfiles`. The rest is by hand, in `WORK-USER.md`. Only kim commits and pushes; the work user has no personal GitHub credentials. Work names, emails and accounts never go in this repo.
- **`setup-work-laptop.sh`** (run on the laptop, same `--dry-run`) sets up the laptop's work login like the desktop's. As kim, `setup-work-laptop.sh <user>` runs `setup.sh` and `setup-work-user.sh`. As the work user, `setup-work-laptop.sh <desktop address>` copies files from the desktop over SSH (one way, never over a newer file), runs the setup scripts, logs in to GitHub, clones the work repos and installs the uv tools and Claude Code plugins. What to copy and clone is listed in the desktop's untracked `~/.config/work-laptop/`, because work names never go in this repo. Steps are in `WORK-USER.md`.
- **`create-dotfiles-symlinks.sh`** symlinks config into place from its `LINKS` table (`"repo path|target"`; to deploy a new file, add a line). A real file or directory at a target is **moved aside to `<target>.pre-dotfiles`, never deleted**. `--check` reports links that are missing or were replaced by an app saving over them (nwg-look, `xdg-mime` and flameshot do this). A few links are conditional, added after the table: Hyprland's (on machines with a `hypr/hosts/<host>.lua`) and libinput-gestures' (where it's installed, i.e. the laptop). Dropping an entry doesn't remove a link that already exists; delete it by hand.
- **`setup-hyprland-desktop.sh`** (same style and `--dry-run` as `setup.sh`) sets up the Hyprland session on a machine with a `hypr/hosts/<host>.lua`: installs `packages/hyprland.txt`, runs the symlink script, copies `waypaper/config.ini` once and runs Hyprland's config check. On such a machine, `setup.sh`, `pkg-drift` and the symlink script include the Hyprland packages and links too.
- **`setup-obs-worklog.sh`** (same style and `--dry-run`; run as each user that records, OBS closed; needs a systemd user manager, not a desktop session) sets up OBS to record the work day: `~/Videos/worklog`, the `worklog` profile and scene collection from `obs-studio/` (only if missing; an existing collection only gets both audio sources moved to the `default` device) and selected in `user.ini`, OBS's WebSocket server with a per-user password on port 4455 + (uid − 1000), and links and enables `bin/obs-audio-watchdog` (`obs-audio-watchdog.service`) and the `worklog-cleanup` timer (deletes recordings after 14 days). The watchdog reattaches OBS's audio when a device appears or the default changes, and sends a critical notification when a recording has had no live mic signal for 30 s; `obs-audio-watchdog --selftest` checks it. It exists because a USB mic dropout on 2026-12-14 left 9 hours of recordings silent.
- **`bin/pkg-drift`** (linked to `~/.local/bin`) compares `pacman -Qqe` with this host's package lists. No output means they agree.
- **`bin/caffeinate`** (Hyprland, linked to `~/.local/bin`) keeps the screen awake and Slack from going away until Ctrl+C: a systemd idle inhibitor (hypridle honours it) plus a `wtype` Shift tap every 60s, which Hyprland counts as input. Replaces the X11-only AUR `caffeinate`.
- `system/` files are **copied** into `/etc`, not symlinked, so edits there need `./setup.sh` (and usually an X restart).

Because configs are symlinked, most edits are live immediately. Exceptions that need a reload: i3 (`$mod+Shift+r` restart), zsh (new shell), X resources and `.xprofile` (log out and back in). Hyprland reloads its own config on save; `$mod+Shift+r` there also reloads Waybar and SwayNC. Waybar re-reads its `config.jsonc` and `style.css` on `pkill -SIGUSR2 waybar` (which `$mod+Shift+r` sends).

## Verifying changes

There is no test suite, but most configs have a syntax check. Run these after editing. A broken i3 config in particular can leave the session unusable.

- `i3 -C -c i3/config`: validate the i3 config without applying it; exit 0 and no output means clean.
  - It does report errors inside included files, but **a missing include file passes silently**.
  - The host include uses `uname -n`, so on the desktop it only checks the desktop's host file. To check another host's file, validate a copy of `i3/config` whose include line names that file directly.
  - Also note that `bindsym` commands are only parsed when the key is pressed, so `-C` won't catch a typo in one.
- `Hyprland --verify-config -c ~/.config/hypr/hyprland.lua`: validate the Hyprland config; the verdict (`config ok`, or the errors) is printed after the startup log. Unlike `i3 -C`, it runs the whole file, host file included, so it catches unknown options, bad key names, bad rule fields and bad dispatcher arguments. Code inside a bound Lua function only runs when the key is pressed.
- `cd hypr && lua-language-server --check .`: type-check the Lua against Hyprland's stubs (`hypr/.luarc.json` points at `/usr/share/hypr/stubs`; Neovim's lua_ls uses the same file).
- `shellcheck setup.sh setup-work-user.sh setup-work-laptop.sh setup-hyprland-desktop.sh setup-obs-worklog.sh create-dotfiles-symlinks.sh bin/pkg-drift bin/chrome-profile bin/snippets bin/caffeinate i3/scripts/* i3/hosts/*.sh i3blocks/scripts/* hypr/scripts/*`
- `zsh -n .zshrc`: parse-check zsh without sourcing it.
- `bin/theme --check`: every theme's generated files match its `theme.toml`, and every generated `hyprland.lua` passes Hyprland's check. No output and exit 0 means clean.
- `./setup.sh --dry-run`, `pkg-drift` and `./create-dotfiles-symlinks.sh --check`: does the machine match the repo?
- Individual i3blocks blocks are just executables: run `i3blocks/scripts/<name>` directly to see what the bar will render.
- `python3 -c "compile(open('bin/launcher').read(), 'launcher', 'exec')"` (a syntax check that writes no `__pycache__`), then `ROFI_RETV=0 bin/launcher` prints the launcher's rows (`\0`/`\x1f`-separated rofi script output).
- For anything under `nvim/`, use the checks in `nvim/CLAUDE.md` (`stylua --check .`, `nvim --headless "+Lazy! sync" +qa`).

## Layout

Each app directory maps to one tool's config, named after its `~/.config/<name>` (or `~/.<name>`) destination. Notable parts:

- **`nvim/`**: a full Neovim config (kickstart.nvim fork) that is its own subtree with **its own `nvim/CLAUDE.md`**. Read that before touching anything under `nvim/`. It has real tooling (`stylua`, `:Lazy`, a committed `lazy-lock.json`).
- **`i3/config`**: the window manager config shared by both machines.
  - `$mod` is Mod4 (Super). Colours are Tokyo Night, defined as `set $var` at the top.
  - The i3-config-wizard header says "auto-generated / will not be overwritten". Ignore it: this file is hand-edited.
  - It ends with `include ~/.config/i3/hosts/\`uname -n\`.conf`.
- **`i3/hosts/<host>.conf`** holds the machine-specific i3 bits, with `<host>.screenlayout.sh` beside each:
  - desktop: xrandr layout, `mouse-tweak`, workspace-to-output assignment
  - laptop: autorandr, brightness keys, nm-applet, xss-lock + i3lock, libinput-gestures (three-finger swipe switches workspace; config in `libinput-gestures/`)

  `i3/hosts/archlinux.conf` is an untracked local alias kept only until the desktop is renamed; it is excluded via `.git/info/exclude`.
- **`i3/scripts/`**: helpers bound to keys. `volume-osd` and `brightness-osd` are self-replacing dunst OSDs; each has a matching `[…-osd]` rule in `dunst/dunstrc`.
- **`bin/chrome-profile`** (`$mod+b` in both sessions; Hyprland passes it the glass theme): a rofi list of Chrome profiles, numbered so a number key opens one without the mouse. It reads them from Chrome's `Local State` on each run, so each machine shows its own. Accounts listed in `~/.config/chrome-profile/pinned` (one per line, per machine, untracked) come first, in that order; the rest follow Chrome's menu order. Ctrl+E adds the accounts missing from that file, in the order shown, and opens it in Neovim (the same floating Alacritty as `snippets`), so reordering is moving lines.
- **`bin/snippets`** (`$mod+g` in both sessions; Hyprland passes it the glass theme): a rofi list of text Kim often types, numbered like `chrome-profile`. A number key or Enter copies the snippet to the clipboard with no trailing newline, and a notification confirms it. Ctrl+E opens both snippet files side by side in Neovim, in a floating Alacritty (`snippets-edit`, floated by rules in both sessions).
  - The snippets come from `~/.config/snippets/shared.txt`, linked from `snippets/shared.txt`, and then `~/.config/snippets/local.txt`, which is per machine and untracked. Both are re-read on every run.
  - Snippets are separated by blank lines, so a snippet can span lines but can't contain an empty one. There are no comments.
  - **Client material goes only in `local.txt`**: `shared.txt` is in this repo.
- **`bin/audio-out`** (`$mod+a` in both sessions; Hyprland passes it the glass theme): a rofi list of audio outputs (PipeWire sinks), numbered like `chrome-profile`, the current one marked ●. Picking one makes it the default, moves every playing stream to it and shows an OSD (swayosd under Hyprland; under i3, dunst through the `volume-osd` rule).
  - Labels and the hide list come from `audio-out/outputs` (linked as `~/.config/audio-out`): `glob|label|hide` lines matched against the sink name, first match wins. Listed outputs come first in file order; unlisted ones show PipeWire's short name. A hidden output is still listed while it's the current one.
  - `audio-out --label` prints the current output's label; the i3blocks volume block (left click opens the picker, middle click pavucontrol) and a Waybar `custom/audio-out` module before the volume module show it (a click on it opens the picker). In Waybar, a `pulseaudio/slider` after the percentage sets the volume by dragging (up to 100%).
- **`themes/`**, **`bin/theme`** and **`bin/theme-settings`** (Hyprland, both machines): the desktop theme. Themes are `tokyonight` (the base look), `vimix` (the flat Material look of the Vimix-dark-doder GTK theme carried everywhere: opaque greys, `#4285F4` blue only on focus and selection, Material-coloured bar blocks, a solid 2px border, 6px corners, no blur, Roboto), `tokyo-night-storm` (the Storm palette, glass bar with values in their icons' colours, a still gradient border, Inter, recoloured adw-gtk3 with Papirus-Dark indigo folders) and `phosphor` (green monochrome CRT: `#33ff33` on `#000c00`, red only for alerts, 3270 Nerd Font, square and opaque, no animations, black wallpaper, Chicago95 cursor).
  - **`themes/<name>/theme.toml` is the only hand-edited file in a theme**; every other file in the folder is generated from it and committed (each says so in its header). The generator is the Python package `lib/themekit/`: `schema.py` lists every setting (type, default, label, GUI page), `generate.py` writes the files, `apply.py` switches and reloads, `manage.py` creates and deletes themes. A theme stores its palette plus only what differs from the schema's defaults, which are expressions over the palette (`"@accent/0.25"`, `"mix(@bg, @fg, 0.1)"`, `"@bar.bg"`). The Tokyo Night look's exceptions live in `themes/tokyonight/theme.toml` like any other theme's.
  - After editing a `theme.toml` by hand: `theme --build` (or `theme NAME` to switch and rebuild), then commit the regenerated files with it. `theme --check` exits 1 when committed files are stale; `setup.sh` rebuilds them. A new themed value goes in `schema.py` (with a default that suits any palette) and the matching emitter in `generate.py`, then `theme --build`.
  - **The base configs hold structure only**: `hypr/hyprland.lua`, `{waybar,swaync,swayosd,wlogout}/style.css`, `rofi/glass.rasi`, `hypr/hyprlock.conf`, `alacritty/alacritty.toml`, `ghostty/config` and `.tmux.conf` import `~/.local/state/theme/current/<file>`, then `~/.local/state/theme/host/<file>`. Each generated file sets every themed value, not just a difference. `hyprlock.conf` keeps Tokyo Night fallbacks before its imports, because a lock screen must never fail to start.
  - `current` links to `themes/<name>/`. `host` links to `themes/<name>/hosts/<uname -n>/` when the theme has `[host.<uname -n>]` overrides (generated full copies of the files they change, stubs for the rest), else to `themes/_nohost/` (stubs). The stubs exist because wlogout's GTK3 drops its whole stylesheet over a missing import. Files read on their own (`gsettings`, `gtk-4.0.css`, `rofi.env`, `cursor`, `wallpaper`, `nvim`) are read from `host/` first, then `current/`. The symlink script creates missing links (Tokyo Night, `_nohost`); switching only repoints them, so **switching never changes tracked files**.
  - `theme NAME` switches; `theme --list`; `theme` alone, or `$mod+Shift+t`, opens **Theme settings** (`bin/theme-settings`, GTK4/libadwaita, floated by a window rule). It has a sidebar of themes (number keys preview, drag to reorder, rename, delete, import or export a `theme.toml`, and new themes from a duplicate, from an image's colours via Pillow, or from three colours) and pages for Colours, Window, Animations, Fonts & GTK, Bar & Terminal and Wallpaper, each with an Advanced expander of per-app values.
    - Selecting a theme previews it on the desktop; closing without "Use this theme" switches back. Edits apply live after 400 ms (a bar change sends Waybar SIGUSR2, which re-reads its stylesheet and imports).
    - Save writes `theme.toml` and regenerates. The computer toggle on a field keeps that value for this machine only.
    - The GUI never touches git.
  - Every generated `hyprland.lua` goes through `Hyprland --verify-config` (in a temporary home) before it's written; a rejected one stops `theme --build` and Save, and the live preview skips it.
  - Switching reloads Hyprland and Waybar, restarts swayosd, reloads SwayNC's CSS, applies the cursor (`mouse-tweak --apply`), touches the Alacritty config, re-sources tmux and sends `:colorscheme` to every Neovim socket. GTK4 apps need a restart.
  - **The theme owns the cursor** (theme and size), under Hyprland and on the GDM login screen (`mouse-tweak --gdm-keyfile` reads it; re-run `./setup.sh` after changing it). The i3 session keeps the cursor in the tracked X and GTK files.
  - GTK3: a theme names an installed GTK3 theme or `generated`, which writes `themes/<name>/gtk/`: adw-gtk3-dark with its named colours (`[gtk_colors]`, also used for GTK4's user CSS) redefined, linked by name into `~/.local/share/themes`. Plain Adwaita can't be recoloured that way.
  - Neovim: `nvim.colorscheme` names any installed colorscheme (`tokyonight-storm` comes with tokyonight.nvim; `nvim/colors/phosphor.lua` and `vimix.lua` are hand-built with mini.hues), or `generated`, which writes `nvim/colors/<name>.lua` from the terminal colours.
  - Papirus folder colours come from `papirus-folders`, which edits the system Papirus theme. Switching to a theme whose `gtk.papirus_folders` differs from `/var/lib/papirus-folders/keep` runs it through pkexec (a password prompt); the package's pacman hook keeps the colour across Papirus upgrades.
  - Waybar's status blocks are each a static icon module (`custom/<name>-icon`) plus the value module, so a theme can colour them apart (`bar.<block>_icon` and `bar.<block>`). The theme's `[bar]` table generates `waybar.css`; its `popup_*` settings style Waybar's tooltips. The unread-notification count is its own module (`custom/notification-count`, hidden at zero), drawn as a badge or, with `notifications = "dot"`, a dot.
  - Vimix still has Tokyo Night's tab-group text colours and empty-desktop colour; they were carried over exactly as before.
- **`bin/launcher`** (Hyprland's `$mod+d`; i3 keeps `rofi -show drun`): a rofi script mode in Python (GIO lists the desktop entries, `gtk-launch` starts them). Starred apps come first, marked ★, in file order; the rest follow by launch count. Alt+P stars or unstars the highlighted app, Alt+Up/Down reorder favorites; the bind passes these as `-kb-custom-1..3`. Rofi runs it with `-no-sort -matching normal`, so typing filters without re-sorting and a matching favorite stays on top.
  - Favorites are desktop IDs from `rofi/favorites` (reached through the `~/.config/rofi` link) and then `~/.local/state/launcher/favorites`, per machine and untracked. Alt+P adds to the shared file; unstarring removes from whichever has it. IDs not installed on a machine are skipped but kept.
  - **Client apps go only in the local file**: `rofi/favorites` is in this repo.
  - Launch counts are per machine in `~/.local/state/launcher/usage`, seeded on first run from rofi's `~/.cache/rofi3.druncache`.
- **`i3blocks/`**: the status bar. `config` defines the blocks; `scripts/` holds the per-block commands.
  - The default command is `scripts/$BLOCK_NAME`.
  - `net_speed.sh` uses the interface that holds the default route.
  - `battery` prints nothing, which hides the block, on machines without a battery.
- **`hypr/`**: the Hyprland session, linked as a whole to `~/.config/hypr`.
  - `hyprland.lua` mirrors `i3/config`: the same keys, section order and Tokyo Night colours. Each i3 habit maps to a native equivalent:
    - `$mod+v`/`$mod+n` → `hl.dsp.layout("preselect …")`
    - `$mod+w` → tab groups; `$mod+e` and `$mod+space` are small Lua functions in the file
    - `$mod+Shift+1..0` → `hl.dsp.window.move({ workspace = n, follow = false })`
    - the resize mode → `hl.define_submap`
  - Where it departs from i3:
    - Workspace 1 uses the `scrolling` layout (a workspace rule), so preselect and flipping a split do nothing there. `$mod+Shift+h/l` swaps whole columns there (`swapcol`) instead of stacking the window in the next one, except into or out of a tab group. `$mod` + mouse wheel moves focus through the columns there, stopping at the ends; on other layouts it does nothing.
    - `$mod+grave` toggles a dropdown terminal instead of i3's back_and_forth. `$mod+i` (Claude Code, started in `$HOME`) and `$mod+t` (TickTick, the AUR desktop app) are special workspaces too. The `scratchpads` table creates each one: a `workspace.created` hook starts its app when the workspace opens empty, and a window rule floats it.
    - Window swallowing is on for apps started from Ghostty or Alacritty, though not from inside tmux.
    - There's no exit mode: `$mod+Shift+x` opens the power menu (wlogout, through `scripts/power-menu`, which centres a small row of buttons by working out wlogout's pixel margins from the focused monitor; Waybar's power button runs it too) instead, and logging out goes through it. In it, h and l move between buttons (a GTK `@binding-set` in `wlogout/style.css`), so Lock is Shift+L. `$mod+Shift+e` is unbound. Each time it opens, `hypr/hyprland.lua` appends a line to `~/.local/state/hypr-exit.log`.
  - **Every bind has a `description`**, `"Category: text"` (Apps, Windows, Workspaces, Media, System), which the `$mod+/` popup (`scripts/keybinds`) lists. Binds made in a loop share one description, so they show as one row. Keys inside a submap get plain text and are listed under the bind that enters the submap. A bind without a description shows in red there, so give every new bind one, host files included.
  - It ends by reading the hostname and running `require("hosts." .. host)`, which loads `hosts/<uname -n>.lua` (monitors, input devices, GPU env). A machine without one gets a config error, like i3's include.
    - desktop: the 144 Hz DP-1 monitor and the NVIDIA env
    - laptop: the eDP-1 panel, touchpad settings (Hyprland ignores the X11 touchpad config), three-finger workspace swipe via `hl.gesture` (no libinput-gestures), brightness keys with a swayosd popup, nm-applet. Locking on suspend is `hypridle`'s job on both.
  - `hyprlock.conf`, `hypridle.conf`, `hyprsunset.conf` are the lock screen, lock-before-sleep (plus the monitor turning off after 15 idle minutes) and night light. These tools still use the hyprlang format.
  - `scripts/` holds the helpers bound to keys, `screenshot` (grim + slurp + satty, remembering the last region; like flameshot, it captures on the keypress and selects on a screen frozen by hyprpicker, because slurp's overlay takes focus and closes open menus), `clipboard-sanitize` and `keybinds` (a rofi list of the live binds from `hyprctl binds -j`, keys shown as ❖ ⇧ ⌃ symbols but searchable by name; `$mod+/` toggles it), plus `daily-wallpaper`. That one runs from autostart with `--watch` and sets a new wallpaper once a day through waypaper. It uses Windows Spotlight's photo feed (`fd.api.iris.microsoft.com`), which returns a random pick on every call: it asks for 4 and takes the first whose `entityId` isn't in `~/.cache/daily-wallpaper/spotlight-seen`. It keeps the last 30 days in `~/Pictures/Wallpapers/<provider>/`. `PROVIDER` at the top switches to Bing's image of the day (the previous default) or a random Wallhaven nature photo (tried and set aside). Wallhaven searches must be filtered to `+photography`, because plain ones return mostly digital art.
- **Hyprland's other config**:
  - `waybar/`: the bar (`config.jsonc`, `style.css`); the i3blocks blocks, with the same icons and colours. The network block runs `i3blocks/scripts/net_speed.sh`, which uses the interface holding the default route (a per-adapter sum would count Docker bridges too). Special workspaces (the scratchpads) aren't shown.
  - `swaync/`: imports the default theme and overrides its colour variables
  - `swayosd/`: the volume and media OSD, replacing `volume-osd` there
  - `wlogout/`, `satty/`
  - `rofi/glass.rasi`: a translucent overlay of the rofi theme, used only by Hyprland
  - `waypaper/config.ini`: **copied once** by `setup-hyprland-desktop.sh`, not linked, because waypaper rewrites it
- **`packages/`**: `common.txt`, `kim-desktop.txt`, `kim-laptop.txt`, `hyprland.txt` (repo and AUR mixed; `#` comments allowed), and `volta.txt` (`volta install` arguments, in order; the last node or yarn listed becomes the default).
- **`system/`**: files for `/etc`, as `system/<common|host>/etc/...`. Includes the libinput mouse config (matches the UGREEN mouse), the laptop touchpad config and the desktop's backups: btrbk (`etc/btrbk/btrbk.conf`, `btrbk.timer` made hourly by a drop-in) snapshots `/@home` into `/btrbk_snapshots` and copies each run to the `backup` SSD (`/mnt/backup`, mounted by `mnt-backup.mount` only when btrbk runs). On the desktop `/home` is its own subvolume, `/@home`, with `~/.cache` a nested one so snapshots skip it.
- **Other linked config**:
  - `x11/` (`.xprofile`, `.Xresources`; `.xprofile` also merges `x11/<host>.Xresources`)
  - `gtk/` (GTK 2/3/4 theme and cursor: Vimix jade, and the `Vimix-cursors` cursor theme at 48)
  - `xdg/` (`mimeapps.list`, `user-dirs.dirs`; `applications/org.gnome.Nautilus.desktop` shadows the system entry without `DBusActivatable`, so launching Files opens a new window instead of focusing the open one)
  - `git/` (`.gitconfig`, global ignore). `user.email` comes from the untracked `~/.config/git/user.local`, which `.gitconfig` includes.
  - `flameshot/`, `yazi/`
  - `thunar/uca.xml` (Thunar's custom actions; "Open Terminal Here" runs Ghostty). Thunar is `$mod+m` in both sessions, yazi `$mod+Shift+m`, and the folder default (`inode/directory` in `mimeapps.list`)
  - `dbus/services/` (linked into `~/.local/share/dbus-1/services/`): a copy of Thunar's `org.freedesktop.FileManager1` service file. Nautilus ships one for the same name and which one D-Bus picks is undefined; the user-level copy wins, so Chrome's "Show in folder" opens Thunar. A running Nautilus still claims the name while it's open.
  - `mouse-tweak/` (pointer speed and acceleration for `bin/mouse-tweak`, plus its "Mouse" desktop entry). The same GUI and `settings.ini` work under Hyprland, where it uses `hyprctl` instead of `xinput`. The cursor is the desktop theme's: `--apply` sets it live under Hyprland (and the GTK cursor gsettings Wayland apps read). The GDM login screen follows both, but only through `./setup.sh` (it needs root). After you save, the GUI says when the login screen is out of date.
  - `claude/` (`CLAUDE.md`, `RTK.md` for `~/.claude`; `settings.json`, only the hooks and plugins, is copied, not linked, by `setup.sh` when `~/.claude/settings.json` doesn't exist yet, i.e. for a new user). Kim's own skills and their autopilots (`reading-autopilot`, `fiction-autopilot`) are not here: they live in the public repo `~/Documents/claude-skills` (cloned from `repos.txt`, linked by its own `install.sh`, tested by its README's commands). That repo is public, so private values stay out of it: bootstrap-autopilot reads the droplet IP and domain from `BOOTSTRAP_DROPLET_IP` / `BOOTSTRAP_DOMAIN` in `secrets.zsh`.
- **`alacritty/`**: the terminal. `alacritty.toml` holds only settings; colours, font and padding come from the desktop theme's generated `alacritty.toml`. Tokyo Night's font is FiraCode Nerd Font Mono (`ttf-firacode-nerd`).
- **`ghostty/`**: the default terminal (`$mod+Return`, yazi, Thunar, rofi), set up to match Alacritty, which still runs the scratchpads and the floating `snippets-edit` editor. `config` holds only keys and behaviour; the rest comes from the theme's generated `ghostty.conf` (same `term.*` settings). `bin/theme` reloads it with SIGUSR2.
- **`.tmux.conf`** stays at the repo root. `tmux/` (linked to `~/.config/tmux`) holds only `cheatsheet.md`, which `prefix ?` shows in a popup through `bat`. The sheet is hand-written, so update it whenever a binding changes (tmux-sensible, tpm and resurrect add bindings too). `prefix r` reloads the config.
- **`repos.txt`**: personal repos only, cloned by `setup.sh`. **Client engagement repos must never be added**: they're cloned by hand per engagement with that engagement's own credentials.
- **`.vimrc`**: a standalone ~360-line Vim config, **unrelated to `nvim/`**. It's still deployed to `$HOME`, but Neovim reads `nvim/`, not this. Editing one does not affect the other.
- `groupThing.sh` is an unused one-off.

## Conventions

- **Theme is Tokyo Night** across i3, i3blocks, dunst and rofi, and in Hyprland, Waybar, SwayNC, swayosd, wlogout and hyprlock (Hyprland switches between themes: `themes/`; a new themed surface is a new setting in `lib/themekit/schema.py` plus its output in `generate.py`, which every theme then gets). When adding UI colour, reuse the existing palette (`#7aa2f7` blue, `#9ece6a` green, `#f7768e`/`#ff899d` red, `#e0af68` yellow, `#bb9af7` purple, `#1f2335` bg, `#c0caf5` fg) rather than introducing new colours.
- **Icons** in i3blocks and i3 scripts are Nerd Font glyphs. The OSDs and battery block use Material Design code points (`U+F0xxx`, e.g. volume-high `U+F057E`). They require a Nerd Font and render as boxes without one.
- Commits: short, lowercase, often scoped (`i3: ...`, `nvim: ...`). Some messages are in Cebuano: they aren't meaningful English, so don't pattern-match on them.

## Gotchas

- **Secrets never go in this repo.**
  - API keys and tokens live in `~/.config/zsh/secrets.zsh` (mode 600, per machine, template in `secrets.zsh.example`), which `.zshrc` sources.
  - Nor do personal identifiers: the droplet's IP (`.zshrc` builds `$DROPLET` from `BOOTSTRAP_DROPLET_IP` in `secrets.zsh`), email addresses, client names, or the details of past engagements (`claude/CLAUDE.md` imports them from the untracked `~/.claude/engagements.md`).
  - History was scrubbed with `git filter-repo` on 2026-12-11 (secrets, client names, emails, the droplet IP, `autokey/` and `espanso/`), and the GitHub repo recreated. Clones made before then carry the old history: re-clone, never pull or push from them.
- `.zshrc` aliases assume sibling repos exist under `~/Documents/`. They're personal shortcuts, not part of this repo.
- Removing `lightdm` used to take `xorg-server` with it (lightdm was its only dependent). `xorg-server` is now listed in `packages/common.txt`, and `setup.sh` marks listed packages explicit.
- `pacman.conf` holds `IgnorePkg = flameshot` (the desktop stays on 13.x). A hold only blocks upgrades: a fresh install still gets the current version.
- **Hyprland's config is Lua** (`hyprland.lua`). The hyprlang `hyprland.conf` format is dropped in Hyprland 0.57.
  - When both files exist, Hyprland loads the `.lua` one.
  - With a Lua config, `hyprctl dispatch` takes Lua (`hyprctl dispatch 'hl.dsp.exit()'`), and `hyprctl keyword` doesn't work (use `hyprctl eval`). `hypridle.conf` and `wlogout/layout` use this form.
  - A bar must support Lua dispatch for workspace clicks to work, and parse Hyprland 0.57's special workspaces, which have no numeric `id` in `hyprctl -j workspaces`. Waybar 0.16 does both. ironbar 0.19 (through hyprland-rs) failed on the missing `id` and stopped tracking workspaces whenever a scratchpad existed; Waybar 0.15 sent old-style dispatches, so its clicks did nothing.
  - Deleting or renaming the config file of a running session makes Hyprland reload into a stub with almost no keybinds. Run `hyprctl keyword misc:disable_autoreload true` first (under a Lua config: `hyprctl eval 'hl.config({ misc = { disable_autoreload = true } })'`).
- `HYPRLAND_NO_RT=1` (`hypr/environment.d/hyprland-no-rt.conf`, linked into `~/.config/environment.d/`) keeps Hyprland 0.57 off realtime scheduling. With rtkit installed, its SCHED_RR main thread has a 200 ms `RLIMIT_RTTIME`; a slow NVIDIA DRM call exceeds it, and the kernel SIGKILLs Hyprland: no crash report, and start-hyprland restarts it in safe mode (hyprwm/Hyprland#16648). Delete the file and its link once a Hyprland release ships the fix (PR #16737). It takes effect at the next GDM login.
- Hyprland ignores `system/…/xorg.conf.d`. Pointer speed and the cursor come from `mouse-tweak --apply`, which `hypr/hyprland.lua` runs at startup and after every reload. The theme's generated `hyprland.lua` sets the cursor environment apps start with.
  - Don't hard-code device names in the Lua config. Hyprland adds `-1` to a name that's already taken, and the UGREEN mouse's keyboard interface often takes `ugreen-mouse` first, so the mouse becomes `ugreen-mouse-1`. `mouse-tweak` looks the name up at apply time.
  - Vimix-black only ships 24–48 px cursors. X11 shows the nearest size the theme has, but Hyprland scales to the exact size asked for, so 128 looked like 48 under i3 and huge under Hyprland. Theme settings shows a cursor theme's real sizes.
  - Use a dedicated cursor theme (`Vimix-cursors`, from `vimix-cursors`), not an icon theme that happens to ship cursors (`Vimix`, `Vimix-black`, from `vimix-icon-theme`).
    - Those icon themes inherit Adwaita.
    - Hyprland's XCursor loader reads a theme's cursors plus every inherited theme's, sorted by path, and keeps the first copy of each shape. So "Vimix" showed Adwaita's arrow under Hyprland, while GDM and X11 (libXcursor, which searches the named theme first) showed Vimix's.
    - Theme settings warns when a cursor theme inherits another theme's cursors (`lib/themekit/cursors.py`).
- The GDM login screen is gnome-shell on Wayland (GDM 50 has no X11 greeter). It runs as a dynamic user, `gdm-greeter`, not `gdm`, with its config dir at `/var/lib/gdm/seat0/config`. None of the session config reaches it: xorg.conf.d, `mouse-tweak --apply` and Hyprland's monitor lines all miss it.
  - **Mouse and cursor** come from its gsettings (dconf profile `gdm`). `setup.sh` fills them (speed from `settings.ini`, cursor from the desktop theme) from `mouse-tweak --gdm-keyfile` into `/etc/dconf/db/gdm.d/90-mouse-tweak`, then runs `dconf update`.
    - GDM's shipped dconf profile has no `system-db:gdm`. That directory is read only because `system/common/etc/dconf/profile/gdm` overrides the profile.
  - **144 Hz** comes from `system/kim-desktop/etc/xdg/monitors.xml`, mutter's system-wide display config (the monitor prefers 60).
    - Mutter uses it only if it matches exactly: the KMS connector (`DP-1`, not X's `DP-0`), the EDID's vendor, product and serial strings, and the rate. It also has to be the only monitor connected.
    - Its `<policy>` puts it ahead of any `monitors.xml` in the greeter's own config dir.
  - Changes show at the next greeter (log out). If one doesn't take, the greeter's log says why: `journalctl -b -t gnome-shell`.
- `.gitignore` excludes `nvim/plugin/*` (generated plugin output).
- `alacritty/alacritty.toml.a9e8e17c.bak` and `i3/config.bak` are stray committed backups, not live config.
