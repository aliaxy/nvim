# Neovim v2 架构蓝图、进度清单与外部工具台账

本文档是 `feat/v2` 重构的唯一进度追踪表与外部依赖台账。**每完成一个模块或插件，在同一个 Git commit 中将对应项勾选为 `[x]`，并同步更新下方外部工具台账。**

---

## 1. 核心设计共识

- **目标版本**：Neovim `>= 0.13`（轻量兼容 `0.12`）。
- **定位与风格**：可胜任主力开发的全功能 IDE，保持 `nvimdots` 式的视觉秩序与克制，全量采用 2026 年现代高性能插件与严格懒加载。
- **单一事实源（SSOT）**：`~/nvim` 为纯 Lua 唯一仓库；Phase 4 时由 `~/nix` 通过 `flake = false`
  input 消费，注入 `NVIM_NIX=1` 并移除 `~/nix` 内的 `_config/` 副本。
- **架构模式**：保留 `lua/{core,plugins,configs,keymaps,utils}` 分层，多语言采用
  `lua/plugins/lang/<lang>.lua` **纵向切片**（每门语言自包含 Treesitter / LSP / Formatter / Linter /
  DAP / Neotest / 专属插件）。
- **执行节奏**：严格单插件闭环（实现 1 个单元 → 无头验证 → 用户实测确认 → Conventional Commit）。

---

## 2. 分阶段逐插件实现清单

### Step 0：仓库重置与文档规范

- [x] 切出 `feat/v2` 分支并清空旧 Lua 实现（保留目录骨架、`LICENSE`、`.gitignore`）
- [x] 建立 `.stylua.toml`、`AGENTS.md`、`README.md`、`README_CN.md`、`docs/ROADMAP.md`
- [x] 搭建 `devenv` 开发与测试环境（`devenv.yaml`、`devenv.nix`、`.envrc`、
  `treefmt`、`git-hooks`、动态 `.luarc.json`、`nvim-dev` / `nvim-smoke`）

### Phase 1：核心底座 + UI 骨架 + 编辑层

#### 1.1 核心底座（`init.lua` / `utils/` / `core/`）

- [x] `init.lua` + `lua/utils/{system,keymap,icons}.lua`（跨平台、`NVIM_NIX` 与只读目录探测、统一图标与键位辅助）
- [x] `lua/core/{init,settings,options,keymaps,autocmds,lazy}.lua`
  （0.13 现代化选项、修旧坑、`lazy.nvim` 自举与只读 lockfile 重定向）

#### 1.2 UI 骨架（`lua/plugins/ui.lua`）

- [x] `catppuccin/nvim`（`macchiato` 主题与全局高光定制）
- [x] `nvim-mini/mini.icons`（图标库 + `mock_nvim_web_devicons`）
- [x] `folke/which-key.nvim`（`<Space>` 语义分组提示）
- [x] `folke/snacks.nvim`（dashboard / explorer / picker+frecency / notifier / indent / input /
  words / bigfile / quickfile / bufdelete / lazygit / terminal / image）
- [x] `stevearc/oil.nvim`（类 Buffer 目录编辑，接管 `nvim .`；`-` / `<leader>fo` 呼出）
- [x] `akinsho/bufferline.nvim`（顶部标签栏与侧栏偏移）
- [x] `Bekaboo/dropbar.nvim`（懒加载语义面包屑）
- [x] `nvim-lualine/lualine.nvim`（基于 `gitsigns` 的 O(1) Git 状态、多 LSP 进度与 `snacks_dashboard` 排除）
- [x] `folke/edgy.nvim`（固定停靠面板规则：explorer / trouble / terminal / dap-view / sidekick）
- [x] `folke/noice.nvim`（悬浮命令行、消息路由与 LSP hover/signature UI，与 `snacks.notifier` / `lualine` 无冲突衔接）

#### 1.3 编辑层（`lua/plugins/editor.lua`）

- [x] `folke/flash.nvim`（全屏极速跳转与 Treesitter 选区）
- [x] `saghen/blink.pairs`（Rust 高性能自动括号 + 彩虹括号）
- [x] `nvim-mini/mini.ai` + `mini.surround` + `mini.align`（文本对象、包裹编辑与对齐）
- [x] `folke/ts-comments.nvim`（增强原生 `gc` 混合语法注释）
- [x] `NMAC427/guess-indent.nvim`（纯 Lua 自动识别缩进）
- [x] `folke/todo-comments.nvim`（高亮并接入 `snacks.picker` / `trouble`）
- [x] `MagicDuck/grug-far.nvim`（项目级交互搜索与批量替换）
- [x] `brenoprata10/nvim-highlight-colors`（行内颜色预览）
- [x] `mrjones2014/smart-splits.nvim`（窗口跳转与缩放，兼容 Ghostty / tmux）

### Phase 2：语法、LSP、补全、格式化与诊断核心

- [x] `nvim-treesitter`（`main` 分支）+ `nvim-treesitter-textobjects` + `nvim-treesitter-context` + `nvim-ts-autotag`（`lua/plugins/treesitter.lua`）
- [x] `mason-org/mason.nvim` + `WhoIsSethDaniel/mason-tool-installer.nvim`（Nix 下默认禁用，非 Nix/WSL 条件启用）
- [x] 原生 LSP 底座（`lua/utils/lsp.lua` + `lua/plugins/lsp.lua` + `nvim-lspconfig` 默认字典 + `LspAttach` 键位与折叠）
- [x] `saghen/blink.cmp` + `rafamadriz/friendly-snippets`（代码 + `cmdline` + 函数签名补全，`lua/plugins/completion.lua`）
- [x] `stevearc/conform.nvim`（保存自动格式化 + `<leader>uf` 一键开关，`lua/plugins/formatting.lua`）
- [x] `mfussenegger/nvim-lint`（纯 Linter 异步诊断，`lua/plugins/formatting.lua`）
- [x] `folke/trouble.nvim`（诊断/引用/符号面板，接入 `edgy`）
- [x] `rachartier/tiny-inline-diagnostic.nvim`（现代多行行内诊断）
- [x] `rachartier/tiny-code-action.nvim`（带 diff 预览的 Code Action，复用 `snacks` 后端）
- [x] `dnlhc/glance.nvim`（VS Code 风格 `gp*` 就地 Peek 定义/引用框）

### Phase 3：多语言纵向切片 + 工程工具 + AI

#### 3.1 工程、Git、测试与调试基础底座

- [x] `lewis6991/gitsigns.nvim`（行内改动、blame 与 hunk 操作，`lua/plugins/git.lua`）
- [x] `sindrets/diffview.nvim`（多文件 diff、文件历史与冲突解决，`lua/plugins/git.lua`）
- [x] `folke/persistence.nvim`（按目录/分支自动会话持久化，`lua/plugins/tools.lua`）
- [x] `stevearc/overseer.nvim`（异步构建与任务运行器，`lua/plugins/tools.lua`）
- [x] `nvim-neotest/neotest`（统一单测运行底座，`lua/plugins/test.lua`）
- [x] `mfussenegger/nvim-dap` + `igorlfs/nvim-dap-view` + `theHamsta/nvim-dap-virtual-text`（调试核心与现代底栏 UI，`lua/plugins/dap.lua`）

#### 3.2 13 门语言纵向切片（`lua/plugins/lang/<lang>.lua`）

- [x] `lang/lua.lua`：`lazydev.nvim` + `lua_ls` + `stylua`
- [x] `lang/nix.lua`：`nixd` + `nixfmt` + `statix` / `deadnix`
- [x] `lang/shell.lua`：`bashls` + `fish_lsp` + `shfmt` + `fish_indent` + `fish`
- [x] `lang/data.lua`：`SchemaStore.nvim` + `jsonls` + `yamlls` + `biome` + `tombi` + `yamlfmt`
- [x] `lang/markdown.lua`：`render-markdown.nvim` + `rumdl`（配合 `snacks.image`）
- [x] `lang/go.lua`：`gopls` + `golangci-lint` + `gofumpt`/`goimports` + `gopher.nvim` + `nvim-dap-go` + `neotest-golang`
- [x] `lang/rust.lua`：`rustaceanvim` + `crates.nvim` + `codelldb` + `neotest` 集成
- [x] `lang/python.lua`：`ruff` + `ty`（回退 `basedpyright`）+ `venv-selector.nvim` + `nvim-dap-python` + `neotest-python`
- [x] `lang/web.lua`：`vtsls` + `vue_ls` + `biome` / `prettier` + `tailwindcss` + `ts-error-translator.nvim` + `neotest-vitest`
- [x] `lang/cpp.lua`：`clangd` + `clangd_extensions.nvim` + `cmake-tools.nvim` + `clang-format` + `codelldb`
- [x] `lang/sql.lua`：`sqruff` + `sqls` + `vim-dadbod` + `vim-dadbod-ui` + `vim-dadbod-completion`（接入 `blink.cmp`）
- [x] `lang/swift.lua`：`sourcekit-lsp` + `swiftformat` + `xcodebuild.nvim`（`system.is_macos` 专属门控）
- [x] `lang/protobuf.lua`：`buf_ls` + `conform(buf)`

#### 3.3 AI 集成（`lua/plugins/ai.lua`）

- [x] `zbirenbaum/copilot.lua` + `fang2hou/blink-copilot`（Copilot 补全融入 `blink.cmp`、敏感文件隔离与 `lualine` 状态）
- [x] `folke/sidekick.nvim`（嵌入式 `claude` / `codex` / `grok` / `agy` CLI 侧栏 + Copilot NES，停靠 `edgy` 右侧）

### Phase 4：Nix 单一事实源接入（在 `~/nix` 执行）

- [x] `~/nix/flake.nix` 新增 `nvim-config` input（`flake = false`）
- [x] `~/nix/modules/configs/nvim/default.nix` 注入 `NVIM_NIX=1`、
  按台账补齐 Layer 1/2 `extraPackages`、移除 `initLua` 与 `_config/` 副本
- [x] 合并 `feat/v2` → `main` 并在 `~/nix` 通过 `nix fmt`、`nix flake check`、`nix build`

### 后续扩展池（按需再加）

- [ ] `kevinhwang91/nvim-bqf`（Quickfix 窗口预览与过滤增强）
- [ ] `gbprod/yanky.nvim`（剪贴板历史循环粘贴，接入 `snacks.picker`）
- [ ] `andymass/vim-matchup`（增强 `%` 结构匹配跳转）

---

## 3. 外部工具链与 Nix `extraPackages` 三层台账

> 状态说明：`[hm]` 已在 `~/nix/modules/packages/hm.nix`；
> `[nvim]` 已在 `~/nix/modules/configs/nvim/default.nix`；
> `[todo-nix]` 需补进 `nvim/default.nix` 的 `extraPackages`；
> `[devenv]` 由各项目 `devenv` 提供（非 Nix/WSL 由 `mason` 自动装）。

### Layer 1：Neovim 运行期核心依赖

| 二进制 / Nix 包                            | 用途                                         | 当前 Nix 状态     |
| :----------------------------------------- | :------------------------------------------- | :---------------- |
| `git`                                      | `lazy.nvim` / `gitsigns` / `diffview`        | `[hm]`            |
| `ripgrep`                                  | `snacks.picker` / `grug-far` / `:grep`       | `[nvim]`          |
| `fd`                                       | `snacks.picker` / `snacks.explorer`          | `[nvim]`          |
| `tree-sitter`                              | `nvim-treesitter` (`main`) 编译 parser       | `[nvim]`          |
| `nodejs`                                   | `copilot.lua` / 部分 LSP                     | `[hm]`            |
| `lazygit`                                  | `snacks.lazygit`                             | `[hm]`            |
| `imagemagick`                              | `snacks.image`（非 PNG 图片、PDF、公式渲染） | `[nvim]`          |
| *(已清理)* `lua51Packages.luarocks`、`doq` | 旧配置遗留，v2 无依赖                        | 已在 Phase 4 清理 |

### Layer 2：全局基础语言工具（无需进入项目 `devenv` 即开箱即用）

| 语言     | 工具 / Nix 包                                             | 用途                               | 当前 Nix 状态 |
| :------- | :-------------------------------------------------------- | :--------------------------------- | :------------ |
| Nix      | `nixd`、`nixfmt`                                          | LSP + Format                       | `[hm]`        |
| Nix      | `statix`、`deadnix`                                       | `nvim-lint` 静态检查               | `[nvim]`      |
| Lua      | `lua-language-server`、`stylua`                           | LSP + Format                       | `[nvim]`      |
| Shell    | `fish`、`fish_indent`                                     | Fish 运行时与格式化                | `[hm]`        |
| Shell    | `bash-language-server`、`shellcheck`、`shfmt`、`fish-lsp` | LSP + Lint + Format                | `[nvim]`      |
| Data     | `biome`、`tombi`、`yamlfmt`                               | JSON/TOML/YAML LSP & Format        | `[hm]`        |
| Data     | `vscode-langservers-extracted`、`yaml-language-server`    | `jsonls`/`html`/`cssls` + `yamlls` | `[nvim]`      |
| Markdown | `rumdl`                                                   | Lint + Format                      | `[hm]`        |

### Layer 3：业务语言工具链（Nix 走项目 `devenv`，非 Nix/WSL 走 `mason`）

| 语言     | 工具清单                                                                           | 状态               |
| :------- | :--------------------------------------------------------------------------------- | :----------------- |
| Go       | `gopls`、`golangci-lint`、`gofumpt`、`goimports`、`delve`                          | `[devenv]`         |
| Rust     | `rust-analyzer`、`rustfmt`、`clippy`、`codelldb`                                   | `[devenv]`         |
| Python   | `ruff`、`ty`（或 `basedpyright`）、`debugpy`                                       | `[devenv]`         |
| TS / Vue | `vtsls`、`vue-language-server`、`biome`、`prettier`、`tailwindcss-language-server` | `[devenv]`         |
| C / C++  | `clangd`、`clang-format`、`cmake`、`codelldb`                                      | `[devenv]`         |
| SQL      | `sqruff`、`sqls`                                                                   | `[devenv]`         |
| Swift    | `sourcekit-lsp`（Xcode 自带）、`swiftformat`                                       | macOS / `[devenv]` |
| Protobuf | `buf`                                                                              | `[devenv]`         |

---

## 4. 隔离开发与验证命令速查

```bash
# 无头启动与加载烟测（零报错退出码为 0）
NVIM_APPNAME=nvim-v2 nvim --headless -u ~/nvim/init.lua "+qa"

# 交互式体验（独立 data/state/cache，不影响日常 Nix nvim）
NVIM_APPNAME=nvim-v2 nvim -u ~/nvim/init.lua

# Lua 格式检查（安装 stylua 后）
stylua --check ~/nvim
```
