return {
  default_file_explorer = true,
  delete_to_trash = true,
  skip_confirm_for_simple_edits = true,
  columns = { "icon" },
  view_options = {
    show_hidden = true,
    is_always_hidden = function(name)
      return name == ".git" or name == ".DS_Store"
    end,
  },
  float = {
    padding = 2,
    max_width = 0.75,
    max_height = 0.75,
    border = "rounded",
  },
  keymaps = {
    -- Keep <C-h>/<C-l> free for global window navigation.
    ["<C-h>"] = false,
    ["<C-l>"] = false,
    ["q"] = { "actions.close", mode = "n" },
  },
}
