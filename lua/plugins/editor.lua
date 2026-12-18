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
        disabled_filetypes = { "snacks_picker_input", "snacks_dashboard", "oil" },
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
}
