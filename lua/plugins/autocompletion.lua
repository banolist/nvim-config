return { -- Autocompletion
  'saghen/blink.cmp',
  event = 'VimEnter',
  version = '1.*',
  dependencies = {
    {
      'milanglacier/minuet-ai.nvim',
      config = function()
        require('minuet').setup {
          blink = {
            enable_auto_complete = true,
          },
          provider = 'openai_compatible',
          n_completions = 2,
          request_timeout = 2.5,
          throttle = 1500, -- Increase to reduce costs and avoid rate limits
          debounce = 600, -- Increase to reduce costs and avoid rate limits
          provider_options = {
            openai_compatible = {
              api_key = 'OPENROUTER_API_KEY',
              end_point = 'https://openrouter.ai/api/v1/chat/completions',
              model = 'deepseek/deepseek-chat-v3-0324',
              name = 'Openrouter',
              optional = {
                max_tokens = 56,
                top_p = 0.9,
                provider = {
                  -- Prioritize throughput for faster completion
                  sort = 'throughput',
                },
              },
            },
          },
        }
      end,
    },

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
        {
          'rafamadriz/friendly-snippets',
          config = function()
            require('luasnip.loaders.from_vscode').lazy_load()
            require('luasnip.loaders.from_vscode').lazy_load { paths = vim.fn.stdpath 'config' .. '/snippets/' }
          end,
        },
      },
      opts = {},
    },
    'folke/lazydev.nvim',
    'mikavilpas/blink-ripgrep.nvim',
    'folke/snacks.nvim',
    'moyiz/blink-emoji.nvim',
    'echasnovski/mini.icons',
  },
  config = function()
    --- @module 'blink.cmp'
    --- @type blink.cmp.Config
    local config = {
      keymap = {
        -- -- For an understanding of why the 'default' preset is recommended,
        -- you will need to read `:help ins-completion`
        -- -- All presets have the following mappings:
        -- <tab>/<s-tab>: move to right/left of your snippet expansion
        -- <c-space>: Open menu or open docs if already open
        -- <c-n>/<c-p> or <up>/<down>: Select next/previous item
        -- <c-e>: Hide menu
        -- <c-k>: Toggle signature help
        -- See :h blink-cmp-config-keymap for defining your own keymap
        preset = 'default',
        -- ['<Tab>'] = { 'accept', 'fallback' },
        -- -- If completion hasn't been triggered yet, insert the first suggestion; if it has, cycle to the next suggestion.
        -- ['<Tab>'] = {
        --   function(cmp)
        --     local has_words_before = function()
        --       local col = vim.api.nvim_win_get_cursor(0)[2]
        --       if col == 0 then
        --         return false
        --       end
        --       local line = vim.api.nvim_get_current_line()
        --       return line:sub(col, col):match '%s' == nil
        --     end
        --     if has_words_before() then
        --       return cmp.insert_next()
        --     end
        --   end,
        --   'fallback',
        -- },
        -- -- Navigate to the previous suggestion or cancel completion if currently on the first one.
        -- ['<S-Tab>'] = { 'insert_prev' },
        -- ['.'] = {
        --   function(cmp)
        --     if cmp.is_visible() then
        --       cmp.accept()
        --     end
        --     vim.api.nvim_feedkeys('.', 'n', false)
        --   end,
        -- },
        --
        -- For more advanced Luasnip keymaps (e.g. selecting choice nodes, expansion) see:
        --    https://github.com/L3MON4D3/LuaSnip?tab=readme-ov-file#keymaps
        -- Manually invoke minuet completion.
        ['<A-y>'] = require('minuet').make_blink_map(),
        ghost_text = { enabled = true },
      },

      appearance = {
        -- 'mono' (default) for 'Nerd Font Mono' or 'normal' for 'Nerd Font'
        -- Adjusts spacing to ensure icons are aligned
        nerd_font_variant = 'mono',
      },

      completion = {
        -- By default, you may press `<c-space>` to show the documentation.
        -- Optionally, set `auto_show = true` to show the documentation after a delay.
        documentation = { auto_show = true, auto_show_delay_ms = 500 },
        trigger = {
          show_on_keyword = true,
          show_on_trigger_character = true,
          show_on_insert_on_trigger_character = true,
          prefetch_on_insert = false, -- setted for minuet-ai
        },
        accept = {
          -- Write completions to the `.` register
          dot_repeat = true,
          -- Create an undo point when accepting a completion item
          create_undo_point = true,
          -- How long to wait for the LSP to resolve the item with additional information before continuing as-is
          resolve_timeout_ms = 100,
          -- Experimental auto-brackets support
          auto_brackets = {
            -- Whether to auto-insert brackets for functions
            enabled = true,
            -- Default brackets to use for unknown languages
            default_brackets = { '(', ')' },
            -- Overrides the default blocked filetypes
            override_brackets_for_filetypes = {},
            -- Synchronously use the kind of the item to determine if brackets should be added
            kind_resolution = {
              enabled = true,
              blocked_filetypes = { 'typescriptreact', 'javascriptreact', 'vue' },
            },
            -- Asynchronously use semantic token to determine if brackets should be added
            semantic_token_resolution = {
              enabled = true,
              blocked_filetypes = { 'java' },
              -- How long to wait for semantic tokens to return before assuming no brackets should be added
              timeout_ms = 400,
            },
          },
          -- ghost_text ={
          --   enabled = true
          -- }
        },
        menu = {
          draw = {
            treesitter = { 'lsp' },
            columns = { { 'kind_icon', 'label', 'label_description', gap = 1 }, { 'source_name' } },
            components = {
              kind_icon = {
                text = function(ctx)
                  local kind_icon, _, _ = require('mini.icons').get('lsp', ctx.kind)
                  return kind_icon
                end,
                -- (optional) use highlights from mini.icons
                highlight = function(ctx)
                  local _, hl, _ = require('mini.icons').get('lsp', ctx.kind)
                  return hl
                end,
              },
              kind = {
                -- (optional) use highlights from mini.icons
                highlight = function(ctx)
                  local _, hl, _ = require('mini.icons').get('lsp', ctx.kind)
                  return hl
                end,
              },
              -- label_description = {
              --   text = function(ctx)
              --     -- Возьмем данные из `detail` или другого поля completion_item
              --     return ctx.label_detail
              --   end,
              --   highlight = 'Comment', -- Опционально: задайте подсветку
              -- },
            },
          },
        },
      },

      sources = {
        default = { 'lsp', 'path', 'snippets', 'lazydev', 'ripgrep', 'buffer', 'minuet' },
        providers = {
          lazydev = { module = 'lazydev.integrations.blink', score_offset = 50 },
          ripgrep = {
            module = 'blink-ripgrep',
            name = 'Ripgrep',
            -- the options below are optional, some default values are shown
            ---@module "blink-ripgrep"
            ---@type blink-ripgrep.Options
            opts = {
              -- For many options, see `rg --help` for an exact description of
              -- the values that ripgrep expects.

              -- the minimum length of the current word to start searching
              -- (if the word is shorter than this, the search will not start)
              prefix_min_len = 3,

              -- The number of lines to show around each match in the preview
              -- (documentation) window. For example, 5 means to show 5 lines
              -- before, then the match, and another 5 lines after the match.
              context_size = 5,

              -- The maximum file size of a file that ripgrep should include in
              -- its search. Useful when your project contains large files that
              -- might cause performance issues.
              -- Examples:
              -- "1024" (bytes by default), "200K", "1M", "1G", which will
              -- exclude files larger than that size.
              max_filesize = '1M',

              -- Specifies how to find the root of the project where the ripgrep
              -- search will start from. Accepts the same options as the marker
              -- given to `:h vim.fs.root()` which offers many possibilities for
              -- configuration. If none can be found, defaults to Neovim's cwd.
              --
              -- Examples:
              -- - ".git" (default)
              -- - { ".git", "package.json", ".root" }
              project_root_marker = '.git',

              -- Enable fallback to neovim cwd if project_root_marker is not
              -- found. Default: `true`, which means to use the cwd.
              project_root_fallback = true,

              -- The casing to use for the search in a format that ripgrep
              -- accepts. Defaults to "--ignore-case". See `rg --help` for all the
              -- available options ripgrep supports, but you can try
              -- "--case-sensitive" or "--smart-case".
              search_casing = '--ignore-case',

              -- (advanced) Any additional options you want to give to ripgrep.
              -- See `rg -h` for a list of all available options. Might be
              -- helpful in adjusting performance in specific situations.
              -- If you have an idea for a default, please open an issue!
              --
              -- Not everything will work (obviously).
              additional_rg_options = {},

              -- When a result is found for a file whose filetype does not have a
              -- treesitter parser installed, fall back to regex based highlighting
              -- that is bundled in Neovim.
              fallback_to_regex_highlighting = true,

              -- Absolute root paths where the rg command will not be executed.
              -- Usually you want to exclude paths using gitignore files or
              -- ripgrep specific ignore files, but this can be used to only
              -- ignore the paths in blink-ripgrep.nvim, maintaining the ability
              -- to use ripgrep for those paths on the command line. If you need
              -- to find out where the searches are executed, enable `debug` and
              -- look at `:messages`.
              ignore_paths = {},

              -- Any additional paths to search in, in addition to the project
              -- root. This can be useful if you want to include dictionary files
              -- (/usr/share/dict/words), framework documentation, or any other
              -- reference material that is not available within the project
              -- root.
              additional_paths = {},

              -- Keymaps to toggle features on/off. This can be used to alter
              -- the behavior of the plugin without restarting Neovim. Nothing
              -- is enabled by default. Requires folke/snacks.nvim.
              toggles = {
                -- The keymap to toggle the plugin on and off from blink
                -- completion results. Example: "<leader>tg"
                on_off = nil,
              },

              -- Features that are not yet stable and might change in the future.
              -- You can enable these to try them out beforehand, but be aware
              -- that they might change. Nothing is enabled by default.
              future_features = {
                backend = {
                  -- The backend to use for searching. Defaults to "ripgrep".
                  -- Available options:
                  -- - "ripgrep", always use ripgrep
                  -- - "gitgrep", always use git grep
                  -- - "gitgrep-or-ripgrep", use git grep if possible, otherwise
                  --   ripgrep
                  use = 'ripgrep',
                },
              },

              -- Show debug information in `:messages` that can help in
              -- diagnosing issues with the plugin.
              debug = false,
            },

            -- (optional) customize how the results are displayed. Many options
            -- are available - make sure your lua LSP is set up so you get
            -- autocompletion help
            -- transform_items = function(_, items)
            --   for _, item in ipairs(items) do
            --     -- example: append a description to easily distinguish rg results
            --     item.labelDetails = {
            --       description = '(rg)',
            --     }
            --   end
            --   return items
            -- end,
          },
          lsp = {
            score_offset = 75, -- Максимальный приоритет для LSP
          },
          buffer = {
            score_offset = -50, -- Понижаем вес buffer
          },
          minuet = {
            name = 'minuet',
            module = 'minuet.blink',
            async = true,
            -- Should match minuet.config.request_timeout * 1000,
            -- since minuet.config.request_timeout is in seconds
            timeout_ms = 3000,
            score_offset = 100, -- Gives minuet higher priority among suggestions
          },
        },
      },

      snippets = { preset = 'luasnip' },

      -- Blink.cmp includes an optional, recommended rust fuzzy matcher,
      -- which automatically downloads a prebuilt binary when enabled.
      --
      -- By default, we use the Lua implementation instead, but you may enable
      -- the rust implementation via `'prefer_rust_with_warning'`
      --
      -- See :h blink-cmp-config-fuzzy for more information
      fuzzy = {
        implementation = 'prefer_rust_with_warning',
        sorts = {
          'exact',
          'score',
          'sort_text',
        },
      },

      cmdline = {
        enabled = true,
        keymap = { preset = 'default' },
        completion = {
          trigger = {
            show_on_blocked_trigger_characters = {},
            show_on_x_blocked_trigger_characters = {},
          },
          list = {
            selection = {
              -- When `true`, will automatically select the first item in the completion list
              preselect = true,
              -- When `true`, inserts the completion item automatically when selecting it
              auto_insert = true,
            },
          },
          -- Whether to automatically show the window when new completion items are available
          menu = { auto_show = false },
          -- Displays a preview of the selected item on the current line
          ghost_text = { enabled = true },
        },
      },

      -- Shows a signature help window while you type arguments for a function
      signature = { enabled = true },
    }
    require('blink-cmp').setup(config)
  end,
}
