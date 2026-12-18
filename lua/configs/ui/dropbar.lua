local excluded_ft = {
  help = true,
  lazy = true,
  noice = true,
  notify = true,
  oil = true,
  qf = true,
  snacks_dashboard = true,
  snacks_input = true,
  snacks_layout_box = true,
  snacks_picker_input = true,
  snacks_picker_list = true,
  snacks_picker_preview = true,
  snacks_terminal = true,
  trouble = true,
}

return function()
  local ui = require("utils.icons").get("ui")
  local utils = require("dropbar.utils")
  local sources = require("dropbar.sources")

  -- Display only the leaf filename before semantic breadcrumbs.
  local leaf_path = {
    get_symbols = function(buf, win, cursor)
      local symbols = sources.path.get_symbols(buf, win, cursor)
      return symbols[#symbols] and { symbols[#symbols] } or {}
    end,
  }

  return {
    bar = {
      hover = false,
      truncate = true,
      pick = { pivots = "etovxqpdygfblzhckisuran" },
      enable = function(buf, win)
        if not vim.api.nvim_buf_is_valid(buf) or not vim.api.nvim_win_is_valid(win) then
          return false
        end
        if vim.fn.win_gettype(win) ~= "" or vim.wo[win].winbar ~= "" then
          return false
        end
        local bt = vim.bo[buf].buftype
        if bt ~= "" and bt ~= "terminal" then
          return false
        end
        if excluded_ft[vim.bo[buf].filetype] then
          return false
        end
        return vim.api.nvim_buf_get_name(buf) ~= ""
      end,
      sources = function(buf)
        if vim.bo[buf].filetype == "markdown" then
          return { leaf_path, sources.markdown }
        end
        if vim.bo[buf].buftype == "terminal" then
          return { sources.terminal }
        end
        return {
          leaf_path,
          utils.source.fallback({
            sources.lsp,
            sources.treesitter,
          }),
        }
      end,
    },
    icons = {
      enable = true,
      ui = {
        bar = { separator = "  " },
        menu = { indicator = ui.ArrowClosed },
      },
    },
  }
end
