return {
  'CopilotC-Nvim/CopilotChat.nvim',
  dependencies = {
    { 'github/copilot.vim' }, -- or zbirenbaum/copilot.lua
    { 'nvim-lua/plenary.nvim', branch = 'master' }, -- for curl, log and async functions
  },
  build = 'make tiktoken', -- Only on MacOS or Linux
  opts = {
    -- See Configuration section for options
    sticky = '#buffer:visible',
    model = 'gpt-5', -- Set the model to GPT-5
    mappings = {
      complete = {
        insert = '<C-e>',
      },
    },
  },
  -- See Commands section for default commands if you want to lazy load on them
}
