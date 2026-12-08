local M = {}

--- Removes packages that an extra asks Mason to install but this config doesn't use.
---@param opts { ensure_installed: string[] }
---@param packages string[]
function M.skip_install(opts, packages)
  opts.ensure_installed = vim.tbl_filter(function(package)
    return not vim.tbl_contains(packages, package)
  end, opts.ensure_installed)
end

return M
