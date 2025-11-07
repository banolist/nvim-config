return {
  -- Treesitter is a new parser generator tool that we can
  -- use in Neovim to power faster and more accurate
  -- syntax highlighting.
  {
    'nvim-treesitter/nvim-treesitter',
    branch = 'main',
    build = ':TSUpdate',
    version = false, -- last release is way too old and doesn't work on Windows
    -- build = function()
    --     local TS = require 'nvim-treesitter'
    --     if not TS.get_installed then
    --         LazyVim.error 'Please restart Neovim and run `:TSUpdate` to use the `nvim-treesitter` **main** branch.'
    --         return
    --     end
    --     -- make sure we're using the latest treesitter util
    --     package.loaded['lazyvim.util.treesitter'] = nil
    --     LazyVim.treesitter.build(function()
    --         TS.update(nil, { summary = true })
    --     end)
    -- end,
    -- [[ Configure Treesitter ]] See `:help nvim-treesitter`

    lazy = false,
    cmd = { 'TSUpdate', 'TSInstall', 'TSLog', 'TSUninstall' },
    ---@alias lazyvim.TSFeat { enable?: boolean, disable?: string[] }
    ---@class lazyvim.TSConfig: TSConfig
    opts = {
      auto_install = true,
      highlight = {
        enable = true,
      },
      indent = { enable = true },
      autotag = {
        enable = true,
      },
      folds = { enable = true },
      ensure_installed = {
        'bash',
        'c',
        'html',
        'lua',
        'luadoc',
        'markdown',
        'markdown_inline',
        'query',
        'vim',
        'vimdoc',
        'go',
        'typescript',
        'javascript',
        'rust',
        'yaml',
        'json',
        'json5',
        'css',
        'csv',
        'dockerfile',
        'gotmpl',
      },
    },
    ---@param opts lazyvim.TSConfig
    config = function(_, opts)
      local TS = require 'nvim-treesitter'

      if not TS.get_installed then
        return vim.notify('Please use `:Lazy` and update `nvim-treesitter`', vim.log.levels.ERROR)
      elseif type(opts.ensure_installed) ~= 'table' then
        return vim.notify('`nvim-treesitter` opts.ensure_installed must be a table', vim.log.levels.ERROR)
      end

      TS.setup {
        -- Directory to install parsers and queries to
        install_dir = vim.fn.stdpath 'data' .. '/site',
      }

      local syntax_map = {
        ['tiltfile'] = 'starlark',
      }

      local already_installed = TS.get_installed()
      local parsers_to_install = vim
        .iter(opts.ensure_installed)
        :filter(function(parser)
          return not vim.tbl_contains(already_installed, parser)
        end)
        :totable()
      if #parsers_to_install > 0 then
        TS.install(parsers_to_install)
      end

      local function ts_start(bufnr, parser_name)
        vim.treesitter.start(bufnr, parser_name)
        -- Use regex based syntax-highlighting as fallback as some plugins might need it
        vim.bo[bufnr].syntax = 'ON'
        -- Use treesitter for folds
        vim.wo.foldlevel = 99
        vim.wo.foldmethod = 'expr'
        vim.wo.foldexpr = 'v:lua.vim.treesitter.foldexpr()'
        vim.wo.foldtext = 'v:lua.vim.treesitter.foldtext()'
        -- Use treesitter for indentation
        vim.bo[bufnr].indentexpr = "v:lua.require'nvim-treesitter'.indentexpr()"
      end

      -- Auto-install and start parsers for any buffer
      vim.api.nvim_create_autocmd({ 'FileType' }, {
        desc = 'Enable Treesitter',
        callback = function(event)
          local bufnr = event.buf
          local filetype = event.match

          -- Skip if no filetype
          if filetype == '' then
            return
          end

          -- Get parser name based on filetype
          local lang = vim.tbl_get(syntax_map, filetype)
          if lang == nil then
            lang = filetype
          else
            vim.notify('Using language override ' .. lang)
          end
          local parser_name = vim.treesitter.language.get_lang(lang)
          if not parser_name then
            vim.notify(vim.inspect('No treesitter parser found for filetype: ' .. lang), vim.log.levels.WARN)
            return
          end

          -- Try to get existing parser
          if not vim.tbl_contains(TS.get_available(), parser_name) then
            return
          end

          -- Check if parser is already installed
          if not vim.tbl_contains(already_installed, parser_name) then
            -- If not installed, install parser asynchronously and start treesitter
            vim.notify('Installing parser for ' .. parser_name, vim.log.levels.INFO)
            TS.install({ parser_name }):await(function()
              ts_start(bufnr, parser_name)
            end)
            return
          end

          -- Start treesitter for this buffer
          ts_start(bufnr, parser_name)
        end,
      })

      --  helm dialect
      -- local parser_config = require('nvim-treesitter.parsers').get_parser_configs()
      -- parser_config.helm = {
      --   install_info = {
      --     url = 'https://github.com/ngalaiko/tree-sitter-go-template',
      --     files = { 'src/parser.c', 'src/scanner.c' },
      --     branch = 'main',
      --     generate_requires_npm = false,
      --     requires_generate_from_grammar = false,
      --   },
      --   filetype = 'helm',
      -- }
    end,
  },
  {
    'nvim-treesitter/nvim-treesitter-textobjects',
    branch = 'main',
    event = 'VeryLazy',
    opts = {
      move = {
        enable = true,
        set_jumps = true, -- whether to set jumps in the jumplist
        -- LazyVim extention to create buffer-local keymaps
        keys = {
          goto_next_start = { [']f'] = '@function.outer', [']c'] = '@class.outer', [']a'] = '@parameter.inner' },
          goto_next_end = { [']F'] = '@function.outer', [']C'] = '@class.outer', [']A'] = '@parameter.inner' },
          goto_previous_start = { ['[f'] = '@function.outer', ['[c'] = '@class.outer', ['[a'] = '@parameter.inner' },
          goto_previous_end = { ['[F'] = '@function.outer', ['[C'] = '@class.outer', ['[A'] = '@parameter.inner' },
        },
      },
    },
    config = function(_, opts)
      local TS = require 'nvim-treesitter-textobjects'
      if not TS.setup then
        vim.notify('Please use `:Lazy` and update `nvim-treesitter`', vim.log.levels.ERROR)
        return
      end
      TS.setup(opts)

      local function attach(buf)
        local ft = vim.bo[buf].filetype
        if not (vim.tbl_get(opts, 'move', 'enable') and require('nvim-treesitter').get_installed(ft, 'textobjects')) then
          return
        end
        ---@type table<string, table<string, string>>
        local moves = vim.tbl_get(opts, 'move', 'keys') or {}

        for method, keymaps in pairs(moves) do
          for key, query in pairs(keymaps) do
            local queries = type(query) == 'table' and query or { query }
            local parts = {}
            for _, q in ipairs(queries) do
              local part = q:gsub('@', ''):gsub('%..*', '')
              part = part:sub(1, 1):upper() .. part:sub(2)
              table.insert(parts, part)
            end
            local desc = table.concat(parts, ' or ')
            desc = (key:sub(1, 1) == '[' and 'Prev ' or 'Next ') .. desc
            desc = desc .. (key:sub(2, 2) == key:sub(2, 2):upper() and ' End' or ' Start')
            if not (vim.wo.diff and key:find '[cC]') then
              vim.keymap.set({ 'n', 'x', 'o' }, key, function()
                require('nvim-treesitter-textobjects.move')[method](query, 'textobjects')
              end, {
                buffer = buf,
                desc = desc,
                silent = true,
              })
            end
          end
        end
      end

      vim.api.nvim_create_autocmd('FileType', {
        group = vim.api.nvim_create_augroup('lazyvim_treesitter_textobjects', { clear = true }),
        callback = function(ev)
          attach(ev.buf)
        end,
      })
      vim.tbl_map(attach, vim.api.nvim_list_bufs())
    end,
  },

  -- Automatically add closing tags for HTML and JSX
  {
    'windwp/nvim-ts-autotag',
    -- event = 'LazyFile',
    opts = {},
  },
}
