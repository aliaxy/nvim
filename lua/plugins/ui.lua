return {
  {
    "catppuccin/nvim",
    name = "catppuccin",
    lazy = false,
    priority = 1000,
    opts = function()
      return require("configs.ui.catppuccin")
    end,
    config = function(_, opts)
      require("catppuccin").setup(opts)
      vim.cmd.colorscheme(require("core.settings").colorscheme)
    end,
  },
  {
    "nvim-mini/mini.icons",
    lazy = true,
    opts = {
      file = {
        [".keep"] = { glyph = "󰊢", hl = "MiniIconsGrey" },
        [".gitkeep"] = { glyph = "󰊢", hl = "MiniIconsGrey" },
        ["devcontainer.json"] = { glyph = "", hl = "MiniIconsAzure" },
      },
      filetype = {
        dotenv = { glyph = "", hl = "MiniIconsYellow" },
      },
    },
    init = function()
      -- Load `mini.icons` lazily only when a plugin requests `nvim-web-devicons`.
      package.preload["nvim-web-devicons"] = function()
        require("mini.icons").mock_nvim_web_devicons()
        return package.loaded["nvim-web-devicons"]
      end
    end,
  },
  {
    "folke/which-key.nvim",
    event = "VeryLazy",
    opts_extend = { "spec" },
    keys = {
      {
        "<leader>?",
        function()
          require("which-key").show({ global = false })
        end,
        desc = "Buffer local keymaps",
      },
    },
    opts = function()
      return require("configs.ui.which-key")
    end,
  },
  {
    "folke/snacks.nvim",
    priority = 1000,
    lazy = false,
    keys = require("keymaps.ui.snacks"),
    opts = function()
      return require("configs.ui.snacks")
    end,
    init = function()
      vim.api.nvim_create_autocmd("User", {
        pattern = "VeryLazy",
        callback = function()
          Snacks.toggle.option("spell", { name = "Spelling" }):map("<leader>us")
          Snacks.toggle.option("wrap", { name = "Wrap" }):map("<leader>uw")
          Snacks.toggle.option("relativenumber", { name = "Relative number" }):map("<leader>uL")
          Snacks.toggle.line_number():map("<leader>ul")
          Snacks.toggle.diagnostics():map("<leader>ud")
          Snacks.toggle
            .option("conceallevel", { off = 0, on = vim.o.conceallevel > 0 and vim.o.conceallevel or 2 })
            :map("<leader>uc")
          Snacks.toggle.treesitter():map("<leader>uT")
          Snacks.toggle.inlay_hints():map("<leader>uh")
          Snacks.toggle.indent():map("<leader>ug")
          Snacks.toggle.dim():map("<leader>uD")
          Snacks.toggle.zen():map("<leader>uz")
        end,
      })
    end,
  },
  {
    "stevearc/oil.nvim",
    dependencies = { "nvim-mini/mini.icons" },
    cmd = "Oil",
    keys = {
      {
        "-",
        function()
          if vim.fn.win_gettype() ~= "" then
            return
          end
          local bt, ft = vim.bo.buftype, vim.bo.filetype
          if bt ~= "" and ft ~= "snacks_dashboard" and ft ~= "oil" then
            return
          end
          require("oil").open()
        end,
        desc = "Open parent directory (oil)",
      },
      {
        "<leader>fo",
        function()
          if vim.fn.win_gettype() ~= "" then
            return
          end
          require("oil").open_float()
        end,
        desc = "Open directory float (oil)",
      },
    },
    init = function()
      if vim.fn.argc(-1) == 1 then
        local arg = vim.fn.argv(0) --[[@as string]]
        local stat = arg ~= "" and vim.uv.fs_stat(arg)
        if stat and stat.type == "directory" then
          require("lazy").load({ plugins = { "oil.nvim" } })
        end
      end
    end,
    opts = function()
      return require("configs.ui.oil")
    end,
  },
  {
    "akinsho/bufferline.nvim",
    event = { "BufReadPre", "BufNewFile", "BufAdd" },
    dependencies = { "nvim-mini/mini.icons" },
    keys = {
      { "<leader>bb", "<cmd>BufferLinePick<cr>", desc = "Pick buffer" },
      { "<leader>bP", "<cmd>BufferLineTogglePin<cr>", desc = "Toggle pin" },
      { "<leader>bX", "<cmd>BufferLineGroupClose ungrouped<cr>", desc = "Delete non-pinned buffers" },
      {
        "<leader>br",
        function()
          local state = require("bufferline.state")
          local groups = require("bufferline.groups")
          local idx = require("bufferline.commands").get_current_element_index(state)
          if not idx then
            return
          end
          local to_close = {}
          for i = idx + 1, #state.components do
            local item = state.components[i]
            if item and not groups._is_pinned(item) then
              table.insert(to_close, item.id)
            end
          end
          for _, id in ipairs(to_close) do
            Snacks.bufdelete({ buf = id })
          end
        end,
        desc = "Delete unpinned buffers to the right",
      },
      {
        "<leader>bl",
        function()
          local state = require("bufferline.state")
          local groups = require("bufferline.groups")
          local idx = require("bufferline.commands").get_current_element_index(state)
          if not idx then
            return
          end
          local to_close = {}
          for i = 1, idx - 1 do
            local item = state.components[i]
            if item and not groups._is_pinned(item) then
              table.insert(to_close, item.id)
            end
          end
          for _, id in ipairs(to_close) do
            Snacks.bufdelete({ buf = id })
          end
        end,
        desc = "Delete unpinned buffers to the left",
      },
      { "[b", "<cmd>BufferLineCyclePrev<cr>", desc = "Prev buffer" },
      { "]b", "<cmd>BufferLineCycleNext<cr>", desc = "Next buffer" },
      { "[B", "<cmd>BufferLineMovePrev<cr>", desc = "Move buffer prev" },
      { "]B", "<cmd>BufferLineMoveNext<cr>", desc = "Move buffer next" },
    },
    opts = function()
      return require("configs.ui.bufferline")
    end,
  },
  {
    "Bekaboo/dropbar.nvim",
    event = { "BufReadPost", "BufNewFile" },
    dependencies = { "nvim-mini/mini.icons" },
    keys = {
      {
        "<leader>cb",
        function()
          require("dropbar.api").pick()
        end,
        desc = "Pick breadcrumb",
      },
      {
        "[;",
        function()
          require("dropbar.api").goto_context_start()
        end,
        desc = "Goto context start",
      },
      {
        "];",
        function()
          require("dropbar.api").select_next_context()
        end,
        desc = "Select next context",
      },
    },
    opts = function()
      return require("configs.ui.dropbar")()
    end,
  },
  {
    "nvim-lualine/lualine.nvim",
    event = "VeryLazy",
    dependencies = { "nvim-mini/mini.icons" },
    opts = function()
      return require("configs.ui.lualine")
    end,
  },
}
