local function get_mini_icon(ctx)
  local mini_icons = require("mini.icons")
  if ctx.source_name == "Path" and ctx.item.data and ctx.item.data.type then
    local unknown = vim.tbl_contains({ "link", "socket", "fifo", "char", "block", "unknown" }, ctx.item.data.type)
    local icon, hl = mini_icons.get(unknown and "os" or ctx.item.data.type, unknown and "" or ctx.label)
    if icon then
      return icon, hl
    end
  end

  local icon, hl, is_default = mini_icons.get("lsp", ctx.kind)
  if is_default and ctx.kind_icon and ctx.kind_icon ~= "" then
    return ctx.kind_icon, ctx.kind_hl
  end
  return icon, hl
end

return {
  {
    "saghen/blink.cmp",
    version = "1.*",
    dependencies = {
      "rafamadriz/friendly-snippets",
    },
    event = { "InsertEnter", "CmdlineEnter" },
    opts_extend = { "sources.default" },
    ---@module "blink.cmp"
    ---@type blink.cmp.Config
    opts = {
      keymap = {
        preset = "enter",
        -- `<C-Space>` switches input methods on macOS; mirror trigger on `<C-l>`.
        ["<C-l>"] = { "show", "show_documentation", "hide_documentation" },
        ["<C-y>"] = { "select_and_accept", "fallback" },
        ["<Tab>"] = {
          "select_next",
          "snippet_forward",
          function()
            if package.loaded["sidekick"] then
              return require("sidekick").nes_jump_or_apply()
            end
          end,
          "fallback",
        },
        ["<S-Tab>"] = { "select_prev", "snippet_backward", "fallback" },
      },
      appearance = {
        nerd_font_variant = "mono",
      },
      completion = {
        accept = {
          auto_brackets = { enabled = true },
        },
        list = {
          selection = {
            preselect = true,
            auto_insert = false,
          },
        },
        menu = {
          border = "rounded",
          draw = {
            treesitter = { "lsp" },
            columns = { { "kind_icon" }, { "label", "label_description", gap = 1 }, { "kind" } },
            components = {
              kind_icon = {
                text = function(ctx)
                  local icon = get_mini_icon(ctx)
                  return (icon or ctx.kind_icon) .. ctx.icon_gap
                end,
                highlight = function(ctx)
                  local _, hl = get_mini_icon(ctx)
                  return { { group = hl or ctx.kind_hl, priority = 20000 } }
                end,
              },
              kind = {
                highlight = function(ctx)
                  local _, hl = get_mini_icon(ctx)
                  return hl or ctx.kind_hl
                end,
              },
            },
          },
        },
        documentation = {
          auto_show = true,
          auto_show_delay_ms = 200,
          window = {
            border = "rounded",
          },
        },
        -- Keep insert ghost text free for Copilot / Sidekick NES in Phase 3.
        ghost_text = {
          enabled = false,
        },
      },
      signature = {
        enabled = true,
        trigger = {
          show_on_accept = true,
        },
        window = {
          border = "rounded",
          show_documentation = false,
        },
      },
      cmdline = {
        enabled = true,
        keymap = {
          preset = "cmdline",
        },
        completion = {
          list = {
            selection = {
              preselect = false,
              auto_insert = true,
            },
          },
          menu = {
            auto_show = function()
              return vim.fn.getcmdtype() == ":"
            end,
          },
          ghost_text = {
            enabled = true,
          },
        },
      },
      snippets = {
        preset = "default",
      },
      sources = {
        default = { "lsp", "path", "snippets", "buffer" },
      },
      fuzzy = {
        implementation = "prefer_rust_with_warning",
      },
    },
  },
}
