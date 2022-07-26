-----------------------------------
-- config
-----------------------------------
vim.g.mapleader = ','
vim.o.expandtab = true
vim.o.tabstop = 2
vim.o.softtabstop = 2
vim.o.shiftwidth = 2
vim.o.autoindent = true
vim.o.hlsearch = true
vim.o.ignorecase = true
vim.o.incsearch = true
vim.o.smartcase = true
vim.o.signcolumn = 'yes'
vim.o.foldmethod = 'manual'
vim.o.wrap = false
vim.o.swapfile = false
vim.o.hidden = true
vim.o.termguicolors = true
vim.o.encoding = 'utf-8'
vim.o.updatetime = 50
vim.o.t_Co = 256
vim.o.scrolloff = 5
vim.o.clipboard = 'unnamed'
vim.o.bg = 'dark'
vim.o.cursorline = true
vim.o.number = true
vim.o.relativenumber = true
vim.o.ruler = true
vim.o.completeopt = "menu,menuone,noselect"
vim.o.splitright = true
vim.o.splitbelow = true
vim.o.foldmethod = 'expr'
vim.o.foldexpr = 'nvim_treesitter#foldexpr()'
vim.o.foldlevel = 99

vim.cmd [[colorscheme onedark]]
vim.cmd [[set iskeyword+=-]]

-- require('onedark').load()

vim.api.nvim_exec(
  [[
    augroup YankHighlight
      autocmd!
      autocmd TextYankPost * silent! lua vim.highlight.on_yank({ timeout=200 })
    augroup end
  ]],
  false
)

-- nvim-treesitter
local configs = require 'nvim-treesitter.configs'
configs.setup {
  ensure_installed = { "html", "css", "prisma", "javascript", "typescript", "tsx" },
  highlight = {
    enable = true
  },
  indent = {
    enable = true
  }
}

-- telescope
require('telescope').load_extension('project')
require('telescope').setup {
  defaults = {
    file_ignore_patterns = { "__pycache__", "node_modules" },
  },
  extensions = {
    project = {
      base_dirs = {
        '~/Documents'
      },
      display_type = 'full',
      theme = 'dropdown'
    }
  }
}

-- lualine
require('lualine').setup()

-- bufferline
require('bufferline').setup {
  options = {
    custom_filter = function(buf_number)
      if vim.bo[buf_number].filetype ~= "qf" then
        return true
      end
    end,
    numbers = "buffer_id",
  }
}

-- nvim-tree
require("nvim-tree").setup({
  disable_netrw = true,
  hijack_directories = {
    auto_open = true
  },
  view = {
    adaptive_size = false,
    side = "left",
    mappings = {
      list = {
        { key = "u", action = "dir_up" },
      },
    },
  },
})

-- lsp installer
require("nvim-lsp-installer").setup()

require("indent_blankline").setup {
  space_char_blankline = " ",
  show_current_context = true,
  show_current_context_start = true,
}

-- cmp
local cmp = require('cmp')
cmp.setup({
  snippet = {
    expand = function(args)
      vim.fn["vsnip#anonymous"](args.body) -- For `vsnip` users.
    end,
  },
  window = {
    -- completion = cmp.config.window.bordered(),
    -- documentation = cmp.config.window.bordered(),
  },
  mapping = cmp.mapping.preset.insert({
    ['<C-b>'] = cmp.mapping.scroll_docs(-4),
    ['<C-f>'] = cmp.mapping.scroll_docs(4),
    ['<C-Space>'] = cmp.mapping.complete(),
    ['<C-e>'] = cmp.mapping.abort(),
    ['<CR>'] = cmp.mapping.confirm({ select = false }), -- Accept currently selected item. Set `select` to `false` to only confirm explicitly selected items.
  }),
  sources = cmp.config.sources({
    { name = 'nvim_lsp' },
    { name = 'vsnip' }, -- For vsnip users.
  }, {
    { name = 'buffer' },
  })
})

-- Set configuration for specific filetype.
cmp.setup.filetype('gitcommit', {
  sources = cmp.config.sources({
    { name = 'cmp_git' }, -- You can specify the `cmp_git` source if you were installed it.
  }, {
    { name = 'buffer' },
  })
})

-- Use buffer source for `/` (if you enabled `native_menu`, this won't work anymore).
cmp.setup.cmdline('/', {
  mapping = cmp.mapping.preset.cmdline(),
  sources = {
    { name = 'buffer' }
  }
})

-- Use cmdline & path source for ':' (if you enabled `native_menu`, this won't work anymore).
cmp.setup.cmdline(':', {
  mapping = cmp.mapping.preset.cmdline(),
  sources = cmp.config.sources({
    { name = 'path' }
  }, {
    { name = 'cmdline' }
  })
})

-- Setup lspconfig.
local capabilities = require('cmp_nvim_lsp').update_capabilities(vim.lsp.protocol.make_client_capabilities())
require('lspconfig')['sumneko_lua'].setup {
  capabilities = capabilities,
  settings = {
    Lua = {
      diagnostics = {
        globals = { 'vim', 'use', 'packer_plugins' }
      },
    }
  }
}
require('lspconfig')['eslint'].setup {
  capabilities = capabilities
}
require('lspconfig')['tsserver'].setup {
  capabilities = capabilities
}
require('lspconfig')['html'].setup {
  capabilities = capabilities
}
require('lspconfig')['pyright'].setup {
  capabilities = capabilities
}
require('lspconfig')['cssmodules_ls'].setup {
  capabilities = capabilities
}

-- toggle term
require("toggleterm").setup{
  size = 20,
  open_mapping = [[<c-\>]],
  hide_numbers = true,
  shade_filetypes = {},
  shade_terminals = true,
  shading_factor = 2,
  start_in_insert = true,
  insert_mappings = true,
  persist_size = true,
  direction = 'float',
  close_on_exit = true,
  shell = vim.o.shell,
  float_opts = {
    border = 'curved',
    winblend = 0,
    highlights = {
      border = 'Normal',
      background = 'Normal',
    }
  },
}
