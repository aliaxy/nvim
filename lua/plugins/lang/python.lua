local ui_icons = require("utils.icons").get("ui")
local system = require("utils.system")

return {
  {
    "nvim-treesitter/nvim-treesitter",
    optional = true,
    opts = {
      ensure_installed = { "python", "rst" },
    },
  },
  {
    "neovim/nvim-lspconfig",
    optional = true,
    opts = {
      servers = {
        ruff = {
          on_attach = function(client)
            -- Let the type-checker LSP (`ty` / `basedpyright`) own hover docs.
            client.server_capabilities.hoverProvider = false
          end,
        },
        ty = {},
        basedpyright = {
          -- Only enable `basedpyright` as a fallback when `ty` is unavailable.
          enabled = not system.executable("ty"),
        },
      },
    },
  },
  {
    "stevearc/conform.nvim",
    optional = true,
    opts = {
      formatters_by_ft = {
        python = { "ruff_organize_imports", "ruff_format" },
      },
    },
  },
  {
    "linux-cultist/venv-selector.nvim",
    ft = "python",
    cmd = "VenvSelect",
    keys = {
      { "<leader>cv", "<cmd>VenvSelect<cr>", ft = "python", desc = "Select Python venv" },
    },
    opts = {
      options = {
        picker = "snacks",
        notify_user_on_venv_activation = true,
        selected_venv_marker_icon = ui_icons.Accepted,
      },
    },
  },
  {
    "mfussenegger/nvim-dap-python",
    ft = "python",
    dependencies = { "mfussenegger/nvim-dap" },
    config = function()
      local dap_python = require("dap-python")
      local python = system.executable("debugpy-adapter") and "debugpy-adapter"
        or (system.executable("uv") and "uv" or "python3")
      dap_python.setup(python)
    end,
  },
  {
    "nvim-neotest/neotest",
    optional = true,
    dependencies = {
      "nvim-neotest/neotest-python",
    },
    opts = {
      adapters = {
        ["neotest-python"] = {
          runner = "pytest",
          dap = { justMyCode = false },
        },
      },
    },
  },
  {
    "WhoIsSethDaniel/mason-tool-installer.nvim",
    optional = true,
    opts = {
      ensure_installed = {
        "ruff",
        "ty",
        "debugpy",
      },
    },
  },
}
