# Kim's setup

Arch Linux + i3 (X11) on two machines, **kim-desktop** and **kim-laptop**, kept identical from this repo.

| What | Where in the repo | How it gets onto a machine |
| --- | --- | --- |
| Packages (repo + AUR) | `packages/common.txt` + `packages/<host>.txt` | `./setup.sh` |
| Node toolchain (Volta) | `packages/volta.txt` | `./setup.sh` |
| `/etc` files | `system/common/`, `system/<host>/` | `./setup.sh` (copied with sudo) |
| Services, groups, shell | lists at the top of `setup.sh` | `./setup.sh` |
| Config files | everything else | `./create-dotfiles-symlinks.sh` (symlinks, so edits are live) |
| Personal repos | `repos.txt` | `./setup.sh` |
| Secrets, logins | **never in git**: your password manager | by hand, once per machine |

`<host>` is `uname -n`. Differences between the machines live in `packages/<host>.txt`, `system/<host>/`, `i3/hosts/<host>.conf` and (optionally) `x11/<host>.Xresources`.

## Setting up a new machine

### 1. Install Arch with `archinstall`

- **Disk**: btrfs with the default subvolumes and zstd compression. On the laptop, turn on **disk encryption (LUKS)**, since it leaves the house with client code and credentials on it.
- **Bootloader**: systemd-boot. **Swap**: zram.
- **Hostname**: `kim-laptop` (it must match `packages/<host>.txt`).
- **User** `kim` with sudo. Pick a **new** root password.
- **Profile**: Minimal (`setup.sh` installs X, GDM and i3 from the package lists).
- **Network**: NetworkManager. **Audio**: pipewire.
- **Timezone** Asia/Manila, **locale** en_US.UTF-8.
- **Additional packages**: `git openssh github-cli`

### 2. First boot (TTY)

```sh
nmtui                                  # join Wi-Fi
ssh-keygen -t ed25519                  # a NEW key for this machine; never copy another machine's key
gh auth login                          # choose SSH; it uploads the key to GitHub
git clone git@github.com:kim-nejudne/dotfiles.git ~/Documents/dotfiles
cd ~/Documents/dotfiles
./setup.sh --dry-run                   # optional: see what it's going to do
./setup.sh
reboot
```

In GDM, click the gear and pick **i3** once; GDM remembers it.

`setup.sh` also does Neovim's first launch for you, headlessly. It installs the plugins at the versions pinned in `nvim/lazy-lock.json`, compiles the treesitter parsers and installs the Mason LSP servers and formatters, so the first `nvim` opens ready to use. That step takes a few minutes.

`setup.sh` is safe to re-run at any point: it only changes what differs from the repo. If GitHub SSH isn't working yet, it skips the private repo clones and says so; re-run it once the key works.

### 3. By hand, once per machine

These are deliberately not automated: they're credentials or per-device.

- Sign in to Chrome/Brave/Firefox (sync brings bookmarks and extensions), Slack, Zoom.
- `claude` and log in. Reinstall skills: `~/.claude/skills` entries point into `~/.agents/skills`, which isn't in this repo. Kim's own skills come from `~/Documents/claude-skills` (cloned and linked by `setup.sh`).
- Secrets: `install -Dm600 secrets.zsh.example ~/.config/zsh/secrets.zsh`, then fill in the values from your password manager.
- Printer: add it once in CUPS (http://localhost:631).
- VPN: generate **new** Surfshark WireGuard configs for this device into `/etc/wireguard/`. Don't copy another machine's private keys.
- Optional CLIs that come from vendor installers: Antigravity (`agy`), GitHub Copilot CLI.
- **Client engagement repos**: clone each one by hand, with that engagement's own credentials (its own SSH key, account and remote). They're kept out of `repos.txt` on purpose, and never share a key or account between engagements.

### 4. Laptop tuning after the first login

- **Monitors**: set each layout up once with `arandr`, then save it with `autorandr --save mobile` (panel only) or `autorandr --save docked`. i3 applies the matching profile at login.
- **HiDPI**: if text is too small, create `x11/kim-laptop.Xresources` with e.g. `Xft.dpi: 144`, then log out and back in. Only put keys there that `x11/.Xresources` doesn't set: GDM loads that file last, so its values win.
- **Touchpad**: `system/kim-laptop/etc/X11/xorg.conf.d/30-touchpad.conf` (tap to click, disable while typing). Re-run `./setup.sh` after editing it, then log out and back in.

## Work user

A second login for work, sharing this repo from `/opt/dotfiles` (only `kim` commits): run
`./setup-work-user.sh <user>`, then follow [WORK-USER.md](WORK-USER.md). To give the laptop the same
work login as the desktop, use `./setup-work-laptop.sh` ([steps](WORK-USER.md#the-laptop)).

## Hyprland (kim-desktop)

The desktop can also run Hyprland, with the same keys as i3 and more polish: blur, animations, rounded windows and gradient borders. i3 stays installed; GDM's gear icon switches between them.

```sh
./setup-hyprland-desktop.sh --dry-run   # optional: see what it's going to do
./setup-hyprland-desktop.sh             # packages, links, cursor settings, config check
```

Then log out and pick **Hyprland** in GDM. Don't pick "Hyprland (uwsm-managed)": uwsm isn't installed.

What's different from i3:
- **Bar and notifications:** Waybar replaces i3blocks, and SwayNC replaces dunst. `$mod+Shift+grave` opens the notification panel.
- **Volume:** swayosd shows the volume popup.
- **Screenshots:** `$mod+p` goes through satty, which works like flameshot.
- **Wallpaper:** a new photo every day, like Windows: one of Windows Spotlight's lock-screen photos, with a notification naming the place. `$mod+Shift+w` (waypaper) picks one by hand, and that stays until the next day's photo. `~/.config/hypr/scripts/daily-wallpaper` checks right away.
- **New keys:** `$mod+Escape` locks, `$mod+Shift+e` is the power menu, `$mod+Ctrl+v` is clipboard history, `$mod+Ctrl+p` is the colour picker.
- **Tabs:** `$mod+w` makes a tab group, and `$mod+e` turns it back into split windows.
- **Splits:** `$mod+v` / `$mod+n` choose where the *next* window opens.
- **Mouse:** "Mouse" in `$mod+d` sets the pointer speed, the same tool and settings as on i3.
- **Theme:** `$mod+Shift+t` opens Theme settings: switch themes (number keys preview one), edit colours, borders, blur, animations, fonts, the cursor and the wallpaper live, or make a new theme from the wallpaper's colours. Each theme is one `themes/<name>/theme.toml`; `theme NAME` switches from a terminal.

To set Hyprland up on another machine, add a `hypr/hosts/<host>.lua` (monitors, input devices) like the desktop's, then run `./setup-hyprland-desktop.sh` there.

## Keeping the machines in sync

- **Config**: commit and push on one machine, `git pull` on the other. Symlinked files are live right away; reload i3 with `$mod+Shift+r`, or open a new shell for zsh.
- **Packages**: install things as usual with `yay`. Every now and then run `pkg-drift`: it lists packages installed but not in any list (add them to `packages/common.txt` or `packages/<host>.txt`, or uninstall them) and packages listed but not installed. Commit, and the other machine picks them up with `./setup.sh`.
- **Links**: some apps save by replacing a file (nwg-look, `xdg-mime`, flameshot), which turns the symlink back into a plain file. `./create-dotfiles-symlinks.sh --check` reports that; copy the new file into the repo, then run `./create-dotfiles-symlinks.sh` to link it again.
- **New config file**: put it in the repo and add a `"repo path|target"` line to `LINKS` in `create-dotfiles-symlinks.sh`. Anything a target path replaces is moved aside to `<target>.pre-dotfiles`, never deleted.
