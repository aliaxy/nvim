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
    -- Load on buffer read so Copilot LSP and Sidekick NES are ready before the first InsertEnter.
    event = { "BufReadPost", "BufNewFile" },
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
  {
    "folke/sidekick.nvim",
    event = "VeryLazy",
    init = function()
      vim.api.nvim_create_autocmd("User", {
        pattern = "VeryLazy",
        once = true,
        callback = function()
          Snacks.toggle({
            name = "Copilot NES",
            get = function()
              if not package.loaded["sidekick.nes"] then
                return vim.g.sidekick_nes ~= false
              end
              return require("sidekick.nes").enabled
            end,
            set = function(enabled)
              vim.g.sidekick_nes = enabled
              require("sidekick.nes").enable(enabled)
            end,
          }):map("<leader>an")
        end,
      })
    end,
    ---@module "sidekick"
    ---@type sidekick.Config
    opts = {
      nes = {
        enabled = true,
      },
      cli = {
        picker = "snacks",
        win = {
          layout = "right",
        },
        tools = {
          agy = {
            cmd = { "agy" },
            is_proc = "\\<agy\\>",
            continue = { "--continue" },
            resume = { "--resume" },
          },
        },
      },
    },
    -- stylua: ignore
    keys = {
      {
        "<Tab>",
        function()
          if not require("sidekick").nes_jump_or_apply() then
            return "<Tab>"
          end
        end,
        expr = true,
        desc = "Goto/Apply Next Edit Suggestion",
      },
      { "<leader>aa", function() require("sidekick.cli").toggle() end, desc = "Toggle AI CLI" },
      { "<leader>as", function() require("sidekick.cli").select({ filter = { installed = true } }) end, desc = "Select AI CLI" },
      { "<leader>ad", function() require("sidekick.cli").close() end, desc = "Detach AI CLI session" },
      { "<leader>at", function() require("sidekick.cli").send({ msg = "{this}" }) end, mode = { "n", "x" }, desc = "Send this to AI" },
      { "<leader>af", function() require("sidekick.cli").send({ msg = "{file}" }) end, desc = "Send file to AI" },
      { "<leader>av", function() require("sidekick.cli").send({ msg = "{selection}" }) end, mode = { "x" }, desc = "Send selection to AI" },
      { "<leader>ap", function() require("sidekick.cli").prompt() end, mode = { "n", "x" }, desc = "Select AI prompt" },
      { "<leader>ac", function() require("sidekick.cli").toggle({ name = "claude", focus = true }) end, desc = "Toggle Claude" },
      { "<leader>ax", function() require("sidekick.cli").toggle({ name = "codex", focus = true }) end, desc = "Toggle Codex" },
      { "<leader>ag", function() require("sidekick.cli").toggle({ name = "grok", focus = true }) end, desc = "Toggle Grok" },
      { "<leader>aA", function() require("sidekick.cli").toggle({ name = "agy", focus = true }) end, desc = "Toggle Antigravity" },
    },
  },
}
