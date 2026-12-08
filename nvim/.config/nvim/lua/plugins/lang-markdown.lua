local MARKDOWN_FILETYPES = { "markdown", "markdown.mdx" }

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
      opts.linters_by_ft.markdown = nil
    end,
  },

  {
    "stevearc/conform.nvim",
    opts = function(_, opts)
      for _, ft in ipairs(MARKDOWN_FILETYPES) do
        opts.formatters_by_ft[ft] = { "prettier", "markdown-toc" }
      end
    end,
  },

  {
    "mason-org/mason.nvim",
    opts = function(_, opts)
      require("config.mason").skip_install(opts, { "markdownlint-cli2" })
    end,
  },
}
