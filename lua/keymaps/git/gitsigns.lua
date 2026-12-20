local buf_map = require("utils.keymap").buf_set

local M = {}

---@param bufnr integer
function M.attach(bufnr)
  local gs = require("gitsigns")

  -- Hunk navigation (falls back to native diff navigation in diff mode)
  buf_map(bufnr, "n", "]g", function()
    if vim.wo.diff then
      vim.cmd.normal({ "]c", bang = true })
    else
      gs.nav_hunk("next")
    end
  end, "Next git hunk")

  buf_map(bufnr, "n", "[g", function()
    if vim.wo.diff then
      vim.cmd.normal({ "[c", bang = true })
    else
      gs.nav_hunk("prev")
    end
  end, "Prev git hunk")

  buf_map(bufnr, "n", "]G", function()
    gs.nav_hunk("last")
  end, "Last git hunk")

  buf_map(bufnr, "n", "[G", function()
    gs.nav_hunk("first")
  end, "First git hunk")

  -- Stage & reset
  buf_map(bufnr, "n", "<leader>gs", gs.stage_hunk, "Stage / unstage hunk")
  buf_map(bufnr, "x", "<leader>gs", function()
    gs.stage_hunk({ vim.fn.line("."), vim.fn.line("v") })
  end, "Stage / unstage selected lines")

  buf_map(bufnr, "n", "<leader>gr", gs.reset_hunk, "Reset hunk")
  buf_map(bufnr, "x", "<leader>gr", function()
    gs.reset_hunk({ vim.fn.line("."), vim.fn.line("v") })
  end, "Reset selected lines")

  buf_map(bufnr, "n", "<leader>ga", gs.stage_buffer, "Stage buffer")
  buf_map(bufnr, "n", "<leader>gR", gs.reset_buffer, "Reset buffer")

  -- Preview, blame & diff
  buf_map(bufnr, "n", "<leader>gp", gs.preview_hunk_inline, "Preview hunk inline")
  buf_map(bufnr, "n", "<leader>gP", gs.preview_hunk, "Preview hunk popup")
  buf_map(bufnr, "n", "<leader>gb", function()
    gs.blame_line({ full = true })
  end, "Blame line")
  buf_map(bufnr, "n", "<leader>gf", gs.blame, "Blame file")
  buf_map(bufnr, "n", "<leader>gD", gs.diffthis, "Diff this")

  -- Text object
  buf_map(bufnr, { "o", "x" }, "ih", ":<C-U>Gitsigns select_hunk<CR>", "Git hunk")
end

return M
