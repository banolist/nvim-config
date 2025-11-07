return {
  -- preview image support
  { '3rd/image.nvim', opts = {
    integrations = {
      html = {
        enabled = true,
      },
      css = {
        enabled = true,
      },
    },
  } },
  {
    'sindrets/diffview.nvim',
    opts = {},
  },
  {
    'nvim-lua/plenary.nvim',
  },
  {
    -- Tmux & split window navigation
    'christoomey/vim-tmux-navigator',
  },
  {
    -- Detect tabstop and shiftwidth automatically
    'tpope/vim-sleuth',
  },
  {
    -- Powerful Git integration for Vim
    'tpope/vim-fugitive',
  },
  {
    -- GitHub integration for vim-fugitive
    'tpope/vim-rhubarb',
  },

  'meain/vim-jsontogo',
}
