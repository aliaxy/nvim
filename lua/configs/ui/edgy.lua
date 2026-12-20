local function trouble_filter(position, mode_predicate)
  return function(_, win)
    local trouble = vim.w[win].trouble
    return trouble
      and trouble.position == position
      and trouble.type == "split"
      and trouble.relative == "editor"
      and not vim.w[win].trouble_preview
      and (not mode_predicate or mode_predicate(trouble.mode))
  end
end

return {
  animate = { enabled = false },
  close_when_all_hidden = true,
  -- Avoid edgy's unguarded `vim.cmd("qa")` inside `WinClosed`, which throws an
  -- uncaught Lua traceback on `E37` when a buffer has unsaved edits.
  -- `QuitPre` in `lua/core/autocmds.lua` closes leftover sidebars cleanly.
  exit_when_last = false,
  wo = {
    winbar = true,
    winfixwidth = true,
    winfixheight = false,
    winhighlight = "WinBar:EdgyWinBar,Normal:EdgyNormal",
  },
  -- Use edgy's built-in `<C-w>+/-/>/<` and `<C-w>=` resize keys (macOS claims
  -- `<C-Arrow>` and AeroSpace claims `<A-*>`).
  -- Keep `snacks.explorer` unmanaged here so its nested input+list layout stays intact.
  bottom = {
    {
      ft = "snacks_terminal",
      size = { height = 0.3 },
      title = "Terminal %{b:snacks_terminal.id}",
      filter = function(_, win)
        local sw = vim.w[win].snacks_win
        return sw and sw.position == "bottom" and sw.relative == "editor" and not vim.w[win].trouble_preview
      end,
    },
    { ft = "qf", title = "QuickFix", size = { height = 0.3 } },
    {
      ft = "help",
      title = "Help",
      size = { height = 0.35 },
      filter = function(buf)
        return vim.bo[buf].buftype == "help"
      end,
    },
    {
      ft = "noice",
      size = { height = 0.35 },
      filter = function(_, win)
        return vim.api.nvim_win_get_config(win).relative == ""
      end,
    },
    { ft = "trouble", title = "Trouble", size = { height = 0.3 }, filter = trouble_filter("bottom") },
    -- Preserve `nvim-dap-view`'s interactive section tabs and control buttons in its own winbar.
    { ft = "dap-view", title = "Debug", size = { height = 0.28 }, wo = { winbar = false } },
    { ft = "dap-repl", title = "REPL", size = { height = 0.28 }, wo = { winbar = false } },
    { ft = "neotest-output-panel", title = "Test Output", size = { height = 0.3 } },
  },
  right = {
    {
      ft = "trouble",
      title = "Symbols",
      size = { width = 0.25 },
      filter = trouble_filter("right", function(mode)
        return mode == "symbols"
      end),
    },
    {
      ft = "trouble",
      title = "LSP",
      size = { width = 0.25 },
      filter = trouble_filter("right", function(mode)
        return mode ~= "symbols"
      end),
    },
    { ft = "grug-far", title = "Search & Replace", size = { width = 0.35 } },
    { ft = "OverseerList", title = "Tasks", size = { width = 0.25 } },
    { ft = "neotest-summary", title = "Tests", size = { width = 0.25 } },
    { ft = "sidekick_terminal", title = "AI", size = { width = 0.35 } },
  },
}
