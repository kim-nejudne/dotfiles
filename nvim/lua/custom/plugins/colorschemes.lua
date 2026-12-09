-- Colorschemes the desktop themes name (themes/*/theme.toml's nvim.colorscheme
-- in the dotfiles), most from the Omarchy themes. Lazy: lazy.nvim loads one
-- when :colorscheme asks for it. aether builds the "generated" ones
-- (nvim/colors/<theme>.lua), and loads when those require it.
return {
  { 'omacom/aether.nvim', branch = 'v3', name = 'aether', lazy = true },
  { 'catppuccin/nvim', name = 'catppuccin', lazy = true },
  { 'neanias/everforest-nvim', lazy = true },
  { 'ellisonleao/gruvbox.nvim', lazy = true },
  { 'rebelot/kanagawa.nvim', lazy = true },
  { 'EdenEast/nightfox.nvim', lazy = true },
  { 'ficcdaf/ashen.nvim', lazy = true },
  { 'omacom-io/lumon.nvim', lazy = true },
  { 'tahayvr/matteblack.nvim', lazy = true },
  { 'OldJobobo/retro-82.nvim', lazy = true },
}
