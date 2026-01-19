return {
  'CopilotC-Nvim/CopilotChat.nvim',
  dependencies = {
    { 'github/copilot.vim' }, -- or zbirenbaum/copilot.lua
    { 'nvim-lua/plenary.nvim', branch = 'master' }, -- for curl, log and async functions
  },
  build = 'make tiktoken', -- Only on MacOS or Linux
  opts = {
    -- See Configuration section for options
    -- model = 'gpt-5.2', -- AI model to use
    model = 'gpt-5.1', -- AI model to use
    sticky = '#buffer:visible',
    mappings = {
      complete = {
        insert = '<C-e>',
      },
      accept_diff = false, -- fully disable the accept_diff mapping (<C-y>)
    },
  },
  -- See Commands section for default commands if you want to lazy load on them
}
