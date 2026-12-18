return {
  cmdline = {
    enabled = true,
    view = "cmdline_popup",
  },
  messages = {
    enabled = true,
    view = "notify",
    view_error = "notify",
    view_warn = "notify",
    view_history = "messages",
    view_search = "virtualtext",
  },
  popupmenu = {
    enabled = true,
    backend = "nui",
  },
  -- Keep `vim.notify` owned directly by `snacks.notifier` to avoid double wrapping.
  notify = {
    enabled = false,
  },
  lsp = {
    -- `lualine.nvim` already tracks per-client LSP progress; avoid duplicate spinners.
    progress = { enabled = false },
    -- `blink.cmp` owns signature help; keep hover docs styled by noice.
    signature = { enabled = false },
    hover = { enabled = true, silent = true },
    override = {
      ["vim.lsp.util.convert_input_to_markdown_lines"] = true,
      ["vim.lsp.util.stylize_markdown"] = true,
    },
  },
  routes = {
    {
      filter = {
        event = "msg_show",
        any = {
          { find = "%d+L, %d+B" },
          { find = "; after #%d+" },
          { find = "; before #%d+" },
          { find = "%d+ fewer lines" },
          { find = "%d+ more lines" },
          { find = "%d+ lines yanked" },
        },
      },
      view = "mini",
    },
  },
  presets = {
    bottom_search = true,
    command_palette = true,
    long_message_to_split = true,
    inc_rename = false,
    lsp_doc_border = true,
  },
}
