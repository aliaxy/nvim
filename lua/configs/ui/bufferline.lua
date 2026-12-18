local icon_sets = require("utils.icons")
local settings = require("core.settings")

local ui = icon_sets.get("ui")
local diag = icon_sets.get("diagnostics", true)

local function get_palette()
  if not (vim.g.colors_name and vim.g.colors_name:find("catppuccin")) then
    return nil
  end
  local ok, palettes = pcall(require, "catppuccin.palettes")
  return ok and palettes.get_palette(settings.colorscheme_flavour) or nil
end

local cp = get_palette()

local function catppuccin_highlights()
  if not cp then
    return nil
  end
  local ok_bl, bl_theme = pcall(require, "catppuccin.special.bufferline")
  if not ok_bl then
    return nil
  end

  return bl_theme.get_theme({
    styles = { "italic", "bold" },
    custom = {
      all = {
        hint = { fg = cp.rosewater },
        hint_visible = { fg = cp.rosewater },
        hint_selected = { fg = cp.rosewater },
        hint_diagnostic = { fg = cp.rosewater },
        hint_diagnostic_visible = { fg = cp.rosewater },
        hint_diagnostic_selected = { fg = cp.rosewater },
      },
    },
  })
end

return {
  options = {
    mode = "buffers",
    themable = true,
    close_command = function(bufnr)
      Snacks.bufdelete({ buf = bufnr })
    end,
    right_mouse_command = function(bufnr)
      Snacks.bufdelete({ buf = bufnr })
    end,
    indicator = { icon = "▎", style = "icon" },
    modified_icon = "",
    left_trunc_marker = ui.Left,
    right_trunc_marker = ui.Right,
    show_buffer_close_icons = false,
    show_close_icon = false,
    separator_style = "thin",
    max_name_length = 20,
    max_prefix_length = 15,
    tab_size = 18,
    always_show_bufferline = true,
    auto_toggle_bufferline = true,
    diagnostics = "nvim_lsp",
    diagnostics_indicator = function(_, _, diagnostics_dict)
      local parts = {}
      if diagnostics_dict.error then
        table.insert(parts, diag.Error .. diagnostics_dict.error)
      end
      if diagnostics_dict.warning then
        table.insert(parts, diag.Warning .. diagnostics_dict.warning)
      end
      return #parts > 0 and (" " .. table.concat(parts, " ")) or ""
    end,
    groups = {
      items = {
        require("bufferline.groups").builtin.pinned:with({
          icon = "",
          highlight = cp and { fg = cp.peach } or nil,
        }),
      },
    },
    offsets = {
      {
        filetype = "snacks_layout_box",
        text = "Explorer",
        text_align = "center",
        separator = true,
      },
    },
  },
  highlights = catppuccin_highlights(),
}
