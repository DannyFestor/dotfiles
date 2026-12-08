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

local BIOME_CONFIGS = { "biome.json", "biome.jsonc", ".biome.json", ".biome.jsonc" }

local PRETTIER_CONFIGS = {
  ".prettierrc",
  ".prettierrc.json",
  ".prettierrc.json5",
  ".prettierrc.yaml",
  ".prettierrc.yml",
  ".prettierrc.toml",
  ".prettierrc.js",
  ".prettierrc.cjs",
  ".prettierrc.mjs",
  ".prettierrc.ts",
  ".prettierrc.cts",
  ".prettierrc.mts",
  "prettier.config.js",
  "prettier.config.cjs",
  "prettier.config.mjs",
  "prettier.config.ts",
  "prettier.config.cts",
  "prettier.config.mts",
}

---@param ctx conform.Context
local function has_root_file(ctx, names)
  return vim.fs.root(ctx.dirname, names) ~= nil
end

--- Resolves the project's node_modules/.bin/vp, falling back to the global vp.
---@param ctx conform.Context
local function vp_command(_, ctx)
  return require("conform.util").from_node_modules("vp")(nil, ctx)
end

---@param ctx conform.Context
local function is_vite_plus_project(ctx)
  return vp_command(nil, ctx) ~= "vp"
end

--- Vite+ formats its own projects, Biome and Prettier format projects configured for them,
--- and the global vp formats every other package.
---@param ctx conform.Context
local function should_format_with_vp(_, ctx)
  if is_vite_plus_project(ctx) then
    return true
  end
  return not has_root_file(ctx, BIOME_CONFIGS)
    and not has_root_file(ctx, PRETTIER_CONFIGS)
    and vim.fn.executable("vp") == 1
end

---@param ctx conform.Context
local function has_prettier_config(_, ctx)
  return has_root_file(ctx, PRETTIER_CONFIGS)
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
        -- vp fmt refuses to run outside a package
        cwd = function(_, ctx)
          return vim.fs.root(ctx.dirname, "package.json")
        end,
        require_cwd = true,
        condition = should_format_with_vp,
      }
      opts.formatters["biome-check"] = { require_cwd = true }
      opts.formatters.prettier = { condition = has_prettier_config }
    end,
  },

  {
    "neovim/nvim-lspconfig",
    opts = {
      servers = {
        -- both attach only to projects that carry their config
        oxlint = {},
        eslint = {},
        -- conform formats through vp, which runs oxfmt itself
        oxfmt = { enabled = false },
      },
    },
  },
}
