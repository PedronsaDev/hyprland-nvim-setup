-- C# and Unity Engine Configurations
-- Roslyn LSP via roslyn.nvim (broad Unity .sln detection, multi-solution switching, source decompilation)
-- .NET workflow (build, run, test, NuGet, netcoredbg hooks) via easy-dotnet.nvim
-- Strictly lazy-loaded on C#/.NET filetypes so C++ sessions pay zero startup cost.

return {
  -- Roslyn Language Server (Microsoft official C# LSP)
  {
    'seblyng/roslyn.nvim',
    ft = { 'cs', 'razor', 'cshtml' },
    cmd = { 'Roslyn' },
    init = function()
      -- Configure Roslyn server settings via Neovim 0.12 native vim.lsp.config
      vim.lsp.config('roslyn', {
        settings = {
          ['csharp|inlay_hints'] = {
            csharp_enable_inlay_hints_for_implicit_object_creation = true,
            csharp_enable_inlay_hints_for_implicit_variable_types = true,
            csharp_enable_inlay_hints_for_lambda_parameter_types = true,
            csharp_enable_inlay_hints_for_types = true,
            dotnet_enable_inlay_hints_for_indexer_parameters = true,
            dotnet_enable_inlay_hints_for_literal_parameters = true,
            dotnet_enable_inlay_hints_for_object_creation_parameters = true,
            dotnet_enable_inlay_hints_for_other_parameters = true,
            dotnet_enable_inlay_hints_for_parameters = true,
            dotnet_suppress_inlay_hints_for_parameters_that_differ_only_by_suffix = true,
            dotnet_suppress_inlay_hints_for_parameters_that_match_argument_name = true,
            dotnet_suppress_inlay_hints_for_parameters_that_match_method_intent = true,
          },
          ['csharp|code_lens'] = {
            dotnet_enable_references_code_lens = true,
            dotnet_enable_tests_code_lens = true,
          },
          ['csharp|completion'] = {
            dotnet_show_completion_items_from_unimported_namespaces = true,
            dotnet_show_name_completion_suggestions = true,
          },
          ['csharp|background_analysis'] = {
            -- Keep analysis scoped to open files for snappy performance in large Unity solutions
            dotnet_analyzer_diagnostics_scope = 'openFiles',
            dotnet_compiler_diagnostics_scope = 'openFiles',
          },
        },
      })
    end,
    opts = {
      broad_search = true, -- Search upward for Unity / multi-project .sln files
      lock_target = false,
    },
    keys = {
      { '<leader>dS', '<cmd>Roslyn target<CR>', ft = { 'cs', 'razor', 'cshtml' }, desc = 'Dotnet: Switch [S]olution Target' },
    },
  },

  -- .NET Project, Build, Run, Test & NuGet Companion (Easy-Dotnet)
  {
    'GustavEikaas/easy-dotnet.nvim',
    ft = { 'cs', 'csproj', 'sln', 'slnx', 'fs', 'vb' },
    cmd = { 'Dotnet' },
    dependencies = {
      'nvim-lua/plenary.nvim',
      'nvim-telescope/telescope.nvim',
    },
    opts = {
      -- Let roslyn.nvim exclusively own the Roslyn LSP to avoid duplicate language servers
      lsp = {
        enabled = false,
      },
      picker = 'telescope',
    },
    keys = {
      { '<leader>dd', '<cmd>Dotnet<CR>', desc = 'Dotnet: Command Menu' },
      { '<leader>db', '<cmd>Dotnet build<CR>', desc = 'Dotnet: [B]uild' },
      { '<leader>dr', '<cmd>Dotnet run<CR>', desc = 'Dotnet: [R]un' },
      { '<leader>dt', '<cmd>Dotnet testrunner<CR>', desc = 'Dotnet: [T]est Runner' },
      { '<leader>dp', '<cmd>Dotnet add package<CR>', desc = 'Dotnet: Add NuGet [P]ackage' },
      { '<leader>do', '<cmd>Dotnet outdated<CR>', desc = 'Dotnet: [O]utdated Packages' },
    },
  },
}
