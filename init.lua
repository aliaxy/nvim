if vim.loader then
  vim.loader.enable()
end

if vim.g.vscode then
  return
end

-- Resolve the real config directory so `-u /path/to/init.lua` and `NVIM_APPNAME`
-- stay isolated from the default stdpath("config").
local source = debug.getinfo(1, "S").source
if source:sub(1, 1) == "@" then
  local config_dir = vim.fs.dirname(vim.fs.normalize(vim.fs.abspath(source:sub(2))))
  local std_config = vim.fs.normalize(vim.fn.stdpath("config"))

  vim.g.nvim_config_dir = config_dir

  if config_dir ~= std_config then
    vim.opt.runtimepath:remove(std_config)
    vim.opt.runtimepath:remove(vim.fs.joinpath(std_config, "after"))
    vim.opt.runtimepath:prepend(config_dir)
    vim.opt.runtimepath:append(vim.fs.joinpath(config_dir, "after"))
    package.path = table.concat({
      vim.fs.joinpath(config_dir, "lua", "?.lua"),
      vim.fs.joinpath(config_dir, "lua", "?", "init.lua"),
      package.path,
    }, ";")
  end
end

-- Temporary guard until `lua/core/init.lua` lands in Phase 1.1b.
local ok, err = pcall(require, "core")
if not ok and not tostring(err):match("module 'core' not found") then
  error(err)
end
