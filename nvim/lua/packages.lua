-----------------------------------
-- packer
-----------------------------------
require('packer').startup(function()
  use { 'nvim-treesitter/nvim-treesitter', run = ':TSUpdate' }
  use 'neovim/nvim-lspconfig'
  use 'williamboman/nvim-lsp-installer'
  use 'hrsh7th/cmp-nvim-lsp'
  use 'hrsh7th/cmp-buffer'
  use 'hrsh7th/cmp-path'
  use 'hrsh7th/cmp-cmdline'
  use 'hrsh7th/nvim-cmp'
  use 'jremmen/vim-ripgrep'
  use 'editorconfig/editorconfig-vim'
  use 'airblade/vim-gitgutter'
  use 'tpope/vim-fugitive'
  use 'Raimondi/delimitMate'
  use 'tpope/vim-commentary'
  use 'tpope/vim-surround'
  use 'tpope/vim-repeat'
  use 'hrsh7th/cmp-vsnip'
  use 'hrsh7th/vim-vsnip'
  use 'lukas-reineke/indent-blankline.nvim'
  use 'morhetz/gruvbox'
  use 'joshdick/onedark.vim'
  use 'vim-scripts/restore_view.vim'
  use 'qpkorr/vim-bufkill'
  use 'easymotion/vim-easymotion'
  use { 'nvim-lualine/lualine.nvim', requires = { 'kyazdani42/nvim-web-devicons', opt = true } }
  use { 'nvim-telescope/telescope-file-browser.nvim' }
  use { 'nvim-telescope/telescope-project.nvim' }
  use { 'nvim-telescope/telescope.nvim', requires = { { 'nvim-lua/popup.nvim' }, { 'nvim-lua/plenary.nvim' } } }
  use { 'akinsho/nvim-bufferline.lua', requires = 'kyazdani42/nvim-web-devicons' }
  use { 'kyazdani42/nvim-tree.lua', requires = 'kyazdani42/nvim-web-devicons' }
  use {
    "goolord/alpha-nvim",
    config = function()
      require("alpha-config").setup()
    end,
  }
  use { 'mattn/emmet-vim',
    setup = function()
      vim.g.user_emmet_leader_key = ','

      vim.g.user_emmet_settings = {
        indent_blockelement = 1,
      }
    end
  }
end)
