local system = require("utils.system")

local function first_available(names)
  local available = {}
  for _, name in ipairs(names) do
    if system.executable(name) then
      table.insert(available, name)
    end
  end
  available.stop_after_first = true
  return available
end

return {
  formatters_by_ft = {
    lua = first_available({ "stylua" }),
    nix = first_available({ "nixfmt", "nixfmt-rfc-style", "alejandra" }),
    sh = first_available({ "shfmt" }),
    bash = first_available({ "shfmt" }),
    zsh = first_available({ "shfmt" }),
  },
  default_format_opts = {
    lsp_format = "fallback",
    timeout_ms = 1000,
  },
}
