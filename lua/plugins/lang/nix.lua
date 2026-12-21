return {
  {
    "nvim-treesitter/nvim-treesitter",
    optional = true,
    opts = {
      ensure_installed = { "nix" },
    },
  },
  {
    "neovim/nvim-lspconfig",
    optional = true,
    opts = {
      servers = {
        nixd = {
          settings = {
            nixd = {
              formatting = {
                command = { "nixfmt" },
              },
            },
          },
        },
      },
    },
  },
  {
    "stevearc/conform.nvim",
    optional = true,
    opts = {
      formatters_by_ft = {
        nix = { "nixfmt" },
      },
    },
  },
  {
    "mfussenegger/nvim-lint",
    optional = true,
    opts = {
      linters_by_ft = {
        nix = { "statix", "deadnix" },
      },
      linters = {
        deadnix = {
          -- Upstream nvim-lint `deadnix` omits `source`; populate it so diagnostic
          -- UIs and Trouble distinguish `deadnix` from `nixd` and `statix`.
          parser = function(output)
            if output == "" then
              return {}
            end
            local ok, decoded = pcall(vim.json.decode, output)
            if not ok or type(decoded) ~= "table" or type(decoded.results) ~= "table" then
              return {}
            end
            local diagnostics = {}
            for _, diag in ipairs(decoded.results) do
              diagnostics[#diagnostics + 1] = {
                lnum = diag.line - 1,
                end_lnum = diag.line - 1,
                col = diag.column - 1,
                end_col = diag.endColumn,
                message = diag.message,
                severity = vim.diagnostic.severity.WARN,
                source = "deadnix",
              }
            end
            return diagnostics
          end,
        },
      },
    },
  },
}
