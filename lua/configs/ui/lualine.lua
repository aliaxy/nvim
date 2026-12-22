local settings = require("core.settings")
local icon_sets = require("utils.icons")
local system = require("utils.system")

local icons = {
  aichat = icon_sets.get("aichat"),
  diagnostics = icon_sets.get("diagnostics", true),
  git = icon_sets.get("git"),
  misc = icon_sets.get("misc"),
  ui = icon_sets.get("ui"),
}

-- Track concurrent LSP progress per (client_id, token) so parallel servers
-- (e.g. `ruff` + `ty`, `vtsls` + `biome`) do not overwrite each other.
---@type table<string, string>
local lsp_progress = {}
local lsp_spinners = { "", "󰪞", "󰪟", "󰪠", "󰪡", "󰪢", "󰪣", "󰪤", "󰪥", "", "" }

local augroup = vim.api.nvim_create_augroup("nvim_lualine", { clear = true })

vim.api.nvim_create_autocmd("LspProgress", {
  group = augroup,
  pattern = { "begin", "report", "end" },
  callback = function(args)
    local params = args.data and args.data.params
    local data = params and params.value
    if not params or not data then
      return
    end

    local key = tostring(args.data.client_id or 0) .. ":" .. tostring(params.token or "")
    if data.kind == "end" then
      lsp_progress[key] = nil
    else
      local pct = data.percentage or 0
      local idx = 1 + math.floor(pct / 10)
      local spinner = lsp_spinners[idx] or lsp_spinners[#lsp_spinners]
      lsp_progress[key] = ("%s %d%%%% %s"):format(spinner, pct, data.title or "")
    end

    pcall(vim.cmd.redrawstatus)
  end,
})

vim.api.nvim_create_autocmd("LspDetach", {
  group = augroup,
  callback = function(args)
    local prefix = tostring(args.data and args.data.client_id or 0) .. ":"
    for key in pairs(lsp_progress) do
      if vim.startswith(key, prefix) then
        lsp_progress[key] = nil
      end
    end
  end,
})

vim.api.nvim_create_autocmd({ "RecordingEnter", "RecordingLeave" }, {
  group = augroup,
  callback = function()
    vim.schedule(function()
      pcall(vim.cmd.redrawstatus)
    end)
  end,
})

local function active_lsp_progress()
  local _, text = next(lsp_progress)
  return text or ""
end

local function has_catppuccin()
  return type(vim.g.colors_name) == "string" and vim.g.colors_name:find("catppuccin") ~= nil
end

local function get_palette()
  if not has_catppuccin() then
    return nil
  end
  local ok, palettes = pcall(require, "catppuccin.palettes")
  return ok and palettes.get_palette(settings.colorscheme_flavour) or nil
end

local function custom_theme()
  local colors = get_palette()
  if not colors then
    return "auto"
  end

  local bg = settings.transparent_background and "NONE" or colors.mantle
  return {
    normal = {
      a = { fg = colors.lavender, bg = colors.surface0, gui = "bold" },
      b = { fg = colors.text, bg = bg },
      c = { fg = colors.text, bg = bg },
    },
    command = { a = { fg = colors.peach, bg = colors.surface0, gui = "bold" } },
    insert = { a = { fg = colors.green, bg = colors.surface0, gui = "bold" } },
    visual = { a = { fg = colors.flamingo, bg = colors.surface0, gui = "bold" } },
    terminal = { a = { fg = colors.teal, bg = colors.surface0, gui = "bold" } },
    replace = { a = { fg = colors.red, bg = colors.surface0, gui = "bold" } },
    inactive = {
      a = { fg = colors.subtext0, bg = bg, gui = "bold" },
      b = { fg = colors.subtext0, bg = bg },
      c = { fg = colors.subtext0, bg = bg },
    },
  }
end

local function palette_hl(fg, gui)
  return function()
    local colors = get_palette()
    if not colors then
      return {}
    end
    return {
      fg = colors[fg],
      bg = settings.transparent_background and colors.none or nil,
      gui = gui,
    }
  end
end

local function has_enough_room()
  return vim.o.columns > 100
end

local function has_filetype()
  return vim.bo.filetype ~= ""
end

-- Read cached buffer-local state from `gitsigns.nvim` (O(1) and worktree-safe).
local function has_git()
  local head = vim.b.gitsigns_head
  return type(head) == "string" and head ~= ""
end

local function diff_source()
  local gs = vim.b.gitsigns_status_dict
  if gs then
    return { added = gs.added, modified = gs.changed, removed = gs.removed }
  end
end

local function abbreviate_path(path)
  if not path then
    return ""
  end
  path = vim.fs.normalize(path)
  if vim.startswith(path, system.home) then
    return "~" .. path:sub(#system.home + 1)
  end
  return path
end

local components = {}

components.separator = {
  function()
    return "│"
  end,
  padding = 0,
  color = palette_hl("surface1"),
  separator = { left = "", right = "" },
}

components.file_status = {
  function()
    local symbols = {}
    if vim.bo.modified then
      table.insert(symbols, "[+]")
    end
    if not vim.bo.modifiable then
      table.insert(symbols, "[-]")
    end
    if vim.bo.readonly then
      table.insert(symbols, "[RO]")
    end
    local filename = vim.fn.expand("%")
    if filename ~= "" and vim.bo.buftype == "" and vim.fn.filereadable(filename) == 0 then
      table.insert(symbols, "[New]")
    end
    return table.concat(symbols, "")
  end,
  padding = { left = -1, right = 1 },
  cond = has_filetype,
}

components.lsp = {
  function()
    local clients = vim.lsp.get_clients({ bufnr = 0 })
    local names = {}
    local seen = {}
    for _, client in ipairs(clients) do
      if client.name ~= "copilot" and not seen[client.name] then
        seen[client.name] = true
        table.insert(names, client.name)
      end
    end

    if #names == 0 then
      return icons.misc.NoActiveLsp
    end

    local progress = active_lsp_progress()
    if progress ~= "" then
      return ("%s [%s] %s"):format(icons.misc.LspAvailable, table.concat(names, ", "), progress)
    end
    return ("%s [%s]"):format(icons.misc.LspAvailable, table.concat(names, ", "))
  end,
  color = palette_hl("blue", "bold"),
  cond = has_enough_room,
}

components.copilot = {
  function()
    return icons.aichat.Copilot .. " "
  end,
  color = function()
    local colors = get_palette()
    if not colors then
      return {}
    end
    local fg = colors.teal
    if package.loaded["sidekick.status"] then
      local sk = require("sidekick.status").get()
      if sk then
        if sk.kind == "Error" or sk.kind == "Warning" then
          fg = colors.red
        elseif sk.busy then
          fg = colors.yellow
        end
      end
    elseif package.loaded["copilot.status"] then
      local status = require("copilot.status").data.status
      if status == "InProgress" then
        fg = colors.yellow
      elseif status == "Warning" or status == "Error" then
        fg = colors.red
      end
    end
    return {
      fg = fg,
      bg = settings.transparent_background and colors.none or nil,
    }
  end,
  cond = function()
    if not has_enough_room() or not package.loaded["copilot.client"] then
      return false
    end
    local client = require("copilot.client")
    return not client.is_disabled() and client.buf_is_attached(0)
  end,
  padding = { left = 0, right = 1 },
}

components.sidekick_cli = {
  function()
    local sessions = require("sidekick.status").cli()
    return icons.aichat.Chat .. " " .. (#sessions > 1 and tostring(#sessions) or "")
  end,
  color = palette_hl("mauve", "bold"),
  cond = function()
    if not has_enough_room() or not package.loaded["sidekick.status"] then
      return false
    end
    return #require("sidekick.status").cli() > 0
  end,
  padding = { left = 0, right = 1 },
}

components.macro_recording = {
  function()
    local reg = vim.fn.reg_recording()
    return reg ~= "" and ("@" .. reg) or ""
  end,
  color = palette_hl("peach", "bold"),
}

components.python_venv = {
  function()
    if vim.bo.filetype ~= "python" then
      return ""
    end
    local venv = vim.env.CONDA_DEFAULT_ENV or vim.env.VIRTUAL_ENV
    return venv and (icons.misc.PyEnv .. " " .. (vim.fs.basename(venv) or venv)) or ""
  end,
  color = palette_hl("green", "bold"),
  cond = has_enough_room,
}

components.tabwidth = {
  function()
    if vim.bo.expandtab then
      local width = vim.bo.shiftwidth > 0 and vim.bo.shiftwidth or vim.bo.tabstop
      return "SPC " .. width
    end
    return icons.ui.Tab .. " " .. vim.bo.tabstop
  end,
  padding = 1,
}

components.cwd = {
  function()
    return icons.ui.FolderWithHeart .. " " .. abbreviate_path(vim.uv.cwd())
  end,
  color = palette_hl("subtext0", "bold"),
  cond = has_enough_room,
}

components.file_location = {
  function()
    local line = vim.fn.line(".")
    local col = vim.fn.virtcol(".")
    local total = vim.fn.line("$")
    local pos
    if line == 1 then
      pos = "Top"
    elseif line == total then
      pos = "Bot"
    else
      pos = ("%2d%%%%"):format(math.floor(line / total * 100))
    end
    return ("%s · %3d:%-2d"):format(pos, line, col)
  end,
}

return {
  options = {
    icons_enabled = true,
    theme = custom_theme(),
    disabled_filetypes = { statusline = { "snacks_dashboard" }, winbar = {} },
    component_separators = "",
    section_separators = { left = "", right = "" },
    globalstatus = true,
  },
  sections = {
    lualine_a = { "mode" },
    lualine_b = {
      { "filetype", colored = true, icon_only = false, icon = { align = "left" } },
      components.file_status,
      vim.tbl_extend("force", components.separator, {
        cond = function()
          return has_git() and has_filetype()
        end,
      }),
    },
    lualine_c = {
      {
        "b:gitsigns_head",
        icon = icons.git.Branch,
        color = palette_hl("subtext0", "bold"),
        cond = has_git,
      },
      {
        "diff",
        symbols = {
          added = icons.git.Add .. " ",
          modified = icons.git.Mod_alt .. " ",
          removed = icons.git.Remove .. " ",
        },
        source = diff_source,
        colored = false,
        color = palette_hl("subtext0"),
        cond = has_git,
        padding = { right = 1 },
      },
      {
        function()
          return "%="
        end,
      },
      {
        "diagnostics",
        sources = { "nvim_diagnostic" },
        sections = { "error", "warn", "info", "hint" },
        symbols = {
          error = icons.diagnostics.Error,
          warn = icons.diagnostics.Warning,
          info = icons.diagnostics.Information,
          hint = icons.diagnostics.Hint,
        },
      },
      components.lsp,
      components.copilot,
      components.sidekick_cli,
    },
    lualine_x = {
      components.macro_recording,
      { "encoding", show_bomb = true, fmt = string.upper, padding = { left = 1 }, cond = has_enough_room },
      { "fileformat", symbols = { unix = "LF", dos = "CRLF", mac = "CR" }, padding = { left = 1 } },
      components.tabwidth,
    },
    lualine_y = {
      components.separator,
      components.python_venv,
      components.cwd,
    },
    lualine_z = { components.file_location },
  },
  inactive_sections = {
    lualine_a = {},
    lualine_b = {},
    lualine_c = { "filename" },
    lualine_x = { "location" },
    lualine_y = {},
    lualine_z = {},
  },
  extensions = { "lazy", "oil", "quickfix", "trouble" },
}
