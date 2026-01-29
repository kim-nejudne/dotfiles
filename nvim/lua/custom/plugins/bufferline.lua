return {
  'akinsho/bufferline.nvim',
  dependencies = 'nvim-tree/nvim-web-devicons', -- 'requires' is for packer, use 'dependencies' for lazy.nvim
  config = function()
    require('bufferline').setup {
      options = {
        mode = 'buffers', -- Default, but explicit
        separator_style = 'slant', -- Makes it easier to see where one tab ends
        always_show_bufferline = true,
        show_buffer_close_icons = false,
        show_close_icon = false,
        diagnostics = false, -- disable diagnostic tokens like "conf:"
        -- This helps if you use a file explorer on the left
        offsets = {
          {
            filetype = 'nvim-tree',
            text = 'File Explorer',
            text_align = 'left',
            separator = true,
          },
        },
      },
    }
  end,
}
