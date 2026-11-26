-- Quality of Life Plugins
-- Snippets, auto-indent detection, symbols tree, session recovery, search/replace, and Git blame

return {
  -- Guess indentation settings automatically (Guess-indent)
  -- Note: Commenting (gc/gcc) and incremental selection (an/in) are built into Neovim 0.12+
  {
    'NMAC427/guess-indent.nvim',
    opts = {},
  },

  -- Diagnostics Panel (Trouble v3)
  {
    'folke/trouble.nvim',
    version = '^3',
    cmd = 'Trouble',
    dependencies = { 'nvim-tree/nvim-web-devicons' },
    opts = {},
    keys = {
      { '<leader>xx', '<cmd>Trouble diagnostics toggle<CR>', desc = 'Diagnostics (Trouble)' },
      { '<leader>xw', '<cmd>Trouble diagnostics toggle<CR>', desc = 'Workspace Diagnostics' },
      { '<leader>xd', '<cmd>Trouble diagnostics toggle filter.buf=0<CR>', desc = 'Document Diagnostics' },
      { '<leader>xl', '<cmd>Trouble loclist toggle<CR>', desc = 'Location List' },
      { '<leader>xq', '<cmd>Trouble qflist toggle<CR>', desc = 'Quickfix List' },
      { 'gR', '<cmd>Trouble lsp_references toggle<CR>', desc = 'LSP References (Trouble)' },
    },
  },

  -- Symbols Outline (Aerial)
  {
    'stevearc/aerial.nvim',
    dependencies = { 'nvim-treesitter/nvim-treesitter', 'nvim-tree/nvim-web-devicons' },
    opts = {
      layout = { min_width = 30 },
      show_guides = true,
    },
    keys = {
      { '<leader>o', '<cmd>AerialToggle!<CR>', desc = 'Symbols Outline' },
    },
  },

  -- Match word highlights under cursor (Vim-illuminate)
  {
    'RRethy/vim-illuminate',
    event = { 'BufReadPre', 'BufNewFile' },
    config = function()
      require('illuminate').configure {
        delay = 200,
        large_file_cutoff = 2000,
        min_count_to_highlight = 2,
        filetypes_denylist = {
          'NvimTree',
          'neo-tree',
          'TelescopePrompt',
          'help',
          'lazy',
          'mason',
          'qf',
        },
      }

      vim.keymap.set('n', ']r', function() require('illuminate').goto_next_reference(false) end, { desc = 'Next reference' })
      vim.keymap.set('n', '[r', function() require('illuminate').goto_prev_reference(false) end, { desc = 'Prev reference' })
    end,
  },

  -- Git blame details inline (Git-blame)
  {
    'f-person/git-blame.nvim',
    cmd = { 'GitBlameToggle', 'GitBlameEnable', 'GitBlameDisable', 'GitBlameOpenCommitURL' },
    init = function() vim.g.gitblame_enabled = 0 end,
    keys = {
      { '<leader>gb', '<cmd>GitBlameToggle<CR>', desc = 'Git Blame (toggle)' },
    },
  },

  -- Session persistence (Persistence)
  {
    'folke/persistence.nvim',
    event = 'BufReadPre',
    opts = {
      options = { 'buffers', 'curdir', 'tabpages', 'winsize' },
    },
    keys = {
      { '<leader>qs', function() require('persistence').load() end, desc = 'Restore Session' },
      { '<leader>ql', function() require('persistence').load { last = true } end, desc = 'Restore Last Session' },
      { '<leader>qd', function() require('persistence').stop() end, desc = 'Disable Session Saving' },
    },
  },

  -- Project manager with Telescope integration (Project.nvim)
  {
    'coffebar/project.nvim',
    event = 'VimEnter',
    dependencies = { 'nvim-telescope/telescope.nvim' },
    opts = {
      detection_methods = { 'pattern' },
      patterns = { '.git', '*.sln', '*.csproj', 'ProjectSettings', 'compile_commands.json', 'CMakeLists.txt', 'Makefile', 'meson.build' },
      silent_chdir = false,
    },
    config = function(_, opts)
      require('project_nvim').setup(opts)
      require('telescope').load_extension 'projects'
    end,
    keys = {
      { '<leader>sp', '<cmd>Telescope projects<CR>', desc = 'Search Projects' },
    },
  },

  -- Fast interactive search and replace (Grug-Far, replaces nvim-spectre)
  {
    'MagicDuck/grug-far.nvim',
    cmd = 'GrugFar',
    opts = {
      headerMaxWidth = 80,
    },
    keys = {
      {
        '<leader>sR',
        function()
          require('grug-far').open({ transient = true })
        end,
        mode = { 'n', 'x' },
        desc = '[S]earch & [R]eplace (Grug-Far)',
      },
    },
  },

  -- Mini utilities (mini.ai, mini.surround)
  {
    'nvim-mini/mini.nvim',
    config = function()
      require('mini.ai').setup { n_lines = 500 }
      require('mini.surround').setup()
    end,
  },
}
