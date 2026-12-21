local settings = require("core.settings")
local system = require("utils.system")

--- Resolve a linter's configured executable and verify it exists on `$PATH`.
---@param lint table
---@param name string
---@param ctx { filename: string, dirname: string }
---@return boolean
local function linter_available(lint, name, ctx)
  local linter = lint.linters[name]
  if type(linter) == "function" then
    linter = linter()
  end
  if type(linter) ~= "table" then
    return false
  end
  if type(linter.condition) == "function" and not linter.condition(ctx) then
    return false
  end
  local cmd = type(linter.cmd) == "function" and linter.cmd() or linter.cmd
  return type(cmd) == "string" and cmd ~= "" and system.executable(cmd)
end

return {
  {
    "stevearc/conform.nvim",
    event = { "BufWritePre" },
    cmd = { "ConformInfo" },
    keys = {
      {
        "<leader>cf",
        function()
          local format_opts = { async = true, lsp_format = "fallback" }
          -- Work around conform's `range_from_selection` off-by-one in visual-line mode (`V`),
          -- which drops the last byte of the final line (e.g. `}` in stylua).
          if vim.api.nvim_get_mode().mode == "V" then
            local start_row = vim.fn.line("v")
            local end_row = vim.fn.line(".")
            if start_row > end_row then
              start_row, end_row = end_row, start_row
            end
            local end_line = vim.api.nvim_buf_get_lines(0, end_row - 1, end_row, true)[1] or ""
            format_opts.range = {
              start = { start_row, 0 },
              ["end"] = { end_row, #end_line },
            }
          end
          require("conform").format(format_opts, function(err)
            if not err then
              local mode = vim.api.nvim_get_mode().mode
              if vim.startswith(mode:lower(), "v") then
                vim.api.nvim_feedkeys(vim.api.nvim_replace_termcodes("<Esc>", true, false, true), "n", true)
              end
            end
          end)
        end,
        mode = { "n", "x" },
        desc = "Format buffer / selection",
      },
    },
    init = function()
      vim.o.formatexpr = "v:lua.require'conform'.formatexpr()"
      vim.g.autoformat = settings.format_on_save

      vim.api.nvim_create_autocmd("User", {
        pattern = "VeryLazy",
        once = true,
        callback = function()
          Snacks.toggle({
            name = "Format on save (global)",
            get = function()
              return vim.g.autoformat ~= false
            end,
            set = function(state)
              vim.g.autoformat = state
            end,
          }):map("<leader>uf")

          Snacks.toggle({
            name = "Format on save (buffer)",
            get = function()
              if vim.b.autoformat ~= nil then
                return vim.b.autoformat
              end
              return vim.g.autoformat ~= false
            end,
            set = function(state)
              vim.b.autoformat = state
            end,
          }):map("<leader>uF")
        end,
      })
    end,
    ---@module "conform"
    ---@type conform.setupOpts
    opts = {
      default_format_opts = {
        timeout_ms = settings.format_timeout,
        lsp_format = "fallback",
      },
      -- Language modules (`lua/plugins/lang/*.lua`) populate `formatters_by_ft` and `formatters`.
      formatters_by_ft = {},
      formatters = {},
      format_on_save = function(bufnr)
        if vim.b[bufnr].autoformat == false then
          return
        end
        if vim.b[bufnr].autoformat == nil and vim.g.autoformat == false then
          return
        end
        if vim.bo[bufnr].buftype ~= "" or vim.bo[bufnr].filetype == "bigfile" then
          return
        end
        return {
          timeout_ms = settings.format_timeout,
          lsp_format = "fallback",
        }
      end,
      notify_on_error = true,
      notify_no_formatters = false,
    },
  },
  {
    "mfussenegger/nvim-lint",
    event = { "BufReadPost", "BufNewFile", "BufWritePost" },
    cmd = { "Lint", "LintInfo" },
    opts = {
      events = { "BufWritePost", "BufReadPost", "InsertLeave", "TextChanged", "TextChangedI" },
      -- Language modules (`lua/plugins/lang/*.lua`) populate `linters_by_ft` and `linters`.
      ---@type table<string, string[]>
      linters_by_ft = {},
      ---@type table<string, table>
      linters = {},
    },
    config = function(_, opts)
      local lint = require("lint")

      for name, custom in pairs(opts.linters or {}) do
        local existing = lint.linters[name]
        if type(custom) == "table" and type(existing) == "table" then
          lint.linters[name] = vim.tbl_deep_extend("force", existing, custom)
        else
          lint.linters[name] = custom
        end
      end

      lint.linters_by_ft = opts.linters_by_ft or {}

      local function resolve_linters(buf)
        if not vim.api.nvim_buf_is_valid(buf) then
          return {}
        end
        if vim.bo[buf].buftype ~= "" or not vim.bo[buf].modifiable or vim.bo[buf].filetype == "bigfile" then
          return {}
        end

        local names = lint._resolve_linter_by_ft(vim.bo[buf].filetype)
        names = vim.list_extend({}, names)
        if #names == 0 then
          vim.list_extend(names, lint.linters_by_ft["_"] or {})
        end
        vim.list_extend(names, lint.linters_by_ft["*"] or {})

        local filename = vim.api.nvim_buf_get_name(buf)
        local ctx = {
          filename = filename,
          dirname = vim.fs.dirname(filename),
        }

        local seen = {}
        local available = {}
        for _, name in ipairs(names) do
          if not seen[name] and linter_available(lint, name, ctx) then
            seen[name] = true
            available[#available + 1] = name
          end
        end
        return available
      end

      local function run_lint(buf, filter)
        buf = buf or vim.api.nvim_get_current_buf()
        local names = resolve_linters(buf)
        if #names > 0 then
          local lint_opts = filter and { filter = filter } or nil
          vim.api.nvim_buf_call(buf, function()
            lint.try_lint(names, lint_opts)
          end)
        end
      end

      local timers = {}
      local pending_full = {}
      local function debounced_lint(buf, filter, delay_ms)
        if filter == nil then
          pending_full[buf] = true
        end
        local timer = timers[buf]
        if timer then
          timer:stop()
        else
          timer = assert(vim.uv.new_timer())
          timers[buf] = timer
        end
        timer:start(
          delay_ms or 100,
          0,
          vim.schedule_wrap(function()
            local run_filter = pending_full[buf] and nil or filter
            pending_full[buf] = nil
            if timers[buf] == timer then
              timers[buf] = nil
            end
            if not timer:is_closing() then
              timer:stop()
              timer:close()
            end
            run_lint(buf, run_filter)
          end)
        )
      end

      -- Only re-run stdin-capable linters on unsaved edits; run all linters on read/save.
      local live_events = { InsertLeave = true, TextChanged = true, TextChangedI = true }
      vim.api.nvim_create_autocmd(opts.events, {
        group = vim.api.nvim_create_augroup("nvim_lint", { clear = true }),
        callback = function(event)
          local delay = event.event == "TextChangedI" and 300 or 100
          debounced_lint(event.buf, live_events[event.event] and "stdin" or nil, delay)
        end,
        desc = "Run available nvim-lint linters",
      })

      vim.api.nvim_create_user_command("Lint", function()
        run_lint(vim.api.nvim_get_current_buf())
      end, { desc = "Run linters for current buffer" })

      vim.api.nvim_create_user_command("LintInfo", function()
        local buf = vim.api.nvim_get_current_buf()
        local ft = vim.bo[buf].filetype
        local configured = lint._resolve_linter_by_ft(ft)
        local active = resolve_linters(buf)
        local msg = ("filetype: %s\nconfigured: %s\nactive: %s"):format(
          ft ~= "" and ft or "(none)",
          #configured > 0 and table.concat(configured, ", ") or "(none)",
          #active > 0 and table.concat(active, ", ") or "(none)"
        )
        vim.notify(msg, vim.log.levels.INFO, { title = "nvim-lint" })
      end, { desc = "Show configured and active linters for current buffer" })
    end,
  },
}
