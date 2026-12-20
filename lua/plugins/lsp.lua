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
  {
    "rachartier/tiny-inline-diagnostic.nvim",
    -- Load before `BufReadPost` so both `LspAttach` and pure `nvim-lint` (`DiagnosticChanged`) are captured.
    event = { "BufReadPre", "BufNewFile" },
    cmd = { "TinyInlineDiag" },
    init = function()
      local enabled = true
      vim.api.nvim_create_autocmd("User", {
        pattern = "VeryLazy",
        once = true,
        callback = function()
          Snacks.toggle({
            name = "Inline diagnostics",
            get = function()
              return enabled
            end,
            set = function(state)
              enabled = state
              local tid = require("tiny-inline-diagnostic")
              if state then
                tid.enable()
              else
                tid.disable()
              end
            end,
          }):map("<leader>uv")
        end,
      })
    end,
    opts = {
      preset = "modern",
      transparent_bg = settings.transparent_background,
      options = {
        show_source = {
          enabled = true,
          if_many = true,
        },
        show_code = true,
        use_icons_from_diagnostic = true,
        -- Avoid concatenating wide Nerd Font icons with zero spacing when a line has multiple severities.
        add_messages = {
          messages = true,
          display_count = false,
          use_max_severity = true,
          show_multiple_glyphs = false,
        },
        multilines = {
          enabled = true,
          always_show = false,
          trim_whitespaces = true,
        },
        show_all_diags_on_cursorline = true,
        enable_on_insert = false,
        overflow = {
          mode = "wrap",
        },
        overwrite_events = { "LspAttach", "DiagnosticChanged" },
      },
    },
    config = function(_, opts)
      require("tiny-inline-diagnostic").setup(opts)
      -- Disable built-in virtual text so inline diagnostics are not duplicated.
      vim.diagnostic.config({ virtual_text = false })
    end,
  },
  {
    "rachartier/tiny-code-action.nvim",
    dependencies = {
      "nvim-lua/plenary.nvim",
      "folke/snacks.nvim",
    },
    event = "LspAttach",
    opts = {
      backend = "vim",
      picker = "snacks",
    },
  },
  {
    "dnlhc/glance.nvim",
    cmd = "Glance",
    keys = {
      { "gpd", "<cmd>Glance definitions<cr>", desc = "Peek definitions" },
      { "gpr", "<cmd>Glance references<cr>", desc = "Peek references" },
      { "gpt", "<cmd>Glance type_definitions<cr>", desc = "Peek type definitions" },
      { "gpi", "<cmd>Glance implementations<cr>", desc = "Peek implementations" },
    },
    opts = {
      height = 18,
      border = {
        enable = true,
        top_char = "―",
        bottom_char = "―",
      },
      list = {
        position = "right",
        width = 0.33,
      },
      theme = {
        enable = true,
        mode = "auto",
      },
      folds = {
        fold_closed = icons.ui.ArrowClosed,
        fold_open = icons.ui.ArrowOpen,
        folded = false,
      },
      indent_lines = {
        enable = true,
        icon = "│",
      },
      winbar = {
        enable = true,
      },
    },
  },
}
