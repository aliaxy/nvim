local M = {}

function M.join(...)
  return vim.fs.joinpath(...)
end

function M.normalize(path)
  if not path or path == "" then
    return path
  end
  return vim.fs.normalize(path)
end

function M.home()
  return vim.uv.os_homedir()
end

function M.expand_home(path)
  if type(path) ~= "string" or path:sub(1, 1) ~= "~" then
    return path
  end

  return M.join(M.home(), path:sub(3))
end

return M
