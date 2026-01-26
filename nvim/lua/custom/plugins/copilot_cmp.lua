return {
  'zbirenbaum/copilot-cmp',
  after = { 'copilot.lua', 'nvim-cmp' },
  config = function()
    require('copilot_cmp').setup {
      -- default config usually works; you can tune settings here
      method = 'getCompletionsCycling',
    }
  end,
}
