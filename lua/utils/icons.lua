local M = {}

-- Semantic UI icons shared across statusline, git, diagnostics, DAP, and test
-- plugins. File, directory, OS, and LSP kind icons are owned by `mini.icons`.
local data = {
  documents = {
    Default = "",
    File = "",
    Files = "",
    FileFind = "󰈞",
    FileTree = "󰙅",
    Import = "",
    Symlink = "",
    Word = "",
  },
  git = {
    Add = "",
    Branch = "",
    Conflict = "",
    Diff = "",
    Git = "󰊢",
    Ignore = "",
    Mod = "M",
    Mod_alt = "",
    Remove = "",
    Rename = "",
    Repo = "",
    Staged = "",
    Unmerged = "󰘬",
    Unstaged = "",
    Untracked = "󰞋",
  },
  ui = {
    Accepted = "",
    ArrowClosed = "",
    ArrowOpen = "",
    BigCircle = "",
    BigUnfilledCircle = "",
    Bookmark = "󰃃",
    Buffer = "󰓩",
    Bug = "",
    Calendar = "",
    Character = "",
    Check = "󰄳",
    ChevronRight = "",
    Circle = "",
    Close = "󰅖",
    Close_alt = "",
    CloudDownload = "",
    CodeAction = "󰌵",
    Comment = "󰅺",
    Dashboard = "",
    DoubleSeparator = "󰄾",
    Emoji = "󰱫",
    EmptyFolder = "",
    EmptyFolderOpen = "",
    File = "󰈤",
    Fire = "",
    Folder = "",
    FolderOpen = "",
    FolderWithHeart = "󱃪",
    Gear = "",
    History = "󰄉",
    Incoming = "󰏷",
    Indicator = "",
    Keyboard = "",
    Left = "",
    List = "",
    Lock = "󰍁",
    Modified = "✥",
    Modified_alt = "",
    NewFile = "",
    Newspaper = "",
    Note = "󰍨",
    Outgoing = "󰏻",
    Package = "",
    Pencil = "󰏫",
    Perf = "󰅒",
    Play = "",
    Project = "",
    Right = "",
    RootFolderOpened = "",
    Search = "󰍉",
    Separator = "",
    SignIn = "",
    SignOut = "",
    Sort = "",
    Spell = "󰓆",
    Square = "",
    Symlink = "",
    SymlinkFolder = "",
    Tab = "",
    Table = "",
    Telescope = "",
    Window = "",
  },
  diagnostics = {
    Error = "",
    Warning = "",
    Information = "",
    Question = "",
    Hint = "󰌵",
    Error_alt = "󰅚",
    Warning_alt = "󰀪",
    Information_alt = "",
    Question_alt = "",
    Hint_alt = "󰌶",
  },
  misc = {
    Add = "+",
    Added = "",
    Code = "",
    Compass = "󰀹",
    Gavel = "",
    Ghost = "󰊠",
    Glass = "󰂖",
    Lego = "",
    LspAvailable = "󱜙",
    ManUp = "",
    Neovim = "",
    NoActiveLsp = "󱚧",
    PyEnv = "󰢩",
    Squirrel = "",
    Tag = "",
    Tree = "",
    Vbar = "│",
    Vim = "",
    Watch = "",
  },
  dap = {
    Breakpoint = "󰝥",
    BreakpointCondition = "󰟃",
    BreakpointRejected = "",
    LogPoint = "",
    Pause = "",
    Play = "",
    RunLast = "↻",
    StepBack = "",
    StepInto = "󰆹",
    StepOut = "󰆸",
    StepOver = "󰆷",
    Stopped = "",
    Terminate = "󰝤",
  },
  test = {
    Failed = "✖",
    Passed = "✔",
    Running = "⟳",
    Skipped = "○",
    Unknown = "?",
  },
  aichat = {
    Chat = "󱜸",
    Copilot = "",
    Me = "",
  },
}

---@alias IconCategory "documents"|"git"|"ui"|"diagnostics"|"misc"|"dap"|"test"|"aichat"

--- Return an icon table for `category`, optionally appending a trailing space.
---@param category IconCategory
---@param add_space? boolean
---@return table<string, string>
function M.get(category, add_space)
  local group = data[category] or {}
  if not add_space then
    return group
  end

  return setmetatable({}, {
    __index = function(_, key)
      local icon = group[key]
      return icon and (icon .. " ") or ""
    end,
  })
end

return M
