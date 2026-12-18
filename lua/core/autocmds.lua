local system = require("utils.system")
local augroup = vim.api.nvim_create_augroup("nvim_core", { clear = true })

-- Strip inherited global `winborder` from fullscreen backdrop windows that omit `border = "none"`.
vim.api.nvim_create_autocmd("FileType", {
  group = augroup,
  pattern = { "lazy_backdrop", "snacks_win_backdrop" },
  callback = function(event)
    local win = vim.fn.bufwinid(event.buf)
    if win ~= -1 then
      pcall(vim.api.nvim_win_set_config, win, { border = "none" })
    end
  end,
  desc = "Remove inherited border from backdrop windows",
})

-- Close transient UI windows with `q` (match real filetypes, not buftypes or terminals).
vim.api.nvim_create_autocmd("FileType", {
  group = augroup,
  pattern = {
    "checkhealth",
    "dbout",
    "gitsigns-blame",
    "help",
    "man",
    "neotest-output",
    "neotest-output-panel",
    "neotest-summary",
    "notify",
    "qf",
    "startuptime",
  },
  callback = function(event)
    vim.bo[event.buf].buflisted = false
    vim.keymap.set("n", "q", function()
      vim.cmd("close")
    end, { buffer = event.buf, silent = true, desc = "Close window" })
  end,
  desc = "Close temporary windows with q",
})

-- Highlight yanked text (Neovim 0.13 `hl_op` with 0.12 `on_yank` fallback).
vim.api.nvim_create_autocmd("TextYankPost", {
  group = augroup,
  callback = function()
    ---@diagnostic disable-next-line: deprecated
    (vim.hl.hl_op or vim.hl.on_yank)({ timeout = 150 })
  end,
  desc = "Highlight yanked text",
})

-- Restore cursor position when reopening a file (skip VCS commit/rebase messages).
vim.api.nvim_create_autocmd("BufReadPost", {
  group = augroup,
  callback = function(event)
    local buf = event.buf
    local exclude = { gitcommit = true, gitrebase = true, commit = true }
    if exclude[vim.bo[buf].filetype] or vim.b[buf].nvim_last_loc then
      return
    end
    vim.b[buf].nvim_last_loc = true

    local mark = vim.api.nvim_buf_get_mark(buf, '"')
    local line_count = vim.api.nvim_buf_line_count(buf)
    if mark[1] > 0 and mark[1] <= line_count then
      pcall(vim.api.nvim_win_set_cursor, 0, mark)
    end
  end,
  desc = "Restore cursor position",
})

-- Disable persistent undo files for temporary and VCS message buffers.
vim.api.nvim_create_autocmd("BufWritePre", {
  group = augroup,
  pattern = { "*~", "/tmp/*", "*.tmp", "*.bak", "MERGE_MSG", "description", "COMMIT_EDITMSG" },
  callback = function()
    vim.opt_local.undofile = false
  end,
  desc = "Disable undo files for temporary buffers",
})

-- Keep cursorline visible only in the active non-insert editing window.
local function should_toggle_cursorline()
  return vim.bo.filetype ~= "snacks_dashboard" and not vim.wo.previewwindow
end

vim.api.nvim_create_autocmd({ "WinEnter", "BufEnter", "InsertLeave" }, {
  group = augroup,
  callback = function()
    if should_toggle_cursorline() then
      vim.wo.cursorline = true
    end
  end,
  desc = "Enable cursorline in active windows",
})

vim.api.nvim_create_autocmd({ "WinLeave", "BufLeave", "InsertEnter" }, {
  group = augroup,
  callback = function()
    if should_toggle_cursorline() then
      vim.wo.cursorline = false
    end
  end,
  desc = "Disable cursorline in inactive windows",
})

-- Reload buffers modified outside Neovim when returning to the window.
vim.api.nvim_create_autocmd({ "FocusGained", "TermClose", "TermLeave" }, {
  group = augroup,
  callback = function()
    if vim.bo.buftype ~= "nofile" then
      vim.cmd("checktime")
    end
  end,
  desc = "Check for external file changes",
})

-- When `:q` closes the last real editing window, close leftover sidebar/tool
-- windows so Neovim exits cleanly instead of leaving a fullscreen explorer or
-- half-height terminal behind.
local sidebar_ft = {
  OverseerList = true,
  ["dap-repl"] = true,
  ["dap-view"] = true,
  ["grug-far"] = true,
  help = true,
  ["neotest-output-panel"] = true,
  ["neotest-summary"] = true,
  noice = true,
  qf = true,
  sidekick_terminal = true,
  snacks_layout_box = true,
  snacks_picker_input = true,
  snacks_picker_list = true,
  snacks_terminal = true,
  trouble = true,
}

vim.api.nvim_create_autocmd("QuitPre", {
  group = augroup,
  callback = function()
    if vim.bo.modified then
      return
    end
    local cur = vim.api.nvim_get_current_win()
    local cur_ft = vim.bo[vim.api.nvim_win_get_buf(cur)].filetype
    if sidebar_ft[cur_ft] or vim.api.nvim_win_get_config(cur).relative ~= "" then
      return
    end
    for _, buf in ipairs(vim.api.nvim_list_bufs()) do
      if vim.bo[buf].buflisted and vim.bo[buf].modified then
        return
      end
    end

    local to_close = {}
    for _, win in ipairs(vim.api.nvim_tabpage_list_wins(0)) do
      if win ~= cur and vim.api.nvim_win_get_config(win).relative == "" then
        local ft = vim.bo[vim.api.nvim_win_get_buf(win)].filetype
        if not sidebar_ft[ft] then
          return
        end
        table.insert(to_close, win)
      end
    end

    for _, win in ipairs(to_close) do
      if vim.api.nvim_win_is_valid(win) then
        pcall(vim.api.nvim_win_close, win, true)
      end
    end
  end,
  desc = "Close leftover tool windows when quitting the last code window",
})

-- Rebalance splits across tabs on terminal resize without leaving the active tab.
vim.api.nvim_create_autocmd("VimResized", {
  group = augroup,
  callback = function()
    local current_tab = vim.fn.tabpagenr()
    vim.cmd("tabdo wincmd =")
    vim.cmd("tabnext " .. current_tab)
  end,
  desc = "Resize splits when terminal changes size",
})

-- Prevent automatic comment continuation on Enter or `o`.
vim.api.nvim_create_autocmd("FileType", {
  group = augroup,
  pattern = "*",
  callback = function()
    vim.bo.formatoptions = vim.bo.formatoptions:gsub("[cro]", "")
  end,
  desc = "Disable automatic comment continuation",
})

-- Enable soft wrapping for prose-oriented buffers.
vim.api.nvim_create_autocmd("FileType", {
  group = augroup,
  pattern = { "gitcommit", "markdown", "text" },
  callback = function()
    vim.opt_local.wrap = true
  end,
  desc = "Wrap prose buffers",
})

-- Create missing parent directories automatically before saving a file.
vim.api.nvim_create_autocmd("BufWritePre", {
  group = augroup,
  callback = function(event)
    if event.match:match("^%w%w+://") then
      return
    end
    local file = vim.uv.fs_realpath(event.match) or event.match
    system.mkdir_p(vim.fs.dirname(file))
  end,
  desc = "Create parent directories before writing",
})
