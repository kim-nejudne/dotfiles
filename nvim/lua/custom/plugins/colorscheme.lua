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
    -- ~/.local/state/theme/current to themes/<name>, whose `nvim` file holds it
    -- (this machine's host/ layer first). Older themes without one: the folder name.
    local scheme
    for _, layer in ipairs { 'host', 'current' } do
      local f = io.open(vim.fn.expand('~/.local/state/theme/' .. layer .. '/nvim'))
      if f then
        scheme = vim.trim(f:read '*a')
        f:close()
        break
      end
    end
    if not scheme then
      local link = vim.uv.fs_readlink(vim.fn.expand '~/.local/state/theme/current')
      scheme = link and vim.fs.basename(link)
    end
    if not (scheme and pcall(vim.cmd.colorscheme, scheme)) then
      vim.cmd.colorscheme 'tokyonight'
    end
    -- vim.cmd.colorscheme 'monokai-pro'
  end,
}
