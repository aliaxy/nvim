local map = require("utils.keymap").set

-- Save & quit (`<leader>q*` shares the Session/Quit group in which-key)
map({ "n", "i", "x" }, "<C-s>", "<cmd>write<cr><esc>", "Write file")
map("n", "<leader>w", "<cmd>write<cr>", "Write file")
map("n", "<leader>qw", "<cmd>quit<cr>", "Quit window")
map("n", "<leader>qq", "<cmd>quitall<cr>", "Quit all")

-- Motion on wrapped lines
map({ "n", "x" }, "j", "v:count == 0 ? 'gj' : 'j'", "Down", { expr = true })
map({ "n", "x" }, "k", "v:count == 0 ? 'gk' : 'k'", "Up", { expr = true })

-- Clear search highlight
map("n", "<Esc>", "<cmd>nohlsearch<cr><esc>", "Clear search highlight")

-- Keep selection after indenting
map("x", "<", "<gv", "Indent left")
map("x", ">", ">gv", "Indent right")

-- Window navigation (later enhanced by smart-splits.nvim)
map("n", "<C-h>", "<C-w>h", "Focus left window")
map("n", "<C-j>", "<C-w>j", "Focus lower window")
map("n", "<C-k>", "<C-w>k", "Focus upper window")
map("n", "<C-l>", "<C-w>l", "Focus right window")

-- Terminal mode navigation (`<C-q>` avoids the 300ms `<Esc><Esc>` window)
map("t", "<C-q>", [[<C-\><C-n>]], "Exit terminal mode")
map("t", "<Esc><Esc>", [[<C-\><C-n>]], "Exit terminal mode")
map("t", "<C-w>h", "<cmd>wincmd h<cr>", "Focus left window")
map("t", "<C-w>j", "<cmd>wincmd j<cr>", "Focus lower window")
map("t", "<C-w>k", "<cmd>wincmd k<cr>", "Focus upper window")
map("t", "<C-w>l", "<cmd>wincmd l<cr>", "Focus right window")

-- Buffers
map("n", "<leader>bn", "<cmd>bnext<cr>", "Next buffer")
map("n", "<leader>bp", "<cmd>bprevious<cr>", "Previous buffer")
map("n", "]b", "<cmd>bnext<cr>", "Next buffer")
map("n", "[b", "<cmd>bprevious<cr>", "Previous buffer")

-- Tabs
map("n", "<leader><tab>l", "<cmd>tabnext<cr>", "Next tab")
map("n", "<leader><tab>h", "<cmd>tabprevious<cr>", "Previous tab")
map("n", "<leader><tab>d", "<cmd>tabclose<cr>", "Close tab")
map("n", "<leader><tab>o", "<cmd>tabonly<cr>", "Close other tabs")

-- Folds
map("n", "<S-Tab>", "za", "Toggle fold")

-- Diagnostics
map("n", "<leader>cd", vim.diagnostic.open_float, "Line diagnostics")
map("n", "<leader>cl", vim.diagnostic.setloclist, "Diagnostics loclist")
map("n", "]d", function()
  vim.diagnostic.jump({ count = 1 })
end, "Next diagnostic")
map("n", "[d", function()
  vim.diagnostic.jump({ count = -1 })
end, "Prev diagnostic")
map("n", "]e", function()
  vim.diagnostic.jump({ count = 1, severity = vim.diagnostic.severity.ERROR })
end, "Next error")
map("n", "[e", function()
  vim.diagnostic.jump({ count = -1, severity = vim.diagnostic.severity.ERROR })
end, "Prev error")
map("n", "]w", function()
  vim.diagnostic.jump({ count = 1, severity = vim.diagnostic.severity.WARN })
end, "Next warning")
map("n", "[w", function()
  vim.diagnostic.jump({ count = -1, severity = vim.diagnostic.severity.WARN })
end, "Prev warning")

-- Plugins (lazy.nvim)
map("n", "<leader>ph", "<cmd>Lazy<cr>", "Lazy home")
map("n", "<leader>ps", "<cmd>Lazy sync<cr>", "Lazy sync")
map("n", "<leader>pu", "<cmd>Lazy update<cr>", "Lazy update")
map("n", "<leader>pi", "<cmd>Lazy install<cr>", "Lazy install")
map("n", "<leader>pl", "<cmd>Lazy log<cr>", "Lazy log")
map("n", "<leader>pc", "<cmd>Lazy check<cr>", "Lazy check")
map("n", "<leader>pd", "<cmd>Lazy debug<cr>", "Lazy debug")
map("n", "<leader>pp", "<cmd>Lazy profile<cr>", "Lazy profile")
map("n", "<leader>pr", "<cmd>Lazy restore<cr>", "Lazy restore")
map("n", "<leader>px", "<cmd>Lazy clean<cr>", "Lazy clean")
