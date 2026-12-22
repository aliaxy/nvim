local icons = require("utils.icons").get("aichat")
local system = require("utils.system")

local sensitive_basenames = {
  [".dev.vars"] = true,
  ["secrets.yml"] = true,
  ["secrets.yaml"] = true,
}

local sensitive_extensions = {
  cert = true,
  crt = true,
  key = true,
  pem = true,
}

---@param bufname string
---@return boolean
local function is_sensitive_file(bufname)
  if bufname == "" then
    return false
  end
  local name = vim.fs.basename(bufname):lower()
  if name == ".env" or vim.startswith(name, ".env.") or vim.endswith(name, ".env") then
    return true
  end
  if sensitive_basenames[name] then
    return true
  end
  local ext = name:match("%.([^.]+)$")
  return ext ~= nil and sensitive_extensions[ext] == true
end

---@return { type: "binary"|"nodejs", custom_server_filepath?: string }
local function resolve_server()
  local bin = vim.fn.exepath("copilot-language-server")
  if bin ~= "" then
    return {
      type = "binary",
      custom_server_filepath = bin,
    }
  end
  -- Prebuilt Linux binaries fail on NixOS without nix-ld; use the JS server via Node there.
  if system.is_linux and system.is_nix then
    return { type = "nodejs" }
  end
  return { type = "binary" }
end

local function can_run_copilot()
  if vim.fn.exepath("copilot-language-server") ~= "" then
    return true
  end
  if system.is_linux and system.is_nix then
    return system.executable("node")
  end
  return true
end

return {
  {
    "zbirenbaum/copilot.lua",
    cmd = "Copilot",
    event = "InsertEnter",
    cond = can_run_copilot,
    init = function()
      vim.api.nvim_create_autocmd("User", {
        pattern = "VeryLazy",
        once = true,
        callback = function()
          Snacks.toggle({
            name = "Copilot",
            get = function()
              if not package.loaded["copilot.client"] then
                return true
              end
              return not require("copilot.client").is_disabled()
            end,
            set = function(enabled)
              vim.g.copilot_enabled = enabled and 1 or 0
              local command = require("copilot.command")
              if enabled then
                command.enable()
              else
                command.disable()
              end
              vim.schedule(function()
                pcall(vim.cmd.redrawstatus)
              end)
            end,
          }):map("<leader>ua")
        end,
      })
    end,
    opts = function()
      return {
        server = resolve_server(),
        panel = { enabled = false },
        -- Serve completions through `blink-copilot` inside `blink.cmp` (no competing inline ghost text).
        suggestion = { enabled = false },
        filetypes = {
          markdown = true,
          gitcommit = true,
          yaml = true,
          help = false,
          gitrebase = false,
          ["."] = false,
        },
        should_attach = function(bufnr, bufname)
          if not vim.bo[bufnr].buflisted or vim.bo[bufnr].buftype ~= "" then
            return false
          end
          return not is_sensitive_file(bufname)
        end,
      }
    end,
    config = function(_, opts)
      require("copilot").setup(opts)
      require("copilot.status").register_status_notification_handler(function()
        vim.schedule(function()
          pcall(vim.cmd.redrawstatus)
        end)
      end)
    end,
  },
  {
    "fang2hou/blink-copilot",
    cond = can_run_copilot,
    dependencies = { "zbirenbaum/copilot.lua" },
    opts = {
      max_completions = 3,
      max_attempts = 4,
      kind_name = "Copilot",
      kind_icon = icons.Copilot,
      kind_hl = "MiniIconsAzure",
    },
  },
  {
    "saghen/blink.cmp",
    optional = true,
    opts = {
      sources = {
        default = { "copilot" },
        providers = {
          copilot = {
            name = "copilot",
            module = "blink-copilot",
            async = true,
            -- Honor global `<leader>ua` toggle and per-buffer sensitive-file exclusion.
            enabled = function()
              if not can_run_copilot() or not package.loaded["copilot.client"] then
                return false
              end
              local client = require("copilot.client")
              return not client.is_disabled() and client.buf_is_attached(0)
            end,
          },
        },
      },
    },
  },
}
