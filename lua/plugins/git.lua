return {
  {
    "lewis6991/gitsigns.nvim",
    event = { "BufReadPre", "BufNewFile" },
    opts = {
      signs = {
        add = { text = "+" },
        change = { text = "~" },
        delete = { text = "_" },
        topdelete = { text = "‾" },
        changedelete = { text = "~" },
      },
      on_attach = function(bufnr)
        local gitsigns = require("gitsigns")
        local map = require("utils.keymap").buf_set

        map(bufnr, "n", "]h", function()
          gitsigns.nav_hunk("next")
        end, "Next git hunk")

        map(bufnr, "n", "[h", function()
          gitsigns.nav_hunk("prev")
        end, "Previous git hunk")

        map(bufnr, "n", "<leader>ghs", gitsigns.stage_hunk, "Stage hunk")
        map(bufnr, "n", "<leader>ghr", gitsigns.reset_hunk, "Reset hunk")
        map(bufnr, "v", "<leader>ghs", function()
          gitsigns.stage_hunk({ vim.fn.line("."), vim.fn.line("v") })
        end, "Stage hunk")
        map(bufnr, "v", "<leader>ghr", function()
          gitsigns.reset_hunk({ vim.fn.line("."), vim.fn.line("v") })
        end, "Reset hunk")
        map(bufnr, "n", "<leader>ghp", gitsigns.preview_hunk, "Preview hunk")
        map(bufnr, "n", "<leader>ghb", gitsigns.blame_line, "Blame line")
      end,
    },
  },
}
