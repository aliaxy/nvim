--- Resolve a `codelldb` (or `lldb-dap`) adapter config for `nvim-dap`.
---@return table?
local function resolve_codelldb_adapter()
  local bin = vim.fn.exepath("codelldb")
  if bin == "" then
    local mason_bin =
      vim.fs.joinpath(vim.fn.stdpath("data"), "mason", "packages", "codelldb", "extension", "adapter", "codelldb")
    if vim.uv.fs_stat(mason_bin) then
      bin = mason_bin
    end
  end

  if bin ~= "" then
    return {
      type = "server",
      port = "${port}",
      executable = {
        command = bin,
        args = { "--port", "${port}" },
      },
    }
  end

  local lldb = vim.fn.exepath("lldb-dap")
  if lldb ~= "" then
    return {
      type = "executable",
      command = lldb,
      name = "lldb",
    }
  end

  return nil
end

return {
  {
    "nvim-treesitter/nvim-treesitter",
    optional = true,
    opts = {
      ensure_installed = { "c", "cpp", "cmake" },
    },
  },
  {
    "p00f/clangd_extensions.nvim",
    ft = { "c", "cpp", "objc", "objcpp", "cuda" },
    cmd = {
      "ClangdAST",
      "ClangdSymbolInfo",
      "ClangdTypeHierarchy",
      "ClangdMemoryUsage",
    },
    keys = {
      {
        "<leader>ch",
        "<cmd>LspClangdSwitchSourceHeader<cr>",
        ft = { "c", "cpp", "objc", "objcpp", "cuda" },
        desc = "Switch source/header",
      },
    },
    opts = {
      ast = {
        role_icons = {
          type = "",
          declaration = "",
          expression = "",
          specifier = "",
          statement = "",
          ["template argument"] = "",
        },
        kind_icons = {
          Compound = "",
          Recovery = "",
          TranslationUnit = "",
          PackExpansion = "",
          TemplateTypeParm = "",
          TemplateTemplateParm = "",
          TemplateParamObject = "",
        },
      },
      memory_usage = {
        border = "rounded",
      },
      symbol_info = {
        border = "rounded",
      },
    },
  },
  {
    "Civitasv/cmake-tools.nvim",
    dependencies = {
      "nvim-lua/plenary.nvim",
      "stevearc/overseer.nvim",
    },
    ft = { "cmake" },
    cmd = {
      "CMakeGenerate",
      "CMakeBuild",
      "CMakeRun",
      "CMakeDebug",
      "CMakeClean",
      "CMakeSelectBuildType",
      "CMakeSelectLaunchTarget",
      "CMakeQuickBuild",
      "CMakeQuickRun",
    },
    init = function()
      local loaded = false
      local function check()
        if loaded then
          return
        end
        if vim.uv.fs_stat(vim.uv.cwd() .. "/CMakeLists.txt") then
          loaded = true
          require("lazy").load({ plugins = { "cmake-tools.nvim" } })
        end
      end
      vim.api.nvim_create_autocmd("DirChanged", {
        group = vim.api.nvim_create_augroup("nvim_cmake_tools", { clear = true }),
        callback = check,
      })
      check()
    end,
    opts = {
      cmake_executor = {
        name = "overseer",
        opts = {},
      },
      cmake_runner = {
        name = "overseer",
        opts = {},
      },
      cmake_dap_configuration = {
        name = "cpp",
        type = "codelldb",
        request = "launch",
        stopOnEntry = false,
        runInTerminal = true,
      },
    },
  },
  {
    "neovim/nvim-lspconfig",
    optional = true,
    opts = {
      servers = {
        clangd = {
          cmd = {
            "clangd",
            "--background-index",
            "--clang-tidy",
            "--header-insertion=iwyu",
            "--completion-style=detailed",
            "--function-arg-placeholders=1",
            "--fallback-style=llvm",
            "--query-driver=/nix/store/*-wrapper-*/bin/*,/usr/bin/clang*,/usr/bin/g++*",
          },
          capabilities = {
            offsetEncoding = { "utf-16" },
          },
          init_options = {
            usePlaceholders = true,
            completeUnimported = true,
            clangdFileStatus = true,
          },
        },
        neocmake = {},
      },
    },
  },
  {
    "stevearc/conform.nvim",
    optional = true,
    opts = {
      formatters_by_ft = {
        c = { "clang-format" },
        cpp = { "clang-format" },
        objc = { "clang-format" },
        objcpp = { "clang-format" },
      },
    },
  },
  {
    "mfussenegger/nvim-dap",
    optional = true,
    opts = function()
      local dap = require("dap")
      if not dap.adapters.codelldb then
        dap.adapters.codelldb = function(cb, config)
          local resolved = resolve_codelldb_adapter()
          if not resolved then
            vim.notify("codelldb / lldb-dap not found on $PATH", vim.log.levels.ERROR, { title = "nvim-dap" })
            return
          end
          if type(resolved) == "function" then
            resolved(cb, config)
          else
            cb(resolved)
          end
        end
      end

      for _, lang in ipairs({ "c", "cpp" }) do
        dap.configurations[lang] = dap.configurations[lang]
          or {
            {
              type = "codelldb",
              request = "launch",
              name = "Launch executable",
              program = function()
                return vim.fn.input("Path to executable: ", vim.fn.getcwd() .. "/", "file")
              end,
              cwd = "${workspaceFolder}",
              stopOnEntry = false,
            },
            {
              type = "codelldb",
              request = "attach",
              name = "Attach to process",
              pid = require("dap.utils").pick_process,
              cwd = "${workspaceFolder}",
            },
          }
      end
    end,
  },
  {
    "WhoIsSethDaniel/mason-tool-installer.nvim",
    optional = true,
    opts = {
      ensure_installed = {
        "clangd",
        "clang-format",
        "codelldb",
        "neocmakelsp",
      },
    },
  },
}
