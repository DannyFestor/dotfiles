return {
  {
    "mason-org/mason.nvim",
    opts = {
      ensure_installed = {
        -- general
        "shellcheck",
        "shfmt",

        -- php
        -- "intelephense",
        "phpantom_lsp",
        "phpstan",
        "pint",

        -- go
        "goimports",
        "golangci-lint",
        "gomodifytags",
        "gopls",
        "gotests",
        "staticcheck",

        -- lua
        "lua-language-server",
        "stylua",

        -- odin
        "ols",

        -- typescript
        "typescript-language-server",
        "vtsls",
        -- vue
        "vue-language-server",
      },
    },
  },

  {
    "neovim/nvim-lspconfig",
    ---@class PluginLspOpts
    opts = {
      ---@type lspconfig.options
      servers = {
        stylua = {},
        -- intelephense = {},
        phpantom_lsp = {},
        gofmt = {},
        goimports = {},
        ols = {},
        dartls = {},
        vtsls = {
          keys = {
            {
              "<leader>cR",
              function()
                Snacks.rename.rename_file()
              end,
              desc = "Rename File",
            },
          },
        },
        vue_ls = {},
      },

      setup = {},
    },
  },

  -- vtsls + vue plugin for .vue SFC TypeScript support
  {
    "neovim/nvim-lspconfig",
    opts = function(_, opts)
      opts.servers.vtsls.filetypes = vim.list_extend(
        opts.servers.vtsls.filetypes
          or { "javascript", "javascriptreact", "javascript.jsx", "typescript", "typescriptreact", "typescript.tsx" },
        { "vue" }
      )
      LazyVim.extend(opts.servers.vtsls, "settings.vtsls.tsserver.globalPlugins", {
        {
          name = "@vue/typescript-plugin",
          location = LazyVim.get_pkg_path("vue-language-server", "/node_modules/@vue/language-server"),
          languages = { "vue" },
          configNamespace = "typescript",
          enableForWorkspaceTypeScriptVersions = true,
        },
      })
    end,
  },
}
