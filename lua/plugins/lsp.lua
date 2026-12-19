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
}
