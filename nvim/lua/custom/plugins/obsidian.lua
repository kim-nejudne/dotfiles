return {
  'obsidian-nvim/obsidian.nvim',
  version = '*',
  -- the vault is a personal repo (repos.txt); other users, like the work user, don't have it
  cond = vim.fn.isdirectory(vim.fn.expand '~/Documents/personal-notes') == 1,
  ---@module 'obsidian'
  ---@type obsidian.config
  opts = {
    legacy_commands = false,
    workspaces = {
      { name = 'personal-notes', path = '~/Documents/personal-notes' },
    },
    daily_notes = {
      folder = 'JOURNAL',
      date_format = 'YYYY/YYYY-MM/YYYY-MM-DD', -- slashes create the year/month subfolders
      default_tags = {}, -- match existing entries (`tags: []`), not the plugin default `daily-notes`
    },
    checkbox = {
      order = { ' ', '-', '~', '!', '>', 'x' },
    },
    ui = {
      hl_groups = {
        ObsidianInProgress = { bold = true, fg = '#ffcb6b' },
      },
    },
  },
  config = function(_, opts)
    require('obsidian').setup(opts)
    -- Added after setup: passing ui.checkboxes in opts triggers a stale deprecation warning every session.
    Obsidian.opts.ui.checkboxes['-'] = { char = '◐', hl_group = 'ObsidianInProgress' }
  end,
}
