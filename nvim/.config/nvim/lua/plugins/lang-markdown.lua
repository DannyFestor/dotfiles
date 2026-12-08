return {
  {
    "MeanderingProgrammer/render-markdown.nvim",
    opts = {
      heading = { icons = { "󰲡 ", "󰲣 ", "󰲥 ", "󰲧 ", "󰲩 ", "󰲫 " } },
      checkbox = { enabled = true },
    },
  },

  {
    "mfussenegger/nvim-lint",
    opts = function(_, opts)
      -- Obsidian notes don't follow markdownlint's rules
      opts.linters_by_ft.markdown = nil
    end,
  },
}
