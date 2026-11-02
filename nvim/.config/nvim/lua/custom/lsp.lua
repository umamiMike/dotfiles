local M = {}

M.lazydev = {
  -- `lazydev` configures Lua LSP for your Neovim config, runtime and plugins
  -- used for completion, annotations and signatures of Neovim apis
  'folke/lazydev.nvim',
  ft = 'lua',
  opts = {
    library = {
      -- Load luvit types when the `vim.uv` word is found
      { path = '${3rd}/luv/library', words = { 'vim%.uv' } },
    },
  },
}

M.lspconfig = {
  -- Main LSP Configuration
  'neovim/nvim-lspconfig',
  dependencies = {
    -- Automatically install LSPs and related tools to stdpath for Neovim
    -- Mason must be loaded before its dependents so we need to set it up here.
    -- NOTE: `opts = {}` is the same as calling `require('mason').setup({})`
    { 'mason-org/mason.nvim', opts = {} },
    'mason-org/mason-lspconfig.nvim',
    'WhoIsSethDaniel/mason-tool-installer.nvim',

    -- Useful status updates for LSP.
    { 'j-hui/fidget.nvim', opts = {} },

    -- Allows extra capabilities provided by blink.cmp
    'saghen/blink.cmp',
  },
  config = function()
    vim.api.nvim_create_autocmd('LspAttach', {
      group = vim.api.nvim_create_augroup('kickstart-lsp-attach', { clear = true }),
      callback = function(event)
        -- NOTE: Remember that Lua is a real programming language, and as such it is possible
        -- to define small helper and utility functions so you don't have to repeat yourself.
        --
        -- In this case, we create a function that lets us more easily define mappings specific
        -- for LSP related items. It sets the mode, buffer and description for us each time.
        local map = function(keys, func, desc, mode)
          mode = mode or 'n'
          vim.keymap.set(mode, keys, func, { buffer = event.buf, desc = 'LSP: ' .. desc })
        end

        map('<leader>lr', vim.lsp.buf.rename, '[R]e[n]ame')
        map('<leader>la', vim.lsp.buf.code_action, 'Code [A]ction', { 'n', 'x' })
        map('<leader>lR', require('telescope.builtin').lsp_references, '[R]eferences')
        map('<leader>li', require('telescope.builtin').lsp_implementations, '[I]mplementation')
        map('<leader>ld', require('telescope.builtin').lsp_definitions, '[D]efinition')
        map('<leader>lD', vim.lsp.buf.declaration, '[D]eclaration')
        map('<leader>lo', require('telescope.builtin').lsp_document_symbols, 'Document Symbols ([O]utline)')
        map('<leader>lw', require('telescope.builtin').lsp_dynamic_workspace_symbols, '[W]orkspace Symbols')
        map('<leader>lt', require('telescope.builtin').lsp_type_definitions, '[T]ype Definition')
        map('<leader>lv', function()
          require('telescope.builtin').lsp_definitions { jump_type = 'vsplit' }
        end, 'Definition in [V]ert split')

        -- Jump to the next (1) or previous (-1) LSP symbol in this buffer.
        local function jump_symbol(direction)
          local bufnr = event.buf
          local client = vim.lsp.get_clients({ bufnr = bufnr, method = 'textDocument/documentSymbol' })[1]
          if not client then
            vim.notify('No LSP with document symbols', vim.log.levels.INFO)
            return
          end
          local params = { textDocument = vim.lsp.util.make_text_document_params(bufnr) }
          client:request(
            'textDocument/documentSymbol',
            params,
            vim.schedule_wrap(function(err, result)
              if err or not result then
                return
              end
              -- Servers return either nested DocumentSymbol[] or flat SymbolInformation[].
              local positions = {}
              local function collect(symbols)
                for _, s in ipairs(symbols) do
                  local range = s.selectionRange or (s.location and s.location.range)
                  if range then
                    table.insert(positions, { range.start.line + 1, range.start.character })
                  end
                  if s.children then
                    collect(s.children)
                  end
                end
              end
              collect(result)
              table.sort(positions, function(a, b)
                return a[1] < b[1] or (a[1] == b[1] and a[2] < b[2])
              end)

              local line = vim.api.nvim_win_get_cursor(0)[1]
              local target
              if direction > 0 then
                for _, p in ipairs(positions) do
                  if p[1] > line then
                    target = p
                    break
                  end
                end
              else
                for i = #positions, 1, -1 do
                  if positions[i][1] < line then
                    target = positions[i]
                    break
                  end
                end
              end

              if target then
                vim.cmd "normal! m'" -- so <C-o> jumps back
                vim.api.nvim_win_set_cursor(0, target)
              else
                vim.notify('No more symbols', vim.log.levels.INFO)
              end
            end),
            bufnr
          )
        end

        map(']]', function()
          jump_symbol(1)
        end, 'Next symbol')
        map('[[', function()
          jump_symbol(-1)
        end, 'Previous symbol')

        -- This function resolves a difference between neovim nightly (version 0.11) and stable (version 0.10)
        ---@param client vim.lsp.Client
        ---@param method vim.lsp.protocol.Method
        ---@param bufnr? integer some lsp support methods only in specific files
        ---@return boolean
        local function client_supports_method(client, method, bufnr)
          if vim.fn.has 'nvim-0.11' == 1 then
            return client:supports_method(method, bufnr)
          else
            return client.supports_method(method, { bufnr = bufnr })
          end
        end

        -- The following two autocommands are used to highlight references of the
        -- word under your cursor when your cursor rests there for a little while.
        --    See `:help CursorHold` for information about when this is executed
        -- When you move your cursor, the highlights will be cleared (the second autocommand).
        local client = vim.lsp.get_client_by_id(event.data.client_id)
        if client and client_supports_method(client, vim.lsp.protocol.Methods.textDocument_documentHighlight, event.buf) then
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
        -- This may be unwanted, since they displace some of your code
        if client and client_supports_method(client, vim.lsp.protocol.Methods.textDocument_inlayHint, event.buf) then
          map('<leader>th', function()
            vim.lsp.inlay_hint.enable(not vim.lsp.inlay_hint.is_enabled { bufnr = event.buf })
          end, '[T]oggle Inlay [H]ints')
        end
      end,
    })
    -- Diagnostic Config
    -- See :help vim.diagnostic.Opts
    vim.diagnostic.config {
      severity_sort = true,
      float = { border = 'rounded', source = 'if_many' },
      underline = { severity = vim.diagnostic.severity.ERROR },
      signs = vim.g.have_nerd_font and {
        text = {
          [vim.diagnostic.severity.ERROR] = '󰅚 ',
          [vim.diagnostic.severity.WARN] = '󰀪 ',
          [vim.diagnostic.severity.INFO] = '󰋽 ',
          [vim.diagnostic.severity.HINT] = '󰌶 ',
        },
      } or {},
      virtual_text = {
        source = 'if_many',
        spacing = 2,
        format = function(diagnostic)
          local diagnostic_message = {
            [vim.diagnostic.severity.ERROR] = diagnostic.message,
            [vim.diagnostic.severity.WARN] = diagnostic.message,
            [vim.diagnostic.severity.INFO] = diagnostic.message,
            [vim.diagnostic.severity.HINT] = diagnostic.message,
          }
          return diagnostic_message[diagnostic.severity]
        end,
      },
    }
    local capabilities = require('blink.cmp').get_lsp_capabilities()
    local servers = {
      -- gopls = {},
      jsonls = {},
      ruff = {
        settings = {},
      },
      taplo = {},
      pyright = {
        settings = {
          python = {
            analysis = {
              autoSearchPaths = true,
              useLibraryCodeForTypes = true,
            },
            venvPath = '.',
            pythonPath = vim.fn.has 'wsl' == 1 and '/mnt/c/Users/mikew/AppData/Local/refuge/pipeline/bin/python/python.exe' or nil,
          },
        },
      },
      lua_ls = {
        settings = {
          Lua = {
            completion = {
              callSnippet = 'Replace',
            },
          },
        },
      },
    }

    local ensure_installed = vim.tbl_keys(servers or {})
    vim.list_extend(ensure_installed, {
      'stylua', -- Used to format Lua code
    })
    require('mason-tool-installer').setup { ensure_installed = ensure_installed }

    require('mason-lspconfig').setup {
      ensure_installed = {}, -- explicitly set to an empty table (Kickstart populates installs via mason-tool-installer)
      automatic_enable = true,
      automatic_installation = false,
      handlers = {
        function(server_name)
          local server = servers[server_name] or {}
          -- This handles overriding only values explicitly passed
          -- by the server configuration above. Useful when disabling
          -- certain features of an LSP (for example, turning off formatting for ts_ls)
          server.capabilities = vim.tbl_deep_extend('force', {}, capabilities, server.capabilities or {})
          require('lspconfig')[server_name].setup(server)
        end,
      },
    }

    if vim.fn.executable 'haskell-language-server-wrapper' == 1 then
      vim.lsp.config('hls', { capabilities = capabilities })
      vim.lsp.enable 'hls'
    end
  end,
}
vim.lsp.config('codebook', {
  filetypes = {
    'c',
    'css',
    'gitcommit',
    'go',
    'html',
    'java',
    'javascript',
    'javascriptreact',
    'lua',
    'markdown',
    'php',
    'python',
    'ruby',
    'rust',
    'swift',
    'toml',
    'text',
    'typescript',
    'typescriptreact',
    'zig',
  },
})

M.conform = { -- Autoformat
  'stevearc/conform.nvim',
  event = { 'BufWritePre' },
  cmd = { 'ConformInfo', 'Format' },
  keys = {
    {
      '<leader>f',
      function()
        require('conform').format { async = true, lsp_format = 'fallback' }
      end,
      mode = '',
      desc = '[F]ormat buffer',
    },
  },
  config = function(_, opts)
    require('conform').setup(opts)
    vim.api.nvim_create_user_command('Format', function(args)
      local range = nil
      if args.count ~= -1 then
        local end_line = vim.api.nvim_buf_get_lines(0, args.line2 - 1, args.line2, true)[1]
        range = {
          start = { args.line1, 0 },
          ['end'] = { args.line2, end_line:len() },
        }
      end
      require('conform').format { async = true, lsp_format = 'fallback', range = range }
    end, { range = true, desc = 'Format buffer or range' })
  end,
  opts = {
    notify_on_error = false,
    -- format_on_save = function(bufnr)
    -- 	-- Disable "format_on_save lsp_fallback" for languages that don't
    -- 	-- have a well standardized coding style. You can add additional
    -- 	-- languages here or re-enable it for the disabled ones.
    -- 	local disable_filetypes = { c = true, cpp = true }
    -- 	if disable_filetypes[vim.bo[bufnr].filetype] then
    -- 		return nil
    -- 	else
    -- 		return {
    -- 			timeout_ms = 500,
    -- 			lsp_format = 'fallback',
    -- 		}
    -- 	end
    -- end,
    formatters_by_ft = {
      haskell = { 'fourmolu' },
      lua = { 'stylua' },
      -- Conform can also run multiple formatters sequentially
      python = { 'ruff_fix', 'ruff_format' },
      cpp = { 'clang-format' },
      markdown = { 'prettierd', 'prettier', stop_after_first = true },
      json = { 'prettierd', 'prettier', stop_after_first = true },
      toml = { ' taplo' },
      -- You can use 'stop_after_first' to run the first available formatter from the list
      -- javascript = { "prettierd", "prettier", stop_after_first = true },
    },
  },
}

M.blink = { -- Autocompletion
  'saghen/blink.cmp',
  event = 'VimEnter',
  version = '1.*',
  dependencies = {
    -- Snippet Engine
    {
      'L3MON4D3/LuaSnip',
      version = '2.*',
      build = (function()
        -- Build Step is needed for regex support in snippets.
        -- This step is not supported in many windows environments.
        -- Remove the below condition to re-enable on windows.
        if vim.fn.has 'win32' == 1 or vim.fn.executable 'make' == 0 then
          return
        end
        return 'make install_jsregexp'
      end)(),
      dependencies = {
        -- `friendly-snippets` contains a variety of premade snippets.
        --    See the README about individual language/framework/plugin snippets:
        --    https://github.com/rafamadriz/friendly-snippets
        { 'rafamadriz/friendly-snippets' },
      },
      opts = {},
      config = function()
        require('luasnip.loaders.from_vscode').lazy_load()
        require('luasnip.loaders.from_lua').lazy_load { paths = { vim.fn.stdpath 'config' .. '/lua/snippets' } }
      end,
    },
    'folke/lazydev.nvim',
  },
  --- @module 'blink.cmp'
  --- @type blink.cmp.Config
  opts = {
    keymap = {
      preset = 'enter',
      ['<Tab>'] = { 'snippet_forward', 'fallback' },
      ['<S-Tab>'] = { 'snippet_backward', 'fallback' },
    },

    appearance = {
      -- 'mono' (default) for 'Nerd Font Mono' or 'normal' for 'Nerd Font'
      -- Adjusts spacing to ensure icons are aligned
      nerd_font_variant = 'mono',
    },

    completion = {
      documentation = { auto_show = true, auto_show_delay_ms = 200 },
    },

    sources = {
      default = { 'lsp', 'path', 'snippets', 'buffer', 'lazydev' },
      providers = {
        lazydev = { module = 'lazydev.integrations.blink', score_offset = 100 },
      },
    },
    snippets = { preset = 'luasnip' },
    fuzzy = { implementation = 'lua' },

    signature = { enabled = true },
  },
}

-- Diagnostic keymaps
vim.keymap.set('n', '<leader>q', vim.diagnostic.setloclist, { desc = 'Open diagnostic [Q]uickfix list' })

return M
