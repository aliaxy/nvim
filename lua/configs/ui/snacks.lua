local settings = require("core.settings")
local icon_sets = require("utils.icons")

local icons = {
  documents = icon_sets.get("documents", true),
  misc = icon_sets.get("misc", true),
  ui = icon_sets.get("ui", true),
}

local function dashboard_footer()
  local stats = require("lazy.stats").stats()
  local ms = math.floor(stats.startuptime * 100 + 0.5) / 100
  local version = vim.version()

  return {
    align = "center",
    padding = 1,
    text = {
      { " neovim ", hl = "footer" },
      { ("v%d.%d.%d"):format(version.major, version.minor, version.patch), hl = "special" },
      { " loaded ", hl = "footer" },
      { stats.loaded .. "/" .. stats.count, hl = "special" },
      { " plugins in ", hl = "footer" },
      { ms .. "ms", hl = "special" },
    },
  }
end

-- `snacks.dashboard` opens with `buf = 0, win = 0` on startup (skipping
-- `Snacks.win` style keys) and sets filetype under `eventignore = "all"`, so
-- lock scrolling via the `SnacksDashboardOpened` user event instead.
vim.api.nvim_create_autocmd("User", {
  group = vim.api.nvim_create_augroup("nvim_snacks_dashboard", { clear = true }),
  pattern = "SnacksDashboardOpened",
  callback = function()
    local buf = vim.api.nvim_get_current_buf()
    local win = vim.api.nvim_get_current_win()
    vim.wo[win].scrolloff = 0
    vim.wo[win].sidescrolloff = 0

    local blocked = {
      "<ScrollWheelUp>",
      "<ScrollWheelDown>",
      "<ScrollWheelLeft>",
      "<ScrollWheelRight>",
      "<S-ScrollWheelUp>",
      "<S-ScrollWheelDown>",
      "<S-ScrollWheelLeft>",
      "<S-ScrollWheelRight>",
      "<C-ScrollWheelUp>",
      "<C-ScrollWheelDown>",
      "<C-ScrollWheelLeft>",
      "<C-ScrollWheelRight>",
      "<M-ScrollWheelUp>",
      "<M-ScrollWheelDown>",
      "<M-ScrollWheelLeft>",
      "<M-ScrollWheelRight>",
      "<C-d>",
      "<C-u>",
      "<C-f>",
      "<C-b>",
      "<C-e>",
      "<C-y>",
      "h",
      -- Keep `l` free for the dashboard's `:Lazy` shortcut.
      "<Left>",
      "<Right>",
      "zh",
      "zl",
    }
    for _, key in ipairs(blocked) do
      vim.keymap.set({ "n", "i", "v", "x" }, key, "<Nop>", { buffer = buf, silent = true, nowait = true })
    end
  end,
})

return {
  bigfile = {
    enabled = true,
    notify = true,
    size = 1.5 * 1024 * 1024,
    line_length = 1000,
  },

  dashboard = {
    enabled = settings.dashboard_enabled,
    width = 52,
    pane_gap = 4,
    preset = {
      header = table.concat(settings.dashboard_header, "\n"),
      keys = {
        { icon = icons.documents.FileFind, key = "f", desc = "Find file", action = ":lua Snacks.picker.files()" },
        { icon = icons.misc.Neovim, key = "s", desc = "Smart find", action = ":lua Snacks.picker.smart()" },
        { icon = icons.documents.Word, key = "g", desc = "Grep text", action = ":lua Snacks.picker.grep()" },
        { icon = icons.documents.Files, key = "r", desc = "Recent files", action = ":lua Snacks.picker.recent()" },
        { icon = icons.ui.FolderWithHeart, key = "p", desc = "Projects", action = ":lua Snacks.picker.projects()" },
        {
          icon = icons.ui.History,
          key = "R",
          desc = "Restore session",
          action = ":lua require('persistence').load()",
        },
        {
          icon = icons.ui.Gear,
          key = "c",
          desc = "Config",
          action = ":lua Snacks.picker.files({ cwd = require('utils.system').config_dir })",
        },
        { icon = icons.ui.Package, key = "l", desc = "Lazy", action = ":Lazy" },
        { icon = icons.ui.SignOut, key = "q", desc = "Quit", action = ":qa" },
      },
    },
    sections = {
      { section = "header" },
      { section = "keys", gap = 1, padding = 1 },
      dashboard_footer,
    },
  },

  dim = {
    enabled = false,
    animate = { enabled = false },
  },

  -- Keep netrw free for `oil.nvim` to own `nvim .`; open the expandable tree
  -- sidebar on demand via `<C-n>` or `<leader>e`.
  explorer = {
    enabled = true,
    replace_netrw = false,
  },

  image = {
    enabled = true,
    doc = {
      enabled = true,
      inline = true,
      float = true,
      max_width = 80,
      max_height = 40,
    },
  },

  indent = {
    enabled = true,
    animate = { enabled = false },
    scope = { enabled = true },
  },

  input = {
    enabled = true,
    icon = icons.ui.Pencil,
    expand = true,
  },

  lazygit = {
    enabled = true,
    configure = true,
  },

  notifier = {
    enabled = true,
    timeout = 3000,
    style = "compact",
    top_down = true,
    -- Suppress harmless Neovim 0.13 LSP watcher notices when servers (e.g. `gopls`)
    -- register watches on optional directories like `vendor/` that do not exist yet.
    filter = function(notif)
      if type(notif.msg) == "string" and notif.msg:find("file watcher failed: ENOENT", 1, true) then
        return false
      end
      return true
    end,
  },

  picker = {
    enabled = true,
    ui_select = true,
    prompt = icons.ui.ChevronRight,
    layout = {
      cycle = true,
      preset = function()
        return vim.o.columns >= 120 and "default" or "vertical"
      end,
    },
    matcher = {
      fuzzy = true,
      smartcase = true,
      ignorecase = true,
      filename_bonus = true,
      file_pos = true,
      cwd_bonus = true,
      frecency = true,
      history_bonus = true,
    },
    formatters = {
      file = {
        filename_first = true,
        truncate = 60,
      },
    },
    sources = {
      explorer = {
        hidden = true,
        ignored = false,
        win = {
          -- Override snacks.picker's default `<c-n> = list_down` so `<C-n>` toggles closed.
          list = { keys = { ["<c-n>"] = { "close", mode = { "n", "i" } } } },
          input = { keys = { ["<c-n>"] = { "close", mode = { "n", "i" } } } },
        },
      },
    },
  },

  quickfile = { enabled = true },
  scope = { enabled = true },
  scroll = { enabled = false },
  statuscolumn = { enabled = false },

  terminal = {
    enabled = true,
    win = {
      style = "terminal",
    },
  },

  words = {
    enabled = true,
    debounce = 200,
    notify_jump = false,
  },

  styles = {
    dashboard = {
      wo = {
        scrolloff = 0,
        sidescrolloff = 0,
        wrap = false,
      },
    },
    notification = {
      wo = {
        wrap = true,
        linebreak = true,
      },
    },
  },
}
