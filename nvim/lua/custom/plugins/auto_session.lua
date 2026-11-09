return {
  'rmagatti/auto-session',
  lazy = false,

  ---enables autocomplete for opts
  ---@module "auto-session"
  ---@type AutoSession.Config
  opts = {
    suppressed_dirs = { '~/', '~/Projects', '~/Downloads', '/' },
    -- a saved neo-tree buffer restores as a plain buffer holding neo-tree's name, so neo-tree can't create its own
    close_filetypes_on_save = { 'checkhealth', 'neo-tree' },
    -- log_level = 'debug',
  },
}
