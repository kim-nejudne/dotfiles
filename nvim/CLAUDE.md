# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## What this is

A personal Neovim configuration, derived from [kickstart.nvim](https://github.com/nvim-lua/kickstart.nvim) but refactored from the original single-file layout into modules under `lua/`. It lives in a larger dotfiles repo (`git@github.com:kim-nejudne/dotfiles.git`); this directory is the `nvim/` subtree.

`~/.config/nvim` is a symlink to this directory. Editing files here changes the live Neovim config immediately — there is no build/install step.

## Verifying changes

There is no test suite. To check that a change is valid:

- `nvim --headless "+Lazy! sync" +qa` — headless plugin sync; surfaces Lua load errors.
- Inside Neovim: `:Lazy` (plugin status), `:Mason` (LSP/tool installs), `:checkhealth` (and `:checkhealth kickstart` — see `lua/kickstart/health.lua`).
- `stylua --check .` — Lua formatting check. Config in `.stylua.toml` (2-space indent, single quotes, `call_parentheses = "None"`, 160 col). The GitHub Action `.github/workflows/stylua.yml` is gated by `if: github.repository == 'nvim-lua/kickstart.nvim'`, so it never runs on this fork — formatting is enforced locally only, plus on-save via conform.

## Architecture

**Load order** (`init.lua`): sets `<Space>` as leader, then requires in sequence: `options` → `keymaps` → `autocmds` → `lazy_setup` → `snippets`. Order matters — `lazy_setup` must run after the basics so plugin specs can assume options/keymaps exist.

**Plugin system** (`lua/lazy_setup.lua`): uses lazy.nvim. It does `{ import = 'custom.plugins' }` — every `*.lua` file in `lua/custom/plugins/` is auto-loaded and must `return` a lazy.nvim spec table. **To add a plugin, drop a new file in that directory; to disable one, delete its file or set `enabled = false`.** On top of the auto-import, six modules are required explicitly: `kickstart.plugins.{debug,indent_line,lint,autopairs,neo-tree,gitsigns}`.

**Two layers of plugin config:** `lua/custom/plugins/` is the user's own specs (the ones that matter for changes here). `lua/kickstart/plugins/` is upstream kickstart code, mostly left as-is.

**LSP** (`custom/plugins/nvim_lspconfig.lua`): mason + mason-lspconfig + mason-tool-installer auto-install everything. Add a server by adding an entry to the `servers` table; its key is auto-added to `ensure_installed`.
  - **Don't also list that server's Mason package name** in the extra-tools list (e.g. `lua-language-server` next to `lua_ls`), and don't list anything another plugin installs (`delve` belongs to mason-nvim-dap).
  - mason-tool-installer never marks an entry done if its package is already installing, so a duplicate makes `:MasonToolsInstallSync` hang forever on a fresh install. That's the command setup.sh uses. Buffer-local LSP keymaps (`gd`, `gr`, `gI`, `<leader>rn`, `<leader>ca`, etc.) are set in the `LspAttach` autocmd and route through Telescope, not raw `vim.lsp`. Active servers: `lua_ls`, `ts_ls`, `emmet_language_server`, `bashls`, `gopls`.

**Completion** (`custom/plugins/nvim_cmp.lua`): nvim-cmp + LuaSnip. Copilot is wired in as a cmp source and via `<C-e>` (accept Copilot suggestion → else expand/jump snippet → else confirm completion). Copilot-related keymaps live under `<leader>c*` in `keymaps.lua`; note these plugin specs are toggled in/out, so a referenced `Copilot*` command may not exist if the spec is currently removed.

**Snippets** (`lua/snippets.lua`): hand-written LuaSnip snippets registered with `ls.add_snippets` per filetype (not friendly-snippets). This is a standalone require, not a plugin spec.

**Project-local config:** `options.lua` sets `vim.o.exrc = true`, enabling Neovim's native per-directory `.nvim.lua`/`.exrc`, which is loaded behind a trust prompt.

**Buffers/UI:** barbar.nvim is the active bufferline (`<Tab>`/`<S-Tab>` cycle, extensive `<leader>b*` mappings in `keymaps.lua`). Colorscheme is tokyonight (alternatives commented in `colorscheme.lua`). Git via Neogit (`<leader>gs`) and gitsigns; vim-fugitive `Git blame` on `<leader>gb`.

## Notes

- `TEST.md` in the repo root is unrelated scratch content (a Next.js/Prisma walkthrough), not part of this config — ignore it.
- The `lazy-lock.json` is committed; changing it (via `:Lazy update`) is a real config change to commit, not noise.
- The dotfiles' `setup.sh` pre-installs everything on a new machine with `NVIM_BOOTSTRAP=1 nvim --headless "+Lazy! restore" "+MasonToolsInstallSync" +qa`.
  - `restore` installs the locked versions without rewriting `lazy-lock.json`, unlike `sync`.
  - `custom/plugins/treesitter.lua` waits for its parser install when `NVIM_BOOTSTRAP` is set, so that headless run doesn't quit mid-compile. Keep that hook if the treesitter spec is rewritten.
