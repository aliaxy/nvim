local system = require("utils.system")

-- stylua: ignore
return {
  -- Top-level quick pickers & explorer
  { "<leader><space>", function() Snacks.picker.smart() end, desc = "Smart find" },
  { "<leader>,", function() Snacks.picker.buffers() end, desc = "Buffers" },
  { "<leader>/", function() Snacks.picker.grep() end, desc = "Grep" },
  { "<leader>:", function() Snacks.picker.command_history() end, desc = "Command history" },
  { "<leader>e", function() Snacks.explorer() end, desc = "Toggle explorer" },
  { "<C-n>", function() Snacks.explorer() end, desc = "Toggle explorer" },
  { "<leader>n", function() Snacks.notifier.show_history() end, desc = "Notification history" },
  { "<leader>un", function() Snacks.notifier.hide() end, desc = "Dismiss notifications" },

  -- Buffers
  { "<leader>bd", function() Snacks.bufdelete() end, desc = "Delete buffer" },
  { "<leader>bD", function() Snacks.bufdelete({ force = true }) end, desc = "Force delete buffer" },
  { "<leader>bo", function() Snacks.bufdelete.other() end, desc = "Delete other buffers" },

  -- Find & files
  { "<leader>fb", function() Snacks.picker.buffers() end, desc = "Buffers" },
  { "<leader>fc", function() Snacks.picker.files({ cwd = system.config_dir }) end, desc = "Config files" },
  { "<leader>ff", function() Snacks.picker.files() end, desc = "Find files" },
  { "<leader>fg", function() Snacks.picker.git_files() end, desc = "Git files" },
  { "<leader>fp", function() Snacks.picker.projects() end, desc = "Projects" },
  { "<leader>fr", function() Snacks.picker.recent() end, desc = "Recent files" },

  -- Git (`<leader>gs` is reserved for gitsigns.stage_hunk)
  { "<leader>gg", function() Snacks.lazygit() end, desc = "Lazygit" },
  { "<leader>gB", function() Snacks.gitbrowse() end, mode = { "n", "v" }, desc = "Git browse" },
  { "<leader>gl", function() Snacks.picker.git_log() end, desc = "Git log" },
  { "<leader>gL", function() Snacks.picker.git_log_line() end, desc = "Git log line" },
  { "<leader>gS", function() Snacks.picker.git_status() end, desc = "Git status" },

  -- Search
  { '<leader>s"', function() Snacks.picker.registers() end, desc = "Registers" },
  { "<leader>s/", function() Snacks.picker.search_history() end, desc = "Search history" },
  { "<leader>sa", function() Snacks.picker.autocmds() end, desc = "Autocmds" },
  { "<leader>sb", function() Snacks.picker.lines() end, desc = "Buffer lines" },
  { "<leader>sB", function() Snacks.picker.grep_buffers() end, desc = "Grep open buffers" },
  { "<leader>sc", function() Snacks.picker.command_history() end, desc = "Command history" },
  { "<leader>sC", function() Snacks.picker.commands() end, desc = "Commands" },
  { "<leader>sd", function() Snacks.picker.diagnostics() end, desc = "Diagnostics" },
  { "<leader>sD", function() Snacks.picker.diagnostics_buffer() end, desc = "Buffer diagnostics" },
  { "<leader>sh", function() Snacks.picker.help() end, desc = "Help pages" },
  { "<leader>sH", function() Snacks.picker.highlights() end, desc = "Highlights" },
  { "<leader>si", function() Snacks.picker.icons() end, desc = "Icons" },
  { "<leader>sj", function() Snacks.picker.jumps() end, desc = "Jumps" },
  { "<leader>sk", function() Snacks.picker.keymaps() end, desc = "Keymaps" },
  { "<leader>sl", function() Snacks.picker.loclist() end, desc = "Location list" },
  { "<leader>sm", function() Snacks.picker.marks() end, desc = "Marks" },
  { "<leader>sM", function() Snacks.picker.man() end, desc = "Man pages" },
  { "<leader>sq", function() Snacks.picker.qflist() end, desc = "Quickfix list" },
  { "<leader>sR", function() Snacks.picker.resume() end, desc = "Resume picker" },
  { "<leader>su", function() Snacks.picker.undo() end, desc = "Undo history" },
  { "<leader>sw", function() Snacks.picker.grep_word() end, mode = { "n", "x" }, desc = "Grep word or selection" },

  -- Terminal
  { "<C-/>", function() Snacks.terminal() end, mode = { "n", "t" }, desc = "Toggle terminal" },
  { "<C-_>", function() Snacks.terminal() end, mode = { "n", "t" }, desc = "Toggle terminal" },

  -- LSP word references
  { "]]", function() Snacks.words.jump(vim.v.count1) end, mode = { "n", "t" }, desc = "Next reference" },
  { "[[", function() Snacks.words.jump(-vim.v.count1) end, mode = { "n", "t" }, desc = "Prev reference" },
}
