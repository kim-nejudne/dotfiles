-- [[ Basic Keymaps ]]
vim.keymap.set('n', '<Esc>', function()
  vim.cmd 'nohlsearch'
end, { desc = 'Clear search highlight' })

vim.keymap.set('n', '<leader>q', vim.diagnostic.setloclist, { desc = 'Open diagnostic [Q]uickfix list' })

vim.keymap.set('t', '<Esc><Esc>', function()
  local seq = vim.api.nvim_replace_termcodes('<C-\\><C-n>', true, false, true)
  vim.api.nvim_feedkeys(seq, 'n', true)
end, { desc = 'Exit terminal mode' })

vim.keymap.set('n', '<left>', function()
  vim.cmd 'echo "Use h to move!!"'
end, { desc = 'Warn to use h' })

vim.keymap.set('n', '<right>', function()
  vim.cmd 'echo "Use l to move!!"'
end, { desc = 'Warn to use l' })

vim.keymap.set('n', '<up>', function()
  vim.cmd 'echo "Use k to move!!"'
end, { desc = 'Warn to use k' })

vim.keymap.set('n', '<down>', function()
  vim.cmd 'echo "Use j to move!!"'
end, { desc = 'Warn to use j' })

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
end, { desc = '[E]xplore (Neotree)' })

vim.keymap.set({ 'n', 'v' }, '<leader>er', function()
  vim.cmd 'Neotree reveal'
end, { desc = '[R]eveal (Neotree)' })

-- Buffer Keymaps

vim.keymap.set('n', '<leader>bw', function()
  vim.cmd 'bw'
end, { desc = '[B]uffer [W]ipeout Current' })

vim.keymap.set('n', '<leader>bs', function()
  local bufs = {}
  for _, b in ipairs(vim.api.nvim_list_bufs()) do
    if vim.fn.bufloaded(b) == 1 and vim.fn.buflisted(b) == 1 then
      local name = vim.api.nvim_buf_get_name(b)
      name = name ~= '' and name or '[No Name]'
      table.insert(bufs, { bufnr = b, text = string.format('%d: %s', b, name) })
    end
  end
  if #bufs == 0 then
    vim.notify('No listed buffers to wipeout', vim.log.levels.INFO)
    return
  end
  local items = {}
  for _, v in ipairs(bufs) do
    table.insert(items, v.text)
  end
  vim.ui.select(items, { prompt = 'Wipeout buffer:' }, function(choice, idx)
    if choice and idx then
      vim.cmd(('bw %d'):format(bufs[idx].bufnr))
    end
  end)
end, { desc = '[B]uffer Wipeout ([S]elect)' })

vim.keymap.set('n', '<leader>bd', function()
  vim.cmd 'bd'
end, { desc = '[B]uffer [D]elete Current' })

vim.keymap.set('n', '<leader>ba', function()
  vim.cmd '%bd'
end, { desc = '[B]uffer Delete [A]ll' })

vim.keymap.set('n', '<leader>bo', function()
  vim.cmd '%bd|e#|bd#'
end, { desc = '[B]uffer Delete [O]thers' })

vim.keymap.set('n', '<Tab>', function()
  vim.cmd 'BufferNext'
end, { desc = 'Next buffer' })

vim.keymap.set('n', '<S-Tab>', function()
  vim.cmd 'BufferPrevious'
end, { desc = 'Previous buffer' })

vim.keymap.set('n', '<leader>bc', function()
  vim.cmd 'BufferClose'
end, { desc = '[B]uffer [C]lose' })

vim.keymap.set('n', '<leader>bp', function()
  vim.cmd 'BufferPin'
end, { desc = '[B]uffer [P]in' })

vim.keymap.set('n', '<leader>bb', function()
  vim.cmd 'BufferOrderByBufferNumber'
end, { desc = '[B]uffer Order by [B]uffer [N]umber' })

vim.keymap.set('n', '<leader><', function()
  vim.cmd 'BufferMovePrevious'
end, { desc = 'Buffer move previous' })

vim.keymap.set('n', '<leader>>', function()
  vim.cmd 'BufferMoveNext'
end, { desc = 'Buffer move next' })

vim.keymap.set('n', '<leader>gb', function()
  vim.cmd 'Git blame'
end, { desc = '[G]it [B]lame' })

vim.keymap.set('n', '[[', function()
  vim.cmd 'b#'
end, { desc = 'Toggle between last two buffers' })

vim.keymap.set('n', ']]', function()
  vim.cmd 'b#'
end, { desc = 'Toggle between last two buffers' })

-- vim.keymap.set('n', '<C-h>', '<C-w><C-h>', { desc = 'Move focus to the left window' })
-- vim.keymap.set('n', '<C-l>', '<C-w><C-l>', { desc = 'Move focus to the right window' })
-- vim.keymap.set('n', '<C-j>', '<C-w><C-j>', { desc = 'Move focus to the lower window' })
-- vim.keymap.set('n', '<C-k>', '<C-w><C-k>', { desc = 'Move focus to the upper window' })
