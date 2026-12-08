-- Phosphor: green monochrome CRT, the nvim side of the desktop theme of the
-- same name (bin/theme in the dotfiles). mini.hues builds the highlight groups
-- (plugins included); every hue becomes a green shade, except red for errors
-- and removed lines.
local hues = require 'mini.hues'
local p = hues.make_palette { background = '#000c00', foreground = '#33ff33', accent = 'green' }

local shades = {
  orange = '#a0ffa0',
  yellow = '#c8ffc8',
  green = '#33ff33',
  cyan = '#7fff7f',
  azure = '#66ff66',
  blue = '#5fdf5f',
  purple = '#88ff88',
}
for hue, shade in pairs(shades) do
  p[hue] = shade
  p[hue .. '_bg'] = '#0a3a0a'
end
p.red, p.red_bg = '#ff3333', '#3a0a0a'
p.accent, p.accent_bg = '#33ff33', '#0a3a0a'

hues.apply_palette(p)
vim.g.colors_name = 'phosphor'
vim.api.nvim_set_hl(0, 'Visual', { bg = '#0a3a0a' })
