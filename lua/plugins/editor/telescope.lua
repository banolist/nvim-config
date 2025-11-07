-- See `:help telescope.builtin`
local function builtin()
  return require 'telescope.builtin'
end

return {
  { -- Fuzzy Finder (files, lsp, etc)
    'nvim-telescope/telescope.nvim',
    event = 'VimEnter',
    dependencies = {
      'nvim-lua/plenary.nvim',
      {
        'nvim-telescope/telescope-fzf-native.nvim',
        build = 'make',
        cond = function()
          return vim.fn.executable 'make' == 1
        end,
      },
      { 'nvim-telescope/telescope-ui-select.nvim' },
      { 'nvim-tree/nvim-web-devicons', enabled = vim.g.have_nerd_font },
    },
    keys = {
      { '<leader>sh', builtin().help_tags, desc = '[S]earch [H]elp' },
      { '<leader>sk', builtin().keymaps, desc = '[S]earch [K]eymaps' },
      { '<leader>sf', builtin().find_files, desc = '[S]earch [F]iles' },
      { '<leader>ss', builtin().builtin, desc = '[S]earch [S]elect Telescope' },
      { '<leader>sw', builtin().grep_string, desc = '[S]earch current [W]ord' },
      { '<leader>sg', builtin().live_grep, desc = '[S]earch by [G]rep' },
      { '<leader>sd', builtin().diagnostics, desc = '[S]earch [D]iagnostics' },
      { '<leader>sr', builtin().resume, desc = '[S]earch [R]esume' },
      { '<leader>s.', builtin().oldfiles, desc = '[S]earch Recent Files ("." for repeat)' },
      { '<leader><leader>', builtin().buffers, desc = '[ ] Find existing buffers' },

      -- Slightly advanced example of overriding default behavior and theme
      {
        '<leader>/',
        function()
          -- You can pass additional configuration to Telescope to change the theme, layout, etc.
          builtin().current_buffer_fuzzy_find(require('telescope.themes').get_dropdown {
            winblend = 10,
            previewer = false,
          })
        end,
        desc = '[/] Fuzzily search in current buffer',
      },
      -- It's also possible to pass additional configuration options.
      --  See `:help telescope.builtin.live_grep()` for information about particular keys
      {
        '<leader>s/',
        function()
          builtin().live_grep {
            grep_open_files = true,
            prompt_title = 'Live Grep in Open Files',
          }
        end,
        desc = '[S]earch [/] in Open Files',
      },
      -- Shortcut for searching your Neovim configuration files
      {
        '<leader>sn',
        function()
          builtin().find_files { cwd = vim.fn.stdpath 'config' }
        end,
        desc = '[S]earch [N]eovim files',
      },
    },

    opts = function()
      local actions = require 'telescope.actions'

      local open_with_trouble = function(...)
        return require('trouble.sources.telescope').open(...)
      end
      local find_files_no_ignore = function()
        local action_state = require 'telescope.actions.state'
        local line = action_state.get_current_line()
        LazyVim.pick('find_files', { no_ignore = true, default_text = line })()
      end
      local find_files_with_hidden = function()
        local action_state = require 'telescope.actions.state'
        local line = action_state.get_current_line()
        LazyVim.pick('find_files', { hidden = true, default_text = line })()
      end

      local function find_command()
        if 1 == vim.fn.executable 'rg' then
          return { 'rg', '--files', '--color', 'never', '-g', '!.git' }
        elseif 1 == vim.fn.executable 'fd' then
          return { 'fd', '--type', 'f', '--color', 'never', '-E', '.git' }
        elseif 1 == vim.fn.executable 'fdfind' then
          return { 'fdfind', '--type', 'f', '--color', 'never', '-E', '.git' }
        elseif 1 == vim.fn.executable 'find' and vim.fn.has 'win32' == 0 then
          return { 'find', '.', '-type', 'f' }
        elseif 1 == vim.fn.executable 'where' then
          return { 'where', '/r', '.', '*' }
        end
      end

      return {
        defaults = {
          prompt_prefix = ' ',
          selection_caret = ' ',
          -- open files in the first window that is an actual file.
          -- use the current window if no other window is available.
          get_selection_window = function()
            local wins = vim.api.nvim_list_wins()
            table.insert(wins, 1, vim.api.nvim_get_current_win())
            for _, win in ipairs(wins) do
              local buf = vim.api.nvim_win_get_buf(win)
              if vim.bo[buf].buftype == '' then
                return win
              end
            end
            return 0
          end,
          mappings = {
            i = {
              ['<c-t>'] = open_with_trouble,
              ['<a-t>'] = open_with_trouble,
              ['<a-i>'] = find_files_no_ignore,
              ['<a-h>'] = find_files_with_hidden,
              ['<C-Down>'] = actions.cycle_history_next,
              ['<C-Up>'] = actions.cycle_history_prev,
              ['<C-f>'] = actions.preview_scrolling_down,
              ['<C-b>'] = actions.preview_scrolling_up,
            },
            n = {
              ['q'] = actions.close,
            },
          },
        },
        pickers = {
          find_files = {
            find_command = find_command,
            hidden = true,
          },
        },
        extensions = {
          ['ui-select'] = {
            require('telescope.themes').get_dropdown(),
          },
        },
      }
    end,
    config = function(_, opts)
      require('telescope').setup(opts)

      -- Enable Telescope extensions if they are installed
      pcall(require('telescope').load_extension, 'fzf')
      pcall(require('telescope').load_extension, 'ui-select')
    end,
  },
  -- better vim.ui with telescope
  {
    'stevearc/dressing.nvim',
    lazy = true,
    init = function()
      ---@diagnostic disable-next-line: duplicate-set-field
      vim.ui.select = function(...)
        require('lazy').load { plugins = { 'dressing.nvim' } }
        return vim.ui.select(...)
      end
      ---@diagnostic disable-next-line: duplicate-set-field
      vim.ui.input = function(...)
        require('lazy').load { plugins = { 'dressing.nvim' } }
        return vim.ui.input(...)
      end
    end,
  },
  -- {
  --   "neovim/nvim-lspconfig",
  --   opts = {
  --     servers = {
  --       ["*"] = {
  --         -- stylua: ignore
  --         keys = {
  --           { "gd", function() require("telescope.builtin").lsp_definitions({ reuse_win = true }) end, desc = "Goto Definition", has = "definition" },
  --           { "gr", "<cmd>Telescope lsp_references<cr>", desc = "References", nowait = true },
  --           { "gI", function() require("telescope.builtin").lsp_implementations({ reuse_win = true }) end, desc = "Goto Implementation" },
  --           { "gy", function() require("telescope.builtin").lsp_type_definitions({ reuse_win = true }) end, desc = "Goto T[y]pe Definition" },
  --         },
  --       },
  --     },
  --   },
  -- },
}
