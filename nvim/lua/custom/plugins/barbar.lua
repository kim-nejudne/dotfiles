return {
  'romgrk/barbar.nvim',
  dependencies = { 'nvim-tree/nvim-web-devicons' },
  event = 'BufReadPre',
  config = function()
    for _, g in ipairs { 'BufferCurrent', 'BufferCurrentMod', 'BufferCurrentSign', 'BufferCurrentIndex' } do
      vim.api.nvim_set_hl(0, g, { bold = true })
    end
    require('barbar').setup {
      highlight_visible = false,
      icons = {
        diagnostics = {
          [vim.diagnostic.severity.ERROR] = { enabled = true },
          [vim.diagnostic.severity.WARN] = { enabled = true },
          [vim.diagnostic.severity.INFO] = { enabled = true },
          [vim.diagnostic.severity.HINT] = { enabled = true },
        },
      },
    }
  end,
}
