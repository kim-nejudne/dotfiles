# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## What this is

Personal dotfiles for Arch Linux + i3 (X11), kept identical across two machines: **kim-desktop** (AMD CPU, NVIDIA GPU, one 3440x1440 monitor on DP-0) and **kim-laptop** (AMD integrated graphics, battery, Wi-Fi via NetworkManager). Everything is configuration: there is no application, build step or test suite. Config files are symlinked into place, so editing a file here changes the live config directly.

Tools: i3, i3blocks, Alacritty, zsh (oh-my-zsh), Neovim, GDM as the display manager. Package managers are `pacman` and `yay` (AUR).

Both machines also have a **Hyprland** session next to i3 (picked in GDM), with the same keybindings, ironbar in place of i3blocks and SwayNC in place of dunst. A machine gets it when a `hypr/hosts/<host>.lua` exists.

**Per-machine differences are keyed on `uname -n`, not `hostname`**: the `hostname` binary comes from `inetutils`, which isn't installed on either machine. A machine named `<host>` needs `packages/<host>.txt` and `i3/hosts/<host>.conf`, and can have `system/<host>/` and `x11/<host>.Xresources`. Prefer making things detect the hardware over adding per-host files (the i3blocks network and battery blocks do this).

## Deployment

- **`setup.sh`** brings a machine in line with the repo, and is safe to re-run: every step checks first and only changes what differs. `./setup.sh --dry-run` prints what it would do and runs no sudo. Steps, in order:
  1. `pacman.conf` tweaks
  2. yay bootstrap
  3. `yay -S --needed` from `packages/common.txt` + `packages/<host>.txt`, then marks every listed package as explicitly installed; on Hyprland machines, builds ironbar from `pkgbuilds/ironbar` when the installed one is older
  4. `/etc` files from `system/common/` + `system/<host>/`
  5. services and groups
  6. zsh login shell and the hBlock `/etc/hosts` blocklist
  7. the symlink script, then the GDM login screen's cursor and mouse speed (generated from `mouse-tweak/settings.ini`)
  8. oh-my-zsh, tmux plugins, Volta (`packages/volta.txt`), and the claude and bun installers
  9. Neovim's first launch, run headlessly: plugins at the versions in `lazy-lock.json` (`Lazy! restore`, never `sync`), treesitter parsers and Mason tools
  10. repo clones from `repos.txt`, then `~/Documents/claude-skills/install.sh`, which links the Claude Code skills and autopilots

  Service lists are at the top of the script.
- **`create-dotfiles-symlinks.sh`** symlinks config into place from its `LINKS` table (`"repo path|target"`; to deploy a new file, add a line). A real file or directory at a target is **moved aside to `<target>.pre-dotfiles`, never deleted**. `--check` reports links that are missing or were replaced by an app saving over them (LXAppearance, `xdg-mime` and flameshot do this). A few links are conditional, added after the table: Hyprland's (on machines with a `hypr/hosts/<host>.lua`) and libinput-gestures' (where it's installed, i.e. the laptop). Dropping an entry doesn't remove a link that already exists; delete it by hand.
- **`setup-hyprland-desktop.sh`** (same style and `--dry-run` as `setup.sh`) sets up the Hyprland session on a machine with a `hypr/hosts/<host>.lua`: installs `packages/hyprland.txt`, runs the symlink script, copies `waypaper/config.ini` once and runs Hyprland's config check. On such a machine, `setup.sh`, `pkg-drift` and the symlink script include the Hyprland packages and links too.
- **`bin/pkg-drift`** (linked to `~/.local/bin`) compares `pacman -Qqe` with this host's package lists. No output means they agree.
- `system/` files are **copied** into `/etc`, not symlinked, so edits there need `./setup.sh` (and usually an X restart).

Because configs are symlinked, most edits are live immediately. Exceptions that need a reload: i3 (`$mod+Shift+r` restart), zsh (new shell), X resources and `.xprofile` (log out and back in). Hyprland reloads its own config on save; `$mod+Shift+r` there also reloads ironbar and SwayNC. ironbar's `style.css` reloads on save, but its `config.toml` needs `ironbar reload`.

## Verifying changes

There is no test suite, but most configs have a syntax check. Run these after editing. A broken i3 config in particular can leave the session unusable.

- `i3 -C -c i3/config`: validate the i3 config without applying it; exit 0 and no output means clean.
  - It does report errors inside included files, but **a missing include file passes silently**.
  - The host include uses `uname -n`, so on the desktop it only checks the desktop's host file. To check another host's file, validate a copy of `i3/config` whose include line names that file directly.
  - Also note that `bindsym` commands are only parsed when the key is pressed, so `-C` won't catch a typo in one.
- `Hyprland --verify-config -c ~/.config/hypr/hyprland.lua`: validate the Hyprland config; the verdict (`config ok`, or the errors) is printed after the startup log. Unlike `i3 -C`, it runs the whole file, host file included, so it catches unknown options, bad key names, bad rule fields and bad dispatcher arguments. Code inside a bound Lua function only runs when the key is pressed.
- `cd hypr && lua-language-server --check .`: type-check the Lua against Hyprland's stubs (`hypr/.luarc.json` points at `/usr/share/hypr/stubs`; Neovim's lua_ls uses the same file).
- `shellcheck setup.sh setup-hyprland-desktop.sh create-dotfiles-symlinks.sh bin/pkg-drift bin/chrome-profile bin/snippets bin/theme i3/scripts/* i3/hosts/*.sh i3blocks/scripts/* hypr/scripts/*`
- `zsh -n .zshrc`: parse-check zsh without sourcing it.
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
- **`bin/chrome-profile`** (`$mod+b` in both sessions; Hyprland passes it the glass theme): a rofi list of Chrome profiles, numbered so a number key opens one without the mouse. It reads them from Chrome's `Local State` on each run, so each machine shows its own. The `pinned` accounts at the top of the script come first, in that order; the rest follow Chrome's menu order. Only personal accounts go in `pinned`: client accounts must not be named in this repo.
- **`bin/snippets`** (`$mod+g` in both sessions; Hyprland passes it the glass theme): a rofi list of text Kim often types, numbered like `chrome-profile`. A number key or Enter copies the snippet to the clipboard with no trailing newline, and a notification confirms it. Ctrl+E opens both snippet files side by side in Neovim, in a floating Alacritty (`snippets-edit`, floated by rules in both sessions).
  - The snippets come from `~/.config/snippets/shared.txt`, linked from `snippets/shared.txt`, and then `~/.config/snippets/local.txt`, which is per machine and untracked. Both are re-read on every run.
  - Snippets are separated by blank lines, so a snippet can span lines but can't contain an empty one. There are no comments.
  - **Client material goes only in `local.txt`**: `shared.txt` is in this repo.
- **`bin/audio-out`** (`$mod+a` in both sessions; Hyprland passes it the glass theme): a rofi list of audio outputs (PipeWire sinks), numbered like `chrome-profile`, the current one marked ●. Picking one makes it the default, moves every playing stream to it and shows an OSD (swayosd under Hyprland; under i3, dunst through the `volume-osd` rule).
  - Labels and the hide list come from `audio-out/outputs` (linked as `~/.config/audio-out`): `glob|label|hide` lines matched against the sink name, first match wins. Listed outputs come first in file order; unlisted ones show PipeWire's short name. A hidden output is still listed while it's the current one.
  - `audio-out --label` prints the current output's label; the i3blocks volume block (left click opens the picker, middle click pavucontrol) and an ironbar `script` module before the volume module show it.
- **`bin/theme`** and **`themes/`** (`$mod+Shift+t` in Hyprland, both machines): a desktop theme switcher, numbered like `chrome-profile`. Themes are `tokyonight` (the base look, and the laptop's), `vimix` (kim-desktop's: the flat Material look of the Vimix-dark-doder GTK theme carried everywhere: opaque `#292b2e`/`#333539` greys, `#4285F4` blue only on focus and selection, Google Material 300 colours in Alacritty and Neovim, Material-coloured bar blocks with a blue focused workspace, a solid 2px blue border, 6px corners, no blur, dimmed inactive windows, faster animations on Material's emphasized curve, Roboto and RobotoMono Nerd Font, Vimix icons (amber folders; the `-dark` variants are monochrome at small sizes), Storm's line icons in wlogout), `tokyonight-storm` (the Storm palette throughout, glass bar with muted values and coloured icons, a still 2px gradient border, dimmed inactive windows, Inter for UI text, recoloured adw-gtk3 with Papirus-Dark indigo folders, 12px Alacritty padding, line icons in wlogout) and `phosphor` (green monochrome CRT: `#33ff33` on `#000c00`, red `#ff3333` only for alerts, 3270 Nerd Font, square and opaque, no animations, black wallpaper, Cathode Phosphor icons, Chicago95 cursor). `theme NAME` switches from the CLI.
  - `~/.local/state/theme/current` links to `themes/<name>/`; the symlink script creates it (Tokyo Night) on every machine when missing, because the shared configs read through it. Switching only repoints it, so **switching never changes tracked files**.
  - Each themed config pulls in `current/<file>` after its own Tokyo Night values, so a theme file holds only what differs: `hyprland.lua` (a partial `hl.config`, `dofile`d before the host file), `alacritty.toml`, `tmux.conf`, `hyprlock.conf` (redefines the `$vars`), `rofi.rasi` (`?import` at the end of `glass.rasi`), `rofi.env` (font and colours for `keybinds` and the launcher's ★), `{ironbar,swaync,swayosd,wlogout}.css` (`@import` at the end of each `style.css`), `gsettings` (GTK theme, icons, colour scheme, font), `gtk-4.0.css` (linked as `~/.config/gtk-4.0/gtk.css`), and optional `cursor` (read by `mouse-tweak --apply` and `hyprland.lua`) and `wallpaper` (a solid colour; `daily-wallpaper` pauses while one is set).
  - Exceptions: Alacritty's own values would win over an import, so its colours and font live in each theme's `alacritty.toml`. wlogout's GTK3 drops its whole stylesheet if an import is missing, so every theme has every CSS file, even as a one-line stub. The theme name is also the Neovim colorscheme (`tokyonight-storm` comes with tokyonight.nvim; `nvim/colors/phosphor.lua` and `vimix.lua` are built with mini.hues).
  - Switching reloads Hyprland (the cursor follows through mouse-tweak), restarts ironbar and swayosd, reloads SwayNC's CSS, touches the Alacritty config (open windows reload), re-sources tmux and sends `:colorscheme` to every Neovim socket. GTK4 apps need a restart.
  - The Phosphor and Storm GTK3 themes (`themes/<name>/gtk`, linked as `~/.local/share/themes/Phosphor` and `TokyoNight-Storm`) are adw-gtk3-dark with its named colours redefined; plain Adwaita can't be recoloured that way.
  - Storm's indigo folders come from `papirus-folders`, which edits the system Papirus theme. Run once by hand (`sudo papirus-folders -C indigo --theme Papirus-Dark`); the package's own pacman hook restores the colour (saved in `/var/lib/papirus-folders/keep`) after Papirus upgrades.
  - ironbar's status blocks are each an icon `label` module (`<name>-icon`) plus the value module, so a theme can colour them apart; a theme that recolours blocks has to cover both.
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
    - the resize and exit modes → `hl.define_submap`
  - **Every bind has a `description`**, `"Category: text"` (Apps, Windows, Workspaces, Media, System), which the `$mod+/` popup (`scripts/keybinds`) lists. Binds made in a loop share one description, so they show as one row. Keys inside a submap get plain text and are listed under the bind that enters the submap. A bind without a description shows in red there, so give every new bind one, host files included.
  - It ends by reading the hostname and running `require("hosts." .. host)`, which loads `hosts/<uname -n>.lua` (monitors, input devices, GPU env). A machine without one gets a config error, like i3's include.
    - desktop: the 144 Hz DP-1 monitor and the NVIDIA env
    - laptop: the eDP-1 panel, touchpad settings (Hyprland ignores the X11 touchpad config), three-finger workspace swipe via `hl.gesture` (no libinput-gestures), brightness keys with a swayosd popup, nm-applet. Locking on suspend is `hypridle`'s job on both.
  - `hyprlock.conf`, `hypridle.conf`, `hyprsunset.conf` are the lock screen, lock-before-sleep (plus the monitor turning off after 15 idle minutes) and night light. These tools still use the hyprlang format.
  - `scripts/` holds the helpers bound to keys, `screenshot` (grim + slurp + satty, remembering the last region; like flameshot, it captures on the keypress and selects on a screen frozen by hyprpicker, because slurp's overlay takes focus and closes open menus), `clipboard-sanitize` and `keybinds` (a rofi list of the live binds from `hyprctl binds -j`, keys shown as ❖ ⇧ ⌃ symbols but searchable by name; `$mod+/` toggles it), plus `daily-wallpaper`. That one runs from autostart with `--watch` and sets a new wallpaper once a day through waypaper. It uses Bing's image of the day and keeps the last 30 days in `~/Pictures/Wallpapers/<provider>/`. `PROVIDER` at the top switches to a random Wallhaven nature photo (tried and set aside). Wallhaven searches must be filtered to `+photography`, because plain ones return mostly digital art.
- **Hyprland's other config**:
  - `ironbar/`: the bar; the i3blocks blocks, with the same icons and colours. The network block runs `i3blocks/scripts/net_speed.sh`, which uses the interface holding the default route (ironbar's own `net_down` would add up every adapter, Docker bridges included).
  - `swaync/`: imports the default theme and overrides its colour variables
  - `swayosd/`: the volume and media OSD, replacing `volume-osd` there
  - `wlogout/`, `satty/`
  - `rofi/glass.rasi`: a translucent overlay of the rofi theme, used only by Hyprland
  - `waypaper/config.ini`: **copied once** by `setup-hyprland-desktop.sh`, not linked, because waypaper rewrites it
- **`pkgbuilds/ironbar/`**: Arch's ironbar PKGBUILD plus a patch (see Gotchas); `setup.sh` copies it to `~/.cache/makepkg/ironbar/` and builds it there.
- **`packages/`**: `common.txt`, `kim-desktop.txt`, `kim-laptop.txt`, `hyprland.txt` (repo and AUR mixed; `#` comments allowed), and `volta.txt` (`volta install` arguments, in order; the last node or yarn listed becomes the default).
- **`system/`**: files for `/etc`, as `system/<common|host>/etc/...`. Includes the libinput mouse config (matches the UGREEN mouse) and the laptop touchpad config.
- **Other linked config**:
  - `x11/` (`.xprofile`, `.Xresources`; `.xprofile` also merges `x11/<host>.Xresources`)
  - `gtk/` (GTK 2/3/4 theme and cursor: Vimix jade, and the `Vimix-cursors` cursor theme at 48)
  - `xdg/` (`mimeapps.list`, `user-dirs.dirs`; `applications/org.gnome.Nautilus.desktop` shadows the system entry without `DBusActivatable`, so launching Files opens a new window instead of focusing the open one)
  - `git/` (`.gitconfig`, global ignore)
  - `flameshot/`, `yazi/`
  - `thunar/uca.xml` (Thunar's custom actions; "Open Terminal Here" runs Alacritty). Thunar is `$mod+m` in both sessions, yazi `$mod+Shift+m`, and the folder default (`inode/directory` in `mimeapps.list`)
  - `dbus/services/` (linked into `~/.local/share/dbus-1/services/`): a copy of Thunar's `org.freedesktop.FileManager1` service file. Nautilus ships one for the same name and which one D-Bus picks is undefined; the user-level copy wins, so Chrome's "Show in folder" opens Thunar. A running Nautilus still claims the name while it's open.
  - `mouse-tweak/` (settings for `bin/mouse-tweak`, which rewrites the GTK, Xresources and cursor files in place, through the symlinks; plus its "Mouse & Cursor" desktop entry). The same GUI and `settings.ini` work under Hyprland: there it uses `hyprctl` instead of `xinput`/`xrdb`, and also sets the GTK cursor gsettings, which Wayland GTK apps read instead of `settings.ini`. The GDM login screen follows it too, but only through `./setup.sh` (it needs root). After you save, the GUI says when the login screen is out of date.
  - `claude/` (`CLAUDE.md`, `RTK.md` for `~/.claude`; a `settings.json` placed here is copied, not linked, by `setup.sh`). Kim's own skills and their autopilots (`reading-autopilot`, `fiction-autopilot`) are not here: they live in the public repo `~/Documents/claude-skills` (cloned from `repos.txt`, linked by its own `install.sh`, tested by its README's commands). That repo is public, so private values stay out of it: bootstrap-autopilot reads the droplet IP and domain from `BOOTSTRAP_DROPLET_IP` / `BOOTSTRAP_DOMAIN` in `secrets.zsh`.
- **`alacritty/`**: the terminal. `alacritty.toml` holds only settings; colours and font come from the current theme's `alacritty.toml` (`bin/theme`). Tokyo Night's font is FiraCode Nerd Font Mono (`ttf-firacode-nerd`).
- **`.tmux.conf`** stays at the repo root. `tmux/` (linked to `~/.config/tmux`) holds only `cheatsheet.md`, which `prefix ?` shows in a popup through `bat`. The sheet is hand-written, so update it whenever a binding changes (tmux-sensible, tpm and resurrect add bindings too). `prefix r` reloads the config.
- **`repos.txt`**: personal repos only, cloned by `setup.sh`. **Client engagement repos must never be added**: they're cloned by hand per engagement with that engagement's own credentials.
- **`.vimrc`**: a standalone ~360-line Vim config, **unrelated to `nvim/`**. It's still deployed to `$HOME`, but Neovim reads `nvim/`, not this. Editing one does not affect the other.
- `groupThing.sh` is an unused one-off.

## Conventions

- **Theme is Tokyo Night** across i3, i3blocks, dunst and rofi, and in Hyprland, ironbar, SwayNC, swayosd, wlogout and hyprlock (kim-desktop's Hyprland uses Vimix and can switch to Tokyo Night Storm or Phosphor: `bin/theme`; a new themed surface needs Vimix, Storm and Phosphor overrides too). When adding UI colour, reuse the existing palette (`#7aa2f7` blue, `#9ece6a` green, `#f7768e`/`#ff899d` red, `#e0af68` yellow, `#bb9af7` purple, `#1f2335` bg, `#c0caf5` fg) rather than introducing new colours.
- **Icons** in i3blocks and i3 scripts are Nerd Font glyphs. The OSDs and battery block use Material Design code points (`U+F0xxx`, e.g. volume-high `U+F057E`). They require a Nerd Font and render as boxes without one.
- Commits: short, lowercase, often scoped (`i3: ...`, `nvim: ...`). Some messages are in Cebuano: they aren't meaningful English, so don't pattern-match on them.

## Gotchas

- **Secrets never go in this repo.**
  - API keys and tokens live in `~/.config/zsh/secrets.zsh` (mode 600, per machine, template in `secrets.zsh.example`), which `.zshrc` sources.
  - Git history still holds a real `GEMINI_API_KEY` (old `.zshrc:128`), which must be treated as leaked and rotated.
  - `autokey/` is dead config (autokey isn't installed or linked). Its `data/expansions/` includes plaintext passwords and a home address. Removing the folder doesn't remove them from history; scrubbing history means `git filter-repo` plus a force-push.
- `.zshrc` aliases assume sibling repos exist under `~/Documents/`. They're personal shortcuts, not part of this repo.
- Removing `lightdm` used to take `xorg-server` with it (lightdm was its only dependent). `xorg-server` is now listed in `packages/common.txt`, and `setup.sh` marks listed packages explicit.
- `pacman.conf` holds `IgnorePkg = flameshot` (the desktop stays on 13.x). A hold only blocks upgrades: a fresh install still gets the current version.
- Both machines run ironbar as a local build, `0.19.1-2.1`, from `pkgbuilds/ironbar/` (Arch's PKGBUILD plus upstream PR JakeStanger/ironbar#1633, which stops the focused workspace turning urgent (orange) and staying urgent when Chrome opens). The PR is merged but not in a release yet. `setup.sh` builds it (over 10 minutes) only when the installed ironbar is older (`vercmp`), so it never downgrades a newer official package.
  - The next official ironbar package replaces it with no hold, even a same-version rebuild (`0.19.1-2` did this). If that release includes the PR, delete `pkgbuilds/ironbar/`. If it doesn't, the bug returns: update the PKGBUILD from Arch's, set `pkgrel` to the official one plus `.1`, and re-run `./setup.sh` on each machine.
- **Hyprland's config is Lua** (`hyprland.lua`). The hyprlang `hyprland.conf` format is dropped in Hyprland 0.57.
  - When both files exist, Hyprland loads the `.lua` one.
  - With a Lua config, `hyprctl dispatch` takes Lua (`hyprctl dispatch 'hl.dsp.exit()'`), and `hyprctl keyword` doesn't work (use `hyprctl eval`). `hypridle.conf` and `wlogout/layout` use this form.
  - A bar must support Lua dispatch for workspace clicks to work. That's why the bar is ironbar (0.19+ detects a Lua config); Waybar 0.15 still sent old-style dispatches, so its clicks did nothing.
  - Deleting or renaming the config file of a running session makes Hyprland reload into a stub with almost no keybinds. Run `hyprctl keyword misc:disable_autoreload true` first (under a Lua config: `hyprctl eval 'hl.config({ misc = { disable_autoreload = true } })'`).
- `HYPRLAND_NO_RT=1` (`hypr/environment.d/hyprland-no-rt.conf`, linked into `~/.config/environment.d/`) keeps Hyprland 0.57 off realtime scheduling. With rtkit installed, its SCHED_RR main thread has a 200 ms `RLIMIT_RTTIME`; a slow NVIDIA DRM call exceeds it, and the kernel SIGKILLs Hyprland: no crash report, and start-hyprland restarts it in safe mode (hyprwm/Hyprland#16648). Delete the file and its link once a Hyprland release ships the fix (PR #16737). It takes effect at the next GDM login.
- Hyprland ignores `system/…/xorg.conf.d`. Pointer speed and the cursor come from `mouse-tweak --apply`, which `hypr/hyprland.lua` runs at startup and after every reload. The config also reads the cursor theme and size from `settings.ini` for the environment apps start with.
  - Don't hard-code device names in the Lua config. Hyprland adds `-1` to a name that's already taken, and the UGREEN mouse's keyboard interface often takes `ugreen-mouse` first, so the mouse becomes `ugreen-mouse-1`. `mouse-tweak` looks the name up at apply time.
  - Vimix-black only ships 24–48 px cursors. X11 shows the nearest size the theme has, but Hyprland scales to the exact size asked for, so 128 looked like 48 under i3 and huge under Hyprland. The GUI shows a theme's real sizes.
  - Use a dedicated cursor theme (`Vimix-cursors`, from `vimix-cursors`), not an icon theme that happens to ship cursors (`Vimix`, `Vimix-black`, from `vimix-icon-theme`).
    - Those icon themes inherit Adwaita.
    - Hyprland's XCursor loader reads a theme's cursors plus every inherited theme's, sorted by path, and keeps the first copy of each shape. So "Vimix" showed Adwaita's arrow under Hyprland, while GDM and X11 (libXcursor, which searches the named theme first) showed Vimix's.
    - The mouse-tweak GUI warns when a theme inherits another theme's cursors.
- The GDM login screen is gnome-shell on Wayland (GDM 50 has no X11 greeter). It runs as a dynamic user, `gdm-greeter`, not `gdm`, with its config dir at `/var/lib/gdm/seat0/config`. None of the session config reaches it: xorg.conf.d, `mouse-tweak --apply` and Hyprland's monitor lines all miss it.
  - **Mouse and cursor** come from its gsettings (dconf profile `gdm`). `setup.sh` fills them from `mouse-tweak --gdm-keyfile` into `/etc/dconf/db/gdm.d/90-mouse-tweak`, then runs `dconf update`.
    - GDM's shipped dconf profile has no `system-db:gdm`. That directory is read only because `system/common/etc/dconf/profile/gdm` overrides the profile.
  - **144 Hz** comes from `system/kim-desktop/etc/xdg/monitors.xml`, mutter's system-wide display config (the monitor prefers 60).
    - Mutter uses it only if it matches exactly: the KMS connector (`DP-1`, not X's `DP-0`), the EDID's vendor, product and serial strings, and the rate. It also has to be the only monitor connected.
    - Its `<policy>` puts it ahead of any `monitors.xml` in the greeter's own config dir.
  - Changes show at the next greeter (log out). If one doesn't take, the greeter's log says why: `journalctl -b -t gnome-shell`.
- nwg-look (the Wayland LXAppearance) also saves by replacing `gtk/` files; `--check` catches it the same way.
- `.gitignore` excludes `nvim/plugin/*` (generated plugin output).
- `alacritty/alacritty.toml.a9e8e17c.bak` and `i3/config.bak` are stray committed backups, not live config.
