local settings = require("core.settings")
local system = require("utils.system")

local M = {}

local attached = false

--- Build default client capabilities, extending with `blink.cmp` when available.
---@return lsp.ClientCapabilities
function M.capabilities()
  local capabilities = vim.lsp.protocol.make_client_capabilities()
  capabilities.textDocument = capabilities.textDocument or {}
  capabilities.textDocument.foldingRange = {
    dynamicRegistration = false,
    lineFoldingOnly = true,
  }

  local ok, blink = pcall(require, "blink.cmp")
  if ok and type(blink.get_lsp_capabilities) == "function" then
    capabilities = blink.get_lsp_capabilities(capabilities)
  end

  return capabilities
end

-- `nvim-lspconfig` servers whose `cmd` is a Lua function (checking local
-- `node_modules/.bin` before global `$PATH`). Map them to their executable
-- name so graceful degradation skips missing binaries instead of spawning.
local function_cmd_bins = {
  biome = "biome",
  cssls = "vscode-css-language-server",
  html = "vscode-html-language-server",
  jsonls = "vscode-json-language-server",
  tailwindcss = "tailwindcss-language-server",
  yamlls = "yaml-language-server",
}

---@param bin string
---@return boolean
local function has_global_or_node_bin(bin)
  if system.executable(bin) then
    return true
  end
  local cwd = vim.uv.cwd()
  if not cwd then
    return false
  end
  local found = vim.fs.find("node_modules/.bin/" .. bin, {
    path = cwd,
    upward = true,
    type = "file",
  })[1]
  return found ~= nil and vim.fn.executable(found) == 1
end

--- Check whether an LSP server's executable is available on `$PATH` (or local `node_modules/.bin`).
---@param name string
---@param cfg? table
---@return boolean
function M.has_server_cmd(name, cfg)
  local cmd = type(cfg) == "table" and cfg.cmd or nil
  if cmd == nil then
    local resolved = vim.lsp.config[name]
    cmd = resolved and resolved.cmd or nil
  end
  if type(cmd) == "function" then
    local bin = function_cmd_bins[name]
    return bin == nil or has_global_or_node_bin(bin)
  end
  if type(cmd) == "table" and type(cmd[1]) == "string" then
    return system.executable(cmd[1])
  end
  return false
end

--- Register an `LspAttach` callback receiving `(client, bufnr)`.
---@param callback fun(client: vim.lsp.Client, bufnr: integer)
---@param desc? string
function M.on_attach(callback, desc)
  vim.api.nvim_create_autocmd("LspAttach", {
    callback = function(event)
      local client_id = event.data and event.data.client_id
      local client = client_id and vim.lsp.get_client_by_id(client_id)
      if client then
        callback(client, event.buf)
      end
    end,
    desc = desc,
  })
end

--- Wire shared `LspAttach` behavior (keymaps, inlay hints, and LSP folding).
function M.setup_attach()
  if attached then
    return
  end
  attached = true

  local attach_keymaps = require("keymaps.lsp.attach")

  vim.api.nvim_create_autocmd("LspAttach", {
    group = vim.api.nvim_create_augroup("nvim_lsp_attach", { clear = true }),
    callback = function(event)
      local client_id = event.data and event.data.client_id
      local client = client_id and vim.lsp.get_client_by_id(client_id)
      if not client then
        return
      end

      local buf = event.buf
      attach_keymaps.attach(client, buf)

      if client:supports_method("textDocument/inlayHint") then
        pcall(vim.lsp.inlay_hint.enable, settings.lsp_inlay_hints, { bufnr = buf })
      end

      if client:supports_method("textDocument/foldingRange") then
        local win = vim.fn.bufwinid(buf)
        if win ~= -1 then
          vim.wo[win][0].foldmethod = "expr"
          vim.wo[win][0].foldexpr = "v:lua.vim.lsp.foldexpr()"
        end
      end
    end,
    desc = "Attach LSP keymaps, inlay hints, and folding",
  })
end

--- Configure global LSP defaults and enable declared servers whose binaries exist.
---@param servers? table<string, boolean|table>
function M.setup_servers(servers)
  vim.lsp.config("*", {
    capabilities = M.capabilities(),
    root_markers = { ".git" },
  })

  M.setup_attach()

  if type(servers) ~= "table" then
    return
  end

  for name, raw in pairs(servers) do
    if raw ~= false then
      local cfg = type(raw) == "table" and vim.deepcopy(raw) or {}
      local enabled = cfg.enabled ~= false
      cfg.enabled = nil

      if enabled then
        if next(cfg) ~= nil then
          vim.lsp.config(name, cfg)
        end
        if M.has_server_cmd(name, cfg) then
          vim.lsp.enable(name)
        end
      end
    end
  end
end

return M
