#!/bin/bash
# setup-obs-worklog.sh — set up OBS to record the work day for the user who runs
# it, with the audio safeguards. Safe to re-run: every step checks the current
# state first and only changes what differs. Run it as each user that records.
#
#   ./setup-obs-worklog.sh             apply
#   ./setup-obs-worklog.sh --dry-run   print what would change, change nothing
#
# What it does:
#   1. ~/Videos/worklog for the recordings
#   2. the OBS profile and scene collection "worklog" from obs-studio/, if OBS
#      doesn't have them yet: screen capture, hourly files, NVENC HEVC. An
#      existing collection is only changed to put both audio sources on the
#      "default" device (copy kept at worklog.json.pre-dotfiles).
#   3. OBS's WebSocket server on, with a password of the user's own (never
#      shared between users) on port 4455 + (uid - 1000), so two users' OBS
#      don't fight over one port
#   4. OBS set to open on that profile and scene collection, with its
#      first-run wizard skipped (~/.config/obs-studio/user.ini)
#   5. bin/obs-audio-watchdog, obs-audio-watchdog.service and the
#      worklog-cleanup timer (deletes recordings older than 14 days), linked
#      into ~/.local/bin and ~/.config/systemd/user, then enabled
# None of it needs a graphical session, only a systemd user manager: a TTY
# login, or `sudo machinectl shell <user>@` from any terminal (su and sudo -iu
# don't start one). OBS itself still runs in the user's desktop session, which
# is where the screen-capture prompt and the test happen.
#
# Why "default" devices and the watchdog: on 2026-12-14 the USB mic dropped off
# the bus before a recording started, OBS kept both audio sources (pinned to
# that device) on the dead streams, and 9 hours were recorded silent.

set -euo pipefail

DOTFILEDIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
SRC="$DOTFILEDIR/obs-studio"
OBS="$HOME/.config/obs-studio"
WS_CONFIG="$OBS/plugin_config/obs-websocket/config.json"
WS_PORT=$((4455 + UID - 1000))

DRY_RUN=false
case "${1-}" in
  "") ;;
  --dry-run) DRY_RUN=true ;;
  *) echo "usage: ${0##*/} [--dry-run]" >&2; exit 2 ;;
esac

# The same helpers as setup.sh.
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
  [[ $EUID -ne 0 ]] || die "run as the user that records, not root"
  local tool
  for tool in obs uv jq pactl notify-send; do
    command -v "$tool" >/dev/null || die "$tool is missing (obs-studio is in packages/kim-desktop.txt)"
  done
  systemctl --user show-environment >/dev/null 2>&1 ||
    die "no systemd user manager for $USER (su and sudo -iu don't start one): run sudo machinectl shell $USER@ and try again there"
  # OBS writes its config back on exit, over anything changed while it runs.
  ! pgrep -u "$UID" -x obs >/dev/null || die "close OBS first: it would overwrite these settings when it exits"
  $DRY_RUN && log "dry run: nothing will be changed"
  return 0
}

recordings_dir() {
  [[ -d $HOME/Videos/worklog ]] && return
  log "creating ~/Videos/worklog"
  run mkdir -p "$HOME/Videos/worklog"
}

profile() {
  local dir="$OBS/basic/profiles/worklog"
  if [[ -e $dir/basic.ini ]]; then
    log "OBS profile worklog exists: kept as it is"
    return
  fi
  log "installing OBS profile worklog"
  run mkdir -p "$dir"
  if ! $DRY_RUN; then
    sed "s|@HOME@|$HOME|g" "$SRC/profile-worklog/basic.ini" > "$dir/basic.ini"
  fi
  run cp "$SRC/profile-worklog/recordEncoder.json" "$dir/"
}

scene_collection() {
  local file="$OBS/basic/scenes/worklog.json"
  if [[ ! -e $file ]]; then
    log "installing OBS scene collection worklog"
    run mkdir -p "$OBS/basic/scenes"
    run cp "$SRC/scenes/worklog.json" "$file"
    return
  fi
  local filter='.DesktopAudioDevice1.settings.device_id = "default" | .AuxAudioDevice1.settings.device_id = "default"'
  if [[ $(jq -c "$filter" "$file") == "$(jq -c . "$file")" ]]; then
    return
  fi
  log "scene collection worklog: both audio sources to the default device (copy at worklog.json.pre-dotfiles)"
  run cp "$file" "$file.pre-dotfiles"
  if ! $DRY_RUN; then
    jq "$filter" "$file.pre-dotfiles" > "$file"
  fi
}

websocket() {
  local current='{}' wanted password
  [[ -e $WS_CONFIG ]] && current=$(jq -c . "$WS_CONFIG")
  password=$(jq -r '.server_password // ""' <<<"$current")
  [[ -n $password ]] || password=$(head -c 24 /dev/urandom | base64 | tr -d '/+=')
  wanted=$(jq -c --arg pw "$password" --argjson port "$WS_PORT" \
    '. + {server_enabled: true, auth_required: true, first_load: false, alerts_enabled: (.alerts_enabled // false), server_port: $port, server_password: $pw}' \
    <<<"$current")
  [[ $wanted == "$current" ]] && return
  log "OBS WebSocket server: on, port $WS_PORT, password set (in $WS_CONFIG)"
  if ! $DRY_RUN; then
    mkdir -p "${WS_CONFIG%/*}"
    (umask 077 && jq . <<<"$wanted" > "$WS_CONFIG.tmp")
    mv "$WS_CONFIG.tmp" "$WS_CONFIG"
  fi
}

# Open OBS on the worklog profile and scene collection, without the first-run
# wizard. OBS keeps both in user.ini, written as key=value without spaces.
select_worklog() {
  local changes
  changes=$(python3 -I - "$OBS/user.ini" "$DRY_RUN" <<'EOF'
import configparser, sys
from pathlib import Path
path, dry = Path(sys.argv[1]), sys.argv[2] == "true"
ini = configparser.ConfigParser(interpolation=None, delimiters=("=",), strict=False)
ini.optionxform = str  # OBS keys are case-sensitive
ini.read(path)
wanted = {
    "General": {"FirstRun": "true"},  # true = the first run is done
    "Basic": {"Profile": "worklog", "ProfileDir": "worklog",
              "SceneCollection": "worklog", "SceneCollectionFile": "worklog.json"},
}
changed = []
for section, keys in wanted.items():
    if not ini.has_section(section):
        ini.add_section(section)
    for key, value in keys.items():
        if ini[section].get(key) != value:
            ini[section][key] = value
            changed.append(f"{key}={value}")
if changed and not dry:
    path.parent.mkdir(parents=True, exist_ok=True)
    with path.open("w") as f:
        ini.write(f, space_around_delimiters=False)
print(" ".join(changed))
EOF
  )
  [[ -z $changes ]] || log "OBS opens on the worklog profile and scene collection (user.ini: $changes)"
}

LINKED=false
# Link $1 (in the repo) to $2. An identical real file is replaced; a different
# one is moved aside to <target>.pre-dotfiles, as create-dotfiles-symlinks.sh does.
link() {
  local src=$1 dst=$2
  [[ -L $dst && $(readlink "$dst") == "$src" ]] && return
  log "linking $dst"
  run mkdir -p "${dst%/*}"
  if [[ -e $dst || -L $dst ]]; then
    if [[ ! -L $dst ]] && cmp -s "$src" "$dst"; then
      run rm "$dst"
    else
      run mv "$dst" "$dst.pre-dotfiles"
    fi
  fi
  run ln -s "$src" "$dst"
  LINKED=true
}

units() {
  local unit
  link "$DOTFILEDIR/bin/obs-audio-watchdog" "$HOME/.local/bin/obs-audio-watchdog"
  for unit in obs-audio-watchdog.service worklog-cleanup.service worklog-cleanup.timer; do
    link "$SRC/systemd/$unit" "$HOME/.config/systemd/user/$unit"
  done
  $LINKED && run systemctl --user daemon-reload
  for unit in obs-audio-watchdog.service worklog-cleanup.timer; do
    if ! systemctl --user -q is-enabled "$unit" 2>/dev/null || ! systemctl --user -q is-active "$unit"; then
      log "enabling $unit"
      run systemctl --user enable --now "$unit"
    fi
  done
  if $LINKED && systemctl --user -q is-active obs-audio-watchdog.service; then
    run systemctl --user restart obs-audio-watchdog.service
  fi
}

preflight
recordings_dir
profile
scene_collection
websocket
select_worklog
units
$DRY_RUN || "$HOME/.local/bin/obs-audio-watchdog" --selftest
log "done. Next time OBS opens in this user's desktop session, it is on the worklog profile: allow the screen capture, then test (start a recording, unplug and replug the mic, mute it for 30 s)."
