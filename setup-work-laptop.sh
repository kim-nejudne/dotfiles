#!/bin/bash
# setup-work-laptop.sh — set up the laptop's work login like the desktop's.
# Safe to re-run. Run it on the laptop, once as each user:
#
#   ./setup-work-laptop.sh [--dry-run] <work user>         as the personal user
#   ./setup-work-laptop.sh [--dry-run] <desktop address>   as the work user
#
# As the personal user: ./setup.sh, then ./setup-work-user.sh <work user>. Use
# the same login name as on the desktop: Claude files its memories by path.
#
# As the work user, with sshd running on the desktop:
#   1. copies Claude's settings, skills, commands and memories, and the files
#      listed on the desktop in ~/.config/work-laptop/files
#   2. runs setup.sh and setup-hyprland-desktop.sh, and picks the same theme
#   3. makes an SSH key for this machine and logs in to GitHub
#   4. clones the repos in ~/.config/work-laptop/repos, plus their untracked
#      Claude and Spec Kit files
#   5. copies .env.local, .pgpass and .pg_service.conf (mode 600)
#   6. installs the uv tools and Claude Code plugins
#
# Copies go from the desktop to the laptop only. They delete nothing and skip
# files that are newer here; a file they do replace is kept in
# ~/.local/state/work-laptop/replaced/.
#
# Work names stay out of this repo, so the lists are untracked files in the
# desktop's ~/.config/work-laptop/ (see WORK-USER.md):
#   repos     "<path> <url>" per line, like repos.txt
#   files     paths to copy, relative to the home folder
#   exclude   rsync patterns to leave out (optional)

set -euo pipefail

DOTFILEDIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
HOST="$(uname -n)"
PERSONAL_USER=kim
UV_TOOLS=(graphifyy specify-cli)

DRY_RUN=false
[[ ${1-} == --dry-run ]] && { DRY_RUN=true; shift; }
[[ $# -eq 1 && $1 != -* ]] || {
  echo "usage: ${0##*/} [--dry-run] <work user, or the desktop's address as the work user>" >&2
  exit 2
}
TARGET=$1

# The same helpers as setup.sh.
log()  { printf '\033[1;34m==>\033[0m %s\n' "$*"; }
warn() { printf '\033[1;33m==> WARNING:\033[0m %s\n' "$*" >&2; }
die()  { printf '\033[1;31m==> ERROR:\033[0m %s\n' "$*" >&2; exit 1; }
run() {
  if $DRY_RUN; then
    printf '    would run: %s\n' "$*"
  else
    "$@"
  fi
}

# --- as the personal user ---------------------------------------------------

create_work_login() {
  local -a flag=()
  if $DRY_RUN; then flag=(--dry-run); fi
  "$DOTFILEDIR/setup.sh" "${flag[@]}"
  if ! "$DOTFILEDIR/setup-work-user.sh" "${flag[@]}" "$TARGET"; then
    $DRY_RUN || die "setup-work-user.sh failed"
    warn "the work-user dry run stopped early; it needs the packages above first"
  fi
  log "done. Reboot, log in as $TARGET on a text console (Ctrl+Alt+F3), and run:"
  printf '    ~/Documents/dotfiles/%s <desktop address>\n' "${0##*/}"
}

# --- as the work user -------------------------------------------------------

# One shared connection, so the desktop's password is asked for once.
connect() {
  TMP="$(mktemp -d)"
  SSH=(ssh -o ControlMaster=auto -o "ControlPath=$TMP/ssh" -o ControlPersist=yes)
  trap '"${SSH[@]}" -O exit "$TARGET" 2>/dev/null || true; rm -rf "$TMP"' EXIT
  log "connecting to $TARGET"
  local remote_host remote_home
  # shellcheck disable=SC2016 # expands on the desktop
  { read -r remote_host; read -r remote_home; } < <("${SSH[@]}" -n "$TARGET" 'uname -n; echo "$HOME"') ||
    die "can't reach $TARGET. On the desktop: sudo systemctl start sshd"
  [[ $remote_host != "$HOST" ]] || die "$TARGET is this machine; run this on the laptop"
  [[ $remote_home == "$HOME" ]] || die "the desktop's home is $remote_home, not $HOME: the login names must match"

  local list
  for list in repos files; do
    "${SSH[@]}" -n "$TARGET" "cat ~/.config/work-laptop/$list" | sed -e 's/#.*//' -e '/^[[:space:]]*$/d' >"$TMP/$list" ||
      die "no ~/.config/work-laptop/$list on the desktop (see WORK-USER.md)"
  done
  { echo '/.claude/skills/synced'; "${SSH[@]}" -n "$TARGET" 'cat ~/.config/work-laptop/exclude 2>/dev/null || true'; } >"$TMP/exclude"
}

# Copy the home-relative paths listed on stdin. Extra arguments go to rsync.
pull() {
  local -a flags=(-a -r --update --backup "--backup-dir=$HOME/.local/state/work-laptop/replaced/$(date +%Y%m%d-%H%M%S)")
  if $DRY_RUN; then flags+=(--dry-run --itemize-changes); fi
  local status=0
  rsync "${flags[@]}" "$@" -e "${SSH[*]}" --files-from=- --exclude-from="$TMP/exclude" \
    "$TARGET:./" "$HOME/" || status=$?
  # 23: some listed files don't exist on the desktop (rsync has named them)
  (( status == 0 || status == 23 )) || die "rsync failed ($status)"
  (( status == 0 )) || warn "some files weren't copied (see above)"
}

pull_files() {
  log "copying Claude's setup and your files"
  # Before setup.sh, which puts a stock ~/.claude/settings.json where there is none.
  "${SSH[@]}" "$TARGET" 'bash -s' >"$TMP/claude" <<'REMOTE'
cd ~
for path in .claude/settings.json .claude/commands .claude/skills .agents/.skill-lock.json \
  .config/git/user.local .claude/projects/*/memory; do
  if [[ -e $path ]]; then printf '%s\n' "$path"; fi
done
REMOTE
  cat "$TMP/claude" "$TMP/files" | pull
}

setup_config() {
  local -a flag=()
  if $DRY_RUN; then flag=(--dry-run); fi
  "$DOTFILEDIR/setup.sh" "${flag[@]}"
  "$DOTFILEDIR/setup-hyprland-desktop.sh" "${flag[@]}"
  export PATH="$HOME/.local/bin:$HOME/.volta/bin:$PATH"

  local theme link="$HOME/.local/state/theme/current"
  # shellcheck disable=SC2016 # expands on the desktop
  theme=$("${SSH[@]}" -n "$TARGET" 'basename "$(readlink ~/.local/state/theme/current)"')
  if [[ -n $theme && $(basename "$(readlink "$link" || true)") != "$theme" ]]; then
    log "theme: $theme (may ask for your password, for the folder icons)"
    run "$DOTFILEDIR/bin/theme" "$theme"
  fi
}

github_ok() { # `ssh -T` exits 1 even when the login works, so read what it says
  local greeting
  greeting=$(ssh -n -o ConnectTimeout=10 -o StrictHostKeyChecking=accept-new -T git@github.com 2>&1 || true)
  [[ $greeting == *"successfully authenticated"* ]]
}

setup_github() {
  if [[ ! -e $HOME/.ssh/id_ed25519 ]]; then
    log "creating this machine's SSH key"
    run ssh-keygen -t ed25519 -C "$USER@$HOST" -f "$HOME/.ssh/id_ed25519"
  fi
  if ! gh auth status -h github.com >/dev/null 2>&1; then
    log "GitHub: log in with the work account, and say yes to uploading the SSH key"
    run gh auth login -h github.com -p ssh
  fi
  if [[ -z $(git -C "$HOME" config user.email || true) ]]; then
    log "git: no email is set for your commits"
    if $DRY_RUN; then
      printf '    would ask for a name and email, for ~/.config/git/user.local\n'
    else
      local name email file="$HOME/.config/git/user.local"
      read -rp "    name for commits: " name
      read -rp "    work email for commits: " email
      mkdir -p "${file%/*}"
      git config -f "$file" user.name "$name"
      git config -f "$file" user.email "$email"
    fi
  fi
  $DRY_RUN || github_ok || die "GitHub doesn't accept this machine's SSH key yet (ssh -T git@github.com). Fix that, then re-run."
}

clone_work_repos() {
  local -a entries
  mapfile -t entries <"$TMP/repos"
  local entry path url
  for entry in "${entries[@]}"; do
    read -r path url <<<"$entry"
    path=${path#\~/}
    printf '%s\n' "$path" >>"$TMP/repo-paths"
    [[ -e $HOME/$path ]] && continue
    log "cloning $url"
    run mkdir -p "$(dirname "$HOME/$path")"
    run git clone "$url" "$HOME/$path"
  done

  log "copying the repos' untracked Claude and Spec Kit files"
  local -a paths
  mapfile -t paths <"$TMP/repo-paths"
  "${SSH[@]}" "$TARGET" "bash -s -- $(printf '%q ' "${paths[@]}")" >"$TMP/repo-files" <<'REMOTE'
cd ~
for repo in "$@"; do
  git -C "$repo" ls-files -o -i --exclude-standard -- .claude .specify |
    grep -vE '^\.claude/worktrees/|\.bak$' | sed "s|^|$repo/|"
done
true
REMOTE
  pull <"$TMP/repo-files"
}

# The laptop travels: don't put secrets on a disk anyone can read without asking.
disk_encrypted() {
  local types
  types=$(lsblk -nso TYPE "$(findmnt -nvo SOURCE -T "$HOME")" 2>/dev/null || true)
  grep -qx crypt <<<"$types"
}

pull_secrets() {
  if ! disk_encrypted; then
    warn "this disk isn't encrypted: anyone who has the laptop can read the secrets on it"
    if ! $DRY_RUN; then
      local answer
      read -rp "    copy .env.local and the Postgres password anyway? [y/N] " answer
      [[ $answer == [yY]* ]] || { log "skipping the secrets"; return 0; }
    fi
  fi
  log "copying secrets"
  local -a paths
  mapfile -t paths <"$TMP/repo-paths"
  "${SSH[@]}" "$TARGET" "bash -s -- $(printf '%q ' "${paths[@]/%//.env.local}")" >"$TMP/secrets" <<'REMOTE'
cd ~
for path in .pgpass .pg_service.conf "$@"; do
  if [[ -f $path ]]; then printf '%s\n' "$path"; fi
done
REMOTE
  pull --chmod=F600 <"$TMP/secrets"
}

install_tools() {
  local tool have
  have=$(uv tool list 2>/dev/null || true)
  for tool in "${UV_TOOLS[@]}"; do
    grep -q "^$tool " <<<"$have" && continue
    log "uv tool install $tool"
    run uv tool install "$tool" || warn "uv tool install $tool failed; re-run later"
  done
}

install_claude_plugins() {
  local settings="$HOME/.claude/settings.json" plugins="$HOME/.claude/plugins"
  [[ -f $settings ]] || { $DRY_RUN || warn "no $settings; skipping Claude plugins"; return 0; }
  local name repo plugin
  local -a marketplaces wanted
  mapfile -t marketplaces < <(jq -r '.extraKnownMarketplaces // {} | to_entries[] | "\(.key) \(.value.source.repo)"' "$settings")
  mapfile -t wanted < <(jq -r '.enabledPlugins // {} | to_entries[] | select(.value) | .key' "$settings")
  for name in "${marketplaces[@]}"; do
    read -r name repo <<<"$name"
    jq -e --arg n "$name" 'has($n)' "$plugins/known_marketplaces.json" >/dev/null 2>&1 && continue
    run claude plugin marketplace add "$repo" || warn "couldn't add the $name marketplace"
  done
  for plugin in "${wanted[@]}"; do
    jq -e --arg p "$plugin" '.plugins | has($p)' "$plugins/installed_plugins.json" >/dev/null 2>&1 && continue
    log "Claude plugin: $plugin"
    run claude plugin install "$plugin" || warn "couldn't install $plugin; try /plugin in Claude Code"
  done
}

setup_work_login() {
  connect
  pull_files
  setup_config
  setup_github
  clone_work_repos
  pull_secrets
  install_tools
  install_claude_plugins
  log "done. Turn sshd off on the desktop: sudo systemctl stop sshd"
  log "then log in to the Hyprland session in GDM, and finish the logins in WORK-USER.md (steps 4 and 5)"
}

main() {
  [[ $EUID -ne 0 ]] || die "run as your user, not root (sudo is used where needed)"
  if $DRY_RUN; then log "dry run: nothing will be changed"; fi
  if [[ $USER == "$PERSONAL_USER" ]]; then
    create_work_login
  else
    setup_work_login
  fi
}

main
