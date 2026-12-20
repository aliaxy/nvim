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
    opts = function(_, opts)
      return vim.tbl_deep_extend("force", require("configs.ui.snacks"), opts or {})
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
  {
    "folke/edgy.nvim",
    event = "VeryLazy",
    keys = {
      {
        "<leader>ue",
        function()
          local edgy = require("edgy")
          local explorer = Snacks.picker.get({ source = "explorer" })[1]
          local edgy_wins = {}
          for _, w in ipairs(vim.api.nvim_tabpage_list_wins(0)) do
            local ew = edgy.get_win(w)
            if ew then
              table.insert(edgy_wins, {
                win = w,
                buf = vim.api.nvim_win_get_buf(w),
                ft = ew.view.ft,
                pos = ew.view.edgebar.pos,
              })
            end
          end

          if explorer or #edgy_wins > 0 then
            local saved = { explorer = explorer ~= nil, qf = false, terminals = {}, bufs = {} }
            if explorer then
              explorer:close()
            end
            for _, item in ipairs(edgy_wins) do
              if item.ft == "qf" then
                saved.qf = true
              elseif item.ft == "snacks_terminal" then
                for _, term in ipairs(Snacks.terminal.list()) do
                  if term.buf == item.buf then
                    table.insert(saved.terminals, item.buf)
                    term:hide()
                  end
                end
              else
                table.insert(saved.bufs, { buf = item.buf, pos = item.pos })
              end
            end
            edgy.close()
            vim.t.nvim_edgy_saved = saved
          elseif vim.t.nvim_edgy_saved then
            local saved = vim.t.nvim_edgy_saved
            vim.t.nvim_edgy_saved = nil
            local cur = vim.api.nvim_get_current_win()
            if saved.explorer then
              Snacks.explorer()
            end
            if vim.api.nvim_win_is_valid(cur) then
              vim.api.nvim_set_current_win(cur)
            end
            if saved.qf then
              vim.cmd("copen")
            end
            for _, item in ipairs(saved.bufs) do
              if vim.api.nvim_buf_is_valid(item.buf) then
                if vim.api.nvim_win_is_valid(cur) then
                  vim.api.nvim_set_current_win(cur)
                end
                local cmd = item.pos == "right" and "botright vsplit" or "botright split"
                vim.cmd(cmd)
                vim.api.nvim_win_set_buf(0, item.buf)
              end
            end
            -- Show terminals on the next tick after explorer/edgy settle so the
            -- PTY does not receive a transient 1-2 col SIGWINCH that wraps prompts.
            vim.schedule(function()
              if vim.api.nvim_win_is_valid(cur) then
                vim.api.nvim_set_current_win(cur)
              end
              for _, tbuf in ipairs(saved.terminals) do
                for _, term in ipairs(Snacks.terminal.list()) do
                  if term.buf == tbuf and vim.api.nvim_buf_is_valid(tbuf) then
                    term:show()
                    vim.cmd("stopinsert")
                  end
                end
              end
              if vim.api.nvim_win_is_valid(cur) then
                vim.api.nvim_set_current_win(cur)
              end
            end)
          else
            edgy.toggle()
          end
        end,
        desc = "Toggle all side/bottom panels",
      },
      {
        "<leader>uE",
        function()
          require("edgy").select()
        end,
        desc = "Select edgy window",
      },
    },
    opts = function()
      return require("configs.ui.edgy")
    end,
  },
  {
    "folke/noice.nvim",
    event = "VeryLazy",
    dependencies = { "MunifTanjim/nui.nvim" },
    -- stylua: ignore
    keys = {
      { "<S-Enter>", function() require("noice").redirect(vim.fn.getcmdline()) end, mode = "c", desc = "Redirect cmdline" },
      { "<leader>snl", function() require("noice").cmd("last") end, desc = "Noice last message" },
      { "<leader>snh", function() require("noice").cmd("history") end, desc = "Noice history" },
      { "<leader>sna", function() require("noice").cmd("all") end, desc = "Noice all" },
      { "<leader>snd", function() require("noice").cmd("dismiss") end, desc = "Dismiss all notifications" },
      { "<leader>snt", function() require("noice").cmd("pick") end, desc = "Noice picker" },
      -- Keep insert mode free so blink.pairs owns `<C-b>` wrap (signature/doc scrolling belongs to blink.cmp).
      { "<C-f>", function() if not require("noice.lsp").scroll(4) then return "<C-f>" end end, silent = true, expr = true, desc = "Scroll forward", mode = { "n", "s" } },
      { "<C-b>", function() if not require("noice.lsp").scroll(-4) then return "<C-b>" end end, silent = true, expr = true, desc = "Scroll backward", mode = { "n", "s" } },
    },
    opts = function()
      return require("configs.ui.noice")
    end,
    config = function(_, opts)
      if vim.bo.filetype == "lazy" then
        vim.cmd([[messages clear]])
      end
      require("noice").setup(opts)
      -- Reclaim the empty bottom command row now that noice renders a floating cmdline.
      vim.o.cmdheight = 0
    end,
  },
}
