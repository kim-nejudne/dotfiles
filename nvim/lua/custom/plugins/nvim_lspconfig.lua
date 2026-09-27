return {
  'neovim/nvim-lspconfig',
  dependencies = {
    { 'williamboman/mason.nvim', config = true },
    'williamboman/mason-lspconfig.nvim',
    'WhoIsSethDaniel/mason-tool-installer.nvim',
    { 'j-hui/fidget.nvim', opts = {} },
    'hrsh7th/cmp-nvim-lsp',
  },
  config = function()
    vim.diagnostic.config {
      virtual_text = true,
      signs = true,
      underline = true,
      update_in_insert = false,
      severity_sort = true,
      float = {
        focusable = false, -- Recommended: popup won't steal keyboard focus
        style = 'minimal', -- Minimal style for the popup
        border = 'single', -- Add a border (can be "none", "single", "double", "rounded")
        max_width = 120, -- Limit the width of the diagnostic popup
        wrap = true, -- Enable text wrapping in the popup
        -- You can also add `source = "always"` if you want to always see the source
        -- of the diagnostic in the popup, even if there's only one.
      },
    }

    -- >>> ADD THIS AUTOCOMMAND FOR AUTOMATIC POPUPS ON CURSOR HOLD <<<
    -- This creates a global autocommand, not tied to a specific buffer initially.
    -- It will trigger `vim.diagnostic.open_float` whenever your cursor stops moving.
    -- vim.api.nvim_create_autocmd('CursorHold', {
    --   callback = function()
    -- Only open the float if the buffer has diagnostics at the current cursor position
    -- 'scope = "cursor"' ensures it only shows for the line under the cursor
    -- vim.diagnostic.open_float { scope = 'cursor', focusable = false }
    --   end,
    --   desc = 'Show diagnostics on CursorHold',
    -- })

    vim.keymap.set('n', '<leader>df', vim.diagnostic.open_float, { desc = 'Open [D]iagnostic [F]loat' })

    vim.api.nvim_create_autocmd('LspAttach', {
      group = vim.api.nvim_create_augroup('kickstart-lsp-attach', { clear = true }),
      callback = function(event)
        local map = function(keys, func, desc, mode)
          mode = mode or 'n'
          vim.keymap.set(mode, keys, func, { buffer = event.buf, desc = 'LSP: ' .. desc })
        end
        map('K', vim.lsp.buf.hover, 'Hover') -- Ensure K opens the LSP hover float (overrides keywordprg or other filetype bindings)
        map('gd', require('telescope.builtin').lsp_definitions, '[G]oto [D]efinition')
        map('gr', require('telescope.builtin').lsp_references, '[G]oto [R]eferences')
        map('gI', require('telescope.builtin').lsp_implementations, '[G]oto [I]mplementation')
        map('<leader>D', require('telescope.builtin').lsp_type_definitions, 'Type [D]efinition')
        map('<leader>ds', require('telescope.builtin').lsp_document_symbols, '[D]ocument [S]ymbols')
        map('<leader>ws', require('telescope.builtin').lsp_dynamic_workspace_symbols, '[W]orkspace [S]ymbols')
        map('<leader>rn', vim.lsp.buf.rename, '[R]e[n]ame')
        map('<leader>ca', vim.lsp.buf.code_action, '[C]ode [A]ction', { 'n', 'x' })
        map('gD', vim.lsp.buf.declaration, '[G]oto [D]eclaration')
        local client = vim.lsp.get_client_by_id(event.data.client_id)
        if client and client.supports_method and client:supports_method(vim.lsp.protocol.Methods.textDocument_documentHighlight) then
          local highlight_augroup = vim.api.nvim_create_augroup('kickstart-lsp-highlight', { clear = false })
          vim.api.nvim_create_autocmd({ 'CursorHold', 'CursorHoldI' }, {
            buffer = event.buf,
            group = highlight_augroup,
            callback = vim.lsp.buf.document_highlight,
          })

          vim.api.nvim_create_autocmd({ 'CursorMoved', 'CursorMovedI' }, {
            buffer = event.buf,
            group = highlight_augroup,
            callback = vim.lsp.buf.clear_references,
          })

          vim.api.nvim_create_autocmd('LspDetach', {
            group = vim.api.nvim_create_augroup('kickstart-lsp-detach', { clear = true }),
            callback = function(event2)
              vim.lsp.buf.clear_references()
              vim.api.nvim_clear_autocmds { group = 'kickstart-lsp-highlight', buffer = event2.buf }
            end,
          })
        end
        if client and client.supports_method and client:supports_method(vim.lsp.protocol.Methods.textDocument_inlayHint) then
          map('<leader>th', function()
            vim.lsp.inlay_hint.enable(not vim.lsp.inlay_hint.is_enabled { bufnr = event.buf })
          end, '[T]oggle Inlay [H]ints')
        end
      end,
    })
    local capabilities = vim.lsp.protocol.make_client_capabilities()
    capabilities = vim.tbl_deep_extend('force', capabilities, require('cmp_nvim_lsp').default_capabilities())
    local servers = {
      lua_ls = {
        settings = {
          Lua = {
            workspace = {
              ignoreDir = { 'node_modules', 'services/frontend/node_modules', '.git', 'dist', 'build' },
              maxPreload = 2000,
              preloadFileSize = 200,
            },
            telemetry = { enable = false },
            completion = {
              callSnippet = 'Replace',
            },
          },
        },
      },
      emmet_language_server = {
        filetypes = { 'html', 'css', 'javascriptreact', 'typescriptreact', 'typescript', 'javascript' },
      },
      ts_ls = {
        settings = {
          javascript = {
            format = { enable = false },
          },
          typescript = {
            format = { enable = false },
          },
        },
      },
      bashls = {},
      -- Go / gopls configuration
      gopls = {
        settings = {
          gopls = {
            usePlaceholders = true,
            gofumpt = true,
            analyses = {
              unusedparams = true,
              nilness = true,
              shadow = true,
              unusedwrite = true,
            },
            staticcheck = true,
            hints = {
              assignVariableTypes = true,
              compositeLiteralFields = true,
              compositeLiteralTypes = true,
              constantValues = true,
              parameterNames = true,
              rangeVariableTypes = true,
            },
          },
        },
      },
    }
    require('mason').setup()
    -- The `servers` keys install their own Mason packages (lua_ls ->
    -- lua-language-server, ts_ls, bashls, emmet_language_server, gopls), so only
    -- list tools that aren't servers here. Never list a package twice, and leave
    -- delve to mason-nvim-dap (kickstart/plugins/debug.lua): mason-tool-installer
    -- skips a package that is already installing without counting it as done,
    -- so :MasonToolsInstallSync (used by setup.sh) would wait forever on a new
    -- machine.
    local ensure_installed = vim.tbl_keys(servers or {})
    vim.list_extend(ensure_installed, {
      'stylua',
      'pyright',
      'prettierd',
      -- Go tools (gopls comes from `servers`)
      'gofumpt',
      'golangci-lint',
    })
    require('mason-tool-installer').setup { ensure_installed = ensure_installed }
    require('mason-lspconfig').setup {
      handlers = {
        function(server_name)
          local server = servers[server_name] or {}
          server.capabilities = vim.tbl_deep_extend('force', {}, capabilities, server.capabilities or {})
          require('lspconfig')[server_name].setup(server)
        end,
      },
    }
  end,
}
