-- nvim-treesitter
local configs = require 'nvim-treesitter.configs'
configs.setup {
  indent = {
    enable = true
  },
  ignore_install = { "help" },
  ensure_installed = { "html", "css", "prisma", "rust", "javascript", "typescript", "tsx", "bash", "vim", "markdown", "yaml", "toml" },
  sync_install = false,
  auto_install = true,
  highlight = {
    enable = true,
    additional_vim_regex_highlighting = false,
  },

}
