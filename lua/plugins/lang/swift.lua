local system = require("utils.system")
local test_icons = require("utils.icons").get("test")

--- Return `sourcekit-lsp` command, stripping Nix `DEVELOPER_DIR`/`SDKROOT` on
--- macOS so Apple's `/usr/bin/sourcekit-lsp` shim resolves Xcode's toolchain.
---@return string[]
local function sourcekit_cmd()
  if
    system.is_macos
    and vim.fn.exepath("sourcekit-lsp") == "/usr/bin/sourcekit-lsp"
    and vim.startswith(vim.env.DEVELOPER_DIR or "", "/nix/store/")
  then
    return { "env", "-u", "DEVELOPER_DIR", "-u", "SDKROOT", "sourcekit-lsp" }
  end
  return { "sourcekit-lsp" }
end

return {
  {
    "nvim-treesitter/nvim-treesitter",
    optional = true,
    opts = {
      ensure_installed = { "swift" },
    },
  },
  {
    "neovim/nvim-lspconfig",
    optional = true,
    opts = {
      servers = {
        sourcekit = {
          cmd = sourcekit_cmd(),
          -- Restrict to Apple languages so `sourcekit-lsp` never competes with
          -- `clangd` on C/C++ buffers (matching Zed's `!sourcekit-lsp` rule).
          filetypes = { "swift", "objc", "objcpp" },
        },
      },
    },
  },
  {
    "stevearc/conform.nvim",
    optional = true,
    opts = {
      formatters_by_ft = {
        swift = { "swiftformat", "swift_format", stop_after_first = true },
      },
      formatters = {
        swiftformat = {
          -- Match Zed's `swiftformat --stdinpath {buffer_path} --indent 2`.
          prepend_args = { "--indent", "2" },
        },
      },
    },
  },
  {
    "mfussenegger/nvim-lint",
    optional = true,
    opts = {
      linters_by_ft = {
        swift = { "swiftlint" },
      },
    },
  },
  {
    "wojciech-kulik/xcodebuild.nvim",
    enabled = system.is_macos,
    ft = { "swift", "objc", "objcpp" },
    cmd = {
      "XcodebuildPicker",
      "XcodebuildSetup",
      "XcodebuildBuild",
      "XcodebuildBuildRun",
      "XcodebuildTest",
      "XcodebuildTestNearest",
      "XcodebuildSelectScheme",
      "XcodebuildSelectDevice",
      "XcodebuildToggleLogs",
    },
    dependencies = {
      "folke/snacks.nvim",
      "MunifTanjim/nui.nvim",
      "nvim-treesitter/nvim-treesitter",
    },
    opts = {
      logs = {
        logs_formatter = system.executable("xcbeautify") and "xcbeautify --disable-colored-output --disable-logging"
          or "",
      },
      marks = {
        success_sign = test_icons.Passed,
        failure_sign = test_icons.Failed,
      },
      test_explorer = {
        success_sign = test_icons.Passed,
        failure_sign = test_icons.Failed,
        progress_sign = test_icons.Running,
        disabled_sign = test_icons.Skipped,
      },
      integrations = {
        snacks_nvim = { enabled = true },
        oil_nvim = { enabled = true },
        xcode_build_server = { enabled = true },
      },
    },
  },
}
