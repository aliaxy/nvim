local system = require("utils.system")
local settings = require("core.settings")

local lazypath = system.path_join(system.data_dir, "lazy", "lazy.nvim")
local lazy_url = settings.use_ssh and "git@github.com:folke/lazy.nvim.git" or "https://github.com/folke/lazy.nvim.git"
local url_format = settings.use_ssh and "git@github.com:%s.git" or "https://github.com/%s.git"

if not vim.uv.fs_stat(lazypath) then
  local result = vim
    .system({
      "git",
      "clone",
      "--filter=blob:none",
      "--branch=stable",
      lazy_url,
      lazypath,
    })
    :wait()

  if result.code ~= 0 then
    error(("Failed to clone lazy.nvim:\n%s"):format(result.stderr or ""))
  end
end

vim.opt.rtp:prepend(lazypath)

local function has_lua_files(rel_dir)
  local dir = system.path_join(system.config_dir, "lua", rel_dir)
  if not vim.uv.fs_stat(dir) then
    return false
  end
  for name, kind in vim.fs.dir(dir) do
    if (kind == "file" or kind == "link") and name:sub(-4) == ".lua" then
      return true
    end
  end
  return false
end

local spec = {}
if has_lua_files("plugins") then
  table.insert(spec, { import = "plugins" })
end
if has_lua_files("plugins/lang") then
  table.insert(spec, { import = "plugins.lang" })
end
for _, plugin in ipairs(settings.disabled_plugins) do
  table.insert(spec, { plugin, enabled = false })
end

-- Preserve custom `-u /path/to/init.lua` directory when lazy.nvim resets rtp.
local extra_rtp = {}
local std_config = vim.fs.normalize(vim.fn.stdpath("config"))
if system.config_dir ~= std_config then
  table.insert(extra_rtp, system.config_dir)
  table.insert(extra_rtp, system.path_join(system.config_dir, "after"))
end

-- Relocate lockfile to `stdpath("data")` when running from a read-only/Nix config.
local lockfile = system.config_writable and system.path_join(system.config_dir, "lazy-lock.json")
  or system.path_join(system.data_dir, "lazy-lock.json")

require("lazy").setup({
  spec = spec,
  lockfile = lockfile,
  git = {
    timeout = 300,
    url_format = url_format,
  },
  rocks = { enabled = false },
  checker = { enabled = false, notify = false },
  change_detection = { notify = false },
  install = {
    missing = true,
    colorscheme = { settings.colorscheme, "habamax" },
  },
  ui = {
    border = "rounded",
    size = { width = 0.88, height = 0.8 },
    wrap = true,
  },
  concurrency = system.is_macos and 20 or nil,
  performance = {
    rtp = {
      paths = extra_rtp,
      disabled_plugins = {
        "gzip",
        "matchit",
        "matchparen",
        "tarPlugin",
        "tohtml",
        "tutor",
        "zipPlugin",
      },
    },
  },
})
