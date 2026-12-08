return {
  -- 'olimorris/onedarkpro.nvim',
  -- priority = 1000,
  -- init = function()
  --   vim.cmd.colorscheme 'onedark'
  --   vim.cmd.hi 'Comment gui=none'
  -- end,

  -- 'loctvl842/monokai-pro.nvim',
  -- priority = 1000,
  -- init = function()
  --   vim.cmd.colorscheme 'monokai-pro'
  --   vim.cmd.hi 'Comment gui=none'
  -- end,

  -- 'loctvl842/monokai-pro.nvim',
  'folke/tokyonight.nvim',
  priority = 1000,
  init = function()
    -- upright comments, also after a live switch (bin/theme runs :colorscheme)
    vim.api.nvim_create_autocmd('ColorScheme', {
      callback = function()
        vim.cmd.hi 'Comment gui=none'
      end,
    })
    -- The desktop theme names the colorscheme: bin/theme in the dotfiles links
    -- ~/.local/state/theme/current to themes/<name> (tokyonight, or colors/phosphor.lua).
    local link = vim.uv.fs_readlink(vim.fn.expand '~/.local/state/theme/current')
    if not (link and pcall(vim.cmd.colorscheme, vim.fs.basename(link))) then
      vim.cmd.colorscheme 'tokyonight'
    end
    -- vim.cmd.colorscheme 'monokai-pro'
  end,
}
