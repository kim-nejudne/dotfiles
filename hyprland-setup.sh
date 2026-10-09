#!/bin/bash
# hyprland-setup.sh — install the Hyprland + Noctalia session next to i3. Safe to
# re-run: it only installs what's missing and fixes what differs.
#
#   ./hyprland-setup.sh             apply
#   ./hyprland-setup.sh --dry-run   print what would change, change nothing (no sudo)
#
# Packages come from packages/hyprland.txt; the configs (hypr/, noctalia/,
# satty/, the dunst drop-in) are linked by create-dotfiles-symlinks.sh. setup.sh
# doesn't run this script, and i3 doesn't need anything from it.

set -euo pipefail

DOTFILEDIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PACKAGE_LIST="$DOTFILEDIR/packages/hyprland.txt"
WALLPAPER="$HOME/Pictures/ArchPapers/img/5.png"   # [wallpaper.default] in noctalia/config.toml
DUNST_DROPIN="$HOME/.config/systemd/user/dunst.service.d/no-wayland.conf"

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

# Package names from a list file: drop comments, whitespace, blank lines.
read_list() { sed -e 's/#.*//' -e 's/[[:space:]]//g' -e '/^$/d' "$@"; }

preflight() {
  [[ $EUID -ne 0 ]] || die "run as your user, not root (sudo is used where needed)"
  [[ -f /etc/arch-release ]] || die "this script targets Arch Linux"
  [[ -f "$PACKAGE_LIST" ]] || die "missing $PACKAGE_LIST"
  command -v yay >/dev/null || die "yay isn't installed; run ./setup.sh first"
  # hypr/hyprland.lua is written for AMD/Intel graphics. Hyprland on NVIDIA
  # needs extra environment variables, and GDM can hide Wayland sessions there.
  [[ ! -d /sys/module/nvidia ]] || warn "the NVIDIA driver is loaded; hypr/hyprland.lua has no NVIDIA settings"
  $DRY_RUN && log "dry run: nothing will be changed"
  return 0
}

# setup.sh's install_packages, for packages/hyprland.txt only.
install_packages() {
  local wanted
  wanted=$(read_list "$PACKAGE_LIST" | sort -u)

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

  # Mark listed packages as explicitly installed, so removing something else
  # can never take one along as an orphan.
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
    "$DOTFILEDIR/create-dotfiles-symlinks.sh"
  fi
}

# systemd only sees the dunst drop-in after a reload.
reload_user_units() {
  if [[ -e "$DUNST_DROPIN" ]] &&
    ! systemctl --user show --property=DropInPaths dunst.service | grep -q no-wayland.conf; then
    log "reloading systemd user units (dunst drop-in)"
    run systemctl --user daemon-reload
  fi
}

# Both checks only read files, so they also run under --dry-run once the
# packages are installed. Prints the problems; returns 1 if there were errors.
validate() {
  local status=0 out
  if command -v Hyprland >/dev/null; then
    if ! out=$(Hyprland --verify-config -c "$DOTFILEDIR/hypr/hyprland.lua" 2>&1); then
      printf '%s\n' "$out" >&2
      warn "hypr/hyprland.lua has errors (above)"
      status=1
    fi
  else
    log "skipping the Hyprland config check: Hyprland isn't installed yet"
  fi
  if command -v noctalia >/dev/null; then
    # Exits 1 on errors. Warnings exit 0 but are still worth seeing.
    if ! out=$(noctalia config validate "$DOTFILEDIR/noctalia" 2>&1); then
      printf '%s\n' "$out" >&2
      warn "noctalia/ has config errors (above)"
      status=1
    elif [[ ${out,,} == *warn* ]]; then
      printf '%s\n' "$out" >&2
    fi
  else
    log "skipping the Noctalia config check: Noctalia isn't installed yet"
  fi
  return "$status"
}

main() {
  preflight
  install_packages
  link_dotfiles
  reload_user_units
  [[ -f "$WALLPAPER" ]] ||
    warn "$WALLPAPER is missing (it comes from the ArchPapers clone in repos.txt); Noctalia will show its own wallpaper"
  validate || die "fix the config errors above, then re-run ${0##*/}"
  $DRY_RUN && return
  log "done. Log out, click the gear in GDM and pick \"Hyprland\" (pick i3 there to go back)."
  printf '    In Hyprland, "hyprctl configerrors" should print nothing, and "hyprctl devices"\n'
  printf '    shows the mouse name that hypr/hyprland.lua expects (ugreen-mouse).\n'
}

main
