#!/bin/bash
# setup-hyprland-desktop.sh — install the Hyprland session next to i3 and link its
# config. Safe to re-run: every step checks the current state first and only
# changes what differs.
#
#   ./setup-hyprland-desktop.sh             apply
#   ./setup-hyprland-desktop.sh --dry-run   print what would change, change nothing (no sudo)
#
# A machine gets Hyprland when it has a hypr/hosts/<uname -n>.lua (today only
# kim-desktop). That file is also what makes setup.sh, pkg-drift and
# create-dotfiles-symlinks.sh include the Hyprland packages and links there.
# i3 stays installed and selectable in GDM.

set -euo pipefail

DOTFILEDIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
HOST="$(uname -n)"

DRY_RUN=false
case "${1-}" in
  "") ;;
  --dry-run) DRY_RUN=true ;;
  *) echo "usage: ${0##*/} [--dry-run]" >&2; exit 2 ;;
esac

# The same helpers as setup.sh.
log()  { printf '\033[1;34m==>\033[0m %s\n' "$*"; }
warn() { printf '\033[1;33m==> WARNING:\033[0m %s\n' "$*" >&2; }
die()  { printf '\033[1;31m==> ERROR:\033[0m %s\n' "$*" >&2; exit 1; }

# Run a command, or only print it under --dry-run.
run() {
  if $DRY_RUN; then
    printf '    would run: %s\n' "$*"
  else
    "$@"
  fi
}

# Package/tool names from list files: drop comments, whitespace, blank lines.
read_list() { sed -e 's/#.*//' -e 's/[[:space:]]//g' -e '/^$/d' "$@"; }

preflight() {
  [[ $EUID -ne 0 ]] || die "run as your user, not root (sudo is used where needed)"
  [[ -f /etc/arch-release ]] || die "this script targets Arch Linux"
  [[ -f "$DOTFILEDIR/hypr/hosts/$HOST.lua" ]] ||
    die "no hypr/hosts/$HOST.lua: Hyprland is only set up for kim-desktop. Add that file (monitors, input devices) to set it up on '$HOST'."
  command -v yay >/dev/null || die "yay is missing; run ./setup.sh first"
  # Every Wayland compositor needs kernel modesetting from the NVIDIA driver.
  if [[ -d /sys/module/nvidia ]]; then
    local modeset
    modeset=$(cat /sys/module/nvidia_drm/parameters/modeset 2>/dev/null || echo unknown)
    [[ $modeset == Y ]] ||
      warn "nvidia_drm modeset is '$modeset', not Y. Hyprland needs it: add nvidia_drm.modeset=1 to the kernel command line."
  fi
  $DRY_RUN && log "dry run for host '$HOST': nothing will be changed"
  return 0
}

install_packages() {
  local wanted
  wanted=$(read_list "$DOTFILEDIR/packages/hyprland.txt" | sort -u)

  local -a missing
  mapfile -t missing < <(comm -13 <(pacman -Qq | sort) <(printf '%s\n' "$wanted"))
  if (( ${#missing[@]} )); then
    log "installing ${#missing[@]} packages: ${missing[*]}"
    if $DRY_RUN; then
      printf '    would run: yay -S --needed <those packages>\n'
    else
      yay -S --needed "${missing[@]}"
    fi
  fi

  # Mark every listed package as explicitly installed, as setup.sh does, so
  # removing something else can never take one along as an orphan.
  local -a as_dep
  mapfile -t as_dep < <(comm -12 <(pacman -Qqd | sort) <(printf '%s\n' "$wanted"))
  if (( ${#as_dep[@]} )); then
    log "marking ${#as_dep[@]} listed packages as explicitly installed: ${as_dep[*]}"
    run sudo pacman -D --asexplicit "${as_dep[@]}"
  fi
}

link_dotfiles() {
  if $DRY_RUN; then
    "$DOTFILEDIR/create-dotfiles-symlinks.sh" --check | sed 's/^/    would fix: /' || true
  else
    log "linking dotfiles"
    "$DOTFILEDIR/create-dotfiles-symlinks.sh"
  fi
}

# Config that its app rewrites is copied once instead of linked (a link would
# be replaced on the first save, like LXAppearance does to gtk/).
seed_state_files() {
  local src="$DOTFILEDIR/waypaper/config.ini" dest="$HOME/.config/waypaper/config.ini"
  if [[ ! -e "$dest" ]]; then
    log "waypaper: starting config (the old feh wallpaper, fitted on #171718)"
    run install -Dm644 "$src" "$dest"
  fi
  local shots="$HOME/Pictures/Screenshots"
  if [[ ! -d "$shots" ]]; then
    log "creating $shots (satty saves there)"
    run mkdir -p "$shots"
  fi
}

# Wayland GTK apps take the cursor from gsettings, not gtk-3.0/settings.ini or
# ~/.Xresources, so without this they fall back to the default cursor.
configure_gsettings() {
  command -v gsettings >/dev/null || { warn "gsettings not found; skipping the GTK cursor settings"; return 0; }
  local schema=org.gnome.desktop.interface pair key value current
  for pair in "cursor-theme='Vimix-black'" "cursor-size=128"; do
    key=${pair%%=*}
    value=${pair#*=}
    current=$(gsettings get "$schema" "$key")
    if [[ $current != "$value" ]]; then
      log "gsettings: $key $current -> $value"
      run gsettings set "$schema" "$key" "${value//\'/}"
    fi
  done
}

verify_config() {
  local conf="$HOME/.config/hypr/hyprland.lua"
  if ! command -v Hyprland >/dev/null || [[ ! -e $conf ]]; then
    $DRY_RUN || warn "Hyprland or its config isn't in place; skipping the config check"
    return 0
  fi
  local result
  # --verify-config logs startup noise first; the verdict follows this header
  result=$(Hyprland --verify-config -c "$conf" 2>&1 | sed -n '/Config parsing result/,$p' | sed '1,2d')
  if [[ $result == "config ok" ]]; then
    log "Hyprland config: ok"
  else
    warn "Hyprland config has errors:"
    printf '%s\n' "${result:-(no verdict from Hyprland --verify-config)}" >&2
  fi
}

main() {
  preflight
  install_packages
  link_dotfiles
  seed_state_files
  configure_gsettings
  verify_config
  log "done. Log out, click the gear in GDM and pick 'Hyprland' (not the uwsm one). i3 is still there."
}

main
