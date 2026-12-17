if vim.env.NVIM_ANDROID == "true" then
  return {}
end

return {
  "Decodetalkers/csharpls-extended-lsp.nvim",
  config = function()
    -- vim.lsp.enable() replaces the deprecated require("lspconfig").csharp_ls.setup()
    vim.lsp.enable("csharp_ls", { cmd = { "csharp-ls-0.16.0-patched" } })
    require("csharpls_extended").buf_read_cmd_bind()
  end,
}
