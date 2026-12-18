local M = {}

local sysname = (vim.uv.os_uname().sysname or "")

M.is_macos = sysname == "Darwin"
M.is_linux = sysname == "Linux"
M.is_windows = sysname == "Windows_NT"
M.is_wsl = vim.fn.has("wsl") == 1
M.is_nix = vim.env.NVIM_NIX == "1"

M.home = vim.fs.normalize(vim.uv.os_homedir() or "~")
M.config_dir = vim.fs.normalize(vim.g.nvim_config_dir or vim.fn.stdpath("config"))
M.cache_dir = vim.fs.normalize(vim.fn.stdpath("cache"))
M.data_dir = vim.fs.normalize(vim.fn.stdpath("data"))
M.state_dir = vim.fs.normalize(vim.fn.stdpath("state"))

-- Treat Nix-managed configs as read-only even when Home Manager uses a writable
-- wrapper directory with recursive symlinked files into /nix/store.
M.config_writable = not M.is_nix and (vim.uv.fs_access(M.config_dir, "W") == true)

--- Join and normalize path segments.
---@param ... string
---@return string
function M.path_join(...)
  return vim.fs.normalize(vim.fs.joinpath(...))
end

--- Return true when `name` exists as an executable on PATH.
---@param name string
---@return boolean
function M.executable(name)
  return type(name) == "string" and name ~= "" and vim.fn.executable(name) == 1
end

--- Return the first executable found in `names`, or nil.
---@param names string[]
---@return string|nil
function M.first_executable(names)
  for _, name in ipairs(names) do
    if M.executable(name) then
      return name
    end
  end
  return nil
end

--- Ensure `dir` and all missing parent directories exist.
---@param dir string
function M.mkdir_p(dir)
  if type(dir) == "string" and dir ~= "" and vim.fn.isdirectory(dir) == 0 then
    vim.fn.mkdir(dir, "p")
  end
end

return M
