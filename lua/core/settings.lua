local system = require("utils.system")

local M = {}

-- Plugin management
M.use_ssh = false
---@type string[]
M.disabled_plugins = {}
-- Defer to Nix / project devenv on Nix-managed hosts; enable Mason elsewhere.
M.use_mason = not system.is_nix

-- Appearance
M.colorscheme = "catppuccin"
---@type "latte"|"frappe"|"macchiato"|"mocha"
M.colorscheme_flavour = "macchiato"
---@type "dark"|"light"
M.background = "dark"
M.transparent_background = false

-- Dashboard
M.dashboard_enabled = true
M.dashboard_header = {
  [[⣿⣿⣿⣿⣿⣿⣿⣿⡿⢟⢫⣵⣾⠟⣫⣾⣿⣿⣿⣿⣿⣿⣿⣽⣶⣶⣶⣿⣿⣿⣿⣮⡻⣿⣿⣿⣿⣿⣿⣿]],
  [[⣿⣿⣿⣿⣿⣿⠟⡋⣸⡏⣾⣿⣷⣾⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⠿⠿⣿⣿⣿⣌⢿⣿⣿⣿⣿⣿]],
  [[⣿⣿⣿⣿⣿⢫⢸⣧⣿⡿⡿⢟⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣶⣶⣮⣥⣝⡛⢿⣿⣿]],
  [[⣿⣿⣿⣿⢣⣸⣿⣿⣷⣿⣾⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣝⡻⣿⣿⣿⣿⡎⣿⣿]],
  [[⣿⣿⣿⣧⢻⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⢻⣿⠻⣿⣿⣿⡿⣿⣦⣝⢿⣿⡇⣿⣿]],
  [[⣿⣿⣿⢋⣼⣿⣿⣿⣿⣿⣿⣿⡿⢟⣽⣿⡿⣿⢿⣿⡿⢹⣿⣿⣿⡇⡙⣷⡙⢿⣿⡹⣮⠻⣿⣯⠻⡇⣿⣿]],
  [[⣿⣿⡇⠿⢻⣿⣿⣿⣿⣿⡿⡩⣰⡿⠛⠕⡰⢋⣼⡟⡔⣾⣿⣿⣿⠘⡿⢊⢧⢁⢻⡇⠹⣷⡙⣿⣷⢸⣿⣿]],
  [[⣿⣿⢟⣴⣿⣿⣼⡇⣾⢏⡶⡰⣫⡾⢃⣪⣤⡓⣿⠹⣹⣿⣿⣿⠇⡇⣶⣿⣇⢸⣧⢻⣶⢹⣷⠸⣿⡇⣿⣿]],
  [[⣿⣿⣎⢿⡟⣿⢿⡇⡏⠚⢁⣤⢄⡀⢉⠫⣽⣿⠻⣰⣿⣿⣿⢏⡞⢸⠇⣊⡁⡐⢦⡄⠙⡇⡇⣇⢻⡇⣿⣿]],
  [[⣿⣿⣿⣮⠳⢻⢸⡇⢡⠰⣿⡿⢿⡿⠂⠀⣿⢟⣴⡿⢟⣛⣵⣿⣃⣾⡿⢿⠟⠁⢸⣷⡠⣣⢡⢣⡾⣇⣿⣿]],
  [[⣿⣿⣿⣿⣿⣬⣧⠁⠘⢿⣯⣛⠦⠞⢋⣼⣧⣶⣶⣦⣽⣿⣿⣿⣿⣿⣯⣂⠯⠕⣻⡿⢱⣇⣾⢸⣿⣿⣿⣿]],
  [[⣿⣿⣿⣿⢻⣿⣿⣇⠸⢌⢿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣟⠭⢸⣿⣿⣿⣿⣿⣿⣿⣿⠣⣿⣿⣿⢹⣿⣿⣿⣿]],
  [[⣿⣿⣿⣿⠀⣿⢸⣿⠘⢶⣦⡻⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⡿⣣⠖⢡⣇⣿⢸⣿⣿⣿⣿]],
  [[⣿⣿⣿⣿⡇⢸⡇⣿⡜⡗⠖⠧⠬⡛⢿⣿⣿⣿⣿⣭⣭⣽⣯⣽⣿⣿⣿⡿⢛⣰⣀⡊⣸⢃⠇⣿⣿⣿⣿⣿]],
  [[⣿⣿⣿⣿⣿⣄⡻⠜⣧⢺⡿⠟⠛⣉⣤⡬⢙⡻⢿⣿⣿⣿⣿⣿⠿⢋⣁⠘⠿⣿⣿⠣⢏⣴⣾⣿⣿⣿⣿⣿]],
  [[⣿⣿⣿⣿⣿⣿⣿⠷⠎⠁⣠⣶⣿⣿⣷⡁⠀⠉⠓⠒⠉⠛⠉⠀⠁⠈⣽⣷⣤⡈⠓⠶⢿⣿⣿⣿⣿⣿⣿⣿]],
  [[⣿⣿⣿⣿⣿⣿⠃⣛⣭⢀⡘⠛⣉⣴⣿⣿⣄⠀⠀⠀⠀⠀⠀⠀⠀⣼⣿⣿⣿⡿⠐⣈⠸⢿⣿⣿⣿⣿⣿⣿]],
  [[⣿⣿⣿⣿⣿⢟⣼⣿⡇⢸⣿⣦⡙⠻⣿⣿⣿⣦⡀⠀⠀⠀⠀⢀⣼⣿⣿⡿⠋⣠⡄⣿⢰⣞⣿⣿⣿⣿⣿⣿]],
  [[⣿⣿⣿⣿⣿⣾⣿⣿⢷⣿⣿⣿⠇⢰⣄⡙⠻⢿⣿⣦⡀⠀⣠⣿⣿⡿⠋⡀⢾⣿⡇⠁⢸⣿⣿⣿⣿⣿⣿⣿]],
}

-- LSP, diagnostics & formatting
M.diagnostics_level = vim.diagnostic.severity.HINT
M.lsp_inlay_hints = false
M.format_on_save = true
M.format_timeout = 1000

return M
