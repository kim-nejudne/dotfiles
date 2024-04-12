-----------------------------------
-- packer
-----------------------------------
local fn = vim.fn

-- Automatically install packer
local install_path = fn.stdpath "data" .. "/site/pack/packer/start/packer.nvim"
if fn.empty(fn.glob(install_path)) > 0 then
  PACKER_BOOTSTRAP = fn.system {
    "git",
    "clone",
    "--depth",
    "1",
    "https://github.com/wbthomason/packer.nvim",
    install_path,
  }
  print "Installing packer close and reopen Neovim..."
  vim.cmd [[packadd packer.nvim]]
end

-- Autocommand that reloads neovim whenever you save the packages.lua file
vim.cmd [[
  augroup packer_user_config
    autocmd!
    autocmd BufWritePost packages.lua source <afile> | PackerSync
  augroup end
]]

-- Use a protected call so we don't error out on first use
local status_ok, packer = pcall(require, "packer")
if not status_ok then
  return
end

-- Have packer use a popup window
packer.init {
  display = {
    open_fn = function()
      return require("packer.util").float { border = "rounded" }
    end,
  },
}

packer.startup(function()
  use "wbthomason/packer.nvim" -- Have packer manage itself
  use "nvim-lua/popup.nvim"    -- An implementation of the Popup API from vim in Neovim
  use "nvim-lua/plenary.nvim"  -- Useful lua functions used ny lots of plugins
  use { 'nvim-treesitter/nvim-treesitter', run = ':TSUpdate' }
  use 'williamboman/nvim-lsp-installer'
  use 'neovim/nvim-lspconfig'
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
  -- use 'morhetz/gruvbox'
  -- use 'ful1e5/onedark.nvim'
  -- use 'mhinz/vim-startify'
  use "olimorris/onedarkpro.nvim"
  use 'shaunsingh/nord.nvim'
  use 'vim-scripts/restore_view.vim'
  use 'qpkorr/vim-bufkill'
  use 'akinsho/toggleterm.nvim'
  use 'junegunn/fzf.vim'
  use 'airblade/vim-rooter'
  use 'nvim-tree/nvim-web-devicons'
  use 'kyazdani42/nvim-web-devicons'
  use 'junegunn/goyo.vim'
  -- use 'Yggdroot/LeaderF'
  -- use { 'nvim-telescope/telescope.nvim', tag = '0.1.0', requires = { 'nvim-lua/plenary.nvim' } }
  use { "windwp/nvim-autopairs", config = function() require("nvim-autopairs").setup {} end }
  use { 'nvim-lualine/lualine.nvim', requires = { 'kyazdani42/nvim-web-devicons', opt = true } }
  use { 'akinsho/nvim-bufferline.lua', requires = 'kyazdani42/nvim-web-devicons' }
  use { 'kyazdani42/nvim-tree.lua', requires = 'kyazdani42/nvim-web-devicons' }
  use {
    'goolord/alpha-nvim',
    requires = { 'nvim-tree/nvim-web-devicons' },
    config = function()
      require 'alpha'.setup(require 'alpha.themes.startify'.config)
    end
  }
  use { 'mattn/emmet-vim',
    setup = function()
      vim.g.user_emmet_leader_key = ','

      vim.g.user_emmet_settings = {
        indent_blockelement = 1,
      }
    end
  }
  if PACKER_BOOTSTRAP then
    require("packer").sync()
  end
end)
