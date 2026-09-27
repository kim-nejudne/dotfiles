-- nvim-treesitter `main` branch (the `master` branch is frozen and is broken
-- on Neovim 0.12 — the legacy directive `all=false` compat path was removed).
-- `main` is a full rewrite: no `nvim-treesitter.configs`, no `opts` table,
-- highlighting/indent are NOT auto-enabled — Neovim core owns them now.
-- Requires `tree-sitter-cli` (>=0.26.1, from your package manager, NOT npm).
return {
  'nvim-treesitter/nvim-treesitter',
  branch = 'main',
  -- `main` does not support lazy-loading; load at startup and keep parsers in
  -- sync with the plugin (`:TSUpdate` is mandatory after every plugin update).
  lazy = false,
  build = ':TSUpdate',
  config = function()
    -- Parsers + queries install into stdpath('data')/site (the default).
    -- Replaces the old `ensure_installed` + `auto_install`. Async; harmless
    -- no-op when already installed.
    local install = require('nvim-treesitter').install {
      'bash',
      'c',
      'css',
      'diff',
      'go',
      'gomod',
      'gosum',
      'html',
      'javascript',
      'json', -- JSONC filetype uses this parser; `main` has no separate jsonc
      'lua',
      'luadoc',
      'markdown',
      'markdown_inline',
      'python',
      'query',
      'tsx',
      'typescript',
      'vim',
      'vimdoc',
      'yaml',
    }
    -- The dotfiles' setup.sh pre-installs everything with a headless Neovim
    -- that sets NVIM_BOOTSTRAP=1; block there so it doesn't quit mid-compile.
    if vim.env.NVIM_BOOTSTRAP then
      install:wait(600000)
    end

    -- Highlighting + experimental treesitter indentation are opt-in per buffer
    -- on `main`. pcall so a not-yet-installed parser doesn't error on FileType.
    vim.api.nvim_create_autocmd('FileType', {
      group = vim.api.nvim_create_augroup('treesitter-start', { clear = true }),
      callback = function()
        if pcall(vim.treesitter.start) then
          vim.bo.indentexpr = "v:lua.require'nvim-treesitter'.indentexpr()"
        end
      end,
    })
  end,
}
