-- [[ Basic Autocommands ]]
vim.api.nvim_create_autocmd('TextYankPost', {
  desc = 'Highlight when yanking (copying) text',
  group = vim.api.nvim_create_augroup('kickstart-highlight-yank', { clear = true }),
  callback = function()
    vim.hl.on_yank()
  end,
})

-- Project-local config is handled by Neovim's native `exrc` (see `vim.o.exrc` in
-- options.lua), which loads a per-directory `.nvim.lua`/`.exrc` behind a trust prompt.
