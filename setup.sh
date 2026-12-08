#!/bin/bash
# setup.sh — bring this machine in line with the dotfiles repo. Safe to re-run:
# every step checks the current state first and only changes what differs.
#
#   ./setup.sh             apply
#   ./setup.sh --dry-run   print what would change, change nothing (no sudo)
#
# Per-machine behaviour is keyed on `uname -n` (the `hostname` binary is not in
# a base Arch install). Each machine needs:
#   packages/<host>.txt   i3/hosts/<host>.conf   (and optionally system/<host>/)
# See README.md for the whole new-machine runbook.

set -euo pipefail

DOTFILEDIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
HOST="$(uname -n)"

# systemd units enabled on every machine, and per host.
COMMON_SERVICES=(gdm bluetooth cups ipp-usb docker systemd-timesyncd systemd-resolved)
declare -A HOST_SERVICES=(
  [kim-desktop]="systemd-networkd"
  [kim-laptop]="NetworkManager power-profiles-daemon"
)
USER_GROUPS=(docker input lp)

DRY_RUN=false
case "${1-}" in
  "") ;;
  --dry-run) DRY_RUN=true ;;
  *) echo "usage: ${0##*/} [--dry-run]" >&2; exit 2 ;;
esac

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
  local f
  for f in "packages/$HOST.txt" "i3/hosts/$HOST.conf"; do
    [[ -f "$DOTFILEDIR/$f" ]] ||
      die "no $f for host '$HOST'. Set the hostname (sudo hostnamectl hostname kim-laptop) or add the file."
  done
  $DRY_RUN && log "dry run for host '$HOST': nothing will be changed"
  return 0
}

configure_pacman() {
  local conf=/etc/pacman.conf multilib_added=false
  if ! grep -q '^\[multilib\]' "$conf"; then
    log "pacman.conf: enabling [multilib]"
    run sudo sed -i '/^#\[multilib\]$/{s/^#//;n;s/^#//}' "$conf"
    multilib_added=true
  fi
  if ! grep -q '^ParallelDownloads' "$conf"; then
    log "pacman.conf: ParallelDownloads = 5"
    run sudo sed -i 's/^#ParallelDownloads.*/ParallelDownloads = 5/' "$conf"
  fi
  # The desktop holds flameshot back from upgrades. A hold doesn't downgrade: a
  # fresh install still gets the current version (use `downgrade flameshot`).
  if ! grep -q '^IgnorePkg.*flameshot' "$conf"; then
    log "pacman.conf: IgnorePkg = flameshot"
    run sudo sed -i '0,/^#IgnorePkg *=.*/s//IgnorePkg = flameshot/' "$conf"
  fi
  if ! $DRY_RUN; then
    grep -q '^\[multilib\]' "$conf" || warn "could not enable [multilib]; edit $conf by hand"
    grep -q '^IgnorePkg.*flameshot' "$conf" || warn "could not add IgnorePkg = flameshot; edit $conf by hand"
  fi
  # A new repo needs its sync database. Full -Syu, never a bare -Sy: syncing
  # without upgrading is how Arch ends up with partial upgrades.
  if $multilib_added; then
    log "syncing package databases (full upgrade)"
    run sudo pacman -Syu --noconfirm
  fi
}

ensure_yay() {
  command -v yay >/dev/null && return
  log "installing yay from the AUR"
  run sudo pacman -S --needed --noconfirm git base-devel
  if $DRY_RUN; then
    printf '    would run: git clone https://aur.archlinux.org/yay.git && makepkg -si\n'
    return
  fi
  local tmp
  tmp="$(mktemp -d)"
  git clone --depth 1 https://aur.archlinux.org/yay.git "$tmp/yay"
  (cd "$tmp/yay" && makepkg -si --noconfirm)
  rm -rf "$tmp"
}

install_packages() {
  local -a lists=("$DOTFILEDIR/packages/common.txt" "$DOTFILEDIR/packages/$HOST.txt")
  # Machines set up for Hyprland (a hypr/hosts/<host>.lua exists) also get its
  # list; setup-hyprland-desktop.sh does the rest of the Hyprland setup.
  if [[ -f "$DOTFILEDIR/hypr/hosts/$HOST.lua" ]]; then
    lists+=("$DOTFILEDIR/packages/hyprland.txt")
  fi
  local wanted
  wanted=$(read_list "${lists[@]}" | sort -u)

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

  # Mark every listed package as explicitly installed, so removing something
  # else can never take it along as an orphan (xorg-server used to be kept
  # installed only by lightdm).
  local -a as_dep
  mapfile -t as_dep < <(comm -12 <(pacman -Qqd | sort) <(printf '%s\n' "$wanted"))
  if (( ${#as_dep[@]} )); then
    log "marking ${#as_dep[@]} listed packages as explicitly installed: ${as_dep[*]}"
    run sudo pacman -D --asexplicit "${as_dep[@]}"
  fi
}

# Hyprland machines run ironbar built from pkgbuilds/ironbar (an upstream fix
# not yet released; see its PKGBUILD). Built only when the installed ironbar is
# older, so a newer official package is left alone.
build_ironbar() {
  [[ -f "$DOTFILEDIR/hypr/hosts/$HOST.lua" ]] || return 0
  local src="$DOTFILEDIR/pkgbuilds/ironbar" dir="$HOME/.cache/makepkg/ironbar" want have
  [[ -f "$src/PKGBUILD" ]] || return 0
  want=$(cd "$src" && makepkg --printsrcinfo | awk '$1 == "pkgver" { v = $3 } $1 == "pkgrel" { r = $3 } END { print v "-" r }')
  have=$(pacman -Q ironbar 2>/dev/null | cut -d' ' -f2)
  if [[ -n $have ]] && (( $(vercmp "$have" "$want") >= 0 )); then
    return 0
  fi
  log "building ironbar $want from pkgbuilds/ironbar (installed: ${have:-none}; takes over 10 minutes)"
  run mkdir -p "$dir"
  run cp "$src"/* "$dir/"
  if $DRY_RUN; then
    printf '    would run: (cd %s && makepkg -sif --nocheck)\n' "$dir"
  else
    (cd "$dir" && makepkg -sif --nocheck)
  fi
}

install_system_files() {
  local root file dest
  for root in "$DOTFILEDIR/system/common" "$DOTFILEDIR/system/$HOST"; do
    [[ -d "$root" ]] || continue
    while IFS= read -r -d '' file; do
      dest="/${file#"$root"/}"
      if ! cmp -s "$file" "$dest"; then
        log "system file: $dest"
        run sudo install -Dm644 "$file" "$dest"
      fi
    done < <(find "$root" -type f -print0)
  done
}

enable_services() {
  local -a services
  read -r -a services <<<"${HOST_SERVICES[$HOST]-}"
  local svc
  for svc in "${COMMON_SERVICES[@]}" "${services[@]}"; do
    if ! systemctl is-enabled --quiet "$svc" 2>/dev/null; then
      log "enabling $svc (starts on next boot)"
      run sudo systemctl enable "$svc"
    fi
  done
}

configure_user() {
  local group
  for group in "${USER_GROUPS[@]}"; do
    getent group "$group" >/dev/null || continue
    if ! id -nG "$USER" | tr ' ' '\n' | grep -qx "$group"; then
      log "adding $USER to group $group (takes effect at next login)"
      run sudo usermod -aG "$group" "$USER"
    fi
  done
  if [[ "$(getent passwd "$USER" | cut -d: -f7)" != /usr/bin/zsh ]]; then
    log "login shell -> zsh"
    run chsh -s /usr/bin/zsh
  fi
}

install_hosts_blocklist() {
  command -v hblock >/dev/null || { $DRY_RUN || warn "hblock not installed; skipping /etc/hosts blocklist"; return 0; }
  if ! grep -q 'Generated with hBlock' /etc/hosts; then
    log "/etc/hosts: generating the hBlock blocklist"
    run sudo hblock
  fi
}

link_dotfiles() {
  # the desktop themes' generated files (themes/<name>/, from theme.toml) come
  # first: the symlink script links their GTK3 themes by name
  if $DRY_RUN; then
    "$DOTFILEDIR/bin/theme" --check | sed 's/^/    would regenerate: /' || true
    "$DOTFILEDIR/create-dotfiles-symlinks.sh" --check | sed 's/^/    would fix: /' || true
  else
    if ! "$DOTFILEDIR/bin/theme" --check >/dev/null; then
      log "regenerating theme files from theme.toml"
      "$DOTFILEDIR/bin/theme" --build | sed 's/^/    /'
    fi
    log "linking dotfiles"
    "$DOTFILEDIR/create-dotfiles-symlinks.sh"
  fi
}

# GDM's login screen is gnome-shell on Wayland, running as its own user: it
# never sees xorg.conf.d or `mouse-tweak --apply`, only its dconf profile. Give it
# the same mouse speed as the sessions, from mouse-tweak's settings.ini, and the
# desktop theme's cursor (both read through links, so this runs after
# link_dotfiles).
# system/common/etc/dconf/profile/gdm is what makes GDM read this database.
configure_gdm_mouse() {
  local dest=/etc/dconf/db/gdm.d/90-mouse-tweak keyfile
  if ! keyfile=$("$DOTFILEDIR/bin/mouse-tweak" --gdm-keyfile); then
    $DRY_RUN || warn "skipping GDM's mouse and cursor (see the mouse-tweak error above)"
    return 0
  fi
  if [[ "$keyfile" != "$(cat "$dest" 2>/dev/null)" ]]; then
    log "GDM: mouse speed (mouse-tweak) and the theme's cursor"
    if $DRY_RUN; then
      printf '    would run: sudo tee %s (mouse-tweak --gdm-keyfile) && sudo dconf update\n' "$dest"
      return
    fi
    sudo install -d "${dest%/*}"
    printf '%s\n' "$keyfile" | sudo tee "$dest" >/dev/null
    sudo dconf update
  elif [[ ! -f /etc/dconf/db/gdm ]]; then
    log "GDM: compiling its dconf database"
    run sudo dconf update
  fi
}

clone_if_missing() { # <url> <dest>
  [[ -e "$2" ]] && return
  log "cloning $1"
  run git clone --depth 1 "$1" "$2"
}

setup_shell_plugins() {
  if [[ ! -d "$HOME/.oh-my-zsh" ]]; then
    log "installing oh-my-zsh"
    if $DRY_RUN; then
      printf '    would run: oh-my-zsh install.sh --unattended (keeping ~/.zshrc)\n'
    else
      # KEEP_ZSHRC: ~/.zshrc is already linked to the repo; RUNZSH=no: the stock
      # installer otherwise starts zsh and blocks the rest of this script.
      RUNZSH=no CHSH=no KEEP_ZSHRC=yes sh -c \
        "$(curl -fsSL https://raw.githubusercontent.com/ohmyzsh/ohmyzsh/master/tools/install.sh)" "" --unattended
    fi
  fi
  local custom="${ZSH_CUSTOM:-$HOME/.oh-my-zsh/custom}"
  clone_if_missing https://github.com/zsh-users/zsh-autosuggestions "$custom/plugins/zsh-autosuggestions"
  clone_if_missing https://github.com/zsh-users/zsh-syntax-highlighting.git "$custom/plugins/zsh-syntax-highlighting"

  clone_if_missing https://github.com/tmux-plugins/tpm "$HOME/.tmux/plugins/tpm"
  local plugin
  for plugin in tmux-sensible tmux-resurrect tmux-continuum; do
    if [[ ! -d "$HOME/.tmux/plugins/$plugin" ]]; then
      log "installing tmux plugins"
      run "$HOME/.tmux/plugins/tpm/bin/install_plugins"
      break
    fi
  done
}

setup_node() {
  if ! command -v volta >/dev/null; then
    $DRY_RUN || warn "volta not installed; skipping packages/volta.txt"
    return 0
  fi
  local have entry name last_node=""
  have=$(volta list all --format=plain 2>/dev/null | awk '{print $2}')
  while IFS= read -r entry; do
    [[ $entry == node@* ]] && last_node=$entry
    name=${entry#@}          # scoped packages start with @
    if [[ $name == *@* ]]; then
      # versioned entry such as node@24: installed if some node@24.x.y is
      grep -q "^${entry//./\\.}\." <<<"$have" && continue
    else
      grep -q "^${entry}@" <<<"$have" && continue
    fi
    log "volta install $entry"
    run volta install "$entry"
  done < <(read_list "$DOTFILEDIR/packages/volta.txt")
  # An already-fetched node is skipped above, so make the last one listed the default here.
  if [[ -n $last_node ]] &&
    ! volta list node --format=plain 2>/dev/null | grep -q "^runtime ${last_node//./\\.}\..*(default)"; then
    log "volta install $last_node (default)"
    run volta install "$last_node"
  fi
}

# Official installers for tools that aren't packaged. Installers like to append
# PATH lines to ~/.zshrc, which is a symlink into this repo and already has
# them, so any such edit is reverted.
vendor_install() { # <command> <installer url>
  command -v "$1" >/dev/null && return
  log "installing $1"
  if $DRY_RUN; then
    printf '    would run: curl -fsSL %s | bash\n' "$2"
    return
  fi
  local before
  before=$(sha1sum "$DOTFILEDIR/.zshrc")
  curl -fsSL "$2" | bash
  if [[ "$(sha1sum "$DOTFILEDIR/.zshrc")" != "$before" ]]; then
    warn "$1's installer edited .zshrc; reverting (the repo .zshrc already covers it)"
    git -C "$DOTFILEDIR" checkout -- .zshrc
  fi
}

# True when Neovim still needs its first-run install: a plugin pinned in
# nvim/lazy-lock.json is missing, or no Mason tools / treesitter parsers exist.
nvim_needs_bootstrap() {
  local data="${XDG_DATA_HOME:-$HOME/.local/share}/nvim" plugin
  while IFS= read -r plugin; do
    [[ -d "$data/lazy/$plugin" ]] || return 0
  done < <(jq -r 'keys[]' "$DOTFILEDIR/nvim/lazy-lock.json")
  compgen -G "$data/mason/packages/*" >/dev/null || return 0
  compgen -G "$data/site/parser/*.so" >/dev/null || return 0
  return 1
}

# Do Neovim's first launch headlessly, so the first real `nvim` opens ready:
# lazy.nvim installs the plugins at the versions in lazy-lock.json (`restore`,
# never `sync`, which would update them and rewrite the lockfile), treesitter
# compiles its parsers (the config waits for them when NVIM_BOOTSTRAP is set),
# and Mason installs the LSP servers and formatters.
setup_nvim() {
  command -v nvim >/dev/null || return 0
  nvim_needs_bootstrap || return 0
  log "installing Neovim plugins, parsers and Mason tools (a few minutes)"
  if $DRY_RUN; then
    printf '    would run: NVIM_BOOTSTRAP=1 nvim --headless "+Lazy! restore" "+MasonToolsInstallSync" +qa\n'
    return
  fi
  # Mason installs the Node-based servers with npm, which comes from Volta.
  # The timeout is only a safety net so a Neovim that never quits can't hang
  # setup.sh (see the ensure_installed note in nvim/.../nvim_lspconfig.lua).
  local status=0
  PATH="$HOME/.volta/bin:$PATH" NVIM_BOOTSTRAP=1 timeout 30m \
    nvim --headless "+Lazy! restore" "+MasonToolsInstallSync" +qa || status=$?
  echo
  if (( status == 124 )); then
    warn "headless Neovim was still running after 30 minutes and was stopped"
  fi
  if nvim_needs_bootstrap; then
    warn "Neovim setup looks incomplete; open nvim and check :Lazy, :Mason and :checkhealth"
  fi
}

setup_claude_settings() {
  local src="$DOTFILEDIR/claude/settings.json" dest="$HOME/.claude/settings.json"
  if [[ -f "$src" && ! -e "$dest" ]]; then
    log "copying Claude Code settings.json"
    run install -Dm644 "$src" "$dest"
  fi
}

clone_repos() {
  # `ssh -T git@github.com` exits 1 even when authentication works (GitHub
  # refuses a shell), so look at what it says instead of its exit status.
  local github_ok=false greeting
  greeting=$(ssh -o BatchMode=yes -o ConnectTimeout=10 -o StrictHostKeyChecking=accept-new \
    -T git@github.com 2>&1 || true)
  [[ $greeting == *"successfully authenticated"* ]] && github_ok=true
  local path url dest
  while read -r path url; do
    dest="${path/#\~/$HOME}"
    [[ -e "$dest" ]] && continue
    if [[ $url == git@github.com:* ]] && ! $github_ok; then
      warn "skipping $path: GitHub SSH isn't set up yet (ssh -T git@github.com). Re-run after adding your key."
      continue
    fi
    log "cloning $url -> $path"
    run mkdir -p "$(dirname "$dest")"
    run git clone "$url" "$dest"
  done < <(sed -e 's/#.*//' -e '/^[[:space:]]*$/d' "$DOTFILEDIR/repos.txt")
}

link_claude_skills() { # Claude Code skills and their autopilots live in their own repo
  local repo="$HOME/Documents/claude-skills"
  if [[ ! -x $repo/install.sh ]]; then
    warn "skipping Claude skills: $repo isn't cloned yet. Re-run after adding your GitHub key."
    return
  fi
  log "linking Claude skills from $repo"
  run "$repo/install.sh"
}

main() {
  preflight
  configure_pacman
  ensure_yay
  install_packages
  build_ironbar
  install_system_files
  enable_services
  configure_user
  install_hosts_blocklist
  link_dotfiles
  configure_gdm_mouse
  setup_shell_plugins
  setup_node
  vendor_install claude https://claude.ai/install.sh
  vendor_install bun https://bun.sh/install
  setup_nvim
  setup_claude_settings
  clone_repos
  link_claude_skills
  log "done. New machine? Reboot, then pick the i3 session in GDM once."
}

main
