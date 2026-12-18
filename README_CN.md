# nvim

[English](./README.md) · [路线图与外部工具台账](./docs/ROADMAP.md) · [开发与架构规范](./AGENTS.md)

个人主力 Neovim（`>= 0.13`）现代 IDE 配置——参考 `nvimdots` 的视觉克制与秩序感，
底层全面采用 2026 年高性能现代插件，严格按需懒加载保持秒开；以纯 Lua 仓库作为唯一事实源（SSOT），
同时支持独立安装与 Nix Home Manager 声明式接入。

> **当前状态**：正在 `feat/v2` 分支按单插件闭环进行推倒重构，实时进度见 [docs/ROADMAP.md](./docs/ROADMAP.md)。

## 核心特性

- **现代 IDE 视觉骨架**：Catppuccin（`macchiato`）、`snacks.nvim`（启动页、侧边文件树、带 frecency 的模糊搜索、通知、缩进线、输入框、内嵌终端、Lazygit、图片/公式预览）、`oil.nvim`、`bufferline.nvim`、`dropbar.nvim`、`lualine.nvim`、`edgy.nvim`、`noice.nvim`、`mini.icons`、`which-key.nvim`。
- **高效编辑与 Treesitter**：`nvim-treesitter`（`main` 分支）+ textobjects / context / autotag、
  `blink.pairs`、`flash.nvim`、`grug-far.nvim`、`mini.ai` / `mini.surround` / `mini.align`、
  `ts-comments.nvim`、`guess-indent.nvim`、`todo-comments.nvim`、`nvim-highlight-colors`、`smart-splits.nvim`。
- **原生 LSP、补全与诊断**：Neovim 0.13 原生 `vim.lsp.config`、`blink.cmp`、
  `conform.nvim`（默认保存自动格式化 + 一键开关）、`nvim-lint`、`trouble.nvim`、
  `tiny-inline-diagnostic.nvim`、`tiny-code-action.nvim`、`glance.nvim`，
  以及按环境条件启用的 `mason.nvim`（Nix 下默认关闭）。
- **13 门语言纵向切片**：Lua、Nix、Shell/Fish、JSON/YAML/TOML、Markdown、Go、Rust、Python、
  TypeScript/Vue、C/C++、SQL、Swift（macOS）、Protobuf——
  全部独立在 `lua/plugins/lang/<lang>.lua` 中按文件类型懒加载。
- **工程工具与 AI**：`gitsigns.nvim`、`diffview.nvim`、`persistence.nvim`、`overseer.nvim`、
  `neotest`、`nvim-dap` + `nvim-dap-view`、`copilot.lua`，
  以及 `sidekick.nvim`（无缝接入本机 `claude-code` / `codex` 等 CLI Agent 与 Copilot NES）。

## 运行前置依赖

| 工具                                        | 用途                                        |
| :------------------------------------------ | :------------------------------------------ |
| [Neovim](https://neovim.io) `>= 0.13`       | 编辑器核心                                  |
| `git`                                       | `lazy.nvim` 自举与 Git 集成                 |
| `ripgrep`（`rg`）                           | 全局文本搜索与 `snacks.picker`              |
| `fd`                                        | 快速文件查找                                |
| `tree-sitter` CLI + C 编译器                | 编译 Treesitter 语法解析器                  |
| `nodejs`                                    | Copilot 与 JS 生态语言服务                  |
| `lazygit`                                   | 通过 `snacks.lazygit` 提供 Git 交互界面     |
| `imagemagick` *(可选)*                      | `snacks.image` 渲染非 PNG 图片 / PDF / 公式 |
| [Nerd Font](https://www.nerdfonts.com) 字体 | 界面与文件图标显示                          |

所有 LSP、Formatter、Linter 与 DAP 均做可执行文件探测并在缺失时静默降级：
Nix 环境由 `extraPackages` 与项目 `devenv` 提供，非 Nix / WSL 环境由 `mason.nvim` 自动补齐。
完整依赖台账见 [docs/ROADMAP.md](./docs/ROADMAP.md)。

## 安装与使用

### 独立使用（macOS / Linux / WSL）

```bash
git clone https://github.com/aliaxy/nvim ~/.config/nvim
nvim
```

### 隔离测试（不污染当前日常配置与插件数据）

```bash
NVIM_APPNAME=nvim-v2 nvim -u ~/nvim/init.lua
```

### Nix Home Manager（Flake Input）

将本仓库作为 `flake = false` input 引入，并通过 `programs.neovim.extraWrapperArgs` 注入 `NVIM_NIX=1`，
配置会自动适配只读 store 目录（将 `lazy-lock.json` 迁至 `stdpath("data")`）并优先使用 Nix / `devenv` 工具链：

```nix
# flake.nix
inputs.nvim-config = {
  url = "github:aliaxy/nvim";
  flake = false;
};
```

```nix
# Home Manager 模块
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

## 目录结构

```text
.
├── init.lua                # 入口（兼容非 stdpath 启动与 NVIM_APPNAME 隔离）
├── AGENTS.md               # 架构设计与 AI 协作开发规范
├── docs/ROADMAP.md         # v2 完整蓝图、逐插件勾选清单与外部工具台账
└── lua/
    ├── core/               # Neovim 原生选项、键位、自动命令与 lazy 引导
    ├── plugins/            # 按功能分组的 lazy.nvim 插件声明
    │   └── lang/           # 每门语言自包含的纵向切片模块
    ├── configs/            # 复杂插件的配置实现
    ├── keymaps/            # 大型入口键位表或 buffer-local 键位
    └── utils/              # 跨平台、Nix 探测、图标、键位与 LSP 工具函数
```

## 快捷键分组总览

Leader 键：`<Space>`。按下 `<Space>` 稍作停顿即可由 `which-key` 弹出完整提示。

| 前缀                                | 功能分组                                     |
| :---------------------------------- | :------------------------------------------- |
| `<leader><space>` / `,` / `/` / `:` | 智能查找 / Buffer 切换 / 全局搜索 / 命令历史 |
| `<leader>a`                         | AI（`sidekick`、Copilot）                    |
| `<leader>b`                         | Buffer 管理                                  |
| `<leader>c`                         | 代码操作 / LSP / 格式化                      |
| `<leader>d`                         | 调试（DAP）                                  |
| `<leader>f`                         | 文件查找与目录编辑（`snacks`、`oil`）        |
| `<leader>g`                         | Git（`gitsigns`、`lazygit`、`diffview`）     |
| `<leader>o`                         | Overseer 任务运行器                          |
| `<leader>p`                         | 插件管理（`lazy.nvim`）                      |
| `<leader>q`                         | 会话恢复与退出（`persistence`）              |
| `<leader>s`                         | 检索与全局替换（`snacks`、`grug-far`）       |
| `<leader>t`                         | 单元测试（`neotest`）                        |
| `<leader>u`                         | 界面与功能开关（`snacks.toggle`）            |
| `<leader>x`                         | 诊断与符号列表（`trouble`）                  |
| `gp*`                               | 就地窥视定义/引用（`glance`）                |

## 许可证

[MIT](./LICENSE)
