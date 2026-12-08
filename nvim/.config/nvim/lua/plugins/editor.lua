local PICKER_SOURCE = {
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
          files = PICKER_SOURCE,
          explorer = PICKER_SOURCE,
          grep = PICKER_SOURCE,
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
