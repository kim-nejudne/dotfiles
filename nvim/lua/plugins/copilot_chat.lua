return {
  'CopilotC-Nvim/CopilotChat.nvim',
  dependencies = {
    { 'github/copilot.vim' }, -- or zbirenbaum/copilot.lua
    { 'nvim-lua/plenary.nvim', branch = 'master' }, -- for curl, log and async functions
  },
  build = 'make tiktoken', -- Only on MacOS or Linux
  opts = {
    -- See Configuration section for options
  },
  -- See Commands section for default commands if you want to lazy load on them
  keys = {
    { '<leader>cc', '<cmd>CopilotChat<cr>', mode = 'n', desc = '[C]opilot [C]hat' },
    { '<leader>cc', '<cmd>CopilotChat<cr>', mode = 'v', desc = '[C]opilot [C]hat' },
    { '<leader>ce', '<cmd>CopilotChatExplain<cr>', mode = 'v', desc = '[C]opilot Chat [E]xplain' },
    { '<leader>cr', '<cmd>CopilotChatReview<cr>', mode = 'v', desc = '[C]opilot Chat [R]eview' },
    { '<leader>cf', '<cmd>CopilotChatFix<cr>', mode = 'v', desc = '[C]opilot Chat [F]ix' },
    { '<leader>ct', '<cmd>CopilotChatToggle<cr>', mode = 'n', desc = '[C]opilot Chat [T]oggle' },
    { '<leader>ct', '<cmd>CopilotChatToggle<cr>', mode = 'v', desc = '[C]opilot Chat [T]oggle' },
  },
}
