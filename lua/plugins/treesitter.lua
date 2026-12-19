local system = require("utils.system")

return {
  {
    "nvim-treesitter/nvim-treesitter",
    branch = "main",
    lazy = false,
    build = ":TSUpdate",
    opts_extend = { "ensure_installed" },
    opts = {
      -- Base parsers; language-specific parsers are appended by `lua/plugins/lang/*.lua`.
      ensure_installed = {
        "diff",
        "git_config",
        "git_rebase",
        "gitattributes",
        "gitcommit",
        "gitignore",
        "html",
        "lua",
        "luadoc",
        "luap",
        "markdown",
        "markdown_inline",
        "printf",
        "query",
        "regex",
        "vim",
        "vimdoc",
        "xml",
      },
    },
    config = function(_, opts)
      local ts = require("nvim-treesitter")
      ts.setup({})

      -- Install missing parsers asynchronously in interactive sessions when `tree-sitter` CLI exists.
      if
        system.executable("tree-sitter")
        and #vim.api.nvim_list_uis() > 0
        and type(opts.ensure_installed) == "table"
      then
        local installed = {}
        for _, lang in ipairs(ts.get_installed()) do
          installed[lang] = true
        end
        local missing = {}
        for _, lang in ipairs(opts.ensure_installed) do
          if not installed[lang] then
            table.insert(missing, lang)
          end
        end
        if #missing > 0 then
          ts.install(missing)
        end
      end

      -- Start native Treesitter highlighting, folds, and indentation per buffer.
      vim.api.nvim_create_autocmd("FileType", {
        group = vim.api.nvim_create_augroup("nvim_treesitter_attach", { clear = true }),
        callback = function(ev)
          local buf = ev.buf
          if vim.bo[buf].buftype ~= "" or vim.b[buf].bigfile then
            return
          end

          local lang = vim.treesitter.language.get_lang(ev.match) or ev.match
          if not lang or not pcall(vim.treesitter.start, buf, lang) then
            return
          end

          if vim.treesitter.query.get(lang, "indents") ~= nil then
            vim.bo[buf].indentexpr = "v:lua.require'nvim-treesitter'.indentexpr()"
          end

          local win = vim.fn.bufwinid(buf)
          if win ~= -1 and vim.wo[win][0].foldmethod ~= "expr" then
            vim.wo[win][0].foldmethod = "expr"
            vim.wo[win][0].foldexpr = "v:lua.vim.treesitter.foldexpr()"
          end
        end,
        desc = "Enable Treesitter highlighting, folds, and indentation",
      })
    end,
  },
  {
    "nvim-treesitter/nvim-treesitter-textobjects",
    branch = "main",
    event = "VeryLazy",
    dependencies = { "nvim-treesitter/nvim-treesitter" },
    init = function()
      -- Prevent built-in ftplugins from overriding `[f`/`]f` or `[[`/`]]`.
      vim.g.no_plugin_maps = true
    end,
    opts = {
      move = {
        set_jumps = true,
      },
    },
    -- Keep `[[`/`]]` free for `snacks.words`.
    -- stylua: ignore
    keys = {
      { "]f", function() require("nvim-treesitter-textobjects.move").goto_next_start("@function.outer", "textobjects") end, mode = { "n", "x", "o" }, desc = "Next function start" },
      { "]F", function() require("nvim-treesitter-textobjects.move").goto_next_end("@function.outer", "textobjects") end, mode = { "n", "x", "o" }, desc = "Next function end" },
      { "[f", function() require("nvim-treesitter-textobjects.move").goto_previous_start("@function.outer", "textobjects") end, mode = { "n", "x", "o" }, desc = "Prev function start" },
      { "[F", function() require("nvim-treesitter-textobjects.move").goto_previous_end("@function.outer", "textobjects") end, mode = { "n", "x", "o" }, desc = "Prev function end" },
      { "]c", function() require("nvim-treesitter-textobjects.move").goto_next_start("@class.outer", "textobjects") end, mode = { "n", "x", "o" }, desc = "Next class start" },
      { "]C", function() require("nvim-treesitter-textobjects.move").goto_next_end("@class.outer", "textobjects") end, mode = { "n", "x", "o" }, desc = "Next class end" },
      { "[c", function() require("nvim-treesitter-textobjects.move").goto_previous_start("@class.outer", "textobjects") end, mode = { "n", "x", "o" }, desc = "Prev class start" },
      { "[C", function() require("nvim-treesitter-textobjects.move").goto_previous_end("@class.outer", "textobjects") end, mode = { "n", "x", "o" }, desc = "Prev class end" },
      { "]a", function() require("nvim-treesitter-textobjects.move").goto_next_start("@parameter.inner", "textobjects") end, mode = { "n", "x", "o" }, desc = "Next parameter start" },
      { "]A", function() require("nvim-treesitter-textobjects.move").goto_next_end("@parameter.inner", "textobjects") end, mode = { "n", "x", "o" }, desc = "Next parameter end" },
      { "[a", function() require("nvim-treesitter-textobjects.move").goto_previous_start("@parameter.inner", "textobjects") end, mode = { "n", "x", "o" }, desc = "Prev parameter start" },
      { "[A", function() require("nvim-treesitter-textobjects.move").goto_previous_end("@parameter.inner", "textobjects") end, mode = { "n", "x", "o" }, desc = "Prev parameter end" },
    },
  },
  {
    "nvim-treesitter/nvim-treesitter-context",
    event = { "BufReadPost", "BufNewFile" },
    opts = {
      max_lines = 3,
      mode = "cursor",
    },
    init = function()
      vim.api.nvim_create_autocmd("User", {
        pattern = "VeryLazy",
        once = true,
        callback = function()
          Snacks.toggle({
            name = "Treesitter context",
            get = function()
              return require("treesitter-context").enabled()
            end,
            set = function(state)
              local tsc = require("treesitter-context")
              if state then
                tsc.enable()
              else
                tsc.disable()
              end
            end,
          }):map("<leader>ut")
        end,
      })
    end,
  },
  {
    "windwp/nvim-ts-autotag",
    event = { "BufReadPost", "BufNewFile" },
    opts = {},
  },
}
