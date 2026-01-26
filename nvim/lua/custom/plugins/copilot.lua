-- return {
--   'github/copilot.vim',
--   init = function()
--     vim.g.copilot_no_tab_map = true
--     vim.g.copilot_assume_mapped = true
--     vim.g.copilot_tab_fallback = ''
--   end,
-- }

return {
  'zbirenbaum/copilot.lua',
  event = 'InsertEnter',
  config = function()
    require('copilot').setup {
      panel = { enabled = true, auto_refresh = true },
      suggestion = {
        enabled = true,
        auto_trigger = true,
        debounce = 75,
        keymap = {
          accept = false, -- leave accepting to copilot-cmp / cmp confirm
          accept_word = false,
          accept_line = false,
          next = '<C-]>',
          prev = false, -- disable mapping that conflicts with <Esc> / <C-[>
          dismiss = '<C-c>',
        },
      },
      filetypes = {
        -- enable for the filetypes you want; "*" to enable everywhere
        ['*'] = true,
        markdown = true,
        gitcommit = true,
        -- disable for types you don't want:
        -- yaml = false,
      },
    }
  end,
}
