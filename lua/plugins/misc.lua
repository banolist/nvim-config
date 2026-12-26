return {
  -- preview image support

  {
    'sindrets/diffview.nvim',
    opts = {},
    keys = {
      { '<leader>gd', '<cmd>DiffviewOpen<cr>', desc = 'Git Diff' },
      { '<leader>gq', '<cmd>DiffviewClose<cr>', desc = 'Git Diff Close' },
    },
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
