return {
  {
    'folke/tokyonight.nvim',
    lazy = false,
    priority = 1000,
    opts = { style = 'moon' },
    config = function(_, opts)
      require('tokyonight').setup(opts)
      vim.cmd.colorscheme 'tokyonight-moon'
    end,
  },
  {
    'catppuccin/nvim',
    lazy = true,
    name = 'catppuccin',
    opts = {
      lsp_styles = {
        underlines = {
          errors = { 'undercurl' },
          hints = { 'undercurl' },
          warnings = { 'undercurl' },
          information = { 'undercurl' },
        },
      },
      integrations = {
        aerial = true,
        alpha = true,
        cmp = true,
        dashboard = true,
        flash = true,
        fzf = true,
        grug_far = true,
        gitsigns = true,
        headlines = true,
        illuminate = true,
        indent_blankline = { enabled = true },
        leap = true,
        lsp_trouble = true,
        mason = true,
        mini = true,
        navic = { enabled = true, custom_bg = 'lualine' },
        neotest = true,
        neotree = true,
        noice = true,
        notify = true,
        snacks = true,
        telescope = true,
        treesitter_context = true,
        which_key = true,
      },
    },
    specs = {
      {
        'akinsho/bufferline.nvim',
        optional = true,
        opts = function(_, opts)
          if (vim.g.colors_name or ''):find 'catppuccin' then
            opts.highlights = require('catppuccin.special.bufferline').get_theme()
          end
        end,
      },
    },
  },
}
-- return {
--   'polirritmico/monokai-nightasty.nvim',
--   lazy = false,
--   priority = 1000,
--   keys = {
--     { '<leader>tt', '<Cmd>MonokaiToggleLight<CR>', desc = 'Monokai-Nightasty: Toggle dark/light theme.' },
--
--     {
--       '<leader>bg',
--       function()
--         local opts = require('monokai-nightasty.config').extend()
--         local bg = opts.dark_style_background or 'dark'
--         local new_bg = (bg == 'dark') and 'transparent' or 'dark'
--
--         opts.dark_style_background = new_bg
--         require('monokai-nightasty').load(opts)
--         vim.cmd.colorscheme 'monokai-nightasty'
--
--         vim.notify('Background: ' .. new_bg)
--       end,
--       desc = 'Toggle Monokai-Nightasty transparency',
--     },
--   },
--   ---@module "monokai-nightasty"
--   ---@type monokai.UserConfig
--   opts = {
--     dark_style_background = 'transparent', -- default, dark, transparent, #RRGGBB
--     light_style_background = 'default', -- default, dark, transparent, #RRGGBB
--     color_headers = true, -- Enable header colors for each header level (h1, h2, etc.)
--     lualine_bold = true, -- Lualine a and z sections font width
--     lualine_style = 'default', -- "dark", "light" or "default" (Follows dark/light style)
--     markdown_header_marks = true, -- Add headers marks highlights (the `#` character) to Treesitter highlight query
--     on_highlights = function(highlights, colors)
--       -- You could add styles like bold, underline, italic
--       highlights.TelescopeSelection = { bold = true }
--       highlights.TelescopeBorder = { fg = colors.grey }
--       highlights['@lsp.type.property.lua'] = { fg = colors.fg }
--     end,
--   },
--   config = function(_, opts)
--     local transparent = true
--
--     vim.cmd.colorscheme 'monokai-nightasty'
--     -- local toggle_transparent = function()
--     --   transparent = not transparent
--     --   opts.dark_style_background = transparent and 'transparent' or 'dark'
--     --   require('monokai-nightasty').load(opts)
--     --   vim.cmd.colorscheme 'monokai-nightasty'
--     --   vim.notify('Transparency: ' .. (transparent and 'ON' or 'OFF'))
--     -- end
--     -- vim.keymap.set('n', '<leader>bg', toggle_transparent, { noremap = true, silent = true, desc = 'Toggle background transparency' })
--   end,
-- }
