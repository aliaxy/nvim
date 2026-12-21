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

-- Reveal leading spaces (`·`) in the active normal window only while in Visual mode.
local function set_visual_lead(enabled)
  local win = vim.api.nvim_get_current_win()
  if not vim.wo[win].list then
    return
  end
  if enabled then
    if vim.bo.buftype ~= "" then
      return
    end
    local local_val = vim.api.nvim_get_option_value("listchars", { scope = "local", win = win })
    if vim.w[win].nvim_saved_listchars == nil then
      vim.w[win].nvim_saved_listchars = local_val
    end
    local base = local_val ~= "" and local_val or vim.o.listchars
    if not base:find("lead:") then
      vim.wo[win].listchars = base == "" and "lead:·" or (base .. ",lead:·")
    end
  elseif vim.w[win].nvim_saved_listchars ~= nil then
    vim.wo[win].listchars = vim.w[win].nvim_saved_listchars
    vim.w[win].nvim_saved_listchars = nil
  end
end

vim.api.nvim_create_autocmd("ModeChanged", {
  group = augroup,
  pattern = "*:[vV\22]*",
  callback = function()
    set_visual_lead(true)
  end,
  desc = "Show leading spaces in Visual mode",
})

vim.api.nvim_create_autocmd("ModeChanged", {
  group = augroup,
  pattern = "[vV\22]*:*",
  callback = function(event)
    local new_mode = event.match:match(":(.*)$") or ""
    if not new_mode:find("^[vV\22]") then
      set_visual_lead(false)
    end
  end,
  desc = "Hide leading spaces when leaving Visual mode",
})

vim.api.nvim_create_autocmd("WinLeave", {
  group = augroup,
  callback = function()
    set_visual_lead(false)
  end,
  desc = "Restore listchars when leaving window",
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

local last_quit_mode = nil ---@type "cur"|"all"|nil

vim.api.nvim_create_autocmd("CmdlineLeave", {
  group = augroup,
  pattern = ":",
  callback = function()
    local aborted = vim.v.event and vim.v.event.abort
    local cmd = (not aborted) and vim.trim(vim.fn.getcmdline()) or ""
    if cmd:match("^qa[l]*!$") or cmd:match("^cq[uit]*!?$") then
      last_quit_mode = "all"
    elseif cmd:match("^q[uit]*!$") then
      last_quit_mode = "cur"
    else
      last_quit_mode = nil
    end
    vim.schedule(function()
      last_quit_mode = nil
    end)
  end,
  desc = "Track force-quit command flags for QuitPre",
})

vim.api.nvim_create_autocmd("QuitPre", {
  group = augroup,
  callback = function()
    local cur = vim.api.nvim_get_current_win()
    local cur_buf = vim.api.nvim_win_get_buf(cur)
    local cur_ft = vim.bo[cur_buf].filetype
    if sidebar_ft[cur_ft] or vim.api.nvim_win_get_config(cur).relative ~= "" then
      return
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
    if #to_close == 0 then
      return
    end

    local quit_mode = last_quit_mode
    local cur_modified = vim.bo[cur_buf].modified
    local other_modified = false
    for _, buf in ipairs(vim.api.nvim_list_bufs()) do
      if buf ~= cur_buf and vim.bo[buf].buflisted and vim.bo[buf].modified then
        other_modified = true
        break
      end
    end

    local blocked = false
    local warn_msg = "Unsaved changes: save with :w or force quit with :q! / :qa!"
    if quit_mode == "all" then
      blocked = false
    elseif quit_mode == "cur" then
      blocked = other_modified
      warn_msg = "Other buffers have unsaved changes: save with :wa or force quit with :qa!"
    else
      blocked = cur_modified or other_modified
    end

    if blocked then
      local view = vim.fn.winsaveview()
      local saved_cmdheight = vim.o.cmdheight
      -- Open a sibling split of the current buffer before `:q` closes `cur`, so
      -- `edgy` never sees zero main windows (which would let `winfixheight`
      -- bottom panels inflate `cmdheight` and crush the restored code window).
      local ok_keep, keep = pcall(vim.api.nvim_open_win, cur_buf, false, { split = "above", win = cur })
      if not ok_keep then
        ok_keep, keep = pcall(vim.api.nvim_open_win, cur_buf, false, { split = "left", win = cur })
      end
      vim.schedule(function()
        if vim.o.cmdheight ~= saved_cmdheight then
          vim.o.cmdheight = saved_cmdheight
        end
        if ok_keep and keep and vim.api.nvim_win_is_valid(keep) then
          vim.api.nvim_set_current_win(keep)
          pcall(vim.fn.winrestview, view)
        end
        vim.notify(warn_msg, vim.log.levels.WARN)
      end)
      return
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
