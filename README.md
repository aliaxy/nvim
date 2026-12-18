# nvim

[中文文档](./README_CN.md) · [Roadmap & Tooling Ledger](./docs/ROADMAP.md) · [Agent Guidelines](./AGENTS.md)

My personal Neovim (`>= 0.13`) IDE configuration — full-featured, visually
restrained, strictly lazy-loaded, and designed as a pure-Lua single source of
truth shared across standalone setups and Nix Home Manager.

> **Status**: Currently under a ground-up **v2 rewrite** on branch `feat/v2`.
> See [docs/ROADMAP.md](./docs/ROADMAP.md) for live module-by-module progress.

## Highlights

- **Visual & Workspace IDE Shell**: Catppuccin (`macchiato`), `snacks.nvim`
  (dashboard, explorer, picker with frecency, notifier, indent, input, terminal,
  lazygit, image), `oil.nvim`, `bufferline.nvim`, `dropbar.nvim`, `lualine.nvim`,
  `edgy.nvim`, `noice.nvim`, `mini.icons`, `which-key.nvim`.
- **Modern Editing & Treesitter**: `nvim-treesitter` (`main`) + textobjects,
  context, autotag, `blink.pairs`, `flash.nvim`, `grug-far.nvim`, `mini.ai`,
  `mini.surround`, `mini.align`, `ts-comments.nvim`, `guess-indent.nvim`,
  `todo-comments.nvim`, `nvim-highlight-colors`, `smart-splits.nvim`.
- **Native LSP, Completion & Diagnostics**: Neovim 0.13 `vim.lsp.config`,
  `blink.cmp`, `conform.nvim` (format-on-save with toggle), `nvim-lint`,
  `trouble.nvim`, `tiny-inline-diagnostic.nvim`, `tiny-code-action.nvim`,
  `glance.nvim`, conditional `mason.nvim` (auto-disabled on Nix).
- **13 Vertical-Slice Languages**: Lua, Nix, Shell/Fish, JSON/YAML/TOML,
  Markdown, Go, Rust, Python, TypeScript/Vue, C/C++, SQL, Swift (macOS),
  Protobuf — each isolated under `lua/plugins/lang/<lang>.lua` and lazy-loaded
  by filetype.
- **Engineering & AI**: `gitsigns.nvim`, `diffview.nvim`, `persistence.nvim`,
  `overseer.nvim`, `neotest`, `nvim-dap` + `nvim-dap-view`, `copilot.lua`, and
  `sidekick.nvim` (integrating local CLI agents like `claude-code` / `codex`).

## Requirements

| Tool                                     | Purpose                                         |
| :--------------------------------------- | :---------------------------------------------- |
| [Neovim](https://neovim.io) `>= 0.13`    | Core editor runtime                             |
| `git`                                    | `lazy.nvim` bootstrap & Git integrations        |
| `ripgrep` (`rg`)                         | Live grep & `snacks.picker`                     |
| `fd`                                     | Fast file search                                |
| `tree-sitter` CLI + C compiler           | Compiling Treesitter parsers                    |
| `nodejs`                                 | Copilot & JS-based language servers             |
| `lazygit`                                | Integrated Git TUI via `snacks.lazygit`         |
| `imagemagick` *(optional)*               | Non-PNG / PDF / LaTeX preview in `snacks.image` |
| A [Nerd Font](https://www.nerdfonts.com) | UI & filetype icons                             |

Language servers, formatters, linters, and debug adapters degrade gracefully
when absent. On Nix machines they come from `extraPackages` and project
`devenv`; on non-Nix/WSL machines `mason.nvim` handles installation
automatically. Full details live in [docs/ROADMAP.md](./docs/ROADMAP.md).

## Installation

### Standalone (macOS / Linux / WSL)

```bash
git clone https://github.com/aliaxy/nvim ~/.config/nvim
nvim
```

### Isolated Testing (without touching existing config)

```bash
NVIM_APPNAME=nvim-v2 nvim -u ~/nvim/init.lua
```

### Nix Home Manager (Flake Input)

Consume this repo as a `flake = false` input and expose `NVIM_NIX=1` through
`programs.neovim.extraWrapperArgs` so Neovim runs read-only-safe and defers
tooling to Nix / `devenv`:

```nix
# flake.nix
inputs.nvim-config = {
  url = "github:aliaxy/nvim";
  flake = false;
};
```

```nix
# Home Manager module
programs.neovim = {
  enable = true;
  extraWrapperArgs = [ "--set" "NVIM_NIX" "1" ];
  extraPackages = with pkgs; [ ripgrep fd tree-sitter /* ... */ ];
};

xdg.configFile."nvim" = {
  source = inputs.nvim-config;
  recursive = true;
};
```

## Structure

```text
.
├── init.lua                # Entrypoint (supports non-stdpath & NVIM_APPNAME)
├── AGENTS.md               # Architecture & agent engineering rules
├── docs/ROADMAP.md         # v2 blueprint, progress checklist & tool ledger
└── lua/
    ├── core/               # Built-in Neovim options, keymaps, autocmds, lazy
    ├── plugins/            # Feature-grouped plugin specs
    │   └── lang/           # Self-contained per-language vertical slices
    ├── configs/            # Complex plugin configurations
    ├── keymaps/            # Large entry & buffer-local keymap tables
    └── utils/              # Platform, Nix, icon, keymap & LSP helpers
```

## Keymap Namespaces

Leader key: `<Space>`. Press `<Space>` and pause for `which-key` hints.

| Prefix                              | Group                                         |
| :---------------------------------- | :-------------------------------------------- |
| `<leader><space>` / `,` / `/` / `:` | Smart find / Buffers / Grep / Command history |
| `<leader>a`                         | AI (`sidekick`, Copilot)                      |
| `<leader>b`                         | Buffers                                       |
| `<leader>c`                         | Code / LSP / Formatting                       |
| `<leader>d`                         | Debug (DAP)                                   |
| `<leader>f`                         | Find & Files (`snacks`, `oil`)                |
| `<leader>g`                         | Git (`gitsigns`, `lazygit`, `diffview`)       |
| `<leader>o`                         | Overseer (Tasks)                              |
| `<leader>p`                         | Plugins (`lazy.nvim`)                         |
| `<leader>q`                         | Session & Quit (`persistence`)                |
| `<leader>s`                         | Search (`snacks`, `grug-far`)                 |
| `<leader>t`                         | Test (`neotest`)                              |
| `<leader>u`                         | UI Toggles (`snacks.toggle`)                  |
| `<leader>x`                         | Diagnostics & Lists (`trouble`)               |
| `gp*`                               | Peek definitions/references (`glance`)        |

## License

[MIT](./LICENSE)
