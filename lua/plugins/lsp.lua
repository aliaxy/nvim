local icon_sets = require("utils.icons")
local icons = {
  ui = icon_sets.get("ui"),
  misc = icon_sets.get("misc"),
}
local settings = require("core.settings")

return {
  {
    "mason-org/mason.nvim",
    enabled = settings.use_mason,
    cmd = { "Mason", "MasonInstall", "MasonUninstall", "MasonUninstallAll", "MasonUpdate", "MasonLog" },
    build = ":MasonUpdate",
    keys = {
      { "<leader>pm", "<cmd>Mason<cr>", desc = "Mason" },
    },
    opts = {
      -- Append Mason bin so Nix / project devenv / system binaries always win when present.
      PATH = "append",
      ui = {
        border = "rounded",
        width = 0.85,
        height = 0.8,
        icons = {
          package_installed = icons.ui.Check,
          package_pending = icons.ui.Modified_alt,
          package_uninstalled = icons.misc.Ghost,
        },
      },
    },
  },
  {
    "WhoIsSethDaniel/mason-tool-installer.nvim",
    enabled = settings.use_mason,
    dependencies = { "mason-org/mason.nvim" },
    cmd = {
      "MasonToolsInstall",
      "MasonToolsInstallSync",
      "MasonToolsUpdate",
      "MasonToolsUpdateSync",
      "MasonToolsClean",
    },
    opts_extend = { "ensure_installed" },
    opts = {
      -- Language modules (`lua/plugins/lang/*.lua`) extend this list for non-Nix/WSL hosts.
      ensure_installed = {},
      -- Keep startup quiet; run `:MasonToolsInstall` on demand on non-Nix/WSL hosts.
      run_on_start = false,
      auto_update = false,
    },
  },
  {
    "neovim/nvim-lspconfig",
    -- Load on BufReadPre so `vim.lsp.enable()` registers before the first buffer's FileType fires.
    event = { "BufReadPre", "BufNewFile" },
    keys = {
      { "<leader>ci", "<cmd>checkhealth vim.lsp<cr>", desc = "LSP info" },
    },
    opts = {
      -- Language modules (`lua/plugins/lang/*.lua`) declare server configs here.
      ---@type table<string, boolean|table>
      servers = {},
    },
    config = function(_, opts)
      require("utils.lsp").setup_servers(opts.servers)
    end,
  },
  {
    "folke/trouble.nvim",
    cmd = { "Trouble" },
    specs = {
      "folke/snacks.nvim",
      opts = function(_, opts)
        return vim.tbl_deep_extend("force", opts or {}, {
          picker = {
            actions = {
              trouble_open = {
                action = function(picker)
                  require("trouble.sources.snacks").open(picker, { type = "smart" })
                end,
                desc = "Open in Trouble",
              },
            },
            win = {
              input = {
                keys = {
                  ["<c-t>"] = { "trouble_open", mode = { "n", "i" } },
                },
              },
            },
          },
        })
      end,
    },
    ---@module "trouble"
    ---@type trouble.Config
    opts = {
      focus = true,
      modes = {
        lsp = {
          win = { position = "right" },
        },
        symbols = {
          win = { position = "right" },
        },
      },
    },
    -- stylua: ignore
    keys = {
      { "<leader>xx", "<cmd>Trouble diagnostics toggle<cr>", desc = "Diagnostics (Trouble)" },
      { "<leader>xX", "<cmd>Trouble diagnostics toggle filter.buf=0<cr>", desc = "Buffer diagnostics (Trouble)" },
      { "<leader>cs", "<cmd>Trouble symbols toggle focus=false<cr>", desc = "Symbols outline (Trouble)" },
      { "<leader>cL", "<cmd>Trouble lsp toggle focus=false win.position=right<cr>", desc = "LSP definitions / references (Trouble)" },
      { "<leader>xL", "<cmd>Trouble loclist toggle<cr>", desc = "Location list (Trouble)" },
      { "<leader>xQ", "<cmd>Trouble qflist toggle<cr>", desc = "Quickfix list (Trouble)" },
      {
        "[q",
        function()
          if require("trouble").is_open() then
            ---@diagnostic disable-next-line: missing-fields, missing-parameter
            require("trouble").prev({ skip_groups = true, jump = true })
          else
            local ok, err = pcall(vim.cmd.cprev)
            if not ok then
              vim.notify(err, vim.log.levels.ERROR)
            end
          end
        end,
        desc = "Prev trouble / quickfix item",
      },
      {
        "]q",
        function()
          if require("trouble").is_open() then
            ---@diagnostic disable-next-line: missing-fields, missing-parameter
            require("trouble").next({ skip_groups = true, jump = true })
          else
            local ok, err = pcall(vim.cmd.cnext)
            if not ok then
              vim.notify(err, vim.log.levels.ERROR)
            end
          end
        end,
        desc = "Next trouble / quickfix item",
      },
    },
  },
}
