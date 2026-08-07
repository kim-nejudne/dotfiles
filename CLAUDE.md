# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## What this is

Personal dotfiles for an Arch Linux + i3 (X11) desktop. Everything is configuration — there is no application, build step, or test suite. Changes take effect by being symlinked into place, so editing a file here changes the live config directly (see Deployment).

Target environment: Arch Linux, i3 window manager, Alacritty terminal, zsh (oh-my-zsh), Neovim. Package managers are `pacman` and `yay` (AUR). NVIDIA GPU, dual monitor.

## Deployment (how config reaches the system)

Two scripts, run from the repo root:

- **`create-dotfiles-symlinks.sh`** — the normal deploy. Symlinks `$HOME`-level dotfiles (`.vimrc`, `.zshrc`, `.vsnip`, `.tmux.conf`) into `$HOME`, and app configs (`picom.conf`, `alacritty`, `i3`, `i3blocks`, `dunst`, `nvim`, `rofi`) into `$HOME/.config/`. **It `rm -rf`s any existing target first** — running it clobbers whatever is currently at those paths. To add a new dotfile to the deploy, append its name to the `HOMEDOTS` or `CONFIGDOTS` array. Reads `$DOTFILEDIR` (defaults to `~/Documents/dotfiles`).
- **`setup.sh`** — one-time bootstrap of a fresh machine: installs git/yay, generates an SSH key, `yay -S`s the full package set, installs oh-my-zsh + plugins + Volta + node globals, clones sibling repos. `README.md` is the manual version of the same steps, with the exact package lists and mouse (`libinput`) config.

Because configs are symlinked, most edits are live immediately. Exceptions that need a reload: i3 (`$mod+Shift+r` restart), zsh (`source ~/.zshrc`), and anything read only at process start.

## Verifying changes

There is no test suite, but most configs have a syntax check. Run these after editing — a broken i3 config in particular can leave the session unusable:

- `i3 -C -c i3/config` — validate the i3 config without applying it. Exit 0 and no output means clean.
- `shellcheck create-dotfiles-symlinks.sh setup.sh i3blocks/scripts/* i3/scripts/*` — the shell scripts (`shellcheck` is installed).
- `zsh -n .zshrc` — parse-check zsh without sourcing it.
- Individual i3blocks blocks are just executables: run `i3blocks/scripts/<name>` directly to see what the bar will render.
- For anything under `nvim/`, use the checks in `nvim/CLAUDE.md` (`stylua --check .`, `nvim --headless "+Lazy! sync" +qa`).

## Layout

Each top-level directory maps to one tool's config; the name matches its `~/.config/<name>` (or `~/.<name>`) destination. Notable ones:

- **`nvim/`** — a full Neovim config (kickstart.nvim fork) that is its own subtree with **its own `nvim/CLAUDE.md`**. Read that before touching anything under `nvim/`. It has real tooling (`stylua`, `:Lazy`, a committed `lazy-lock.json`).
- **`i3/config`** — window manager. `$mod` is Mod4 (Super). Color scheme is Tokyo Night, defined as `set $var` at the top. The i3-config-wizard header says "auto-generated / will not be overwritten" — ignore it, this file is hand-edited. `i3/scripts/` holds helper scripts invoked by keybindings (currently `volume-osd`); it needs no entry in `create-dotfiles-symlinks.sh` because `i3/` is symlinked wholesale.
- **`i3blocks/`** — status bar. `config` defines blocks; `scripts/` holds the per-block commands (block command defaults to `scripts/$BLOCK_NAME`). Network block is hardcoded to interface `enp42s0`.
- **`alacritty/`** — terminal. `alacritty/themes/` is a **git submodule** (upstream themes, tracked here only as a gitlink). Don't edit or commit inside it; changing the theme means pointing `alacritty.toml`'s import at a different file under `themes/`.
- **`rofi/`, `dunst/`, `picom.conf`, `feh/`, `autokey/`** — launcher, notifications, compositor, image viewer, text expansion. `autokey/data/` holds user phrases/scripts.
- **`.vsnip/`** — vim-vsnip snippets (`javascript.json`, `typescript.json`, `markdown.json`).
- **`.vimrc`** — a standalone ~360-line Vim config, **unrelated to `nvim/`**. It's still deployed to `$HOME`, but Neovim reads `nvim/`, not this. Editing one does not affect the other.
- Loose files at the root: `99-libinput-custom-config.conf` is copied by `setup.sh` to `/etc/X11/xorg.conf.d/` (mouse accel; not symlinked, so edits here need a re-copy + X restart). `groupThing.sh` is an unused one-off.

## Conventions

- **Theme is Tokyo Night** across i3, i3blocks, and rofi. When adding UI color, reuse the existing palette (`#7aa2f7` blue, `#9ece6a` green, `#f7768e`/`#ff899d` red, `#e0af68` yellow, `#bb9af7` purple, `#1f2335` bg, `#c0caf5` fg) rather than introducing new colors.
- **Icons** in i3blocks/i3 are Nerd Font glyphs — they require a Nerd Font (Fira Code / JetBrains Mono Nerd) and will render as tofu without one.
- Commits: short, lowercase, often scoped (`i3: ...`, `nvim: ...`). Some messages are in Cebuano — not meaningful English, don't pattern-match on them.

## Gotchas

- **Committed plaintext credentials.** This is a public-ish dotfiles repo. Two places currently hold real secrets:
  - `.zshrc:128` — a real-looking `GEMINI_API_KEY`. (The two `SUPABASE_ACCESS_TOKEN` lines at the end are the placeholder `sbp_xxx`, and are also duplicated — harmless, but the dupe is probably unintended.)
  - `autokey/data/expansions/` — `rootpassword.txt` and `***REMOVED***-password.txt` are **plaintext passwords in git history**, matching autokey abbreviations. Easy to miss because they look like ordinary phrase files.

  Flag these rather than adding more; never commit new keys or passwords here. Note that scrubbing any of them means rewriting history, not just deleting the line.
- `.zshrc` aliases assume sibling repos exist under `~/Documents/` (`***REMOVED***`, `***REMOVED***`, `***REMOVED***`, etc.). They're personal shortcuts, not part of this repo.
- `.gitignore` excludes `nvim/plugin/*` (generated plugin output).
- **`setup.sh` is broken at line 26**: it calls `input -p "..."` where it means `read -p`. `input` is not a command, so the "add your SSH key to GitHub" pause fails and the script barrels on to `yay -S` before the key is registered. Fix it before recommending anyone run `setup.sh` end-to-end.
- `setup.sh` and `README.md` install overlapping but **non-identical** package sets (setup.sh adds volta/chrome/flameshot/tmux/fonts; README adds ksnip/pcmanfm/fd/cargo). Neither is the canonical list — check both when adding a dependency.
- `alacritty/alacritty.toml.a9e8e17c.bak` and `autokey/autokey.json~` are stray committed backups, not live config.
