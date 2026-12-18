local M = {}

--- Define a global keymap with `silent = true` by default and an explicit `desc`.
---@param mode string|string[]
---@param lhs string
---@param rhs string|function
---@param desc string
---@param opts? vim.keymap.set.Opts
function M.set(mode, lhs, rhs, desc, opts)
  opts = vim.tbl_extend("force", { silent = true }, opts or {}, { desc = desc })
  vim.keymap.set(mode, lhs, rhs, opts)
end

--- Define a buffer-local keymap with `silent = true` by default and an explicit `desc`.
---@param bufnr integer
---@param mode string|string[]
---@param lhs string
---@param rhs string|function
---@param desc string
---@param opts? vim.keymap.set.Opts
function M.buf_set(bufnr, mode, lhs, rhs, desc, opts)
  opts = vim.tbl_extend("force", { silent = true }, opts or {}, { buffer = bufnr, desc = desc })
  vim.keymap.set(mode, lhs, rhs, opts)
end

--- Safely remove a keymap without raising if it is not currently mapped.
---@param mode string|string[]
---@param lhs string
---@param opts? vim.keymap.del.Opts
function M.del(mode, lhs, opts)
  pcall(vim.keymap.del, mode, lhs, opts)
end

return M
