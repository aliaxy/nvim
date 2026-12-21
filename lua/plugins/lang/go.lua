return {
  {
    "nvim-treesitter/nvim-treesitter",
    optional = true,
    opts = {
      ensure_installed = { "go", "gomod", "gowork", "gosum" },
    },
  },
  {
    "neovim/nvim-lspconfig",
    optional = true,
    opts = {
      servers = {
        gopls = {
          settings = {
            gopls = {
              gofumpt = true,
              codelenses = {
                gc_details = false,
                generate = true,
                regenerate_cgo = true,
                run_govulncheck = true,
                test = true,
                tidy = true,
                upgrade_dependency = true,
                vendor = true,
              },
              hints = {
                assignVariableTypes = true,
                compositeLiteralFields = true,
                compositeLiteralTypes = true,
                constantValues = true,
                functionTypeParameters = true,
                parameterNames = true,
                rangeVariableTypes = true,
              },
              analyses = {
                nilness = true,
                unusedparams = true,
                unusedwrite = true,
                useany = true,
              },
              usePlaceholders = true,
              completeUnimported = true,
              staticcheck = true,
              directoryFilters = { "-.git", "-.vscode", "-.idea", "-.vscode-test", "-node_modules", "-.devenv" },
              semanticTokens = true,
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
        go = { "goimports", "gofumpt" },
      },
    },
  },
  {
    "mfussenegger/nvim-lint",
    optional = true,
    opts = {
      linters_by_ft = {
        go = { "golangcilint" },
      },
      linters = {
        -- Upstream nvim-lint `golangcilint` only checks `go env GOMOD` in cwd,
        -- which returns `/dev/null` at a `go.work` root and falls back to
        -- single-file linting (causing false `undefined:` errors for sibling
        -- package symbols). Pass the package directory whenever the buffer
        -- belongs to a `go.mod` or `go.work` tree.
        golangcilint = function()
          local linter = vim.deepcopy(require("lint.linters.golangcilint"))
          if type(linter.args) == "table" and #linter.args > 0 then
            linter.args[#linter.args] = function()
              local bufname = vim.api.nvim_buf_get_name(0)
              if vim.fs.root(0, { "go.mod", "go.work" }) then
                return vim.fn.fnamemodify(bufname, ":p:h")
              end
              return vim.fn.fnamemodify(bufname, ":p")
            end
          end
          return linter
        end,
      },
    },
  },
  {
    "leoluz/nvim-dap-go",
    ft = "go",
    dependencies = { "mfussenegger/nvim-dap" },
    opts = {},
  },
  {
    "nvim-neotest/neotest",
    optional = true,
    dependencies = {
      "fredrikaverpil/neotest-golang",
    },
    opts = {
      adapters = {
        ["neotest-golang"] = {
          dap_mode = "dap-go",
          filter_dir_patterns = { ".devenv" },
          testify_enabled = true,
        },
      },
    },
  },
  {
    "olexsmir/gopher.nvim",
    ft = "go",
    cmd = {
      "GoTagAdd",
      "GoTagRm",
      "GoIfErr",
      "GoImpl",
      "GoMod",
      "GoGet",
      "GoTestAdd",
      "GoTestsAll",
      "GoTestsExp",
      "GoCmt",
    },
    dependencies = {
      "nvim-lua/plenary.nvim",
      "nvim-treesitter/nvim-treesitter",
    },
    opts = {},
  },
  {
    "WhoIsSethDaniel/mason-tool-installer.nvim",
    optional = true,
    opts = {
      ensure_installed = {
        "gopls",
        "gofumpt",
        "goimports",
        "golangci-lint",
        "delve",
      },
    },
  },
}
