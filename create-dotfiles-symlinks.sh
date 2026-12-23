#!/bin/bash
# Symlink this repo's config files into place. Safe to re-run.
#
#   ./create-dotfiles-symlinks.sh          create or repair every link below
#   ./create-dotfiles-symlinks.sh --check  only report links that are missing or wrong
#
# A real file or directory already sitting at a target is moved aside to
# <target>.pre-dotfiles, never deleted. Some tools save by replacing the file
# (nwg-look, xdg-mime, flameshot), which turns a symlink back into a plain
# file; --check reports that, and a normal run links it again.
#
# To deploy a new file, add a "repo path|target" line to LINKS.

set -euo pipefail

DOTFILEDIR="${DOTFILEDIR:-${HOME}/Documents/dotfiles}"
CONFIGDIR="${HOME}/.config"

LINKS=(
  # shell, editors, terminal multiplexer
  ".zshrc|${HOME}/.zshrc"
  ".vimrc|${HOME}/.vimrc"
  ".vsnip|${HOME}/.vsnip"
  ".tmux.conf|${HOME}/.tmux.conf"
  "tmux|${CONFIGDIR}/tmux"
  "nvim|${CONFIGDIR}/nvim"

  # X session and desktop
  "x11/.xprofile|${HOME}/.xprofile"
  "x11/.Xresources|${HOME}/.Xresources"
  "i3|${CONFIGDIR}/i3"
  "i3blocks|${CONFIGDIR}/i3blocks"
  "picom.conf|${CONFIGDIR}/picom.conf"
  "dunst|${CONFIGDIR}/dunst"
  "rofi|${CONFIGDIR}/rofi"
  "alacritty|${CONFIGDIR}/alacritty"
  "ghostty|${CONFIGDIR}/ghostty"
  "feh|${CONFIGDIR}/feh"
  "flameshot|${CONFIGDIR}/flameshot"
  "yazi|${CONFIGDIR}/yazi"
  "thunar/uca.xml|${CONFIGDIR}/Thunar/uca.xml"
  "mouse-tweak|${CONFIGDIR}/mouse-tweak"

  # GTK theme and cursor
  "gtk/.gtkrc-2.0|${HOME}/.gtkrc-2.0"
  "gtk/gtk-3.0/settings.ini|${CONFIGDIR}/gtk-3.0/settings.ini"
  "gtk/gtk-4.0/settings.ini|${CONFIGDIR}/gtk-4.0/settings.ini"
  "gtk/icons-default/index.theme|${HOME}/.icons/default/index.theme"

  # default apps and user dirs
  "xdg/mimeapps.list|${CONFIGDIR}/mimeapps.list"
  "xdg/user-dirs.dirs|${CONFIGDIR}/user-dirs.dirs"
  "xdg/applications/org.gnome.Nautilus.desktop|${HOME}/.local/share/applications/org.gnome.Nautilus.desktop"
  "dbus/services/org.freedesktop.FileManager1.service|${HOME}/.local/share/dbus-1/services/org.freedesktop.FileManager1.service"

  # git
  "git/.gitconfig|${HOME}/.gitconfig"
  "git/ignore|${CONFIGDIR}/git/ignore"

  # helper scripts (linked one by one: ~/.local/bin also holds installer-managed binaries)
  "bin/mouse-tweak|${HOME}/.local/bin/mouse-tweak"
  "mouse-tweak/mouse-tweak.desktop|${HOME}/.local/share/applications/mouse-tweak.desktop"
  "bin/pkg-drift|${HOME}/.local/bin/pkg-drift"
  "bin/chrome-profile|${HOME}/.local/bin/chrome-profile"
  "bin/snippets|${HOME}/.local/bin/snippets"
  "bin/launcher|${HOME}/.local/bin/launcher"
  "bin/audio-out|${HOME}/.local/bin/audio-out"
  "audio-out|${CONFIGDIR}/audio-out"
  "snippets/shared.txt|${HOME}/.config/snippets/shared.txt"

  # Claude Code (settings.json is copied by setup.sh instead: Claude Code rewrites it)
  "claude/CLAUDE.md|${HOME}/.claude/CLAUDE.md"
  "claude/RTK.md|${HOME}/.claude/RTK.md"
)

# Hyprland session: only on machines with a hypr/hosts/<uname -n>.lua
# (setup-hyprland-desktop.sh installs the packages). hyprland.lua loads that
# host file itself, so hypr/ is linked as a whole.
host="$(uname -n)"
if [[ -f "${DOTFILEDIR}/hypr/hosts/${host}.lua" ]]; then
  LINKS+=(
    "hypr|${CONFIGDIR}/hypr"
    "waybar|${CONFIGDIR}/waybar"
    "swaync|${CONFIGDIR}/swaync"
    "swayosd|${CONFIGDIR}/swayosd"
    "wlogout|${CONFIGDIR}/wlogout"
    "satty|${CONFIGDIR}/satty"
    "hypr/environment.d/hyprland-no-rt.conf|${CONFIGDIR}/environment.d/hyprland-no-rt.conf"
    # desktop themes: bin/theme switches and rebuilds them, Theme settings
    # ($mod+Shift+t) edits them
    "bin/theme|${HOME}/.local/bin/theme"
    "bin/theme-settings|${HOME}/.local/bin/theme-settings"
    "themes/theme-settings.desktop|${HOME}/.local/share/applications/theme-settings.desktop"
    # keep the screen and Slack awake (wtype input only works under Wayland)
    "bin/caffeinate|${HOME}/.local/bin/caffeinate"
  )
  # a theme's generated GTK3 theme (themes/<name>/gtk) is found by its name
  for index in "${DOTFILEDIR}"/themes/*/gtk/index.theme; do
    [[ -f $index ]] || continue
    gtk_name=$(sed -n 's/^GtkTheme=//p' "$index")
    gtk_dir=${index%/index.theme}
    LINKS+=("${gtk_dir#"${DOTFILEDIR}"/}|${HOME}/.local/share/themes/${gtk_name}")
  done
fi

# Touchpad gestures: only where libinput-gestures is installed, which is the
# laptop (packages/kim-laptop.txt; started from i3/hosts/kim-laptop.conf).
if command -v libinput-gestures >/dev/null; then
  LINKS+=("libinput-gestures/libinput-gestures.conf|${CONFIGDIR}/libinput-gestures.conf")
fi

check_only=false
case "${1-}" in
  "") ;;
  --check) check_only=true ;;
  *) echo "usage: ${0##*/} [--check]" >&2; exit 2 ;;
esac

if [[ ! -d "$DOTFILEDIR" ]]; then
  echo "Dotfiles directory '$DOTFILEDIR' does not exist." >&2
  exit 1
fi

status=0
for entry in "${LINKS[@]}"; do
  src="${DOTFILEDIR}/${entry%%|*}"
  dest="${entry#*|}"

  if [[ ! -e "$src" ]]; then
    echo "missing in repo: $src" >&2
    status=1
    continue
  fi

  if [[ -L "$dest" && "$(readlink "$dest")" == "$src" ]]; then
    continue
  fi

  if $check_only; then
    if [[ -L "$dest" ]]; then
      echo "wrong link:  $dest -> $(readlink "$dest")"
    elif [[ -e "$dest" ]]; then
      echo "not a link:  $dest"
    else
      echo "missing:     $dest"
    fi
    status=1
    continue
  fi

  mkdir -p "$(dirname "$dest")"
  if [[ -L "$dest" ]]; then
    # A symlink pointing somewhere else: replacing it loses nothing.
    rm "$dest"
  elif [[ -e "$dest" ]]; then
    backup="${dest}.pre-dotfiles"
    [[ -e "$backup" ]] && backup="${backup}.$(date +%Y%m%d-%H%M%S)"
    mv "$dest" "$backup"
    echo "moved aside: $dest -> $backup"
  fi
  ln -s "$src" "$dest"
  echo "linked:      $dest -> $src"
done

# The desktop theme: Alacritty, tmux, Neovim, rofi and the Hyprland apps
# read their colours through `current`, and then this machine's overrides of
# the theme through `host` (themes/<name>/hosts/<uname -n>, or the empty
# themes/_nohost). bin/theme repoints both, so only a missing one is set (to
# Tokyo Night, without overrides); which theme they name is not checked.
for pair in "current|themes/tokyonight" "host|themes/_nohost"; do
  theme_link="${HOME}/.local/state/theme/${pair%%|*}"
  theme_target="${DOTFILEDIR}/${pair#*|}"
  [[ -L "$theme_link" ]] && continue
  if $check_only; then
    echo "missing:     $theme_link"
    status=1
  else
    mkdir -p "$(dirname "$theme_link")"
    ln -s "$theme_target" "$theme_link"
    echo "linked:      $theme_link -> $theme_target"
  fi
done

exit "$status"
