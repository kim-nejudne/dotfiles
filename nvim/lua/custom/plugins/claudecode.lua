return {
  'coder/claudecode.nvim',
  dependencies = { 'nvim-lua/plenary.nvim' },
  opts = { focus_after_send = true },
  init = function()
    vim.api.nvim_create_autocmd('TermOpen', {
      callback = function(ev)
        -- unlisted like neo-tree's buffer, so barbar and :bnext skip it
        -- the buffer is named term://<cwd>//<pid>:<resolved command path> <args>
        local cmd = vim.api.nvim_buf_get_name(ev.buf):match '^term://.-//%d+:(%S+)'
        if cmd and vim.fs.basename(cmd) == 'claude' then
          vim.bo[ev.buf].buflisted = false
        end
      end,
    })
  end,
  keys = {
    { '<leader>a', nil, desc = 'AI/Claude Code' },
    { '<leader>ac', '<cmd>ClaudeCode<cr>', desc = 'Toggle Claude' },
    { '<leader>af', '<cmd>ClaudeCodeFocus<cr>', desc = 'Focus Claude' },
    { '<leader>ar', '<cmd>ClaudeCode --resume<cr>', desc = 'Resume Claude' },
    { '<leader>aC', '<cmd>ClaudeCode --continue<cr>', desc = 'Continue Claude' },
    { '<leader>ab', '<cmd>ClaudeCodeAdd %<cr>', desc = 'Add current buffer' },
    { '<leader>as', '<cmd>ClaudeCodeSend<cr>', mode = 'v', desc = 'Send selection to Claude' },
    { '<leader>aa', '<cmd>ClaudeCodeDiffAccept<cr>', desc = 'Accept diff' },
    { '<leader>ad', '<cmd>ClaudeCodeDiffDeny<cr>', desc = 'Deny diff' },
  },
}
