-- [[ Basic Keymaps ]]
vim.keymap.set('n', '<Esc>', '<cmd>nohlsearch<CR>')
vim.keymap.set('n', '<leader>q', vim.diagnostic.setloclist, { desc = 'Open diagnostic [Q]uickfix list' })
vim.keymap.set('t', '<Esc><Esc>', '<C-\\><C-n>', { desc = 'Exit terminal mode' })
vim.keymap.set('n', '<left>', '<cmd>echo "Use h to move!!"<CR>')
vim.keymap.set('n', '<right>', '<cmd>echo "Use l to move!!"<CR>')
vim.keymap.set('n', '<up>', '<cmd>echo "Use k to move!!"<CR>')
vim.keymap.set('n', '<down>', '<cmd>echo "Use j to move!!"<CR>')

vim.keymap.set('n', '<leader>gs', function()
  vim.cmd 'Neogit'
end, { desc = '[G]it [S]tatus (Neogit)' })

vim.keymap.set('n', '<leader>cd', function()
  vim.cmd 'Copilot disable'
end, { desc = '[C]opilot [D]isable' })

vim.keymap.set({ 'n', 'v' }, '<leader>cc', function()
  vim.cmd 'CopilotChat'
end, { desc = '[C]opilot [C]hat' })

vim.keymap.set('v', '<leader>ce', function()
  vim.cmd 'CopilotChatExplain'
end, { desc = '[C]opilot [E]xplain' })

vim.keymap.set('v', '<leader>cr', function()
  vim.cmd 'CopilotChatReview'
end, { desc = '[C]opilot [R]eview' })

vim.keymap.set('v', '<leader>cf', function()
  vim.cmd 'CopilotChatFix'
end, { desc = '[C]opilot [F]ix' })

vim.keymap.set({ 'n', 'v' }, '<leader>ee', function()
  vim.cmd 'Neotree toggle'
end, { desc = '[E]xplore (Neotree)', silent = true })

vim.keymap.set({ 'n', 'v' }, '<leader>er', function()
  vim.cmd 'Neotree reveal'
end, { desc = '[R]eveal (Neotree)', silent = true })

-- Buffer Keymaps
vim.keymap.set('n', '<leader>bd', function()
  vim.cmd 'bd'
end, { desc = '[B]uffer [D]elete Current' })

vim.keymap.set('n', '<leader>ba', function()
  vim.cmd '%bd'
end, { desc = '[B]uffer Delete [A]all' })

vim.keymap.set('n', '<leader>bo', function()
  vim.cmd '%bd|e#|bd#'
end, { desc = '[B]uffer Delete [O]thers' })

vim.keymap.set('n', '[[', function()
  vim.cmd 'bprevious'
end, { desc = 'Go to previous buffer' })

vim.keymap.set('n', ']]', function()
  vim.cmd 'bnext'
end, { desc = 'Go to next buffer' })

vim.keymap.set('n', '<leader>wv', function()
  vim.cmd 'vsplit'
end, { desc = 'Split [W]indow [V]ertical' })

vim.keymap.set('n', '<leader>wh', function()
  vim.cmd 'split'
end, { desc = 'Split [W]indow [H]orizontal' })

vim.keymap.set('n', '<leader>wc', function()
  vim.cmd 'close'
end, { desc = 'Split [W]indow [C]lose' })

-- vim.keymap.set('n', '<C-h>', '<C-w><C-h>', { desc = 'Move focus to the left window' })
-- vim.keymap.set('n', '<C-l>', '<C-w><C-l>', { desc = 'Move focus to the right window' })
-- vim.keymap.set('n', '<C-j>', '<C-w><C-j>', { desc = 'Move focus to the lower window' })
-- vim.keymap.set('n', '<C-k>', '<C-w><C-k>', { desc = 'Move focus to the upper window' })
