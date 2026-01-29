-- [[ Setting options ]]
vim.g.have_nerd_font = true

local o = vim.opt

o.number = true
o.relativenumber = true
o.mouse = 'a'
o.showmode = false
o.breakindent = true
o.undofile = true
o.ignorecase = true
o.smartcase = true
o.smartindent = true
o.signcolumn = 'yes'
o.updatetime = 250
o.timeoutlen = 500
o.splitright = true
o.splitbelow = true
o.wrap = false
o.list = true
o.listchars = { tab = '» ', trail = '·', nbsp = '␣' }
o.inccommand = 'split'
o.cursorline = true
o.scrolloff = 10
o.termguicolors = true
o.clipboard = 'unnamedplus'
o.foldcolumn = '1'
o.tabstop = 2
o.shiftwidth = 2
o.softtabstop = 2
o.expandtab = true
o.autoindent = true
o.hlsearch = true
o.completeopt = { 'menuone', 'noselect' }
o.swapfile = false
o.backup = false
o.writebackup = false
o.laststatus = 3
o.pumheight = 10
o.showtabline = 2
o.cmdheight = 1
o.conceallevel = 2
o.shortmess:append 'c'
o.splitright = true
o.splitbelow = true
o.equalalways = true
o.wrap = false
vim.o.sessionoptions = 'blank,buffers,curdir,folds,help,tabpages,winsize,winpos,terminal,localoptions'
vim.o.exrc = true

-- Copilot settings (example Lua-ready lines, keep commented if you don't want them enabled)
-- vim.g.copilot_no_tab_map = true
-- vim.keymap.set('i', '<S-Tab>', 'copilot#Accept("\\<S-Tab>")', { expr = true, replace_keycodes = false })
