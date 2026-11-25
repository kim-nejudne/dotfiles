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

vim.keymap.set({ 'n', 'v', 'i' }, '`', function()
  local open = false
  for _, win in ipairs(vim.api.nvim_list_wins()) do
    local buf = vim.api.nvim_win_get_buf(win)
    if vim.bo[buf].filetype == 'neo-tree' then
      open = true
      break
    end
  end
  if open then
    vim.cmd 'Neotree close'
  else
    vim.cmd 'Neotree reveal'
  end
end, { desc = '[R]eveal/toggle (Neotree)' })

vim.keymap.set('n', '<leader>nn', function()
  local state, dir
  if vim.bo.filetype == 'neo-tree' then
    local ok, tree_state = pcall(function()
      return require('neo-tree.sources.manager').get_state 'filesystem'
    end)
    if ok and tree_state and tree_state.tree then
      state = tree_state
      local node = state.tree:get_node()
      if node then
        dir = node.type == 'directory' and node:get_id() or node:get_parent_id()
      end
    end
  end
  if not dir then
    local buf_dir = vim.fn.expand '%:p:h'
    dir = buf_dir ~= '' and buf_dir or vim.uv.cwd()
  end

  local path = dir .. '/' .. os.date '%Y-%m-%d' .. '.md'
  if vim.fn.filereadable(path) == 0 then
    vim.fn.writefile({}, path)
  end

  if state then
    -- same refresh path neo-tree's own `add` command uses: expand the folder and reveal the new node
    pcall(function()
      require('neo-tree.sources.filesystem').show_new_children(state, path)
    end)
    vim.schedule(function()
      require('neo-tree.utils').open_file(state, path)
    end)
  else
    vim.cmd.edit(vim.fn.fnameescape(path))
  end
end, { desc = '[N]ote for today (markdown)' })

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
  -- A terminal with a running job (e.g. Claude Code) refuses :bd with E89, so force it,
  -- which kills the job. :bd also closes its window, so the Claude split goes away too.
  if vim.bo.buftype == 'terminal' then
    vim.cmd 'bd!'
  else
    vim.cmd 'bp | bd#'
  end
end, { desc = '[B]uffer [D]elete Current' })

-- Delete listed buffers except `keep`. Skips terminals (a running job, e.g. Claude Code,
-- makes :bd fail with E89) and unsaved buffers.
local function delete_buffers(keep)
  for _, buf in ipairs(vim.api.nvim_list_bufs()) do
    if buf ~= keep and vim.bo[buf].buflisted and vim.bo[buf].buftype ~= 'terminal' and not vim.bo[buf].modified then
      vim.api.nvim_buf_delete(buf, {})
    end
  end
end

vim.keymap.set('n', '<leader>ba', function()
  delete_buffers()
end, { desc = '[B]uffer Delete [A]ll' })

vim.keymap.set('n', '<leader>bo', function()
  delete_buffers(vim.api.nvim_get_current_buf())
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

-- vim.keymap.set('n', '<C-h>', '<C-w><C-h>', { desc = 'Move focus to the left window' })
-- vim.keymap.set('n', '<C-l>', '<C-w><C-l>', { desc = 'Move focus to the right window' })
-- vim.keymap.set('n', '<C-j>', '<C-w><C-j>', { desc = 'Move focus to the lower window' })
-- vim.keymap.set('n', '<C-k>', '<C-w><C-k>', { desc = 'Move focus to the upper window' })
