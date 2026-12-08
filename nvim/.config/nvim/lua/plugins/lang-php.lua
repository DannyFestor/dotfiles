local PHP_CS_FIXER_CONFIGS = { ".php-cs-fixer.php", ".php-cs-fixer.dist.php" }

---@param ctx conform.Context
local function has_php_cs_fixer_config(_, ctx)
  return vim.fs.root(ctx.dirname, PHP_CS_FIXER_CONFIGS) ~= nil
end

---@param ctx conform.Context
local function has_prettier_plugin_blade(_, ctx)
  local node_modules = vim.fs.find("node_modules", { path = ctx.dirname, upward = true, type = "directory" })[1]
  return node_modules ~= nil and vim.uv.fs_stat(vim.fs.joinpath(node_modules, "prettier-plugin-blade")) ~= nil
end

return {
  {
    "nvim-treesitter/nvim-treesitter",
    opts = {
      indent = { disable = { "php" } },
      ensure_installed = { "blade" },
    },
  },

  {
    "stevearc/conform.nvim",
    opts = function(_, opts)
      opts.formatters_by_ft.php = { "php_cs_fixer", "pint", stop_after_first = true }
      opts.formatters_by_ft.blade = { "pint_blade", "blade-formatter", stop_after_first = true }
      opts.formatters.php_cs_fixer = { condition = has_php_cs_fixer_config }
      opts.formatters.pint_blade = {
        inherit = "pint",
        prepend_args = { "--blade" },
        condition = has_prettier_plugin_blade,
      }
    end,
  },

  {
    "mfussenegger/nvim-lint",
    opts = function(_, opts)
      opts.linters_by_ft.php = { "phpstan" }
      opts.linters_by_ft.twig = { "twig-cs-fixer" }
    end,
  },

  {
    "mason-org/mason.nvim",
    opts = function(_, opts)
      require("config.mason").skip_install(opts, { "phpcs", "twigcs" })
      vim.list_extend(opts.ensure_installed, { "pint", "phpstan", "blade-formatter" })
    end,
  },
}
