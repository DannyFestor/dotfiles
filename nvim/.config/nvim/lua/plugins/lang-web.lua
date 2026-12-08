local WEB_FILETYPES = {
  "javascript",
  "javascriptreact",
  "typescript",
  "typescriptreact",
  "vue",
  "css",
  "scss",
  "less",
  "json",
  "jsonc",
  "html",
}

---@param formatter string
---@param ctx conform.Context
local function has_formatter_config(formatter, ctx)
  return require("conform.formatters." .. formatter).cwd(nil, ctx) ~= nil
end

---@param ctx conform.Context
local function find_project_vp(ctx)
  return require("conform.util").find_executable({ "node_modules/.bin/vp" })(nil, ctx)
end

---@param ctx conform.Context
local function vp_command(_, ctx)
  return find_project_vp(ctx) or "vp"
end

--- Vite+ formats its own projects, Biome and Prettier format projects configured for them,
--- and the global vp formats every other package.
---@param ctx conform.Context
local function should_format_with_vp(_, ctx)
  if find_project_vp(ctx) then
    return true
  end
  return not has_formatter_config("biome-check", ctx)
    and not has_formatter_config("prettier", ctx)
    and vim.fn.executable("vp") == 1
end

return {
  {
    "stevearc/conform.nvim",
    opts = function(_, opts)
      for _, ft in ipairs(WEB_FILETYPES) do
        opts.formatters_by_ft[ft] = { "vp", "biome-check", "prettier", stop_after_first = true }
      end
      opts.formatters.vp = {
        command = vp_command,
        args = { "fmt", "--stdin-filepath", "$FILENAME" },
        stdin = true,
        cwd = require("conform.util").root_file({ "package.json" }),
        require_cwd = true,
        condition = should_format_with_vp,
      }
      opts.formatters["biome-check"] = { require_cwd = true }
      opts.formatters.prettier = { require_cwd = true }
    end,
  },

  {
    "neovim/nvim-lspconfig",
    opts = {
      servers = {
        html = { filetypes = { "html", "blade" } },
        cssls = {},
        oxlint = {},
        eslint = {},
        oxfmt = { enabled = false },
      },
    },
  },
}
