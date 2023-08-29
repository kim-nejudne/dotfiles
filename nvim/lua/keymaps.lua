-----------------------------------
-- keymaps
-----------------------------------
local kbdOpts = { noremap = true }

-- navigation stuff
vim.api.nvim_set_keymap('n', '<leader>q', '<cmd>bp<CR>', kbdOpts)
vim.api.nvim_set_keymap('n', '<leader>w', '<cmd>bn<CR>', kbdOpts)
vim.api.nvim_set_keymap('n', '<leader>c', '<cmd>BD<CR>', kbdOpts)
vim.api.nvim_set_keymap('n', '<leader>x', '<cmd>clo<CR>', kbdOpts)
vim.api.nvim_set_keymap('n', '<leader>v', '<cmd>vsplit<CR>', kbdOpts)
vim.api.nvim_set_keymap('n', '<leader>n', '<cmd>split<CR>', kbdOpts)
vim.api.nvim_set_keymap('n', '<c-h>', '<c-w>h', kbdOpts)
vim.api.nvim_set_keymap('n', '<c-j>', '<c-w>j', kbdOpts)
vim.api.nvim_set_keymap('n', '<c-k>', '<c-w>k', kbdOpts)
vim.api.nvim_set_keymap('n', '<c-l>', '<c-w>l', kbdOpts)
vim.api.nvim_set_keymap('n', 'j', 'gj', kbdOpts)
vim.api.nvim_set_keymap('n', 'k', 'gk', kbdOpts)
vim.api.nvim_set_keymap('n', '<c-y>', '5<c-y>', kbdOpts)
vim.api.nvim_set_keymap('n', '<c-e>', '5<c-e>', kbdOpts)

-- lsp stuff
vim.api.nvim_set_keymap('n', 'gD', '<Cmd>lua vim.lsp.buf.declaration()<CR>', kbdOpts)
vim.api.nvim_set_keymap('n', 'gd', '<Cmd>lua vim.lsp.buf.definition()<CR>', kbdOpts)
vim.api.nvim_set_keymap('n', 'K', '<Cmd>lua vim.lsp.buf.hover()<CR>', kbdOpts)
vim.api.nvim_set_keymap('n', 'gi', '<cmd>lua vim.lsp.buf.implementation()<CR>', kbdOpts)
vim.api.nvim_set_keymap('n', '<leader>k', '<cmd>lua vim.lsp.buf.signature_help()<CR>', kbdOpts)
vim.api.nvim_set_keymap('n', '<leader>D', '<cmd>lua vim.lsp.buf.type_definition()<CR>', kbdOpts)
vim.api.nvim_set_keymap('n', '<leader>rn', '<cmd>lua vim.lsp.buf.rename()<CR>', kbdOpts)
vim.api.nvim_set_keymap('n', '<leader>ac', '<cmd>lua vim.lsp.buf.code_action()<CR>', kbdOpts)
vim.api.nvim_set_keymap('n', 'gr', '<cmd>lua vim.lsp.buf.references()<CR>', kbdOpts)
vim.api.nvim_set_keymap('n', '<leader>e', '<cmd>lua vim.diagnostic.open_float()<CR>', kbdOpts)
vim.api.nvim_set_keymap('n', '[d', '<cmd>lua vim.diagnostic.goto_prev()<CR>', kbdOpts)
vim.api.nvim_set_keymap('n', ']d', '<cmd>lua vim.diagnostic.goto_next()<CR>', kbdOpts)
vim.api.nvim_set_keymap('n', '<leader>d', '<cmd>lua vim.diagnostic.setloclist()<CR>', kbdOpts)
vim.api.nvim_set_keymap('n', '<leader>pp', '<cmd>EslintFixAll<CR>', kbdOpts)

-- vim.api.nvim_set_keymap('n', '<leader>f', '<cmd>Telescope live_grep<CR>', kbdOpts)

-- git stuff
vim.api.nvim_set_keymap('n', '<leader>gs', '<cmd>G<CR>', kbdOpts)
vim.api.nvim_set_keymap('n', '<leader>gb', '<cmd>Git blame<CR>', kbdOpts)
vim.api.nvim_set_keymap('n', '<leader>gg', '<cmd>Git log<CR>', kbdOpts)
vim.api.nvim_set_keymap('n', '<leader>g2', '<cmd>diffget //2<CR>', kbdOpts)
vim.api.nvim_set_keymap('n', '<leader>g3', '<cmd>diffget //3<CR>', kbdOpts)
vim.api.nvim_set_keymap('n', '<leader>gv', '<cmd>Gvdiffsplit!<CR>', kbdOpts)
vim.api.nvim_set_keymap('n', '<leader>gf', '<cmd>Git log -10 -- %<CR>', kbdOpts)
vim.api.nvim_set_keymap('n', '<leader>gl', '<cmd>0Gllog<CR>', kbdOpts)

-- nvim tree stuff
vim.api.nvim_set_keymap('n', '<F2>', '<cmd>NvimTreeToggle<CR>', kbdOpts)
vim.api.nvim_set_keymap('n', '<F3>', '<cmd>NvimTreeFindFile<CR>', kbdOpts)
vim.api.nvim_set_keymap('n', '<F4>', '<cmd>NvimTreeCollapse<CR>', kbdOpts)


-- telescope stuff
vim.api.nvim_set_keymap('n', '<C-P>', '<cmd>lua require("telescope.builtin").find_files()<CR>', kbdOpts)

-- misc stuff
vim.api.nvim_set_keymap('n', '<leader><space>', '<cmd>nohl<cr>', kbdOpts)
vim.api.nvim_set_keymap('n', '<F4>', '!!date +"\\%c"<cr>', kbdOpts)
vim.api.nvim_set_keymap('i', '<F4>', '<esc>!!date +"\\%c"<cr>', kbdOpts)
vim.api.nvim_set_keymap('n', '<F5>', 'r✓', kbdOpts)
vim.api.nvim_set_keymap('i', '<F5>', '✓', kbdOpts)
vim.api.nvim_set_keymap('n', '<F6>', 'i================================<esc>', kbdOpts)
vim.api.nvim_set_keymap('i', '<F6>', '================================<esc>', kbdOpts)
vim.api.nvim_set_keymap('i', '<F8>', '<esc>:Goyo<cr>', kbdOpts)
vim.api.nvim_set_keymap('n', '<F8>', ':Goyo<cr>', kbdOpts)
