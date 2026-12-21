local ui_icons = require("utils.icons").get("ui")

return {
  {
    "nvim-treesitter/nvim-treesitter",
    optional = true,
    opts = {
      ensure_installed = { "rust", "ron" },
    },
  },
  {
    "mrcjkb/rustaceanvim",
    version = "^6",
    -- rustaceanvim is already lazy via ftplugin/rust.lua; keep `lazy = false` per upstream docs.
    lazy = false,
    init = function()
      vim.g.rustaceanvim = function()
        local server_config = require("rustaceanvim.config.server")
        local capabilities = server_config.create_client_capabilities()
        local ok_blink, blink = pcall(require, "blink.cmp")
        if ok_blink then
          capabilities = blink.get_lsp_capabilities(capabilities)
        end

        return {
          tools = {
            enable_clippy = true,
            code_actions = {
              group_icon = " " .. ui_icons.ArrowClosed,
            },
          },
          server = {
            capabilities = capabilities,
            on_attach = function(_, bufnr)
              local map = function(lhs, rhs, desc)
                vim.keymap.set("n", lhs, rhs, { buffer = bufnr, silent = true, desc = desc })
              end
              map("<leader>cA", function()
                vim.cmd.RustLsp("codeAction")
              end, "Rust grouped code action")
              map("<leader>ce", function()
                vim.cmd.RustLsp("explainError")
              end, "Rust explain error")
              map("<leader>cm", function()
                vim.cmd.RustLsp("expandMacro")
              end, "Rust expand macro")
              map("<leader>co", function()
                vim.cmd.RustLsp("openCargo")
              end, "Open Cargo.toml")
              map("<leader>dr", function()
                vim.cmd.RustLsp("debuggables")
              end, "Rust debuggables")
            end,
            default_settings = {
              ["rust-analyzer"] = {
                cargo = {
                  allFeatures = true,
                  loadOutDirsFromCheck = true,
                  buildScripts = {
                    enable = true,
                  },
                },
                completion = {
                  callable = {
                    snippets = "fill_arguments",
                  },
                },
                diagnostics = {
                  enable = true,
                },
                procMacro = {
                  enable = true,
                },
                files = {
                  excludeDirs = {
                    ".direnv",
                    ".devenv",
                    ".git",
                    "node_modules",
                    "target",
                  },
                },
              },
            },
          },
        }
      end
    end,
  },
  {
    "saecki/crates.nvim",
    event = { "BufRead Cargo.toml" },
    opts = {
      completion = {
        crates = {
          enabled = true,
        },
      },
      lsp = {
        enabled = true,
        actions = true,
        completion = true,
        hover = true,
      },
    },
  },
  {
    "stevearc/conform.nvim",
    optional = true,
    opts = {
      formatters_by_ft = {
        rust = { "rustfmt" },
      },
    },
  },
  {
    "nvim-neotest/neotest",
    optional = true,
    opts = {
      adapters = {
        ["rustaceanvim.neotest"] = {},
      },
    },
  },
  {
    "WhoIsSethDaniel/mason-tool-installer.nvim",
    optional = true,
    opts = {
      ensure_installed = {
        "codelldb",
      },
    },
  },
}
