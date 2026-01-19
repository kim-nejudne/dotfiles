-- [[ Setting options ]]
vim.g.have_nerd_font = true
vim.opt.number = true
vim.opt.relativenumber = true
vim.opt.mouse = 'a'
vim.opt.showmode = false
vim.opt.breakindent = true
vim.opt.undofile = true
vim.opt.ignorecase = true
vim.opt.smartcase = true
vim.opt.smartindent = true
vim.opt.signcolumn = 'yes'
vim.opt.updatetime = 250
vim.opt.timeoutlen = 500
vim.opt.splitright = true
vim.opt.splitbelow = true
vim.opt.wrap = false
vim.opt.list = true
vim.opt.listchars = { tab = '» ', trail = '·', nbsp = '␣' }
vim.opt.inccommand = 'split'
vim.opt.cursorline = true
vim.opt.scrolloff = 10
vim.opt.termguicolors = true
vim.schedule(function()
  vim.opt.clipboard = 'unnamedplus'
end)
vim.opt.foldcolumn = '1'
vim.opt.tabstop = 2
vim.opt.shiftwidth = 2
vim.opt.softtabstop = 2
vim.opt.expandtab = true
vim.opt.autoindent = true
vim.opt.hlsearch = true
vim.opt.completeopt = { 'menuone', 'noselect' }
vim.opt.swapfile = false
vim.opt.backup = false
vim.opt.writebackup = false
vim.opt.laststatus = 3
vim.opt.pumheight = 10
vim.opt.showtabline = 2
vim.opt.cmdheight = 1
vim.opt.conceallevel = 2
vim.opt.shortmess:append 'c'

-- Copilot settings
vim.g.copilot_no_tab_map = true
vim.keymap.set('i', '<S-Tab>', 'copilot#Accept("\\<S-Tab>")', { expr = true, replace_keycodes = false })
