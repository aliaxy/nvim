local M = {}

local uname = vim.uv.os_uname()
local sysname = uname.sysname or ""
local release = uname.release or ""

function M.is_macos()
  return sysname == "Darwin"
end

function M.is_linux()
  return sysname == "Linux"
end

function M.is_wsl()
  if not M.is_linux() then
    return false
  end

  local version = release:lower()
  if version:find("microsoft", 1, true) or version:find("wsl", 1, true) then
    return true
  end

  local ok, lines = pcall(vim.fn.readfile, "/proc/version", "", 1)
  return ok and lines[1] and lines[1]:lower():find("microsoft", 1, true) ~= nil
end

function M.executable(name)
  return vim.fn.executable(name) == 1
end

return M
