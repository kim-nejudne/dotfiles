# Work user

A second login for work next to `kim`, on the same machine. It has its own Google,
GitHub, Vercel, Supabase, Anthropic and password-manager logins, its own browser profile,
SSH key, Docker daemon and secrets. The only thing it shares with `kim` is this repo, at
`/opt/dotfiles`. Both users edit it live, but **only `kim` commits and pushes**, because the
work user has no personal GitHub credentials.

This file is in a personal repo: keep the employer's name, emails and anything else from work
out of it. Those go in the work user's own untracked files (`~/.config/git/user.local`,
`~/.config/zsh/secrets.zsh`, `~/.claude/engagements.md`).

`<user>` below is the work login name.

## 1. As kim

```sh
cd ~/Documents/dotfiles
./setup.sh                        # installs 1password, 1password-cli, docker-rootless-extras, supabase-bin
                                  # (yay asks to import 1Password's signing key: answer yes)
./setup-work-user.sh --dry-run <user>
./setup-work-user.sh <user>       # moves the repo to /opt/dotfiles, creates <user>, asks for its password
```

Then log out and in again, so `kim` picks up the `dotfiles` group. Terminals and editors that
were open in `~/Documents/dotfiles` are now in `~/Documents/dotfiles.pre-opt`, the old
copy: `cd` out and back in again.

Once everything below works, delete the old copy: `rm -rf ~/Documents/dotfiles.pre-opt`.

## 2. First login as the work user

The new user has no desktop config yet, so do the first run from a text console: press
`Ctrl+Alt+F3`, log in as `<user>`, then:

```sh
cd ~/Documents/dotfiles
./setup.sh                        # system steps are already done; this links the config and
                                  # installs oh-my-zsh, Volta's list, claude, bun, Neovim plugins
./setup-hyprland-desktop.sh       # copies waypaper's config.ini (setup.sh doesn't) and checks the Hyprland config
```

As any user other than `kim`, `setup.sh` skips the `docker` and `libvirt` groups, `repos.txt`
and the Claude skills repo. Then `exit`, go back to a GDM login screen (`Ctrl+Alt+F1`, or the command in step 7 from
`kim`'s session), pick `<user>` and the
**Hyprland** session (gear icon), and log in.

## 3. Git and GitHub (work account)

```sh
ssh-keygen -t ed25519 -C "<work email>"
gh auth login                     # GitHub.com, SSH, upload ~/.ssh/id_ed25519.pub, log in in the browser as the work account
gh auth refresh -h github.com -s admin:ssh_signing_key
gh ssh-key add ~/.ssh/id_ed25519.pub --type signing --title "$(uname -n) signing"

mkdir -p ~/.config/git
cat > ~/.config/git/user.local <<'EOF'
[user]
	name = <user>
	email = <work email>
	signingkey = ~/.ssh/id_ed25519.pub
[gpg]
	format = ssh
[commit]
	gpgsign = true
[tag]
	gpgsign = true
EOF
```

The shared `.gitconfig` sets `user.name = kim-nejudne`, but it includes `user.local` after
that, so these values win. Check with `git config user.name` and `ssh -T git@github.com`
(it should greet the work account).

## 4. Browser and password manager

- Chrome: sign in with the work Google account (sync on).
- 1Password desktop app: sign in. Settings → Developer → **Integrate with 1Password CLI**,
  then `op whoami` in a terminal. Settings → Browser: allow the Chrome extension.
- Chrome extensions: 1Password and **Claude** (sign in with the work Anthropic account).

## 5. CLIs and Claude Code

```sh
install -Dm600 ~/Documents/dotfiles/secrets.zsh.example ~/.config/zsh/secrets.zsh
# fill in only what work needs, from 1Password. Leave BOOTSTRAP_* empty: that's kim's droplet.

claude                            # /login with the work Anthropic account; /chrome to connect the extension
vercel login
supabase login
```

`setup.sh` copied `claude/settings.json` (hooks, plugin marketplaces, enabled plugins) to
`~/.claude/settings.json`. If `/plugin` doesn't list caveman and ponytail as installed, run
`claude plugin install caveman@caveman` and `claude plugin install ponytail@ponytail`.

The shared `CLAUDE.md` imports `~/.claude/engagements.md`. Write the work user's own:

```sh
cat > ~/.claude/engagements.md <<'EOF'
# Engagements (details)

This Linux user is for work at <employer> only (Google account <work email>).
Every account, key and deploy target in this user belongs to <employer>.
Personal projects, the droplet and anything under /home/kim are out of scope here.
EOF
```

## 6. Rootless Docker

```sh
systemctl --user enable --now docker.socket
docker context create rootless --docker "host=unix://$XDG_RUNTIME_DIR/docker.sock"
docker context use rootless
docker run --rm hello-world
```

Images, containers and volumes are separate from `kim`'s (system) Docker. Ports are not:
two containers or dev servers can't both listen on `localhost:3000`, whichever user runs them.
Rootless Docker also can't publish ports below 1024.

## 6b. Recording the work day (OBS)

No desktop session needed, only a systemd user manager. A TTY login has one; a terminal
reached with `su` or `sudo -iu` doesn't, so from there run `sudo machinectl shell <user>@`
first. With OBS closed:

```sh
~/Documents/dotfiles/setup-obs-worklog.sh
```

It sets up the `worklog` profile and scene collection and selects them, turns on the
WebSocket server, and enables the audio watchdog and the cleanup timer. The next time OBS
opens in the desktop session, allow the screen capture and test it: start a recording,
unplug and replug the mic (an "Audio device changed" notification), mute it for 30 s (a
"recording without mic audio" alert), stop, and check the file has sound. Record in the
session the meeting is in: the session in the background gets neither the screen nor the
audio (see 7).

## 7. Switching between users

Both sessions stay running. To get to the other one:

- Lock first (`Super+Escape`).
- Open a new GDM login screen and log in as the other user. GDM switches to that user's running session:

  ```sh
  gdbus call --system --dest org.gnome.DisplayManager \
    --object-path /org/gnome/DisplayManager/LocalDisplayFactory \
    --method org.gnome.DisplayManager.LocalDisplayFactory.CreateTransientDisplay
  ```

- Or switch virtual terminals with `Ctrl+Alt+F1`…`F6` (`loginctl list-sessions` shows which TTY each session is on).

Audio and input go to the session in front. The other one keeps running in the background.

## 8. Check

As the work user:

```sh
id                                # wheel and dotfiles, but not docker or libvirt
ls /home/kim                      # Permission denied
git -C ~/Documents/dotfiles status
touch ~/Documents/dotfiles/.write-test && rm ~/Documents/dotfiles/.write-test
./create-dotfiles-symlinks.sh --check   # no output
```

Both users have sudo, so either one can still read the other's files. This setup separates
logins, not people.
