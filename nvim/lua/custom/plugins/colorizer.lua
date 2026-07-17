return {
  -- maintained fork; norcalli's is abandoned (2024) & uses deprecated vim.tbl_flatten
  'catgoose/nvim-colorizer.lua',
  event = 'BufReadPre',
  config = function()
    require('colorizer').setup()
  end,
}
