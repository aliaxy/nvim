# Neovim Configuration Guidelines

## Project Intent

This is a personal, full-featured Neovim IDE configuration — not a multi-user
distribution.

It draws visual restraint and workspace orderliness from `ayamir/nvimdots`,
while rebuilding the underlying plugin stack around modern, high-performance
2026 plugins and native Neovim APIs. Every plugin is strictly lazy-loaded so
startup stays fast while supporting full-time multi-language development,
testing, debugging, and AI-assisted workflows.

- **Target Neovim version**: `>= 0.13` (keep lightweight `0.12` fallbacks only
  when trivial, e.g. `vim.hl.hl_op or vim.hl.on_yank`).
- **Single Source of Truth (SSOT)**: Runtime config (`init.lua` and `lua/`) is
  100% pure Lua shared across standalone installs and Nix Home Manager (consumed
  as a `flake = false` input). Root-level `devenv.yaml`, `devenv.nix`, and
  `.envrc` are strictly **dev/test-only scaffolding** and should be excluded
  when deploying to `~/.config/nvim`.
- **Progress & Dependency Ledger**: Track every planned module, plugin status,
  and external tool dependency in `docs/ROADMAP.md`.

## Directory Architecture

```text
nvim/
├── init.lua                # Entrypoint (supports non-stdpath & NVIM_APPNAME)
├── AGENTS.md               # Engineering & architecture rules (this file)
├── README.md               # English overview & usage guide
├── README_CN.md            # Chinese overview & usage guide
├── .stylua.toml            # Lua formatting rules
├── docs/
│   └── ROADMAP.md          # Full v2 blueprint, plugin checklist & tool ledger
└── lua/
    ├── core/               # Built-in Neovim config only
    │   ├── init.lua        # Bootstrap sequence
    │   ├── settings.lua    # Lean user toggles & runtime flags
    │   ├── options.lua     # vim.opt & diagnostic defaults
    │   ├── keymaps.lua     # Native Neovim keymaps
    │   ├── autocmds.lua    # Native autocommands
    │   └── lazy.lua        # lazy.nvim bootstrap & spec loader
    ├── plugins/            # Feature-grouped lazy.nvim specs
    │   ├── ui.lua
    │   ├── editor.lua
    │   ├── treesitter.lua
    │   ├── lsp.lua
    │   ├── completion.lua
    │   ├── formatting.lua
    │   ├── git.lua
    │   ├── dap.lua
    │   ├── test.lua
    │   ├── tools.lua
    │   ├── ai.lua
    │   └── lang/           # Self-contained vertical slices per language
    │       ├── lua.lua
    │       ├── nix.lua
    │       ├── shell.lua
    │       ├── data.lua
    │       ├── markdown.lua
    │       ├── go.lua
    │       ├── rust.lua
    │       ├── python.lua
    │       ├── web.lua
    │       ├── cpp.lua
    │       ├── sql.lua
    │       ├── swift.lua
    │       └── protobuf.lua
    ├── configs/            # Complex plugin configs, mirroring <feature>/<plugin>.lua
    ├── keymaps/            # Large entry keymap tables or on_attach groups
    └── utils/              # Reusable helpers (system, icons, keymap, lsp, ...)
```

### Module Boundaries

- **`lua/core/`**: Built-in Neovim behavior only. Do not require plugins here
  (except `lazy.lua` bootstrapping `lazy.nvim`). Keep `settings.lua` lean —
  only active toggles, no commented distribution boilerplate.
- **`lua/plugins/`**: Plugin installation specs and lazy-load triggers. Simple
  plugin configuration stays inline inside `lua/plugins/<feature>.lua`.
- **`lua/plugins/lang/<lang>.lua`**: Vertical-slice language modules. Each file
  owns that language's Treesitter parsers, LSP server config, formatters,
  linters, DAP adapters, Neotest adapters, and language-specific plugins via
  `lazy.nvim` spec merging (`opts` / `opts_extend`). Adding or removing a
  language should only touch its single file.
- **`lua/configs/<feature>/<plugin>.lua`**: Extract setup logic here only when
  a plugin's configuration becomes meaningfully complex. Must contain setup
  logic only, never plugin installation specs.
- **`lua/keymaps/<feature>/<plugin>.lua`**: Extract large `lazy.nvim` `keys`
  tables or buffer-local `on_attach` mapping groups here.
- **`lua/utils/`**: Small shared utilities (platform/Nix detection, icon
  registry, keymap helpers, LSP helpers).

## Modern Neovim API Preferences

Prefer:

- `vim.lsp.config()` and `vim.lsp.enable()` over legacy
  `require("lspconfig").<server>.setup()`.
- `vim.keymap.set()` with explicit `desc` for all non-trivial mappings.
- `vim.api.nvim_create_autocmd()` and `vim.api.nvim_create_augroup()`.
- `vim.fs`, `vim.uv`, and `vim.system` for filesystem, OS, and process work.
- `vim.loader.enable()` during startup.
- `vim.diagnostic.config()` and `opt.winborder = "rounded"`.
- Native `vim.snippet`, native `gc` commenting (enhanced by `ts-comments.nvim`),
  and native OSC52 clipboard support.

Avoid:

- Hardcoded macOS paths such as `/opt/homebrew/bin` or `/Users/...`.
- Shell command pipelines when a native Lua or Neovim API exists.
- Legacy Vimscript plugins when a modern Lua/Rust or built-in alternative exists.
- Duplicate plugin capabilities (keep `snacks.nvim`, `noice.nvim`, `lualine`,
  and `edgy.nvim` responsibilities non-overlapping; let `rustaceanvim` own
  `rust-analyzer` instead of enabling it twice; use `mini.icons` with
  `mock_nvim_web_devicons()` instead of adding `nvim-web-devicons`).

## Cross-Platform & Nix SSOT Rules

Supported platforms: **macOS**, **Linux**, and **WSL**.

- Centralize all platform and environment detection in `lua/utils/system.lua`:
  - `is_macos`, `is_linux`, `is_windows`, `is_wsl`
  - `is_nix` (`vim.env.NVIM_NIX == "1"`, injected by the Nix wrapper)
  - `config_writable` (`vim.uv.fs_access(config_dir, "W")`)
  - `executable(name)`, `path_join(...)`
- Gate macOS-only plugins (such as `xcodebuild.nvim`) with `system.is_macos` so
  Linux and WSL hosts never load or fail on them.
- When `config_writable` is `false` (e.g. Nix store symlink), `lazy.nvim` must
  write its lockfile to `stdpath("data") .. "/lazy-lock.json"`.
- Disable `lazy.nvim` luarocks (`rocks = { enabled = false }`) unless a plugin
  explicitly requires it.

## External Tooling (3-Tier Policy)

External binaries (LSP servers, formatters, linters, DAP adapters) follow a
three-tier model:

1. **Layer 1 — Runtime essentials** (`git`, `rg`, `fd`, `tree-sitter`, `cc`,
   `nodejs`, `imagemagick`): provided by Nix `programs.neovim.extraPackages` on
   Nix hosts, or installed natively on non-Nix hosts.
2. **Layer 2 — Global base languages** (`lua-language-server`, `stylua`,
   `nixd`, `nixfmt`, `bash-language-server`, `shfmt`, `biome`, `tombi`,
   `yamlfmt`, `rumdl`, `statix`, `deadnix`, `vscode-langservers-extracted`,
   `yaml-language-server`): provided by Nix `extraPackages` / `home.packages` on
   Nix hosts, or `mason.nvim` on non-Nix/WSL hosts.
3. **Layer 3 — Project business languages** (Go, Rust, Python, TS/Vue, C/C++,
   SQL, Swift, Protobuf): provided by project `devenv` on Nix hosts, or
   conditional `mason.nvim` on non-Nix/WSL hosts.

**Hard Rule — Graceful Degradation**:

- Every LSP server, formatter, linter, and DAP adapter MUST verify binary
  availability via `system.executable(...)` (or equivalent lazy/conditional
  guard) and silently skip when missing. Never emit startup or buffer-open
  errors just because a language toolchain is not installed in the current
  environment.
- On Nix hosts (`system.is_nix`), `mason.nvim` is disabled by default (or uses
  `PATH = "append"` if explicitly enabled) so Nix and project `devenv` binaries
  always win.

## Keymap Conventions

Leader key is `<Space>` (`mapleader = " "`, `maplocalleader = " "`).

Keep top-level leader namespaces consistent and registered in `which-key.nvim`:

| Prefix                                | Domain                                               |
| :------------------------------------ | :--------------------------------------------------- |
| `<leader><space>` / `,` / `/` / `:`   | Quick Snacks pickers (smart, buffers, grep, history) |
| `<leader>a`                           | AI (`sidekick.nvim`, Copilot)                        |
| `<leader>b`                           | Buffers                                              |
| `<leader>c`                           | Code / LSP / Formatting                              |
| `<leader>d`                           | Debug (DAP)                                          |
| `<leader>f`                           | Find & Files (`snacks.picker`, `oil.nvim`)           |
| `<leader>g`                           | Git (`gitsigns`, `snacks.lazygit`, `diffview`)       |
| `<leader>o`                           | Overseer (build & task runner)                       |
| `<leader>p`                           | Plugins (`lazy.nvim`)                                |
| `<leader>q`                           | Session & Quit (`persistence.nvim`)                  |
| `<leader>s`                           | Search (`snacks.picker`, `grug-far`)                 |
| `<leader>t`                           | Test (`neotest`)                                     |
| `<leader>u`                           | UI & behavior toggles (`snacks.toggle`)              |
| `<leader>x`                           | Diagnostics & Lists (`trouble.nvim`)                 |
| `gp*`                                 | Peek definitions/references (`glance.nvim`)          |
| `[g` / `]g`, `[d` / `]d`, `[f` / `]f` | Next/prev hunk, diagnostic, function                 |

Prefer `lazy.nvim` `keys` for plugin entrypoints so mappings double as lazy-load
triggers. Avoid binding `<A-*>` / `<M-*>` (`Alt`/`Option`) keys because
AeroSpace claims `alt-*` globally on macOS.

## Formatting, Verification & Git Workflow

- **Formatting & Linting**: Format Lua via `.stylua.toml` (2 spaces, double
  quotes, 120 columns) and Markdown via `rumdl`. Inside `devenv`, `treefmt` and
  `git-hooks` run `stylua`, `rumdl`, `nixfmt`, `deadnix`, and `statix`
  automatically.
- **Isolated Testing** (never pollute the user's daily `~/.local/share/nvim`):
  - Full `devenv` suite (runs `git-hooks`, headless smoke tests, and `lua_ls`
    diagnostics):

    ```bash
    devenv test --no-tui
    ```

  - Helper scripts provided by `devenv`: `nvim-dev` (interactive isolated run),
    `nvim-smoke` (headless smoke tests), `nvim-check-lua` (`lua_ls --check`),
    and `nvim-clean` (reset `nvim-v2` data/state/cache).

  - Without `devenv`:

    ```bash
    NVIM_APPNAME=nvim-v2 nvim --headless -u ~/nvim/init.lua "+qa"
    NVIM_APPNAME=nvim-v2 nvim -u ~/nvim/init.lua
    ```

- **Single-Plugin Atomic Workflow**:
  1. Implement **one** core module or **one** plugin at a time.
  2. Run headless smoke validation and verify zero startup/load errors.
  3. Update `docs/ROADMAP.md` (`[ ]` -> `[x]` and external tool ledger if a new
     external binary is introduced).
  4. Present changes and test instructions to the user; wait for confirmation
     before committing.
  5. Commit using Conventional Commits (`feat(ui): ...`, `feat(editor): ...`,
     `feat(lsp): ...`, `feat(lang): ...`, `chore(core): ...`, `docs: ...`).
