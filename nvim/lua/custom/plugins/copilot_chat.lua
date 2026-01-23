return {
  'CopilotC-Nvim/CopilotChat.nvim',
  dependencies = {
    { 'github/copilot.vim' }, -- or zbirenbaum/copilot.lua
    { 'nvim-lua/plenary.nvim', branch = 'master' }, -- for curl, log and async functions
  },
  build = 'make tiktoken', -- Only on MacOS or Linux
  opts = {

    model = 'gpt-5.2',
    settings = {
      reasoning_effort = 'xhigh', -- Options: minimal, low, medium, high, xhigh
      proxy = nil, -- (Optional)
      temperature = 0.1, -- Keep low for deterministic bug hunting
    },
    sticky = '#buffer:visible',
    mappings = {
      submit_prompt = {
        normal = '<CR>',
        insert = '<CR>',
      },
      complete = { insert = '<C-e>' },
      accept_diff = { normal = '<C-a>', insert = '<C-a>' },
    },
  },
}
