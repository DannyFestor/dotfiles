local PICKER_FILTER = {
  hidden = true,
  ignored = true,
  exclude = { ".git", "node_modules", "vendor", "target", ".next", ".nuxt", "dist", "build" },
}

return {
  {
    "folke/snacks.nvim",
    opts = {
      picker = {
        sources = {
          files = PICKER_FILTER,
          explorer = PICKER_FILTER,
          grep = PICKER_FILTER,
        },
      },
    },
  },

  {
    "nvim-mini/mini.splitjoin",
    event = "VeryLazy",
    opts = {},
  },
}
