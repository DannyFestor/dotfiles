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
      opts.ensure_installed = vim.tbl_filter(function(package)
        return package ~= "markdownlint-cli2"
      end, opts.ensure_installed)
    end,
  },
}
