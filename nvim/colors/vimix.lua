-- Vimix: the nvim side of the desktop theme of the same name (bin/theme in the
-- dotfiles). Vimix-dark-doder's window grey with Google Material dark (300)
-- tones, the ones Vimix uses for its error, success and warning colours.
-- mini.hues builds the highlight groups (plugins included) and their tinted
-- backgrounds; only the foreground hues are swapped for Material's.
local hues = require 'mini.hues'
local p = hues.make_palette { background = '#292b2e', foreground = '#e8eaed', accent = 'blue' }

p.red = '#f28b82'
p.orange = '#fcad70'
p.yellow = '#fdd663'
p.green = '#81c995'
p.cyan = '#78d9ec'
p.azure = '#8ab4f8'
p.blue = '#669df6'
p.purple = '#c58af9'
p.accent = '#4285f4'

hues.apply_palette(p)
vim.g.colors_name = 'vimix'
