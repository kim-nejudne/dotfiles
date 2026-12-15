#!/bin/bash
# setup-work-user.sh — add a second login for work next to the personal user,
# sharing this dotfiles repo. Safe to re-run. Run it as the personal user (sudo
# is used where needed), after ./setup.sh has installed packages/common.txt.
#
#   ./setup-work-user.sh <user>             apply
#   ./setup-work-user.sh --dry-run <user>   print what would change, change nothing
#
# What it does:
#   1. moves this repo to /opt/dotfiles, group `dotfiles` (both users) with
#      group-write ACLs, and leaves ~/Documents/dotfiles as a link to it. Every
#      existing link into ~/Documents/dotfiles keeps working through that link.
#      The old copy stays at ~/Documents/dotfiles.pre-opt until you delete it.
#   2. creates <user> (zsh, groups wheel + dotfiles), lets wheel use sudo,
#      asks for its password
#   3. checks <user> got a subuid/subgid range (rootless Docker)
#   4. links /home/<user>/Documents/dotfiles to /opt/dotfiles
# The rest happens logged in as <user>: see WORK-USER.md.

set -euo pipefail

SHARED=/opt/dotfiles
GROUP=dotfiles
OLD="$HOME/Documents/dotfiles"

DRY_RUN=false
[[ ${1-} == --dry-run ]] && { DRY_RUN=true; shift; }
WORK_USER=${1-}
[[ $WORK_USER =~ ^[a-z_][a-z0-9_-]*$ && $# -eq 1 ]] || { echo "usage: ${0##*/} [--dry-run] <user>" >&2; exit 2; }

log()  { printf '\033[1;34m==>\033[0m %s\n' "$*"; }
die()  { printf '\033[1;31m==> ERROR:\033[0m %s\n' "$*" >&2; exit 1; }
run() {
  if $DRY_RUN; then
    printf '    would run: %s\n' "$*"
  else
    "$@"
  fi
}

preflight() {
  [[ $EUID -ne 0 ]] || die "run as your user, not root (sudo is used where needed)"
  [[ $WORK_USER != "$USER" ]] || die "<user> is the work user to create, not you"
  pacman -Q docker-rootless-extras >/dev/null 2>&1 || die "docker-rootless-extras is missing: run ./setup.sh first"
  $DRY_RUN && log "dry run: nothing will be changed"
  return 0
}

ensure_group() {
  if ! getent group "$GROUP" >/dev/null; then
    log "creating group $GROUP"
    run sudo groupadd "$GROUP"
  fi
  if ! grep -qx "$GROUP" < <(id -nG "$USER" | tr ' ' '\n'); then
    log "adding $USER to $GROUP (takes effect at next login)"
    run sudo usermod -aG "$GROUP" "$USER"
  fi
}

# Hyprland reloads into a stub config when its config file disappears, and the
# move below takes ~/.config/hypr's target away for a moment (see CLAUDE.md).
hypr_autoreload() { # true|false = disabled
  [[ -n ${HYPRLAND_INSTANCE_SIGNATURE-} ]] || return 0
  run hyprctl eval "hl.config({ misc = { disable_autoreload = $1 } })"
}

move_repo() {
  if [[ -L $OLD && $(readlink "$OLD") == "$SHARED" ]]; then
    return
  fi
  [[ -d $OLD/.git ]] || die "$OLD is not the dotfiles repo"
  [[ ! -e $SHARED ]] || die "$SHARED already exists; move it away or link $OLD to it by hand"
  [[ ! -e $OLD.pre-opt ]] || die "$OLD.pre-opt already exists from an earlier run; delete it first"

  log "copying $OLD to $SHARED"
  run sudo install -d -o "$USER" -g "$GROUP" -m 2775 "$SHARED"
  run cp -a "$OLD/." "$SHARED/"
  if ! $DRY_RUN; then
    # same commit and same uncommitted changes, or stop before touching $OLD
    [[ "$(git -C "$OLD" rev-parse HEAD) $(git -C "$OLD" status --porcelain | sha1sum)" == \
       "$(git -C "$SHARED" rev-parse HEAD) $(git -C "$SHARED" status --porcelain | sha1sum)" ]] ||
      die "the copy in $SHARED differs from $OLD; nothing else was changed"
  fi

  log "replacing $OLD with a link (old copy kept at $OLD.pre-opt)"
  hypr_autoreload true
  run mv "$OLD" "$OLD.pre-opt"
  run ln -s "$SHARED" "$OLD"
  hypr_autoreload false
  [[ -n ${HYPRLAND_INSTANCE_SIGNATURE-} ]] && run hyprctl reload
  return 0
}

share_repo() {
  # Group-write through ACLs, so files either user creates stay writable for
  # the other whatever their umask; setgid keeps new files in the group.
  log "group $GROUP: write access to $SHARED"
  run sudo chgrp -Rh "$GROUP" "$SHARED"
  run setfacl -RP -m "g:$GROUP:rwX" "$SHARED"
  run find "$SHARED" -type d -exec chmod g+s {} + -exec setfacl -d -m "g:$GROUP:rwX" {} +
  run git -C "$SHARED" config core.sharedRepository group
  # git refuses a repo owned by another user unless it's marked safe
  if ! grep -qx "$SHARED" <<<"$(git config --system --get-all safe.directory 2>/dev/null)"; then
    run sudo git config --system --add safe.directory "$SHARED"
  fi
}

create_user() {
  if ! id "$WORK_USER" >/dev/null 2>&1; then
    log "creating user $WORK_USER"
    run sudo useradd -m -s /usr/bin/zsh -G "wheel,$GROUP" "$WORK_USER"
    # like kim's: ~/.cache as its own subvolume, so btrbk's /@home snapshots skip it
    if [[ $(stat -f -c %T /home) == btrfs ]]; then
      run sudo btrfs subvolume create "/home/$WORK_USER/.cache"
      run sudo chown "$WORK_USER:$WORK_USER" "/home/$WORK_USER/.cache"
      run sudo chmod 700 "/home/$WORK_USER/.cache"
    fi
  fi
  # Arch's /etc/sudoers ships the %wheel rule commented out
  if ! sudo test -e /etc/sudoers.d/10-wheel; then
    log "sudoers: members of wheel may use sudo"
    run sudo sh -c 'echo "%wheel ALL=(ALL:ALL) ALL" > /etc/sudoers.d/10-wheel && chmod 440 /etc/sudoers.d/10-wheel && visudo -cf /etc/sudoers.d/10-wheel'
  fi
  if ! $DRY_RUN && [[ $(sudo passwd -S "$WORK_USER" | awk '{print $2}') != P ]]; then
    log "set a password for $WORK_USER"
    sudo passwd "$WORK_USER"
  fi
}

# Rootless Docker needs a subuid/subgid range for the user. useradd assigns
# one (SUB_UID_COUNT in /etc/login.defs); this only checks it did.
check_subids() {
  $DRY_RUN && return
  if ! grep -q "^$WORK_USER:" /etc/subuid || ! grep -q "^$WORK_USER:" /etc/subgid; then
    die "$WORK_USER has no range in /etc/subuid or /etc/subgid; add one with usermod --add-subuids/--add-subgids"
  fi
}

link_work_home() {
  local link="/home/$WORK_USER/Documents/dotfiles"
  if ! $DRY_RUN && sudo test -L "$link"; then return; fi
  log "linking $link to $SHARED"
  run sudo -u "$WORK_USER" mkdir -p "/home/$WORK_USER/Documents"
  run sudo -u "$WORK_USER" ln -sfn "$SHARED" "$link"
}

preflight
ensure_group
move_repo
share_repo
create_user
check_subids
link_work_home
log "done. Log out and in again (for the $GROUP group), then follow WORK-USER.md as $WORK_USER."
