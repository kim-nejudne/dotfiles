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

## Layout

Each top-level directory maps to one tool's config; the name matches its `~/.config/<name>` (or `~/.<name>`) destination. Notable ones:

- **`nvim/`** — a full Neovim config (kickstart.nvim fork) that is its own subtree with **its own `nvim/CLAUDE.md`**. Read that before touching anything under `nvim/`. It has real tooling (`stylua`, `:Lazy`, a committed `lazy-lock.json`).
- **`i3/config`** — window manager. `$mod` is Mod4 (Super). Color scheme is Tokyo Night, defined as `set $var` at the top. The i3-config-wizard header says "auto-generated / will not be overwritten" — ignore it, this file is hand-edited.
- **`i3blocks/`** — status bar. `config` defines blocks; `scripts/` holds the per-block commands (block command defaults to `scripts/$BLOCK_NAME`). Network block is hardcoded to interface `enp42s0`.
- **`alacritty/`** — terminal. `alacritty/themes/` is a **separate nested git repo** (upstream themes), not part of this repo's history; don't try to commit inside it.
- **`rofi/`, `dunst/`, `picom.conf`, `feh/`, `autokey/`** — launcher, notifications, compositor, image viewer, text expansion. `autokey/data/` holds user phrases/scripts.
- **`.vsnip/`** — vim-vsnip snippets (`javascript.json`, `typescript.json`, `markdown.json`).

## Conventions

- **Theme is Tokyo Night** across i3, i3blocks, and rofi. When adding UI color, reuse the existing palette (`#7aa2f7` blue, `#9ece6a` green, `#f7768e`/`#ff899d` red, `#e0af68` yellow, `#bb9af7` purple, `#1f2335` bg, `#c0caf5` fg) rather than introducing new colors.
- **Icons** in i3blocks/i3 are Nerd Font glyphs — they require a Nerd Font (Fira Code / JetBrains Mono Nerd) and will render as tofu without one.
- Commits: short, lowercase, often scoped (`i3: ...`, `nvim: ...`). Some messages are in Cebuano — not meaningful English, don't pattern-match on them.

## Gotchas

- **`.zshrc` currently has committed secrets** (a real-looking `GEMINI_API_KEY`, `SUPABASE_ACCESS_TOKEN` lines). This is a public-ish dotfiles repo — flag/scrub secrets rather than adding more; never commit new API keys here.
- `.zshrc` aliases assume sibling repos exist under `~/Documents/` (`***REMOVED***`, `***REMOVED***`, `***REMOVED***`, etc.). They're personal shortcuts, not part of this repo.
- `.gitignore` excludes `nvim/plugin/*` (generated plugin output).
