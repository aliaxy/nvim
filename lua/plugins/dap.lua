local dap_icons = require("utils.icons").get("dap")

return {
  {
    "mfussenegger/nvim-dap",
    dependencies = {
      {
        "igorlfs/nvim-dap-view",
        ---@module "dap-view"
        ---@type dapview.Config
        opts = {
          winbar = {
            show = true,
            sections = { "watches", "scopes", "exceptions", "breakpoints", "threads", "repl" },
            default_section = "breakpoints",
            show_keymap_hints = true,
            controls = {
              enabled = true,
              position = "right",
            },
          },
          windows = {
            size = 0.28,
            position = "below",
          },
          icons = {
            breakpoint = dap_icons.Breakpoint,
            pause = dap_icons.Pause,
            play = dap_icons.Play,
            run_last = dap_icons.RunLast,
            step_back = dap_icons.StepBack,
            step_into = dap_icons.StepInto,
            step_out = dap_icons.StepOut,
            step_over = dap_icons.StepOver,
            terminate = dap_icons.Terminate,
          },
          auto_toggle = true,
        },
      },
      {
        "theHamsta/nvim-dap-virtual-text",
        opts = {
          commented = true,
        },
      },
    },
    cmd = {
      "DapViewOpen",
      "DapViewClose",
      "DapViewToggle",
      "DapViewWatch",
      "DapViewHover",
      "DapViewShow",
    },
    -- stylua: ignore
    keys = {
      { "<leader>db", function() require("dap").toggle_breakpoint() end, desc = "Toggle breakpoint" },
      { "<leader>dB", function() require("dap").set_breakpoint(vim.fn.input("Breakpoint condition: ")) end, desc = "Conditional breakpoint" },
      { "<leader>dp", function() require("dap").set_breakpoint(nil, nil, vim.fn.input("Log point message: ")) end, desc = "Log point" },
      { "<leader>dx", function() require("dap").clear_breakpoints() end, desc = "Clear breakpoints" },
      { "<leader>dc", function() require("dap").continue() end, desc = "Continue / start debug" },
      { "<leader>dC", function() require("dap").run_to_cursor() end, desc = "Run to cursor" },
      { "<leader>di", function() require("dap").step_into() end, desc = "Step into" },
      { "<leader>do", function() require("dap").step_out() end, desc = "Step out" },
      { "<leader>dO", function() require("dap").step_over() end, desc = "Step over" },
      { "<leader>dj", function() require("dap").down() end, desc = "Down stack frame" },
      { "<leader>dk", function() require("dap").up() end, desc = "Up stack frame" },
      { "<leader>dl", function() require("dap").run_last() end, desc = "Run last" },
      { "<leader>dP", function() require("dap").pause() end, desc = "Pause" },
      { "<leader>dt", function() require("dap").terminate() end, desc = "Terminate" },
      { "<leader>du", "<cmd>DapViewToggle<cr>", desc = "Toggle DAP view" },
      { "<leader>dw", "<cmd>DapViewWatch<cr>", mode = { "n", "x" }, desc = "Watch expression" },
      { "<leader>de", "<cmd>DapViewHover<cr>", mode = { "n", "x" }, desc = "Evaluate / hover" },
    },
    config = function()
      vim.api.nvim_set_hl(0, "DapStoppedLine", { default = true, link = "Visual" })

      local signs = {
        DapBreakpoint = { text = dap_icons.Breakpoint, texthl = "DapBreakpoint" },
        DapBreakpointCondition = { text = dap_icons.BreakpointCondition, texthl = "DapBreakpointCondition" },
        DapBreakpointRejected = { text = dap_icons.BreakpointRejected, texthl = "DapBreakpointRejected" },
        DapLogPoint = { text = dap_icons.LogPoint, texthl = "DapLogPoint" },
        DapStopped = { text = dap_icons.Stopped, texthl = "DapStopped", linehl = "DapStoppedLine" },
      }
      for name, sign in pairs(signs) do
        vim.fn.sign_define(name, sign)
      end
    end,
  },
}
