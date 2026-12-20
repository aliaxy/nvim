-- LuaLS cannot model `vim.opt`'s `__newindex` accepting raw values for `vim.Option` fields.
---@diagnostic disable: assign-type-mismatch
local opt = vim.opt
local settings = require("core.settings")
local diag_icons = require("utils.icons").get("diagnostics")

-- Files & persistence
opt.autoread = true
opt.autowrite = false
opt.swapfile = false
opt.writebackup = true
opt.undofile = true
opt.history = 2000
-- Omit `blank`/`terminal` and keep `skiprtp` so Nix store paths are never baked into sessions.
opt.sessionoptions = { "buffers", "curdir", "tabpages", "winsize", "help", "globals", "skiprtp", "folds" }
opt.clipboard = "unnamedplus"

-- Editing & indentation
opt.autoindent = true
opt.smartindent = true
opt.smarttab = true
opt.expandtab = true
opt.shiftround = true
opt.shiftwidth = 2
opt.softtabstop = 2
opt.tabstop = 2
opt.backspace = { "indent", "eol", "start" }
opt.formatoptions = "jcroqlnt"
opt.virtualedit = "block"
opt.whichwrap = "h,l,<,>,[,],~"
opt.startofline = false
opt.breakat = [[\ \	;:,!?@*-+/]]
opt.linebreak = true

-- Search & grep
opt.ignorecase = true
opt.smartcase = true
opt.incsearch = true
opt.inccommand = "nosplit"
opt.wrapscan = true
opt.grepformat = "%f:%l:%c:%m"
opt.grepprg = "rg --hidden --vimgrep --smart-case --"

-- UI & layout (`laststatus = 3` and `splitkeep = "screen"` are required by edgy.nvim)
opt.termguicolors = true
opt.number = true
opt.relativenumber = true
opt.cursorline = true
opt.signcolumn = "yes"
opt.laststatus = 3
opt.splitbelow = true
opt.splitright = true
opt.splitkeep = "screen"
opt.showmode = false
opt.showcmd = false
opt.scrolloff = 8
opt.sidescrolloff = 8
opt.smoothscroll = true
opt.wrap = false
opt.list = true
opt.listchars = { tab = "» ", nbsp = "+", trail = "·", extends = "→", precedes = "←" }
opt.fillchars = { foldopen = "", foldclose = "", fold = " ", foldsep = " ", diff = "╱", eob = " " }
opt.pumblend = 0
opt.pumheight = 15
opt.winborder = "rounded"
opt.shortmess:append("WcCI")

-- Completion
opt.completeopt = { "fuzzy", "menuone", "noselect", "popup" }
opt.infercase = true

-- Folding (treesitter / LSP `foldexpr` is attached per buffer once loaded)
opt.foldenable = true
opt.foldlevel = 99
opt.foldlevelstart = 99
opt.foldmethod = "indent"

-- Diff, navigation & timing
opt.diffopt = { "filler", "iwhite", "internal", "linematch:60", "algorithm:patience" }
opt.jumpoptions = { "stack", "view" }
opt.switchbuf = { "usetab", "uselast" }
opt.timeout = true
opt.timeoutlen = 300
opt.ttimeout = true
opt.ttimeoutlen = 0
opt.updatetime = 200
opt.mousescroll = "ver:3,hor:6"
opt.redrawtime = 1500
opt.synmaxcol = 2500

-- Command-line completion
opt.wildignorecase = true
opt.wildignore = {
  ".git",
  ".hg",
  ".svn",
  "*.pyc",
  "*.o",
  "*.out",
  "*.jpg",
  "*.jpeg",
  "*.png",
  "*.gif",
  "*.zip",
  "**/tmp/**",
  "*.DS_Store",
  "**/node_modules/**",
}

-- Built-in diagnostics
vim.diagnostic.config({
  severity_sort = true,
  underline = true,
  update_in_insert = false,
  signs = {
    text = {
      [vim.diagnostic.severity.ERROR] = diag_icons.Error,
      [vim.diagnostic.severity.WARN] = diag_icons.Warning,
      [vim.diagnostic.severity.INFO] = diag_icons.Information,
      [vim.diagnostic.severity.HINT] = diag_icons.Hint,
    },
  },
  virtual_text = {
    spacing = 4,
    source = "if_many",
    prefix = "●",
    severity = { min = settings.diagnostics_level },
  },
  float = {
    border = "rounded",
    source = true,
  },
})
