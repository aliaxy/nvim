# nvim

My personal Neovim configuration — modular, lazy-loaded, and built for daily use.

## Features

- **Plugin management** — [lazy.nvim](https://github.com/folke/lazy.nvim) with lazy-loading and lock file
- **Colorscheme** — [Catppuccin](https://github.com/catppuccin/nvim) (Mocha)
- **Completion** — [blink.cmp](https://github.com/Saghen/blink.cmp) with LSP, path, buffer, and snippet sources
- **LSP** — [nvim-lspconfig](https://github.com/neovim/nvim-lspconfig) with rounded borders and virtual text diagnostics
- **Formatting** — [conform.nvim](https://github.com/stevearc/conform.nvim) for format-on-save
- **Treesitter** — syntax highlighting, folding (`foldmethod=expr`), and indentation
- **File explorer** — [nvim-tree.lua](https://github.com/nvim-tree/nvim-tree.lua)
- **Fuzzy finder / Dashboard** — [snacks.nvim](https://github.com/folke/snacks.nvim) (picker, dashboard, notifier, indent guides)
- **Git integration** — [gitsigns.nvim](https://github.com/lewis6991/gitsigns.nvim) with inline blame and hunk navigation
- **Layout management** — [edgy.nvim](https://github.com/folke/edgy.nvim) for sidebar and quickfix panels
- **Breadcrumbs** — [dropbar.nvim](https://github.com/Bekaboo/dropbar.nvim)
- **Status line** — [lualine.nvim](https://github.com/nvim-lualine/lualine.nvim)
- **Buffer line** — [bufferline.nvim](https://github.com/akinsho/bufferline.nvim)
- Persistent undo, system clipboard, ripgrep integration, Treesitter folding

## Requirements

| Tool | Version |
|------|---------|
| [Neovim](https://neovim.io) | ≥ 0.11 |
| [git](https://git-scm.com) | any recent |
| [ripgrep](https://github.com/BurntSushi/ripgrep) | for `grep` and snacks picker |
| [fd](https://github.com/sharkdp/fd) | for file finding |
| A [Nerd Font](https://www.nerdfonts.com) | for icons |

## Installation

```bash
# Back up existing config (if any)
mv ~/.config/nvim ~/.config/nvim.bak

# Clone
git clone https://github.com/aliaxy/nvim ~/.config/nvim

# Start Neovim — lazy.nvim will bootstrap itself and install plugins
nvim
```

## Structure

```
├── init.lua                     # Entry point (supports non-stdpath usage)
├── lazy-lock.json               # Locked plugin versions
└── lua/
    ├── core/
    │   ├── init.lua             # Loads all core modules
    │   ├── options.lua          # vim.opt settings
    │   ├── keymaps.lua          # Global keymaps
    │   ├── autocmds.lua         # Autocommands
    │   ├── lazy.lua             # lazy.nvim bootstrap and plugin loading
    │   └── settings.lua        # User-facing config toggles
    ├── plugins/
    │   └── ui.lua               # All UI plugin specs
    ├── configs/
    │   └── ui/                  # Per-plugin configuration files
    ├── keymaps/
    │   └── ui/                  # Per-plugin keymap files
    └── utils/
        ├── icons.lua            # Centralized icon registry
        ├── keymap.lua           # Keymap helper utilities
        └── system.lua           # OS / path utilities
```

## Keymaps

Leader key: `<Space>`

### General

| Key | Action |
|-----|--------|
| `<C-s>` / `<leader>w` | Save file |
| `<leader>q` | Quit window |
| `<leader>Q` | Quit all |
| `<S-Tab>` | Toggle fold |

### Windows

| Key | Action |
|-----|--------|
| `<C-h/j/k/l>` | Navigate windows |

### Buffers & Tabs

| Key | Action |
|-----|--------|
| `<leader>bn` | Next buffer |
| `<leader>bp` | Previous buffer |
| `<leader><tab>l` | Next tab |
| `<leader><tab>h` | Previous tab |
| `<leader><tab>o` | Close other tabs |

### Diagnostics

| Key | Action |
|-----|--------|
| `<leader>cd` | Float diagnostic |
| `<leader>cl` | Diagnostics loclist |

### Plugins (lazy.nvim)

| Key | Action |
|-----|--------|
| `<leader>ph` | Lazy home |
| `<leader>ps` | Lazy sync |
| `<leader>pu` | Lazy update |
| `<leader>pr` | Lazy restore (lock file) |
| `<leader>px` | Lazy clean |

## Plugin Roadmap

Using [ayamir/nvimdots](https://github.com/ayamir/nvimdots) as a long-term reference target.

Legend: `[x]` in use · `[~]` covered by a chosen alternative · `[ ]` not yet added

<details>
<summary>Plugin Management</summary>

- [x] `lazy.nvim` — plugin manager

</details>

<details>
<summary>Theme & UI</summary>

- [x] `catppuccin` — colorscheme
- [~] `alpha-nvim` — startup screen; covered by `snacks.nvim` dashboard
- [x] `bufferline.nvim` — buffer tab bar
- [x] `lualine.nvim` — status line
- [x] `dropbar.nvim` — breadcrumbs and symbol navigation
- [x] `edgy.nvim` — sidebar and window layout manager
- [~] `nvim-notify` — notification UI; covered by `snacks.nvim` notifier
- [x] `nvim-web-devicons` — file icons
- [~] `indent-blankline.nvim` — indent guides; covered by `snacks.nvim` indent
- [ ] `nvim-scrollview` — scrollbar
- [ ] `tiny-inline-diagnostic.nvim` — inline diagnostics
- [ ] `paint.nvim` — pattern-based highlighting
- [ ] `nvim-highlight-colors` — color value preview

</details>

<details>
<summary>Editing</summary>

- [ ] `Comment.nvim` — comment toggling
- [ ] `autoclose.nvim` — bracket/quote auto-close
- [ ] `vim-sleuth` — auto-detect indentation
- [ ] `vim-cool` — auto-clear search highlight
- [ ] `vim-matchup` — enhanced bracket and structure matching
- [ ] `flash.nvim` — fast jump
- [ ] `mini.align` — text alignment
- [ ] `mini.cursorword` — highlight word under cursor
- [ ] `smartyank.nvim` — enhanced yank
- [ ] `suda.vim` — privileged file write
- [ ] `nvim-bufdel` — better buffer deletion
- [ ] `smart-splits.nvim` — smart window navigation and resize
- [ ] `neoscroll.nvim` — smooth scrolling
- [ ] `which-key.nvim` — keybinding hints
- [ ] `todo-comments.nvim` — highlight TODO/FIXME comments
- [ ] `nvim-bqf` — enhanced quickfix
- [ ] `wilder.nvim` — command-line completion UI

</details>

<details>
<summary>Files, Projects & Sessions</summary>

- [x] `nvim-tree.lua` — file explorer
- [ ] `project.nvim` — project root detection
- [ ] `persisted.nvim` — session save/restore

</details>

<details>
<summary>Search & Pickers</summary>

- [~] `telescope.nvim` — general picker; covered by `snacks.nvim` picker
- [ ] `telescope-frecency.nvim` — frecency-sorted file picker
- [ ] `telescope-live-grep-args.nvim` — grep with editable args
- [ ] `telescope-undo.nvim` — undo history picker
- [ ] `telescope-zoxide` — zoxide directory picker
- [ ] `grug-far.nvim` — project-wide find and replace
- [ ] `advanced-git-search.nvim` — git history search

</details>

<details>
<summary>Git</summary>

- [x] `gitsigns.nvim` — git signs, inline blame, hunk operations
- [ ] `vim-fugitive` — git command integration
- [ ] `diffview.nvim` — diff and merge view

</details>

<details>
<summary>Treesitter</summary>

- [x] `nvim-treesitter` — parser, highlight, indent
- [ ] `nvim-treesitter-context` — sticky context header
- [ ] `nvim-treesitter-textobjects` — syntax-based textobjects
- [ ] `nvim-ts-autotag` — auto-close/rename tags
- [ ] `rainbow-delimiters.nvim` — rainbow brackets

</details>

<details>
<summary>LSP & Diagnostics</summary>

- [x] `nvim-lspconfig` — LSP server definitions
- [ ] `mason.nvim` — external tool installer
- [ ] `mason-lspconfig.nvim` — mason ↔ lspconfig bridge
- [ ] `lspsaga.nvim` — enhanced LSP UI
- [ ] `lsp_signature.nvim` — function signature hints
- [ ] `trouble.nvim` — diagnostics and references list
- [~] `none-ls.nvim` — formatting handled by `conform.nvim`

</details>

<details>
<summary>Completion & Snippets</summary>

- [~] `nvim-cmp` + sources — replaced by `blink.cmp`
- [~] `LuaSnip` — replaced by native `vim.snippet`
- [x] `friendly-snippets` — common snippet collection

</details>

<details>
<summary>AI</summary>

- [ ] `copilot.lua` — GitHub Copilot
- [ ] `codecompanion.nvim` — AI chat and coding workflow

</details>

<details>
<summary>Debug & Terminal</summary>

- [ ] `nvim-dap` + `nvim-dap-ui` — debug adapter protocol
- [ ] `toggleterm.nvim` — terminal management
- [ ] `sniprun` — run code snippets

</details>

<details>
<summary>Language-specific</summary>

- [ ] `go.nvim` — Go development
- [ ] `rustaceanvim` — Rust development
- [ ] `crates.nvim` — Cargo.toml crate helper
- [ ] `markdown-preview.nvim` — browser Markdown preview
- [ ] `render-markdown.nvim` — in-editor Markdown rendering

</details>

<details>
<summary>Non-nvimdots Choices</summary>

Plugins intentionally used outside the nvimdots target list:

- `blink.cmp` — modern completion engine replacing `nvim-cmp`
- `conform.nvim` — lightweight formatter replacing most of `none-ls`
- `snacks.nvim` — dashboard, picker, notifier, indent guides, and small UI utilities

</details>

## License

MIT
