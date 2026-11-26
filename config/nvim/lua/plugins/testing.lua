-- Unified Test Runner (Neotest)
-- Supports C++ (GoogleTest via neotest-gtest) and C#/.NET (xUnit/NUnit/MSTest via neotest-dotnet).
-- Strictly lazy-loaded on <leader>T* keys for zero startup overhead.

return {
  {
    'nvim-neotest/neotest',
    dependencies = {
      'nvim-neotest/nvim-nio',
      'nvim-lua/plenary.nvim',
      'antoinemadec/FixCursorHold.nvim',
      'nvim-treesitter/nvim-treesitter',
      'alfaix/neotest-gtest',
      'Issafalcon/neotest-dotnet',
    },
    keys = {
      { '<leader>Tn', function() require('neotest').run.run() end, desc = 'Test: Run [N]earest' },
      { '<leader>Tf', function() require('neotest').run.run(vim.fn.expand('%')) end, desc = 'Test: Run Current [F]ile' },
      { '<leader>Td', function() require('neotest').run.run({ strategy = 'dap' }) end, desc = 'Test: [D]ebug Nearest (DAP)' },
      { '<leader>Ts', function() require('neotest').summary.toggle() end, desc = 'Test: Toggle [S]ummary' },
      { '<leader>To', function() require('neotest').output.open({ enter = true, auto_close = true }) end, desc = 'Test: Show [O]utput' },
      { '<leader>TO', function() require('neotest').output_panel.toggle() end, desc = 'Test: Toggle [O]utput Panel' },
      { '<leader>TS', function() require('neotest').run.stop() end, desc = 'Test: [S]top' },
    },
    config = function()
      local adapters = {}

      local ok_gtest, gtest = pcall(require, 'neotest-gtest')
      if ok_gtest then
        table.insert(adapters, type(gtest.setup) == 'function' and gtest.setup({}) or gtest({}))
      end

      local ok_dotnet, dotnet = pcall(require, 'neotest-dotnet')
      if ok_dotnet then
        table.insert(adapters, dotnet({
          discovery_root = 'solution',
        }))
      end

      require('neotest').setup({
        adapters = adapters,
        quickfix = {
          enabled = false,
        },
        output = {
          open_on_run = false,
        },
      })
    end,
  },
}
