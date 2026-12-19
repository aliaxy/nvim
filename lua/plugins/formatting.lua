local settings = require("core.settings")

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
}
