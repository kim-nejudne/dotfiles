return {
  'b0o/incline.nvim',
  config = function()
    require('incline').setup {
      window = {
        margin = { vertical = 0, horizontal = 1 },
      },
      hide = {
        cursorline = false, -- Keep it visible even if cursorline is on
        focused_win = false, -- Show on ALL windows, not just the focused one
        only_win = false, -- Show even if there is only one window
      },
      render = function(props)
        local filename = vim.fn.fnamemodify(vim.api.nvim_buf_get_name(props.buf), ':t')
        if filename == '' then
          filename = '[No Name]'
        end
        local icon, color = require('nvim-web-devicons').get_icon_color(filename)

        return {
          { icon, guifg = color },
          { ' ' },
          { filename, gui = props.focused and 'bold' or 'none' },
        }
      end,
    }
  end,
}
