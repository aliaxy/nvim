# 插件目标清单

这个文件把 `ayamir/nvimdots` 的插件列表作为本配置的长期参考目标。

状态标记：

- `[x]` 当前已经使用同名插件。
- `[~]` 当前已经用另一个有意选择的现代替代方案覆盖同类功能。
- `[ ]` 暂未使用。

## 插件管理

- [x] `lazy.nvim`：插件管理器。

## 主题与 UI

- [x] `catppuccin`：主题。
- [~] `alpha-nvim`：启动页。当前由 `snacks.nvim` dashboard 覆盖。
- [x] `bufferline.nvim`：顶部 buffer 标签栏。
- [x] `lualine.nvim`：状态栏。
- [ ] `dropbar.nvim`：面包屑和符号导航栏。
- [x] `edgy.nvim`：侧边栏和底部窗口布局管理；当前启用 quickfix/help，其他 views 先按 nvimdots 注释占位。
- [~] `nvim-notify`：通知 UI。当前由 `snacks.nvim` notifier 覆盖。
- [~] `nvim-web-devicons`：文件图标。当前由 `mini.icons` 覆盖。
- [~] `indent-blankline.nvim`：缩进线。当前由 `snacks.nvim` indent 覆盖。
- [ ] `nvim-scrollview`：滚动条。
- [ ] `tiny-inline-diagnostic.nvim`：行内诊断显示。
- [ ] `paint.nvim`：基于模式的高亮。
- [ ] `nvim-highlight-colors`：颜色值预览。

## 编辑增强

- [~] `Comment.nvim`：注释切换。当前由 `mini.comment` 覆盖。
- [~] `autoclose.nvim`：括号/引号自动闭合。当前由 `mini.pairs` 覆盖。
- [ ] `vim-sleuth`：自动推断缩进设置。
- [ ] `vim-cool`：搜索后自动取消高亮。
- [ ] `vim-matchup`：增强括号和结构匹配。
- [ ] `flash.nvim`：快速跳转。
- [ ] `hop.nvim`：快速跳转。
- [ ] `nvim-treehopper`：基于 Treesitter 的选择和跳转。
- [ ] `mini.align`：文本对齐。
- [ ] `mini.cursorword`：高亮光标下单词。
- [ ] `smartyank.nvim`：增强 yank 行为。
- [ ] `suda.vim`：用提权方式写入文件。
- [ ] `nvim-bufdel`：更好的 buffer 删除。
- [ ] `smart-splits.nvim`：智能窗口跳转和 resize。
- [ ] `neoscroll.nvim`：平滑滚动。
- [ ] `which-key.nvim`：快捷键提示。
- [ ] `todo-comments.nvim`：高亮和搜索 TODO/FIXME 等注释。
- [ ] `nvim-bqf`：增强 quickfix 窗口。
- [ ] `wilder.nvim`：命令行补全 UI。

## 文件、项目与会话

- [ ] `nvim-tree.lua`：文件树。
- [ ] `project.nvim`：项目根目录检测和切换。
- [ ] `persisted.nvim`：会话保存和恢复。

## 搜索与 Picker

- [~] `telescope.nvim`：通用 picker。当前由 `snacks.nvim` picker 覆盖。
- [~] `telescope-fzf-native.nvim`：Telescope native sorter。使用 `snacks.nvim` 时暂不需要。
- [ ] `telescope-frecency.nvim`：按访问频率和最近使用排序的文件 picker。
- [ ] `telescope-live-grep-args.nvim`：支持编辑参数的 grep picker。
- [ ] `telescope-undo.nvim`：undo 历史 picker。
- [ ] `telescope-zoxide`：zoxide 目录 picker。
- [ ] `search.nvim`：聚合搜索入口。
- [ ] `fzf`：fuzzy finder 后端。
- [ ] `fzf-lua`：基于 fzf 的 picker。
- [ ] `fzy-lua-native`：native fuzzy sorter。
- [ ] `grug-far.nvim`：项目级查找替换。
- [ ] `advanced-git-search.nvim`：Git 历史搜索。

## Git

- [x] `gitsigns.nvim`：Git signs、inline blame 和 buffer-local hunk 操作。
- [ ] `vim-fugitive`：Git 命令集成。
- [ ] `vim-rhubarb`：fugitive 的 GitHub 集成。
- [ ] `diffview.nvim`：diff 和 merge 视图。

## Treesitter

- [x] `nvim-treesitter`：parser、query、高亮和缩进。
- [ ] `nvim-treesitter-context`：顶部固定显示当前代码上下文。
- [ ] `nvim-treesitter-textobjects`：基于语法树的 textobjects。
- [ ] `nvim-ts-autotag`：自动闭合/重命名 tag。
- [ ] `nvim-ts-context-commentstring`：按语法上下文设置 commentstring。
- [ ] `rainbow-delimiters.nvim`：彩虹括号。

## LSP 与诊断

- [x] `nvim-lspconfig`：LSP server 定义。
- [ ] `mason.nvim`：外部工具安装器。
- [ ] `mason-lspconfig.nvim`：mason 与 lspconfig 桥接。
- [ ] `neoconf.nvim`：项目级 Neovim/LSP 配置。
- [ ] `lspsaga.nvim`：增强 LSP UI。
- [ ] `lsp_signature.nvim`：函数签名提示 UI。
- [~] `lsp-format-modifications.nvim`：只格式化修改过的行。当前格式化由 `conform.nvim` 处理。
- [ ] `trouble.nvim`：诊断和 references 列表。
- [~] `none-ls.nvim`：外部工具集成。当前格式化由 `conform.nvim` 处理。
- [ ] `mason-null-ls.nvim`：mason 与 none-ls 桥接。

## 补全与 Snippet

- [~] `nvim-cmp`：补全引擎。当前由 `blink.cmp` 覆盖。
- [~] `cmp-nvim-lsp`：LSP 补全源。当前由 `blink.cmp` 覆盖。
- [~] `cmp-buffer`：buffer 补全源。当前由 `blink.cmp` 覆盖。
- [~] `cmp-path`：路径补全源。当前由 `blink.cmp` 覆盖。
- [~] `cmp_luasnip`：snippet 补全源。当前由 `blink.cmp` 覆盖。
- [ ] `cmp-tmux`：tmux 文本补全源。
- [ ] `cmp-spell`：拼写补全源。
- [ ] `cmp-latex-symbols`：LaTeX 符号补全源。
- [~] `cmp-under-comparator`：补全排序辅助。使用 `blink.cmp` 时暂不需要。
- [~] `LuaSnip`：snippet 引擎。当前使用原生 `vim.snippet`。
- [x] `friendly-snippets`：常用 snippets 集合。

## AI

- [ ] `copilot.lua`：GitHub Copilot 集成。
- [ ] `copilot-cmp`：Copilot 补全源。
- [ ] `codecompanion.nvim`：AI chat/coding 工作流。
- [ ] `codecompanion-history.nvim`：CodeCompanion 历史记录。

## 调试与终端

- [ ] `nvim-dap`：Debug Adapter Protocol 客户端。
- [ ] `nvim-dap-ui`：DAP UI。
- [ ] `mason-nvim-dap.nvim`：mason 与 DAP 桥接。
- [ ] `nvim-nio`：异步 IO 依赖。
- [ ] `sniprun`：运行代码片段。
- [ ] `toggleterm.nvim`：终端管理。

## 语言和文件类型专项

- [ ] `go.nvim`：Go 开发增强。
- [ ] `rustaceanvim`：Rust 开发增强。
- [ ] `crates.nvim`：`Cargo.toml` crates 辅助。
- [ ] `markdown-preview.nvim`：浏览器 Markdown 预览。
- [ ] `render-markdown.nvim`：Neovim 内 Markdown 渲染。
- [ ] `csv.vim`：CSV 编辑增强。

## 工具依赖

- [ ] `plenary.nvim`：通用 Lua 工具库依赖。
- [ ] `guihua.lua`：部分插件使用的 UI 依赖。

## 当前非 nvimdots 选择

这些插件当前有意使用，虽然它们不在 nvimdots 目标清单中：

- `blink.cmp`：现代补全引擎，用来替代 `nvim-cmp` 系列。
- `conform.nvim`：轻量格式化集成，用来覆盖大部分 `none-ls` 格式化职责。
- `mini.nvim`：紧凑的编辑模块集合，用来替代多个单点编辑插件。
- `snacks.nvim`：dashboard、picker、notifier、input、indent 和小型 UI 工具集合。
