" Neovim LSP settings (nvim-lspconfig).
if !has('nvim')
  finish
endif

lua << EOF
local capabilities = require('cmp_nvim_lsp').default_capabilities()

local servers = {
  { 'clangd', 'clangd' },
  { 'gopls', 'gopls' },
  { 'ts_ls', 'typescript-language-server' },
  { 'pyright', 'pyright-langserver' },
  { 'rust_analyzer', 'rust-analyzer' },
  { 'jdtls', 'jdtls' },
  { 'csharp_ls', 'csharp-ls' },
}

-- Neovim 0.11.3+ provides vim.lsp.config/vim.lsp.enable. The legacy
-- require('lspconfig') API is deprecated and unnecessary for our minimum
-- supported Neovim version.
for _, server in ipairs(servers) do
  if vim.fn.executable(server[2]) == 1 then
    vim.lsp.config(server[1], { capabilities = capabilities })
    vim.lsp.enable(server[1])
  end
end
EOF
