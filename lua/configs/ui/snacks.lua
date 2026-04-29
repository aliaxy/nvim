return {
  bigfile = { enabled = true },
  dashboard = {
    enabled = true,
    preset = {
      header = table.concat({
        "███╗   ██╗██╗   ██╗██╗███╗   ███╗",
        "████╗  ██║██║   ██║██║████╗ ████║",
        "██╔██╗ ██║██║   ██║██║██╔████╔██║",
        "██║╚██╗██║╚██╗ ██╔╝██║██║╚██╔╝██║",
        "██║ ╚████║ ╚████╔╝ ██║██║ ╚═╝ ██║",
        "╚═╝  ╚═══╝  ╚═══╝  ╚═╝╚═╝     ╚═╝",
      }, "\n"),
      keys = {
        { icon = " ", key = "f", desc = "Find file", action = ":lua Snacks.picker.files()" },
        { icon = "󰱼 ", key = "g", desc = "Grep text", action = ":lua Snacks.picker.grep()" },
        { icon = " ", key = "r", desc = "Recent files", action = ":lua Snacks.picker.recent()" },
        { icon = " ", key = "c", desc = "Config", action = ":lua Snacks.picker.files({ cwd = vim.fn.stdpath('config') })" },
        { icon = "󰒲 ", key = "l", desc = "Lazy", action = ":Lazy" },
        { icon = " ", key = "q", desc = "Quit", action = ":qa" },
      },
    },
  },
  indent = { enabled = true },
  input = { enabled = true },
  notifier = {
    enabled = true,
    timeout = 3000,
  },
  picker = {
    enabled = true,
    ui_select = true,
  },
  quickfile = { enabled = true },
  words = { enabled = true },
  styles = {
    notification = {
      wo = { wrap = true },
    },
  },
}
