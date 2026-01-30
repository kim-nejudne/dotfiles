return {
  'romgrk/barbar.nvim',
  dependencies = { 'nvim-tree/nvim-web-devicons' },

  -- sensible lazy-loading trigger
  event = 'BufReadPre',

  -- lazy.nvim will register these mappings and lazy-load the plugin on use
  -- keys = {
  --   { '<Tab>', '<Cmd>BufferNext<CR>', desc = 'Next buffer' },
  --   { '<S-Tab>', '<Cmd>BufferPrevious<CR>', desc = 'Previous buffer' },
  --   { '<Leader>bc', '<Cmd>BufferClose<CR>', desc = 'Close buffer' },
  --   { '<Leader>bp', '<Cmd>BufferPin<CR>', desc = 'Pin buffer' },
  --   { '<Leader>bb', '<Cmd>BufferOrderByBufferNumber<CR>', desc = 'Order buffers by number' },
  -- },

  -- keep config for plugin-specific setup only (no duplicate keymaps)
  config = function()
    -- plugin-specific configuration can go here
  end,
}
