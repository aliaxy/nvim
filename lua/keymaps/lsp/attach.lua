local buf_map = require("utils.keymap").buf_set

local M = {}

---@param client vim.lsp.Client
---@param bufnr integer
function M.attach(client, bufnr)
  -- Navigation (Snacks picker gives consistent multi-target list + preview)
  if client:supports_method("textDocument/definition") then
    buf_map(bufnr, "n", "gd", function()
      Snacks.picker.lsp_definitions()
    end, "Goto definition")
  end

  if client:supports_method("textDocument/declaration") then
    buf_map(bufnr, "n", "gD", function()
      Snacks.picker.lsp_declarations()
    end, "Goto declaration")
  end

  if client:supports_method("textDocument/references") then
    buf_map(bufnr, "n", "gr", function()
      Snacks.picker.lsp_references()
    end, "References", { nowait = true })
  end

  if client:supports_method("textDocument/implementation") then
    buf_map(bufnr, "n", "gI", function()
      Snacks.picker.lsp_implementations()
    end, "Goto implementation")
  end

  if client:supports_method("textDocument/typeDefinition") then
    buf_map(bufnr, "n", "gy", function()
      Snacks.picker.lsp_type_definitions()
    end, "Goto type definition")
  end

  -- Documentation & signature help
  if client:supports_method("textDocument/hover") then
    buf_map(bufnr, "n", "K", vim.lsp.buf.hover, "Hover documentation")
  end

  if client:supports_method("textDocument/signatureHelp") then
    -- Insert-mode `<C-k>` is owned by `blink.cmp` (`signature.enabled = true`).
    buf_map(bufnr, "n", "gK", vim.lsp.buf.signature_help, "Signature help")
  end

  -- Code actions, rename, codelens
  if client:supports_method("textDocument/codeAction") then
    buf_map(bufnr, { "n", "x" }, "<leader>ca", function()
      local ok, tca = pcall(require, "tiny-code-action")
      if ok then
        tca.code_action({})
      else
        vim.lsp.buf.code_action()
      end
    end, "Code action")
  end

  if client:supports_method("textDocument/rename") then
    buf_map(bufnr, "n", "<leader>cr", vim.lsp.buf.rename, "Rename symbol")
  end

  buf_map(bufnr, "n", "<leader>cR", function()
    Snacks.rename.rename_file()
  end, "Rename file")

  if client:supports_method("textDocument/codeLens") then
    buf_map(bufnr, { "n", "x" }, "<leader>cc", vim.lsp.codelens.run, "Run codelens")
    buf_map(bufnr, "n", "<leader>cC", function()
      vim.lsp.codelens.enable(not vim.lsp.codelens.is_enabled({ bufnr = bufnr }), { bufnr = bufnr })
    end, "Toggle codelens")
  end

  -- Symbols
  if client:supports_method("textDocument/documentSymbol") then
    buf_map(bufnr, "n", "<leader>ss", function()
      Snacks.picker.lsp_symbols()
    end, "LSP symbols")
  end

  if client:supports_method("workspace/symbol") then
    buf_map(bufnr, "n", "<leader>sS", function()
      Snacks.picker.lsp_workspace_symbols()
    end, "LSP workspace symbols")
  end
end

return M
