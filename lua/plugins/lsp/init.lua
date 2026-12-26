return {
  -- main lsp configuration
  {
    'neovim/nvim-lspconfig',
    dependencies = {
      'mason-org/mason.nvim',
      'mason-org/mason-lspconfig.nvim',
      'nvim-telescope/telescope.nvim',

      -- Useful status updates for LSP.
      { 'j-hui/fidget.nvim', opts = {} },

      'saghen/blink.cmp',
    },
    keys = {

      -- Find references for the word under your cursor.
      { 'grr', require('telescope.builtin').lsp_references, '[G]oto [R]eferences' },
      -- Jump to the implementation of the word under your cursor.
      { 'gri', require('telescope.builtin').lsp_implementations, '[G]oto [I]mplementation' },
      -- Jump to the definition of the word under your cursor.
      --  To jump back, press <C-t>.
      { 'grd', require('telescope.builtin').lsp_definitions, '[G]oto [D]efinition' },
      --  Symbols are things like variables, functions, types, etc.
      { 'gO', require('telescope.builtin').lsp_document_symbols, 'Open Document Symbols' },
      -- Fuzzy find all the symbols in your current workspace.
      --  Similar to document symbols, except searches over your entire project.
      { 'gW', require('telescope.builtin').lsp_dynamic_workspace_symbols, 'Open Workspace Symbols' },
      -- Jump to the type of the word under your cursor.
      --  Useful when you're not sure what type a variable is and you want to see
      --  the definition of its *type*, not where it was *defined*.
      { 'grt', require('telescope.builtin').lsp_type_definitions, '[G]oto [T]ype Definition' },
    },
    opts = function()
      ---@class PluginLspOpts
      local ret = {
        -- options for vim.diagnostic.config()
        ---@type vim.diagnostic.Opts
        diagnostics = {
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
            spacing = 4,
            source = 'if_many',
            prefix = '●',
            -- this will set set the prefix to a function that returns the diagnostics icon based on the severity
            -- prefix = "icons",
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
        },
        -- Enable this to enable the builtin LSP inlay hints on Neovim.
        -- Be aware that you also will need to properly configure your LSP server to
        -- provide the inlay hints.
        inlay_hints = {
          enabled = true,
          exclude = { 'vue' }, -- filetypes for which you don't want to enable inlay hints
        },
        -- Enable this to enable the builtin LSP code lenses on Neovim.
        -- Be aware that you also will need to properly configure your LSP server to
        -- provide the code lenses.
        codelens = {
          enabled = false,
        },
        -- Enable this to enable the builtin LSP folding on Neovim.
        -- Be aware that you also will need to properly configure your LSP server to
        -- provide the folds.
        folds = {
          enabled = true,
        },
        -- options for vim.lsp.buf.format
        -- `bufnr` and `filter` is handled by the LazyVim formatter,
        -- but can be also overridden when specified
        format = {
          formatting_options = nil,
          timeout_ms = nil,
        },

        -- LSP Server Settings
        -- Sets the default configuration for an LSP client (or all clients if the special name "*" is used).
        ---@alias lazyvim.lsp.Config vim.lsp.Config|{mason?:boolean, enabled?:boolean, keys?:LazyKeysLspSpec[]}
        ---@type table<string, lazyvim.lsp.Config|boolean>
        servers = {
          -- configuration for all lsp servers
          ['*'] = {
            capabilities = {
              workspace = {
                fileOperations = {
                  didRename = true,
                  willRename = true,
                },
              },
            },
          },
          eslint = { enabled = false },
          tsgo = { enabled = false }, -- TypeScript 6 is handled by typescript-tools.nvim
          dartls = { enabled = false }, -- managed by flutter-tools.nvim
          kotlin_lsp = { enabled = false }, -- disabled while kmp-lsp is active; see plugins/kotlin.lua
          kmp_lsp = {
            cmd = { vim.fn.stdpath 'data' .. '/mason/bin/kmp-lsp' },
            filetypes = { 'kotlin' },
            root_markers = { 'settings.gradle.kts', 'settings.gradle', '.git' },
          },
          -- stylua: ignore
          keys = {
            { "<leader>cl", function() Snacks.picker.lsp_config() end, desc = "Lsp Info" },
            { 'grn', vim.lsp.buf.rename, '[R]e[n]ame' },
            -- Execute a code action, usually your cursor needs to be on top of an error
            -- or a suggestion from your LSP for this to activate.
            { 'gra', vim.lsp.buf.code_action, '[G]oto Code [A]ction', { 'n', 'x' } },
            -- Find references for the word under your cursor.
            { 'grr', require('telescope.builtin').lsp_references, '[G]oto [R]eferences' },
            -- Jump to the implementation of the word under your cursor.
            { 'gri', require('telescope.builtin').lsp_implementations, '[G]oto [I]mplementation' },
            -- Jump to the definition of the word under your cursor.
            --  To jump back, press <C-t>.
            { 'grd', require('telescope.builtin').lsp_definitions, '[G]oto [D]efinition' },
            -- WARN: This is not Goto Definition, this is Goto Declaration.
            --  For example, in C this would take you to the header.
            { 'grD', vim.lsp.buf.declaration, '[G]oto [D]eclaration' },
            --  Symbols are things like variables, functions, types, etc.
            { 'gO', require('telescope.builtin').lsp_document_symbols, 'Open Document Symbols' },
            -- Fuzzy find all the symbols in your current workspace.
            --  Similar to document symbols, except searches over your entire project.
            { 'gW', require('telescope.builtin').lsp_dynamic_workspace_symbols, 'Open Workspace Symbols' },
            -- Jump to the type of the word under your cursor.
            --  Useful when you're not sure what type a variable is and you want to see
            --  the definition of its *type*, not where it was *defined*.
            { 'grt', require('telescope.builtin').lsp_type_definitions, '[G]oto [T]ype Definition' },
          },
          gopls = {
            -- mason = false,
            -- cmd = { vim.fn.expand('~/go/bin/gopls') },
            settings = {
              gopls = {
                staticcheck = true,
                gofumpt = false,
                completeUnimported = true,
                codelenses = {
                  gc_details = false,
                  generate = true,
                  regenerate_cgo = true,
                  run_govulncheck = true,
                  test = true,
                  tidy = true,
                  upgrade_dependency = true,
                  vendor = true,
                },
                hints = {
                  assignVariableTypes = false,
                  compositeLiteralFields = true,
                  compositeLiteralTypes = true,
                  constantValues = true,
                  functionTypeParameters = true,
                  parameterNames = true,
                  rangeVariableTypes = true,
                },
                analyses = {
                  fieldalignment = true,
                  nilness = true,
                  unusedparams = true,
                  unusedwrite = true,
                  useany = true,
                },
                usePlaceholders = false,
              },
            },
          },
          rust_analyzer = {
            assist = {
              importGranularity = 'module',
              importPrefix = 'by_self',
            },
            diagnostics = {
              enable = true,
              experimental = {
                enable = false,
              },
              disabled = {
                'unresolved-proc-macro', -- медленно и часто шумно
                'inactive-code', -- не нужно в активной разработке
              },
            },
            inlayHints = {
              typeHints = {
                enable = false,
                showReturnTypeHints = false,
              },
              parameterHints = { enable = false },
              chainingHints = { enable = false },
              maxLength = 30,
            },
            cargo = {
              loadOutDirsFromCheck = true, -- кэширует build script output
              runBuildScripts = true, -- нужно для proc macros, но можно false если их нет
            },
            procMacro = {
              enable = true, -- включать только если используете proc macros
              -- ⚠️ Отключите если не используете (например, без `tokio`, `serde`, `axum`)
            },
            -- Отключаем полные чеки при каждом сохранении
            checkOnSave = {
              enable = true, -- не проверять при каждом сохранении
              -- command = 'check', -- если enable = true → лучше "check", не "clippy"
            },
            -- Инкрементальный анализ
            experimental = {
              procAttrMacros = true, -- улучшает работу с макросами
            },
          },
          tailwindcss = {
            classAttributes = { 'class', 'className', 'class:list', 'classList', 'ngClass' },
            includeLanguages = {
              eelixir = 'html-eex',
              eruby = 'erb',
              htmlangular = 'html',
              templ = 'html',
            },
            lint = {
              cssConflict = 'warning',
              invalidApply = 'error',
              invalidConfigPath = 'error',
              invalidScreen = 'error',
              invalidTailwindDirective = 'error',
              invalidVariant = 'error',
              recommendedVariantOrder = 'warning',
            },
          },
          lua_ls = {
            -- cmd = { ... },
            -- filetypes = { ... },
            -- capabilities = {},
            settings = {
              Lua = {
                completion = {
                  callSnippet = 'Replace',
                },
                -- You can toggle below to ignore Lua_LS's noisy `missing-fields` warnings
                -- diagnostics = { disable = { 'missing-fields' } },
                runtime = { version = 'LuaJIT' },
                diagnostics = {
                  globals = { 'vim' },
                },
                workspace = {
                  checkThirdParty = false,
                  library = {
                    '${3rd}/luv/library',
                    unpack(vim.api.nvim_get_runtime_file('', true)),
                  },
                  globals = { 'vim' },
                },
              },
            },
          },
          -- yamlls = {
          --   settings = {
          --     yaml = {
          --       schemas = {
          --         ['https://json.schemastore.org/helmfile.json'] = 'helmfile.yaml',
          --         ['https://raw.githubusercontent.com/yannh/kubernetes-json-schema/master/v1.28.0-standalone-strict/all.json'] = {
          --           '*/templates/*.yaml',
          --           '*.yaml',
          --           '*.yml',
          --         },
          --         ['https://raw.githubusercontent.com/instrumenta/kubernetes-json-schema/master/v1.28.0-standalone-strict/_definitions.json'] = 'values.yaml',
          --       },
          --       -- Специальные теги для Helm шаблонов
          --       customTags = {
          --         '!include scalar',
          --         '!ref scalar',
          --         '!tpl scalar',
          --         '!golang_map_scalar scalar',
          --       },
          --       format = {
          --         enable = true,
          --       },
          --       validate = true,
          --       completion = true,
          --       hover = true,
          --     },
          --   },
          --   filetypes = { 'yaml', 'yaml.helm' },
          -- },
          -- Helm Language Server для Helm-специфичных функций
          -- helm_ls = {
          --   filetypes = { 'yaml', 'yaml.helm' },
          --   settings = {
          --     helm = {
          --       lint = {
          --         enable = true,
          --       },
          --       completion = {
          --         enable = true,
          --       },
          --       hover = {
          --         enable = true,
          --       },
          --     },
          --   },
          -- },
        },
        -- you can do any additional lsp server setup here
        -- return true if you don't want this server to be setup with lspconfig
        ---@type table<string, fun(server:string, opts: vim.lsp.Config):boolean?>
        setup = {
          -- example to setup with typescript.nvim
          -- tsserver = function(_, opts)
          --   require("typescript").setup({ server = opts })
          --   return true
          -- end,
          -- Specify * to use this function as a fallback for any server
          -- ["*"] = function(server, opts) end,
        },
      }

      return ret
    end,
    ---@param opts PluginLspOpts
    config = vim.schedule_wrap(function(_, opts)
      -- inlay hints
      if opts.inlay_hints.enabled then
        Snacks.util.lsp.on({ method = 'textDocument/inlayHint' }, function(buffer)
          if vim.api.nvim_buf_is_valid(buffer) and vim.bo[buffer].buftype == '' and not vim.tbl_contains(opts.inlay_hints.exclude, vim.bo[buffer].filetype) then
            vim.lsp.inlay_hint.enable(true, { bufnr = buffer })
          end
        end)
      end

      -- -- folds
      -- if opts.folds.enabled then
      --   Snacks.util.lsp.on({ method = "textDocument/foldingRange" }, function()
      --     if LazyVim.set_default("foldmethod", "expr") then
      --       LazyVim.set_default("foldexpr", "v:lua.vim.lsp.foldexpr()")
      --     end
      --   end)
      -- end

      -- code lens
      if opts.codelens.enabled and vim.lsp.codelens then
        Snacks.util.lsp.on({ method = 'textDocument/codeLens' }, function(buffer)
          vim.lsp.codelens.refresh()
          vim.api.nvim_create_autocmd({ 'BufEnter', 'CursorHold', 'InsertLeave' }, {
            buffer = buffer,
            callback = vim.lsp.codelens.refresh,
          })
        end)
      end

      -- diagnostics
      -- if type(opts.diagnostics.virtual_text) == 'table' and opts.diagnostics.virtual_text.prefix == 'icons' then
      --   opts.diagnostics.virtual_text.prefix = function(diagnostic)
      --     local icons = LazyVim.config.icons.diagnostics
      --     for d, icon in pairs(icons) do
      --       if diagnostic.severity == vim.diagnostic.severity[d:upper()] then
      --         return icon
      --       end
      --     end
      --     return '●'
      --   end
      -- end
      vim.diagnostic.config(vim.deepcopy(opts.diagnostics))

      if opts.servers['*'] then
        local capabilities = require('blink.cmp').get_lsp_capabilities()
        opts.servers['*'].capabilities = vim.tbl_deep_extend('force', opts.servers['*'].capabilities or {}, capabilities)

        vim.lsp.config('*', opts.servers['*'])
      end

      -- get all the servers that are available through mason-lspconfig
      -- local have_mason = LazyVim.has 'mason-lspconfig.nvim'
      local mason_all = vim.tbl_keys(require('mason-lspconfig.mappings').get_mason_map().lspconfig_to_package) or {} --[[ @as string[] ]]
      local mason_exclude = {} ---@type string[]

      ---@return boolean? exclude automatic setup
      local function configure(server)
        if server == '*' then
          return false
        end
        local sopts = opts.servers[server]
        sopts = sopts == true and {} or (not sopts) and { enabled = false } or sopts --[[@as lazyvim.lsp.Config]]

        if sopts.enabled == false then
          mason_exclude[#mason_exclude + 1] = server
          return
        end

        local use_mason = sopts.mason ~= false and vim.tbl_contains(mason_all, server)
        local setup = opts.setup[server] or opts.setup['*']
        if setup and setup(server, sopts) then
          mason_exclude[#mason_exclude + 1] = server
        else
          vim.lsp.config(server, sopts) -- configure the server
          if not use_mason then
            vim.lsp.enable(server)
          end
        end
        return use_mason
      end

      local install = vim.tbl_filter(configure, vim.tbl_keys(opts.servers))
      -- if have_mason then
      require('mason-lspconfig').setup {
        -- ensure_installed = vim.list_extend(install, LazyVim.opts('mason-lspconfig.nvim').ensure_installed or {}),
        ensure_installed = install,
        automatic_enable = { exclude = mason_exclude },
      }
      -- end

      -- vim.api.nvim_create_autocmd('LspAttach', {
      --   group = vim.api.nvim_create_augroup('kickstart-lsp-attach', { clear = true }),
      --   callback = function(event)
      --     -- This function resolves a difference between neovim nightly (version 0.11) and stable (version 0.10)
      --     ---@param client vim.lsp.Client
      --     ---@param method vim.lsp.protocol.Method
      --     ---@param bufnr? integer some lsp support methods only in specific files
      --     ---@return boolean
      --     local function client_supports_method(client, method, bufnr)
      --       if vim.fn.has 'nvim-0.11' == 1 then
      --         return client:supports_method(method, bufnr)
      --       else
      --         return client.supports_method(method, { bufnr = bufnr })
      --       end
      --     end
      --
      --     -- The following two autocommands are used to highlight references of the
      --     -- word under your cursor when your cursor rests there for a little while.
      --     --    See `:help CursorHold` for information about when this is executed
      --     --
      --     -- When you move your cursor, the highlights will be cleared (the second autocommand).
      --     local client = vim.lsp.get_client_by_id(event.data.client_id)
      --     if client and client_supports_method(client, vim.lsp.protocol.Methods.textDocument_documentHighlight, event.buf) then
      --       local highlight_augroup = vim.api.nvim_create_augroup('kickstart-lsp-highlight', { clear = false })
      --       vim.api.nvim_create_autocmd({ 'CursorHold', 'CursorHoldI' }, {
      --         buffer = event.buf,
      --         group = highlight_augroup,
      --         callback = vim.lsp.buf.document_highlight,
      --       })
      --
      --       vim.api.nvim_create_autocmd({ 'CursorMoved', 'CursorMovedI' }, {
      --         buffer = event.buf,
      --         group = highlight_augroup,
      --         callback = vim.lsp.buf.clear_references,
      --       })
      --
      --       vim.api.nvim_create_autocmd('LspDetach', {
      --         group = vim.api.nvim_create_augroup('kickstart-lsp-detach', { clear = true }),
      --         callback = function(event2)
      --           vim.lsp.buf.clear_references()
      --           vim.api.nvim_clear_autocmds { group = 'kickstart-lsp-highlight', buffer = event2.buf }
      --         end,
      --       })
      --     end
      --   end,
      -- })
    end),
  },
  -- cmdline tools and lsp servers
  {
    'mason-org/mason.nvim',
    cmd = 'Mason',
    keys = { { '<leader>cm', '<cmd>Mason<cr>', desc = 'Mason' } },
    build = ':MasonUpdate',
    opts_extend = { 'ensure_installed' },
    opts = {
      ensure_installed = {
        'stylua',
        'gofumpt',
        'golines',
        -- 'kotlin-lsp', -- re-enable with plugins/kotlin.lua after upstream issue #243 is fixed
      },
    },
    ---@param opts MasonSettings | {ensure_installed: string[]}
    config = function(_, opts)
      require('mason').setup(opts)
      local mr = require 'mason-registry'
      mr:on('package:install:success', function()
        vim.defer_fn(function()
          -- trigger FileType event to possibly load this newly installed LSP server
          require('lazy.core.handler.event').trigger {
            event = 'FileType',
            buf = vim.api.nvim_get_current_buf(),
          }
        end, 100)
      end)

      mr.refresh(function()
        for _, tool in ipairs(opts.ensure_installed) do
          local p = mr.get_package(tool)
          if not p:is_installed() then
            p:install()
          end
        end
      end)
    end,
  },
  require 'plugins.lsp.typescript-tools',
  require 'plugins.lsp.flutter-tools',
}
