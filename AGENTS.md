# Neovim Configuration Guidelines

## Project Intent

This is a personal Neovim configuration, not a distribution.

The config may take inspiration from `github.com/ayamir/nvimdots`, especially its
functional plugin grouping, but it should avoid distribution-style complexity:
multi-user abstractions, broad language matrices, install scripts, excessive
compatibility layers, and feature bundles that are not personally needed.

The current target Neovim version is `0.12.1`. Prefer modern, native, stable
Neovim APIs whenever possible.

## Architecture

Use this Lua layout:

```text
lua
├── core
├── plugins
├── configs
├── keymaps
└── utils
```

Responsibilities:

- `lua/core/`: Neovim builtin configuration only.
- `lua/plugins/`: `lazy.nvim` plugin specs, grouped by feature area.
- `lua/configs/`: complex plugin configuration, grouped by feature area.
- `lua/keymaps/`: large plugin entry keymap tables, grouped by feature area and
  imported from the corresponding `lazy.nvim` spec.
- `lua/utils/`: small reusable helpers for paths, platform checks, keymaps, LSP
  helpers, and similar shared logic.

Preferred feature groups include:

- `ui`
- `editor`
- `lsp`
- `completion`
- `formatting`
- `treesitter`
- `git`
- `finder`

Do not create excessive files upfront. Simple plugin config should stay inside
the relevant `lua/plugins/*.lua` file. Move config into
`lua/configs/<feature>/<plugin>.lua` only when it becomes meaningfully complex.

## Modern Neovim API Preferences

Prefer:

- `vim.lsp.config()` and `vim.lsp.enable()` over legacy
  `require("lspconfig").server.setup()` as the primary LSP style.
- `vim.keymap.set()` for mappings.
- `vim.api.nvim_create_autocmd()` and `vim.api.nvim_create_augroup()` for
  autocmds.
- `vim.fs`, `vim.uv`, and `vim.system` for filesystem, platform, and process
  work.
- `vim.loader.enable()` during startup when appropriate.
- `vim.diagnostic.config()` for diagnostic UI.
- `vim.snippet` where native snippets are sufficient.

Avoid:

- Hardcoded macOS-only paths such as `/opt/homebrew/bin`.
- Shell-specific command construction when a native Lua or Neovim API is
  available.
- Legacy Vimscript patterns unless they are clearly simpler or required.
- Plugin APIs that duplicate good Neovim `0.12` builtins without a real benefit.

## Cross-Platform Requirements

The config should work across:

- macOS
- Linux
- WSL

Keep platform-specific logic small and centralized in `lua/utils/`.

Do not scatter platform checks throughout plugin configs. Use helper functions
such as:

- `is_macos()`
- `is_linux()`
- `is_wsl()`
- `executable(name)`
- `path_join(...)`

## Plugin Philosophy

Prefer modern, high-performance, actively maintained plugins.

Use `PLUGIN_TARGETS.md` as the long-term plugin target list. It is written in
Chinese, based on the `ayamir/nvimdots` plugin set, and marks what is already
used, what is covered by modern alternatives, and what is still pending.

Default first-version stack:

- Plugin manager: `lazy.nvim`
- Completion: `blink.cmp`
- Picker, dashboard, notify, input, indent helpers: `snacks.nvim`
- Formatting: `conform.nvim`
- Git signs: `gitsigns.nvim`
- Syntax: `nvim-treesitter`
- Colorscheme: `catppuccin.nvim`
- LSP: native Neovim LSP with modern `vim.lsp` APIs

Keep UI enhancements restrained. The desired UI style is quiet, fast, and useful,
not a full distribution dashboard experience.

## Keymap Rules

Separate keymaps by dependency boundary:

- Native Neovim keymaps go in `lua/core/keymaps.lua`.
- Plugin entry keymaps go in the corresponding `lazy.nvim` spec under `keys`.
- Large plugin entry keymap tables may live in `lua/keymaps/<feature>/<plugin>.lua`
  and be imported by the corresponding plugin spec.
- Complex plugin-internal or buffer-local mapping groups may live in
  `lua/keymaps/<feature>/<plugin>.lua` and be imported by the corresponding
  plugin config, such as an `on_attach` callback.

Use `desc` for all non-trivial keymaps.

Prefer `lazy.nvim` `keys` for plugin entrypoints so mappings also act as
lazy-load triggers.

## Plugin Config Rules

Simple plugin example:

```lua
return {
  {
    "numToStr/Comment.nvim",
    event = "VeryLazy",
    opts = {},
  },
}
```

Complex plugin example:

```lua
return {
  {
    "folke/snacks.nvim",
    lazy = false,
    priority = 1000,
    config = function()
      require("configs.ui.snacks")
    end,
  },
}
```

Config files under `lua/configs/` should contain setup details, not plugin
installation declarations.

## Nix Migration

This config is first developed directly under `~/.config/nvim`.

Later, after the design stabilizes, migrate the same tree into the Nix
configuration and expose it through Home Manager. The Lua layout should not need
to change during migration.

Avoid decisions that make local development and later Nix migration diverge.
