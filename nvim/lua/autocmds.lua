-- [[ Basic Autocommands ]]
vim.api.nvim_create_autocmd('TextYankPost', {
  desc = 'Highlight when yanking (copying) text',
  group = vim.api.nvim_create_augroup('kickstart-highlight-yank', { clear = true }),
  callback = function()
    vim.highlight.on_yank()
  end,
})

vim.api.nvim_create_autocmd({ 'WinNew', 'WinClosed', 'VimResized' }, {
  callback = function()
    -- defer a bit to avoid racing with plugins that set winfix* or resize after the event
    vim.defer_fn(function()
      vim.cmd 'wincmd ='
    end, 50)
  end,
})

local function find_up(filename, start)
  local dir = vim.fn.expand(start or vim.fn.expand '%:p:h' or vim.fn.getcwd())
  while dir and dir ~= '' and dir ~= '/' do
    local candidate = dir .. '/' .. filename
    if vim.fn.filereadable(candidate) == 1 then
      return candidate
    end
    dir = vim.fn.fnamemodify(dir, ':h')
  end
  return nil
end

local proj_conf = find_up '.nvim.lua'
if proj_conf then
  vim.notify('Loading project config: ' .. proj_conf)
  local ok, err = pcall(dofile, proj_conf)
  if not ok then
    vim.notify('Failed to load project .nvim.lua: ' .. tostring(err), vim.log.levels.ERROR)
  end
end

vim.api.nvim_create_autocmd('BufEnter', {
  pattern = '/home/kim/Documents/work/***REMOVED***/***REMOVED***-api/services/frontend/*',
  callback = function()
    local proj = '/home/kim/Documents/work/***REMOVED***/***REMOVED***-api/services/frontend/.nvim.lua'
    if vim.fn.filereadable(proj) == 1 then
      pcall(dofile, proj)
    end
  end,
})
