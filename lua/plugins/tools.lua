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
  {
    "stevearc/overseer.nvim",
    cmd = {
      "OverseerOpen",
      "OverseerClose",
      "OverseerToggle",
      "OverseerRun",
      "OverseerShell",
      "OverseerTaskAction",
    },
    keys = {
      { "<leader>oo", "<cmd>OverseerToggle<cr>", desc = "Toggle task list" },
      {
        "<leader>or",
        function()
          local dir = vim.fn.getcwd()
          if vim.bo.buftype == "" then
            local name = vim.api.nvim_buf_get_name(0)
            if name ~= "" then
              dir = vim.fs.dirname(name)
            end
          end
          require("overseer.template").list({ dir = dir, filetype = vim.bo.filetype }, function(templates)
            local visible = vim.tbl_filter(function(tmpl)
              return not tmpl.hide
            end, templates or {})
            if #visible == 0 then
              vim.notify(
                "No project task templates found here (use <leader>os to run a shell command)",
                vim.log.levels.INFO,
                { title = "Overseer" }
              )
              return
            end
            vim.cmd("OverseerRun")
          end)
        end,
        desc = "Run task",
      },
      { "<leader>os", "<cmd>OverseerShell<cr>", desc = "Run shell command" },
      { "<leader>oa", "<cmd>OverseerTaskAction<cr>", desc = "Task action" },
      {
        "<leader>ol",
        function()
          local overseer = require("overseer")
          local tasks = overseer.list_tasks()
          if vim.tbl_isempty(tasks) then
            vim.notify("No previous tasks found", vim.log.levels.WARN, { title = "Overseer" })
          else
            overseer.run_action(tasks[1], "restart")
          end
        end,
        desc = "Restart last task",
      },
    },
    ---@module "overseer"
    ---@type overseer.SetupOpts
    opts = {
      dap = true,
      -- Upstream `devenv` template invokes `devenv shell "echo $DEVENV_TASKS"`, which
      -- fails JSON decoding under devenv 2.x and stalls `:OverseerRun`.
      disable_template_modules = { "overseer.template.devenv" },
      task_list = {
        -- Match `edgy.lua` right-side dock (`ft = "OverseerList"`).
        direction = "right",
        keymaps = {
          -- Keep `<C-h/j/k/l>` free for `smart-splits.nvim` window navigation.
          ["<C-h>"] = false,
          ["<C-j>"] = false,
          ["<C-k>"] = false,
          ["<C-l>"] = false,
          ["<C-u>"] = "keymap.scroll_output_up",
          ["<C-d>"] = "keymap.scroll_output_down",
        },
      },
      form = {
        border = "rounded",
      },
      task_win = {
        border = "rounded",
      },
    },
  },
}
