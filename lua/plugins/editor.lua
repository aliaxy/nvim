return {
  {
    "folke/flash.nvim",
    event = "VeryLazy",
    opts = {
      modes = {
        -- Enhance `f`/`t`/`F`/`T` (multi-line + highlight) without noisy jump labels.
        char = {
          enabled = true,
          jump_labels = false,
        },
      },
    },
    -- stylua: ignore
    keys = {
      { "s", mode = { "n", "x", "o" }, function() require("flash").jump() end, desc = "Flash" },
      { "S", mode = { "n", "x", "o" }, function() require("flash").treesitter() end, desc = "Flash treesitter" },
      { "r", mode = "o", function() require("flash").remote() end, desc = "Remote flash" },
      { "R", mode = { "o", "x" }, function() require("flash").treesitter_search() end, desc = "Treesitter search" },
      { "<C-s>", mode = "c", function() require("flash").toggle() end, desc = "Toggle flash search" },
    },
  },
  {
    "saghen/blink.pairs",
    version = "*",
    dependencies = { "saghen/blink.lib" },
    event = { "BufReadPost", "BufNewFile", "InsertEnter" },
    build = function()
      require("lazy").load({ plugins = { "blink.lib" } })
      require("blink.pairs").download():pwait(60000)
    end,
    init = function()
      vim.api.nvim_create_autocmd("User", {
        pattern = "VeryLazy",
        once = true,
        callback = function()
          Snacks.toggle({
            name = "Auto pairs",
            get = function()
              return vim.g.pairs ~= false
            end,
            set = function(state)
              vim.g.pairs = state
            end,
          }):map("<leader>up")
        end,
      })
    end,
    ---@module "blink.pairs"
    ---@type blink.pairs.Config
    opts = {
      mappings = {
        enabled = true,
        cmdline = true,
        disabled_filetypes = { "snacks_picker_input", "snacks_dashboard", "oil", "grug-far" },
      },
      highlights = {
        enabled = true,
        -- Requires experimental `vim._core.ui2`; noice.nvim owns cmdline UI here.
        cmdline = false,
        groups = { "BlinkPairsOrange", "BlinkPairsPurple", "BlinkPairsBlue" },
        unmatched_group = "BlinkPairsUnmatched",
        matchparen = {
          enabled = true,
          cmdline = false,
          include_surrounding = false,
          group = "BlinkPairsMatchParen",
          priority = 250,
        },
      },
    },
  },
  {
    "nvim-mini/mini.ai",
    event = "VeryLazy",
    opts = function()
      local ai = require("mini.ai")
      return {
        n_lines = 500,
        custom_textobjects = {
          o = ai.gen_spec.treesitter({
            a = { "@block.outer", "@conditional.outer", "@loop.outer" },
            i = { "@block.inner", "@conditional.inner", "@loop.inner" },
          }),
          f = ai.gen_spec.treesitter({ a = "@function.outer", i = "@function.inner" }),
          c = ai.gen_spec.treesitter({ a = "@class.outer", i = "@class.inner" }),
        },
      }
    end,
  },
  {
    "nvim-mini/mini.surround",
    -- Use `gs*` so `s` stays free for flash.nvim.
    keys = {
      { "gsa", desc = "Add surrounding", mode = { "n", "x" } },
      { "gsd", desc = "Delete surrounding" },
      { "gsf", desc = "Find right surrounding" },
      { "gsF", desc = "Find left surrounding" },
      { "gsh", desc = "Highlight surrounding" },
      { "gsr", desc = "Replace surrounding" },
      { "gsn", desc = "Update mini.surround n_lines" },
    },
    opts = {
      mappings = {
        add = "gsa",
        delete = "gsd",
        find = "gsf",
        find_left = "gsF",
        highlight = "gsh",
        replace = "gsr",
        update_n_lines = "gsn",
      },
    },
  },
  {
    "nvim-mini/mini.align",
    keys = {
      { "ga", mode = { "n", "x" }, desc = "Align" },
      { "gA", mode = { "n", "x" }, desc = "Align with preview" },
    },
    opts = {},
  },
  {
    "folke/ts-comments.nvim",
    event = "VeryLazy",
    opts = {},
  },
  {
    "NMAC427/guess-indent.nvim",
    cmd = "GuessIndent",
    -- Load on BufReadPre so its BufReadPost hook inspects the first opened file.
    event = { "BufReadPre", "BufNewFile" },
    opts = {
      override_editorconfig = false,
      filetype_exclude = { "netrw", "tutor", "oil" },
    },
  },
  {
    "folke/todo-comments.nvim",
    dependencies = { "nvim-lua/plenary.nvim" },
    cmd = { "TodoQuickFix", "TodoLocList", "TodoTrouble" },
    event = { "BufReadPost", "BufNewFile" },
    opts = {},
    -- stylua: ignore
    keys = {
      { "]t", function() require("todo-comments").jump_next() end, desc = "Next todo comment" },
      { "[t", function() require("todo-comments").jump_prev() end, desc = "Prev todo comment" },
      { "<leader>xt", "<cmd>Trouble todo toggle<cr>", desc = "Todo (Trouble)" },
      { "<leader>xT", "<cmd>Trouble todo toggle filter = {tag = {TODO,FIX,FIXME}}<cr>", desc = "Todo/Fix/Fixme (Trouble)" },
      ---@diagnostic disable-next-line: undefined-field
      { "<leader>st", function() Snacks.picker.todo_comments() end, desc = "Todo" },
      ---@diagnostic disable-next-line: undefined-field
      { "<leader>sT", function() Snacks.picker.todo_comments({ keywords = { "TODO", "FIX", "FIXME" } }) end, desc = "Todo/Fix/Fixme" },
    },
  },
  {
    "MagicDuck/grug-far.nvim",
    cmd = { "GrugFar", "GrugFarWithin" },
    opts = {
      headerMaxWidth = 80,
      transient = true,
    },
    keys = {
      {
        "<leader>sr",
        function()
          local ext = vim.bo.buftype == "" and vim.fn.expand("%:e")
          require("grug-far").open({
            prefills = { filesFilter = ext and ext ~= "" and "*." .. ext or nil },
          })
        end,
        mode = "n",
        desc = "Search and replace",
      },
      {
        "<leader>sr",
        function()
          local ext = vim.bo.buftype == "" and vim.fn.expand("%:e")
          require("grug-far").with_visual_selection({
            prefills = { filesFilter = ext and ext ~= "" and "*." .. ext or nil },
          })
        end,
        mode = "x",
        desc = "Search and replace selection",
      },
    },
  },
  {
    "brenoprata10/nvim-highlight-colors",
    cmd = "HighlightColors",
    event = { "BufReadPost", "BufNewFile" },
    keys = {
      {
        "<leader>uC",
        function()
          require("nvim-highlight-colors").toggle()
        end,
        desc = "Toggle highlight colors",
      },
    },
    opts = {
      render = "virtual",
      virtual_symbol = "󱓻",
      virtual_symbol_prefix = "",
      virtual_symbol_suffix = " ",
      virtual_symbol_position = "inline",
      enable_hex = true,
      enable_short_hex = true,
      enable_rgb = true,
      enable_hsl = true,
      enable_ansi = true,
      enable_var_usage = true,
      -- Avoid coloring plain English color names (`blue`, `red`, `green`) in code/docs.
      enable_named_colors = false,
      enable_tailwind = true,
      exclude_filetypes = { "lazy", "snacks_dashboard", "snacks_picker_list", "oil", "help", "grug-far" },
      exclude_buftypes = { "nofile", "prompt", "terminal" },
    },
  },
  {
    "mrjones2014/smart-splits.nvim",
    event = "VeryLazy",
    opts = {
      ignored_buftypes = { "nofile", "quickfix", "prompt" },
      ignored_filetypes = { "qf" },
      resize = {
        amount = 3,
      },
      move = {
        at_edge = "stop",
      },
    },
    -- Avoid `<A-*>` (AeroSpace) and `<C-Arrow>` (macOS Mission Control).
    -- stylua: ignore
    keys = {
      { "<C-h>", function() require("smart-splits").move_cursor_left() end, desc = "Focus left window" },
      { "<C-j>", function() require("smart-splits").move_cursor_down() end, desc = "Focus lower window" },
      { "<C-k>", function() require("smart-splits").move_cursor_up() end, desc = "Focus upper window" },
      { "<C-l>", function() require("smart-splits").move_cursor_right() end, desc = "Focus right window" },
      { "<C-S-h>", function() require("smart-splits").resize_left() end, desc = "Resize split left" },
      { "<C-S-j>", function() require("smart-splits").resize_down() end, desc = "Resize split down" },
      { "<C-S-k>", function() require("smart-splits").resize_up() end, desc = "Resize split up" },
      { "<C-S-l>", function() require("smart-splits").resize_right() end, desc = "Resize split right" },
    },
  },
}
