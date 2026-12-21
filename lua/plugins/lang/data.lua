return {
  {
    "b0o/SchemaStore.nvim",
    lazy = true,
    version = false,
  },
  {
    "nvim-treesitter/nvim-treesitter",
    optional = true,
    opts = {
      ensure_installed = { "json", "json5", "yaml", "toml" },
    },
  },
  {
    "neovim/nvim-lspconfig",
    optional = true,
    opts = {
      servers = {
        jsonls = {
          before_init = function(_, new_config)
            new_config.settings = new_config.settings or {}
            new_config.settings.json = new_config.settings.json or {}
            new_config.settings.json.schemas = new_config.settings.json.schemas or {}
            vim.list_extend(new_config.settings.json.schemas, require("schemastore").json.schemas())
          end,
          settings = {
            json = {
              format = { enable = true },
              validate = { enable = true },
            },
          },
        },
        yamlls = {
          before_init = function(_, new_config)
            new_config.settings = new_config.settings or {}
            new_config.settings.yaml = new_config.settings.yaml or {}
            new_config.settings.yaml.schemas = vim.tbl_deep_extend(
              "force",
              new_config.settings.yaml.schemas or {},
              require("schemastore").yaml.schemas()
            )
          end,
          settings = {
            redhat = { telemetry = { enabled = false } },
            yaml = {
              keyOrdering = false,
              format = { enable = true },
              validate = true,
              schemaStore = {
                -- Let `SchemaStore.nvim` supply schemas instead of yamlls's built-in store.
                enable = false,
                -- Avoid TypeError when `enable = false` in yamlls.
                url = "",
              },
            },
          },
        },
        tombi = {},
      },
    },
  },
  {
    "stevearc/conform.nvim",
    optional = true,
    opts = {
      formatters_by_ft = {
        json = { "biome" },
        jsonc = { "biome" },
        yaml = { "yamlfmt" },
        toml = { "tombi" },
      },
      formatters = {
        tombi = {
          -- Use cached schemas during formatting so save never blocks or fails offline;
          -- `tombi lsp` refreshes the local cache in the background.
          args = { "format", "--offline", "--stdin-filename", "$FILENAME", "-" },
        },
      },
    },
  },
  {
    "WhoIsSethDaniel/mason-tool-installer.nvim",
    optional = true,
    opts = {
      ensure_installed = {
        "json-lsp",
        "yaml-language-server",
        "biome",
        "tombi",
        "yamlfmt",
      },
    },
  },
}
