--- Locate `@vue/language-server` across Nix store, Mason, or global installs.
---@return string?
local function find_vue_ts_plugin()
  local bin = vim.fn.exepath("vue-language-server")
  if bin ~= "" then
    local real = vim.uv.fs_realpath(bin) or bin
    local bin_dir = vim.fs.dirname(real)
    local candidates = {
      vim.fs.normalize(bin_dir .. "/../lib/language-tools/packages/language-server"),
      vim.fs.normalize(bin_dir .. "/../lib/node_modules/@vue/language-server"),
    }
    for _, dir in ipairs(candidates) do
      if vim.uv.fs_stat(dir) then
        return dir
      end
    end
    local pkg_dir = vim.fs.find("node_modules/@vue/language-server", {
      path = bin_dir,
      upward = true,
      type = "directory",
    })[1]
    if pkg_dir then
      return pkg_dir
    end
  end

  local mason_pkg = vim.fs.joinpath(
    vim.fn.stdpath("data"),
    "mason",
    "packages",
    "vue-language-server",
    "node_modules",
    "@vue",
    "language-server"
  )
  if vim.uv.fs_stat(mason_pkg) then
    return mason_pkg
  end

  return nil
end

local vue_plugin_path = find_vue_ts_plugin()
local vtsls_filetypes = {
  "javascript",
  "javascriptreact",
  "typescript",
  "typescriptreact",
}
local vtsls_global_plugins = {}
if vue_plugin_path then
  vtsls_filetypes[#vtsls_filetypes + 1] = "vue"
  vtsls_global_plugins[#vtsls_global_plugins + 1] = {
    name = "@vue/typescript-plugin",
    location = vue_plugin_path,
    languages = { "vue" },
    configNamespace = "typescript",
  }
end

local js_ts_settings = {
  updateImportsOnFileMove = { enabled = "always" },
  suggest = {
    completeFunctionCalls = true,
  },
  inlayHints = {
    enumMemberValues = { enabled = true },
    functionLikeReturnTypes = { enabled = true },
    parameterNames = { enabled = "literals" },
    parameterTypes = { enabled = true },
    propertyDeclarationTypes = { enabled = true },
    variableTypes = { enabled = false },
  },
}

return {
  {
    "nvim-treesitter/nvim-treesitter",
    optional = true,
    opts = {
      ensure_installed = {
        "javascript",
        "typescript",
        "tsx",
        "jsdoc",
        "vue",
        "html",
        "css",
        "scss",
      },
    },
  },
  {
    "neovim/nvim-lspconfig",
    optional = true,
    opts = {
      servers = {
        vtsls = {
          filetypes = vtsls_filetypes,
          settings = {
            complete_function_calls = true,
            vtsls = {
              enableMoveToFileCodeAction = true,
              autoUseWorkspaceTsdk = true,
              experimental = {
                maxInlayHintLength = 30,
                completion = {
                  enableServerSideFuzzyMatch = true,
                },
              },
              tsserver = {
                globalPlugins = vtsls_global_plugins,
              },
            },
            typescript = js_ts_settings,
            javascript = js_ts_settings,
          },
        },
        vue_ls = {},
        biome = {
          -- Match Zed: exclude `vue` (false unused-var on `<template>` bindings),
          -- `markdown` (owned by `rumdl`), and `yaml` (owned by `yamlls`/`yamlfmt`).
          filetypes = {
            "css",
            "graphql",
            "html",
            "javascript",
            "javascriptreact",
            "json",
            "jsonc",
            "typescript",
            "typescriptreact",
          },
        },
        tailwindcss = {
          -- Avoid attaching to plain `markdown` files (e.g. README.md).
          filetypes = {
            "astro",
            "css",
            "html",
            "javascriptreact",
            "less",
            "mdx",
            "scss",
            "svelte",
            "typescriptreact",
            "vue",
          },
        },
        html = {},
        cssls = {},
      },
    },
  },
  {
    "stevearc/conform.nvim",
    optional = true,
    opts = {
      formatters_by_ft = {
        javascript = { "biome", "prettier", stop_after_first = true },
        javascriptreact = { "biome", "prettier", stop_after_first = true },
        typescript = { "biome", "prettier", stop_after_first = true },
        typescriptreact = { "biome", "prettier", stop_after_first = true },
        css = { "biome", "prettier", stop_after_first = true },
        vue = { "prettier", "biome", stop_after_first = true },
        html = { "prettier", "biome", stop_after_first = true },
        scss = { "prettier", "biome", stop_after_first = true },
        less = { "prettier", "biome", stop_after_first = true },
      },
    },
  },
  {
    "dmmulroy/ts-error-translator.nvim",
    ft = { "typescript", "typescriptreact", "vue" },
    opts = {
      auto_attach = true,
      servers = { "vtsls", "ts_ls", "vue_ls" },
    },
  },
  {
    "nvim-neotest/neotest",
    optional = true,
    dependencies = {
      "marilari88/neotest-vitest",
    },
    opts = {
      adapters = {
        ["neotest-vitest"] = {},
      },
    },
  },
  {
    "WhoIsSethDaniel/mason-tool-installer.nvim",
    optional = true,
    opts = {
      ensure_installed = {
        "vtsls",
        "vue-language-server",
        "biome",
        "prettier",
        "tailwindcss-language-server",
        "html-lsp",
        "css-lsp",
      },
    },
  },
}
