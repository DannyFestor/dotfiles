return {
  {
    "mason-org/mason.nvim",
    opts = {
      ensure_installed = {
        "gomodifytags",
        "gotests",
        "staticcheck",
      },
    },
  },

  {
    "neovim/nvim-lspconfig",
    opts = {
      servers = {
        ols = {},
        dartls = {},
      },
    },
  },
}
