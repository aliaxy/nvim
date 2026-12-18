local settings = require("core.settings")
local system = require("utils.system")

local transparent = settings.transparent_background
local clear_style = {}

return {
  flavour = settings.colorscheme_flavour,
  background = { light = "latte", dark = "macchiato" },
  transparent_background = transparent,
  show_end_of_buffer = false,
  term_colors = true,
  compile_path = system.path_join(system.cache_dir, "catppuccin"),

  -- Automatically enable Catppuccin integrations for installed lazy.nvim plugins.
  auto_integrations = true,

  styles = {
    comments = { "italic" },
    functions = { "bold" },
    keywords = { "italic" },
    operators = { "bold" },
    conditionals = { "bold" },
    loops = { "bold" },
    booleans = { "bold", "italic" },
  },

  integrations = {
    dropbar = { enabled = true, color_mode = true },
    native_lsp = {
      enabled = true,
      virtual_text = {
        errors = { "italic" },
        hints = { "italic" },
        warnings = { "italic" },
        information = { "italic" },
      },
      underlines = {
        errors = { "underline" },
        hints = { "underline" },
        warnings = { "underline" },
        information = { "underline" },
      },
    },
    semantic_tokens = true,
  },

  highlight_overrides = {
    all = function(cp)
      return {
        NormalFloat = { fg = cp.text, bg = transparent and cp.none or cp.mantle },
        FloatBorder = {
          fg = transparent and cp.blue or cp.surface1,
          bg = transparent and cp.none or cp.mantle,
        },
        CursorLineNr = { fg = cp.green },

        DiagnosticVirtualTextError = { bg = cp.none },
        DiagnosticVirtualTextWarn = { bg = cp.none },
        DiagnosticVirtualTextInfo = { bg = cp.none },
        DiagnosticVirtualTextHint = { bg = cp.none },
        LspInfoBorder = { link = "FloatBorder" },

        Pmenu = { fg = cp.overlay2, bg = transparent and cp.none or cp.base },
        PmenuBorder = { fg = cp.surface1, bg = transparent and cp.none or cp.base },
        PmenuSel = { bg = cp.surface1, fg = cp.text, style = { "bold" } },
        PmenuMatch = { fg = cp.blue, style = { "bold" } },
        PmenuMatchSel = { bg = cp.surface1, fg = cp.blue, style = { "bold" } },

        SnacksDashboardHeader = { fg = cp.blue },
        SnacksDashboardIcon = { fg = cp.green },
        SnacksDashboardDesc = { fg = cp.green },
        SnacksDashboardKey = { fg = cp.pink, style = { "italic" } },
        SnacksDashboardFooter = { fg = cp.yellow },
        SnacksDashboardSpecial = { fg = cp.yellow },

        ["@keyword.return"] = { fg = cp.pink, style = clear_style },
        ["@error.c"] = { fg = cp.none, style = clear_style },
        ["@error.cpp"] = { fg = cp.none, style = clear_style },
      }
    end,
  },
}
