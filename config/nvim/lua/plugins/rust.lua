-- Rust and Cargo Specific Configurations
-- Sets up Rustaceanvim (rust-analyzer, debugging with codelldb, runnables)
-- and Crates.nvim for Cargo.toml dependency management

return {
  -- Comprehensive Rust Development Plugin (Rustaceanvim)
  {
    'mrcjkb/rustaceanvim',
    version = '^5',
    lazy = false,
    ft = { 'rust' },
    init = function()
      -- Configure rustaceanvim before it loads
      vim.g.rustaceanvim = {
        server = {
          on_attach = function(client, bufnr)
            local map = function(keys, func, desc)
              vim.keymap.set('n', keys, func, { buffer = bufnr, desc = 'Rust: ' .. desc })
            end

            -- Rust specific actions
            map('<leader>rr', function() vim.cmd.RustLsp('runnables') end, '[R]unnables')
            map('<leader>rd', function() vim.cmd.RustLsp('debuggables') end, '[D]ebuggables')
            map('<leader>re', function() vim.cmd.RustLsp('explainError') end, '[E]xplain Error')
            map('<leader>rm', function() vim.cmd.RustLsp('expandMacro') end, 'Expand [M]acro')
            map('<leader>rc', function() vim.cmd.RustLsp('openCargo') end, 'Open [C]argo.toml')
            map('<leader>rp', function() vim.cmd.RustLsp('parentModule') end, 'Open [P]arent Module')
            map('<leader>ro', function() vim.cmd.RustLsp('openDocs') end, 'Open Docs.rs')
            map('<leader>rt', function() vim.cmd.RustLsp('testables') end, 'Run [T]ests')
            map('<leader>rh', function() vim.cmd.RustLsp({ 'hover', 'actions' }) end, '[H]over Actions')
            map('<leader>ra', function() vim.cmd.RustLsp('codeAction') end, 'Code [A]ction')
          end,
          default_settings = {
            ['rust-analyzer'] = {
              cargo = {
                allFeatures = true,
                loadOutDirsFromCheck = true,
                buildScripts = {
                  enable = true,
                },
              },
              -- Run Clippy on save for deeper warnings
              checkOnSave = true,
              check = {
                command = 'clippy',
                extraArgs = { '--no-deps' },
              },
              procMacro = {
                enable = true,
                ignored = {
                  ['async-trait'] = { 'async_trait' },
                  ['napi-derive'] = { 'napi' },
                  ['async-recursion'] = { 'async_recursion' },
                },
              },
              inlayHints = {
                bindingModeHints = { enable = false },
                chainingHints = { enable = true },
                closingBraceHints = { enable = true, minLines = 25 },
                closureReturnTypeHints = { enable = 'never' },
                lifetimeElisionHints = { enable = 'never', useParameterNames = false },
                typeHints = { enable = true },
              },
            },
          },
        },
        dap = {
          adapter = (function()
            local has_mason_registry, mason_registry = pcall(require, 'mason-registry')
            if has_mason_registry and mason_registry.has_package('codelldb') then
              local codelldb = mason_registry.get_package('codelldb')
              if codelldb:is_installed() then
                local extension_path = codelldb:get_install_path() .. '/extension/'
                local codelldb_path = extension_path .. 'adapter/codelldb'
                local liblldb_path = extension_path .. 'lldb/lib/liblldb' .. (jit.os == 'Windows' and '.dll' or '.so')
                return require('rustaceanvim.config').get_codelldb_adapter(codelldb_path, liblldb_path)
              end
            end
            return nil
          end)(),
        },
      }
    end,
  },

  -- Cargo.toml Dependency Management (Crates.nvim)
  {
    'saecki/crates.nvim',
    event = { 'BufRead Cargo.toml' },
    opts = {
      lsp = {
        enabled = true,
        actions = true,
        completion = true,
        hover = true,
      },
    },
    config = function(_, opts)
      local crates = require('crates')
      crates.setup(opts)

      vim.api.nvim_create_autocmd('BufRead', {
        pattern = 'Cargo.toml',
        callback = function(event)
          local bmap = function(keys, func, desc)
            vim.keymap.set('n', keys, func, { buffer = event.buf, desc = 'Crates: ' .. desc })
          end

          bmap('<leader>Ct', crates.toggle, '[T]oggle Info')
          bmap('<leader>Cr', crates.reload, '[R]eload')
          bmap('<leader>Cv', crates.show_versions_popup, 'Show [V]ersions')
          bmap('<leader>Cf', crates.show_features_popup, 'Show [F]eatures')
          bmap('<leader>Cd', crates.show_dependencies_popup, 'Show [D]ependencies')
          bmap('<leader>Cu', crates.update_crate, '[U]pdate Crate')
          bmap('<leader>CU', crates.update_all_crates, '[U]pgrade All Crates')
          bmap('<leader>Ch', crates.open_homepage, 'Open [H]omepage')
          bmap('<leader>CD', crates.open_documentation, 'Open [D]ocumentation')
        end,
      })
    end,
  },
}
