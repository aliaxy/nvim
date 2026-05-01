if not vim.g.vscode then
  local source = debug.getinfo(1, "S").source
  local config_dir = source:sub(1, 1) == "@" and vim.fs.dirname(vim.fs.normalize(source:sub(2))) or nil
  if config_dir then
    local std_config = vim.fs.normalize(vim.fn.stdpath("config"))
    if config_dir ~= std_config then
      vim.opt.runtimepath:remove(std_config)
    end
    vim.opt.runtimepath:prepend(config_dir)
    package.path = table.concat({
      vim.fs.joinpath(config_dir, "lua", "?.lua"),
      vim.fs.joinpath(config_dir, "lua", "?", "init.lua"),
      package.path,
    }, ";")
  end

  require("core")
end
