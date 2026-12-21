local test_icons = require("utils.icons").get("test")

--- Per-buffer save-watcher fallback (upstream `neotest.watch` requires an LSP
--- client and hits an `expand(name, ":p")` bug on Neovim 0.13).
---@type table<integer, integer>
local watch_autocmds = {}

local function toggle_file_watch()
  local buf = vim.api.nvim_get_current_buf()
  local path = vim.api.nvim_buf_get_name(buf)
  if path == "" then
    vim.notify("Save the buffer to a file before watching tests", vim.log.levels.WARN, { title = "Neotest" })
    return
  end

  local name = vim.fs.basename(path)
  if watch_autocmds[buf] then
    pcall(vim.api.nvim_del_autocmd, watch_autocmds[buf])
    watch_autocmds[buf] = nil
    vim.notify("Stopped watching " .. name, vim.log.levels.INFO, { title = "Neotest" })
    return
  end

  local augroup = vim.api.nvim_create_augroup("nvim_neotest_watch", { clear = false })
  watch_autocmds[buf] = vim.api.nvim_create_autocmd("BufWritePost", {
    group = augroup,
    buffer = buf,
    callback = function()
      local current = vim.api.nvim_buf_get_name(buf)
      if current ~= "" then
        require("neotest").run.run(current)
      end
    end,
    desc = "Re-run neotest file on save",
  })

  vim.api.nvim_create_autocmd("BufWipeout", {
    group = augroup,
    buffer = buf,
    once = true,
    callback = function()
      watch_autocmds[buf] = nil
    end,
  })

  vim.notify("Watching " .. name .. " (re-runs on save)", vim.log.levels.INFO, { title = "Neotest" })
  require("neotest").run.run(path)
end

--- Resolve keyed or list-style adapter specs declared by `lua/plugins/lang/*.lua`.
---@param raw table
---@return table[]
local function resolve_adapters(raw)
  local resolved = {}
  for key, value in pairs(raw or {}) do
    if value ~= false then
      if type(key) == "number" then
        resolved[#resolved + 1] = value
      else
        local ok, adapter = pcall(require, key)
        if ok and adapter then
          local cfg = type(value) == "table" and value or {}
          if type(adapter) == "table" and type(adapter.setup) == "function" then
            adapter = adapter.setup(cfg)
          elseif type(adapter) == "function" then
            adapter = adapter(cfg)
          else
            local mt = getmetatable(adapter)
            if mt and type(mt.__call) == "function" then
              adapter = adapter(cfg)
            end
          end
          if adapter then
            resolved[#resolved + 1] = adapter
          end
        end
      end
    end
  end
  return resolved
end

return {
  {
    "nvim-neotest/neotest",
    dependencies = {
      "nvim-neotest/nvim-nio",
      "nvim-lua/plenary.nvim",
      "nvim-treesitter/nvim-treesitter",
    },
    cmd = { "Neotest" },
    -- stylua: ignore
    keys = {
      { "<leader>tr", function() require("neotest").run.run() end, desc = "Run nearest test" },
      { "<leader>tt", function() require("neotest").run.run(vim.fn.expand("%")) end, desc = "Run current file" },
      { "<leader>tT", function() require("neotest").run.run(vim.uv.cwd()) end, desc = "Run all test files" },
      { "<leader>tl", function() require("neotest").run.run_last() end, desc = "Run last test" },
      { "<leader>ts", function() require("neotest").summary.toggle() end, desc = "Toggle test summary" },
      { "<leader>to", function() require("neotest").output.open({ enter = true, auto_close = true }) end, desc = "Show test output" },
      { "<leader>tO", function() require("neotest").output_panel.toggle() end, desc = "Toggle output panel" },
      { "<leader>tS", function() require("neotest").run.stop() end, desc = "Stop test" },
      { "<leader>tw", toggle_file_watch, desc = "Toggle test watch (on save)" },
      { "<leader>td", function() require("neotest").run.run({ suite = false, strategy = "dap" }) end, desc = "Debug nearest test" },
    },
    opts = {
      -- Language modules (`lua/plugins/lang/*.lua`) register adapters by module name or table here.
      adapters = {},
      status = {
        virtual_text = false,
        signs = true,
      },
      output = {
        -- Avoid racing with `output_panel`'s first-run hidden terminal init
        -- (which emits `WinEnter` and instantly auto-closes the output float).
        -- Press `<leader>to` to inspect output or `<leader>tO` for the panel.
        open_on_run = false,
      },
      floating = {
        border = "rounded",
      },
      icons = {
        failed = test_icons.Failed,
        passed = test_icons.Passed,
        running = test_icons.Running,
        running_animated = { "", "󰪞", "󰪟", "󰪠", "󰪡", "󰪢", "󰪣", "󰪤", "󰪥" },
        skipped = test_icons.Skipped,
        unknown = test_icons.Unknown,
      },
      quickfix = {
        open = function()
          local ok, trouble = pcall(require, "trouble")
          if ok then
            trouble.open({ mode = "quickfix", focus = false })
          else
            vim.cmd("copen")
          end
        end,
      },
    },
    config = function(_, opts)
      opts = vim.deepcopy(opts or {})
      opts.adapters = resolve_adapters(opts.adapters)

      local neotest_ns = vim.api.nvim_create_namespace("neotest")
      vim.diagnostic.config({
        virtual_text = {
          format = function(diagnostic)
            return diagnostic.message:gsub("\n", " "):gsub("\t", " "):gsub("%s+", " "):gsub("^%s+", "")
          end,
        },
      }, neotest_ns)

      require("neotest").setup(opts)
    end,
  },
}
