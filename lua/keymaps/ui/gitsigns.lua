local M = {}

-- Keep gitsigns mappings buffer-local so they only exist after gitsigns attaches.
local function map(bufnr, mode, lhs, rhs, desc, opts)
  opts = opts or {}
  opts.buffer = bufnr
  opts.desc = desc
  vim.keymap.set(mode, lhs, rhs, opts)
end

function M.on_attach(bufnr)
  local gitsigns = require("gitsigns")

  -- Preserve built-in diff navigation when the current window is in diff mode.
  map(bufnr, "n", "]g", function()
    if vim.wo.diff then
      return "]g"
    end
    vim.schedule(function()
      gitsigns.nav_hunk("next")
    end)
    return "<Ignore>"
  end, "Next git hunk", { expr = true })

  map(bufnr, "n", "[g", function()
    if vim.wo.diff then
      return "[g"
    end
    vim.schedule(function()
      gitsigns.nav_hunk("prev")
    end)
    return "<Ignore>"
  end, "Previous git hunk", { expr = true })

  -- Hunk actions use the current hunk in normal mode and the selected range in visual mode.
  map(bufnr, "n", "<leader>gs", gitsigns.stage_hunk, "Stage git hunk")
  map(bufnr, "v", "<leader>gs", function()
    gitsigns.stage_hunk({ vim.fn.line("."), vim.fn.line("v") })
  end, "Stage selected git hunk")

  map(bufnr, "n", "<leader>gr", gitsigns.reset_hunk, "Reset git hunk")
  map(bufnr, "v", "<leader>gr", function()
    gitsigns.reset_hunk({ vim.fn.line("."), vim.fn.line("v") })
  end, "Reset selected git hunk")

  map(bufnr, "n", "<leader>gR", gitsigns.reset_buffer, "Reset git buffer")
  map(bufnr, "n", "<leader>gp", gitsigns.preview_hunk, "Preview git hunk")
  map(bufnr, "n", "<leader>gb", function()
    gitsigns.blame_line({ full = true })
  end, "Blame git line")
  map(bufnr, { "o", "x" }, "ih", gitsigns.select_hunk, "Git hunk")
end

return M
