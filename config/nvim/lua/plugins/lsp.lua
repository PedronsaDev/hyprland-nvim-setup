-- LSP configurations
-- Manages Mason, LSPs, autoformatting, and C++ extensions

return {
  -- Main LSP Config
  {
    'neovim/nvim-lspconfig',
    dependencies = {
      -- Mason for downloading servers
      { 'mason-org/mason.nvim', opts = {} },
      'mason-org/mason-lspconfig.nvim',
      'WhoIsSethDaniel/mason-tool-installer.nvim',

      -- Nice status messages for LSP actions
      { 'j-hui/fidget.nvim', opts = {} },
    },
    config = function()
      -- Set up beautiful, clean diagnostics signs & inline virtual text
      vim.diagnostic.config({
        virtual_text = {
          prefix = '●',
          spacing = 4,
        },
        signs = {
          text = {
            [vim.diagnostic.severity.ERROR] = ' ',
            [vim.diagnostic.severity.WARN] = ' ',
            [vim.diagnostic.severity.INFO] = ' ',
            [vim.diagnostic.severity.HINT] = ' ',
          },
        },
        float = {
          border = 'single',
          source = true,
        },
      })

      -- Suppress false-positive Unity warnings (unused event methods & serialized fields)
      local ignored_unity_codes = {
        ['IDE0051'] = true, -- Private member is unused (Awake, Start, Update, OnCollisionEnter, etc.)
        ['IDE0052'] = true, -- Private member is unread/unwritten
        ['IDE0044'] = true, -- Make field readonly (serialized fields)
        ['CS0169'] = true,  -- Field is never used (serialized fields)
        ['CS0414'] = true,  -- Field is assigned but its value is never used
        ['IDE0130'] = true, -- Namespace does not match folder structure (Unity package/folder convention)
      }

      -- 1) Push diagnostics (textDocument/publishDiagnostics)
      local orig_publish = vim.lsp.handlers['textDocument/publishDiagnostics']
      vim.lsp.handlers['textDocument/publishDiagnostics'] = function(err, result, ctx, config)
        if result and result.diagnostics then
          local filtered = {}
          for _, diag in ipairs(result.diagnostics) do
            if not (diag.code and ignored_unity_codes[tostring(diag.code)]) then
              table.insert(filtered, diag)
            end
          end
          result.diagnostics = filtered
        end
        return orig_publish(err, result, ctx, config)
      end

      -- 2) Pull diagnostics (textDocument/diagnostic handled by vim.lsp.diagnostic.on_diagnostic in Neovim 0.10+)
      local orig_on_diagnostic = vim.lsp.diagnostic.on_diagnostic
      vim.lsp.diagnostic.on_diagnostic = function(error, result, ctx)
        if result and result.items then
          local filtered = {}
          for _, diag in ipairs(result.items) do
            if not (diag.code and ignored_unity_codes[tostring(diag.code)]) then
              table.insert(filtered, diag)
            end
          end
          result.items = filtered
        end
        if result and result.relatedDocuments then
          for _, related_result in pairs(result.relatedDocuments) do
            if related_result and related_result.items then
              local filtered = {}
              for _, diag in ipairs(related_result.items) do
                if not (diag.code and ignored_unity_codes[tostring(diag.code)]) then
                  table.insert(filtered, diag)
                end
              end
              related_result.items = filtered
            end
          end
        end
        return orig_on_diagnostic(error, result, ctx)
      end

      -- Autocmd on LspAttach
      vim.api.nvim_create_autocmd('LspAttach', {
        group = vim.api.nvim_create_augroup('custom-lsp-attach', { clear = true }),
        callback = function(event)
          local buf = event.buf
          local client = vim.lsp.get_client_by_id(event.data.client_id)

          local map = function(keys, func, desc, mode)
            mode = mode or 'n'
            vim.keymap.set(mode, keys, func, { buf = buf, desc = 'LSP: ' .. desc })
          end

          -- Standard LSP mappings
          map('K', vim.lsp.buf.hover, 'Hover Documentation')
          map('gK', vim.lsp.buf.signature_help, 'Signature Help')
          map('<C-k>', vim.lsp.buf.signature_help, 'Signature Help', 'i')
          map('grn', vim.lsp.buf.rename, '[R]e[n]ame')
          map('gra', vim.lsp.buf.code_action, '[C]ode [A]ction', { 'n', 'x' })
          map('<leader>ca', vim.lsp.buf.code_action, '[C]ode [A]ction', { 'n', 'x' })
          map('grD', vim.lsp.buf.declaration, '[G]oto [D]eclaration')
          map('grc', vim.lsp.buf.incoming_calls, '[C]all Hierarchy (Incoming)')
          map('grC', vim.lsp.buf.outgoing_calls, '[C]all Hierarchy (Outgoing)')

          -- Telescope-based LSP mappings (if telescope is loaded)
          local has_telescope, builtin = pcall(require, 'telescope.builtin')
          if has_telescope then
            map('grd', builtin.lsp_definitions, '[G]oto [D]efinition')
            map('<F12>', builtin.lsp_definitions, '[G]oto [D]efinition (Rider)')
            map('grr', builtin.lsp_references, '[G]oto [R]eferences')
            map('gri', builtin.lsp_implementations, '[G]oto [I]mplementation')
            map('<C-F12>', builtin.lsp_implementations, '[G]oto [I]mplementation (Rider)')
            map('grt', builtin.lsp_type_definitions, '[G]oto [T]ype Definition')
            map('gO', builtin.lsp_document_symbols, 'Document Symbols')
            map('gW', builtin.lsp_dynamic_workspace_symbols, 'Workspace Symbols')
          else
            map('grd', vim.lsp.buf.definition, '[G]oto [D]efinition')
            map('<F12>', vim.lsp.buf.definition, '[G]oto [D]efinition (Rider)')
            map('grr', vim.lsp.buf.references, '[G]oto [R]eferences')
            map('gri', vim.lsp.buf.implementation, '[G]oto [I]mplementation')
            map('<C-F12>', vim.lsp.buf.implementation, '[G]oto [I]mplementation (Rider)')
            map('grt', vim.lsp.buf.type_definition, '[G]oto [T]ype Definition')
          end


          -- Highlight symbols under cursor
          if client and client:supports_method('textDocument/documentHighlight', buf) then
            local highlight_augroup = vim.api.nvim_create_augroup('custom-lsp-highlight', { clear = false })
            vim.api.nvim_create_autocmd({ 'CursorHold', 'CursorHoldI' }, {
              buf = buf,
              group = highlight_augroup,
              callback = vim.lsp.buf.document_highlight,
            })

            vim.api.nvim_create_autocmd({ 'CursorMoved', 'CursorMovedI' }, {
              buf = buf,
              group = highlight_augroup,
              callback = vim.lsp.buf.clear_references,
            })

            vim.api.nvim_create_autocmd('LspDetach', {
              group = vim.api.nvim_create_augroup('custom-lsp-detach', { clear = true }),
              callback = function(event2)
                vim.lsp.buf.clear_references()
                vim.api.nvim_clear_autocmds { group = 'custom-lsp-highlight', buf = event2.buf }
              end,
            })
          end

          -- Inlay hints toggle
          if client and client:supports_method('textDocument/inlayHint', buf) then
            map('<leader>th', function()
              vim.lsp.inlay_hint.enable(not vim.lsp.inlay_hint.is_enabled { bufnr = buf }, { bufnr = buf })
            end, '[T]oggle Inlay [H]ints')
          end

          -- Native Neovim 0.12 CodeLens (use built-in `grx` to run lens under cursor)
          if client and client:supports_method('textDocument/codeLens', buf) then
            vim.lsp.codelens.enable(true, { bufnr = buf })
          end

          -- Clangd: Auto-add missing #includes across the current C/C++ buffer
          if client and client.name == 'clangd' then
            map('<leader>ci', function()
              local diagnostics = vim.diagnostic.get(buf)
              local lsp_diags = {}
              for _, d in ipairs(diagnostics) do
                local lsp_diag = d.user_data and d.user_data.lsp
                if lsp_diag then
                  table.insert(lsp_diags, lsp_diag)
                end
              end

              if #lsp_diags == 0 then
                vim.notify('No missing includes found', vim.log.levels.INFO, { title = 'clangd' })
                return
              end

              local last_line = vim.api.nvim_buf_line_count(buf) - 1
              local last_col = #(vim.api.nvim_buf_get_lines(buf, last_line, last_line + 1, false)[1] or '')
              local params = {
                textDocument = vim.lsp.util.make_text_document_params(buf),
                range = {
                  start = { line = 0, character = 0 },
                  ['end'] = { line = last_line, character = last_col },
                },
                context = {
                  diagnostics = lsp_diags,
                  only = { 'quickfix' },
                },
              }

              client:request('textDocument/codeAction', params, function(err, actions)
                if err or not actions or #actions == 0 then
                  vim.notify('No missing include fixes available', vim.log.levels.INFO, { title = 'clangd' })
                  return
                end

                -- 1) Fix undeclared-symbol includes first (e.g. "Include <utility> for symbol std::exchange")
                -- so clangd error-recovery doesn't pull in internal headers via IncludeCleaner
                local combined_changes = {}
                local seen_edits = {}
                local include_fixes = 0

                for _, action in ipairs(actions) do
                  local title = action.title or ''
                  if title:match('^Include [<"][^>"]+[>"]') and action.edit and action.edit.changes then
                    for uri, edits in pairs(action.edit.changes) do
                      combined_changes[uri] = combined_changes[uri] or {}
                      for _, edit in ipairs(edits) do
                        local key = uri .. '\0' .. (edit.newText or '')
                        if not seen_edits[key] then
                          seen_edits[key] = true
                          table.insert(combined_changes[uri], edit)
                          include_fixes = include_fixes + 1
                        end
                      end
                    end
                  end
                end

                if include_fixes > 0 then
                  vim.lsp.util.apply_workspace_edit({ changes = combined_changes }, client.offset_encoding)
                  vim.notify(('Added %d missing include(s)'):format(include_fixes), vim.log.levels.INFO, { title = 'clangd' })
                  return
                end

                -- 2) Otherwise apply clangd IncludeCleaner's bulk "add all missing includes" action
                for _, action in ipairs(actions) do
                  if action.title == 'add all missing includes' and action.edit then
                    vim.lsp.util.apply_workspace_edit(action.edit, client.offset_encoding)
                    vim.notify('Added all missing includes', vim.log.levels.INFO, { title = 'clangd' })
                    return
                  end
                end

                vim.notify('No missing include fixes available', vim.log.levels.INFO, { title = 'clangd' })
              end, buf)
            end, 'Clangd: Fix Missing [I]ncludes')
          end
        end,
      })

      -- Supported servers configuration (C# Roslyn is managed lazily by roslyn.nvim in plugins/csharp.lua)
      local servers = {
        clangd = {
          cmd = {
            'clangd',
            '--background-index',
            '--clang-tidy',
            '--header-insertion=iwyu',
            '--completion-style=detailed',
            '--all-scopes-completion',
            '--pch-storage=memory',
            '--function-arg-placeholders',
            '--fallback-style={BasedOnStyle: LLVM, IndentWidth: 4, TabWidth: 4, UseTab: Never}',
          },
          capabilities = {
            offsetEncoding = { 'utf-16' },
          },
          init_options = {
            usePlaceholders = true,
            completeUnimported = true,
            clangdFileStatus = true,
          },
        },
        cmake = {},
        taplo = {},
        lua_ls = {
          on_init = function(client)
            if client.workspace_folders then
              local path = client.workspace_folders[1].name
              if path ~= vim.fn.stdpath 'config' and (vim.uv.fs_stat(path .. '/.luarc.json') or vim.uv.fs_stat(path .. '/.luarc.jsonc')) then
                return
              end
            end

            client.config.settings.Lua = vim.tbl_deep_extend('force', client.config.settings.Lua, {
              runtime = {
                version = 'LuaJIT',
                path = { 'lua/?.lua', 'lua/?/init.lua' },
              },
              workspace = {
                checkThirdParty = false,
                library = vim.tbl_extend('force', vim.api.nvim_get_runtime_file('', true), {
                  '${3rd}/luv/library',
                  '${3rd}/busted/library',
                }),
              },
            })
          end,
          settings = {
            Lua = {},
          },
        },
      }

      -- Set up Mason installer
      local ensure_installed = vim.tbl_keys(servers or {})
      local manual_servers = { cmake = true }
      ensure_installed = vim.tbl_filter(function(server) return not manual_servers[server] end, ensure_installed)
      vim.list_extend(ensure_installed, {
        'clang-format',
        'stylua',
        'taplo',
        'csharpier',
      })

      require('mason-tool-installer').setup { ensure_installed = ensure_installed }

      -- Dynamic server setup using capabilities
      local capabilities = vim.lsp.protocol.make_client_capabilities()
      capabilities.textDocument.completion.completionItem.snippetSupport = true

      -- Merge capability overrides from blink if loaded
      local has_blink, blink = pcall(require, 'blink.cmp')
      if has_blink then
        capabilities = blink.get_lsp_capabilities(capabilities)
      end

      -- Share capabilities globally across all servers (including lazy-loaded roslyn.nvim)
      vim.lsp.config('*', { capabilities = capabilities })

      for name, server in pairs(servers) do
        if name ~= 'cmake' or vim.fn.executable 'cmake-language-server' == 1 then
          server.capabilities = vim.tbl_deep_extend('force', {}, capabilities, server.capabilities or {})
          vim.lsp.config(name, server)
          vim.lsp.enable(name)
        end
      end
    end,
  },

  -- Autoformatting
  {
    'stevearc/conform.nvim',
    event = { 'BufWritePre' },
    cmd = { 'ConformInfo' },
    keys = {
      {
        '<leader>f',
        function() require('conform').format { async = true, lsp_format = 'fallback' } end,
        mode = '',
        desc = '[F]ormat buffer',
      },
    },
    opts = {
      notify_on_error = false,
      format_on_save = {
        timeout_ms = 500,
        lsp_format = 'fallback',
      },
      formatters_by_ft = {
        lua = { 'stylua' },
        c = { 'clang-format' },
        cpp = { 'clang-format' },
        rust = { 'rustfmt', lsp_format = 'fallback' },
        toml = { 'taplo', lsp_format = 'fallback' },
        cs = { 'csharpier', lsp_format = 'fallback' },
      },
      formatters = {
        ['clang-format'] = {
          prepend_args = { '-fallback-style={BasedOnStyle: LLVM, IndentWidth: 4, TabWidth: 4, UseTab: Never}' },
        },
      },
    },
  },

  -- Clangd Extensions for C++ Visuals/AST/Hierarchy
  {
    'p00f/clangd_extensions.nvim',
    ft = { 'c', 'cpp', 'objc', 'objcpp' },
    config = function()
      require('clangd_extensions').setup {}
      vim.keymap.set('n', '<leader>ch', '<cmd>ClangdSwitchSourceHeader<CR>', { desc = 'Clangd: Switch Source/Header' })
      vim.keymap.set('n', '<leader>cA', '<cmd>ClangdAST<CR>', { desc = 'Clangd: AST' })
      vim.keymap.set('n', '<leader>cH', '<cmd>ClangdTypeHierarchy<CR>', { desc = 'Clangd: Type Hierarchy' })
      vim.keymap.set('n', '<leader>cI', '<cmd>ClangdSymbolInfo<CR>', { desc = 'Clangd: Symbol Info' })
      vim.keymap.set('n', '<leader>cM', '<cmd>ClangdMemoryUsage<CR>', { desc = 'Clangd: Memory Usage' })
    end,
  },
}
