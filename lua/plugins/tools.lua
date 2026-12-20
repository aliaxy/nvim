local function close_tool_windows()
  local ok_edgy, edgy = pcall(require, "edgy")
  if ok_edgy then
    pcall(edgy.close)
  end

  local ok_snacks, snacks = pcall(require, "snacks")
  if ok_snacks and snacks.picker then
    for _, picker in ipairs(snacks.picker.get({ source = "explorer" })) do
      pcall(picker.close, picker)
    end
  end
end

local function load_session(opts)
  local persistence = require("persistence")
  local target = opts and opts.last and persistence.last() or persistence.current()
  if not target or vim.fn.filereadable(target) == 0 then
    if not (opts and opts.last) then
      target = persistence.current({ branch = false })
    end
  end
  if not target or vim.fn.filereadable(target) == 0 then
    vim.notify("No saved session found", vim.log.levels.INFO, { title = "Session" })
    return
  end
  persistence.load(opts)
end

return {
  {
    "folke/persistence.nvim",
    event = "BufReadPre",
    opts = {
      need = 1,
      branch = true,
    },
    config = function(_, opts)
      require("persistence").setup(opts)

      -- Close docked sidebars and explorer before `mksession` so restored sessions stay clean.
      vim.api.nvim_create_autocmd("User", {
        group = vim.api.nvim_create_augroup("nvim_persistence", { clear = true }),
        pattern = "PersistenceSavePre",
        callback = close_tool_windows,
        desc = "Close tool windows before saving session",
      })
    end,
    -- stylua: ignore
    keys = {
      { "<leader>qs", function() load_session() end, desc = "Restore session" },
      { "<leader>qS", function() require("persistence").select() end, desc = "Select session" },
      { "<leader>ql", function() load_session({ last = true }) end, desc = "Restore last session" },
      {
        "<leader>qd",
        function()
          require("persistence").stop()
          vim.notify("Session auto-save disabled for this instance", vim.log.levels.INFO, { title = "Session" })
        end,
        desc = "Don't save current session",
      },
    },
  },
}
