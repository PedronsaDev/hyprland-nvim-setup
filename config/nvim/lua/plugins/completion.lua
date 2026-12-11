-- Completion configuration
-- Uses blink.cmp for blazing fast code completions
-- Copilot is integrated as a blink source so LSP and AI share one unified dropdown
-- LuaSnip with friendly-snippets (including Unity framework snippets)

return {
  -- Snippet engine
  {
    'L3MON4D3/LuaSnip',
    lazy = false,
    version = '2.*',
    build = (function()
      if vim.fn.has('win32') == 1 or vim.fn.executable('make') == 0 then
        return
      end
      return 'make install_jsregexp'
    end)(),
    dependencies = {
      'rafamadriz/friendly-snippets',
    },
    config = function()
      require('luasnip.loaders.from_vscode').lazy_load()
      -- Extend C# filetype with Unity lifecycle and attribute snippets
      require('luasnip').filetype_extend('cs', { 'unity' })
    end,
  },

  -- Fast autocompletion
  {
    'saghen/blink.cmp',
    lazy = false,
    version = '1.*',
    dependencies = {
      'L3MON4D3/LuaSnip',
      'giuxtaposition/blink-cmp-copilot',
    },
    ---@module 'blink.cmp'
    ---@type blink.cmp.Config
    opts = {
      keymap = {
        preset = 'super-tab',
      },

      appearance = {
        nerd_font_variant = 'mono',
      },

      completion = {
        -- Debounce menu appearance slightly to eliminate typing lag spikes while typing fast
        menu = {
          auto_show = true,
          auto_show_delay_ms = 80,
        },
        -- Limit maximum items to prevent rendering thousands of items at once
        list = {
          max_items = 100,
        },
        -- Show documentation panel on selection with a comfortable delay
        documentation = {
          auto_show = true,
          auto_show_delay_ms = 350,
        },
        -- Disable blink ghost text — Copilot handles AI suggestions in dropdown or inline
        ghost_text = {
          enabled = false,
        },
      },

      sources = {
        -- LSP is primary; buffer is used as a fallback so it doesn't scan 10k words on every keystroke
        default = { 'lsp', 'path', 'snippets', 'copilot' },
        providers = {
          lsp = {
            name = 'LSP',
            fallbacks = { 'buffer' },
          },
          buffer = {
            name = 'Buffer',
            min_keyword_length = 3,
            max_items = 5,
          },
          copilot = {
            name = 'copilot',
            module = 'blink-cmp-copilot',
            -- Rank below LSP so clangd/LSP completions (with auto-imports/includes) win on <Tab>
            score_offset = -5,
            async = true,
            min_keyword_length = 2,
          },
          snippets = {
            name = 'Snippets',
            min_keyword_length = 2,
          },
        },
      },

      snippets = {
        preset = 'luasnip',
      },

      fuzzy = {
        -- Use native Rust SIMD fuzzy matching instead of slow Lua loops
        implementation = 'prefer_rust_with_warning',
      },

      signature = {
        enabled = true,
      },
    },
  },
}
