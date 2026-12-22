" asyncomplete.vim settings (Vim only).
" LSP の補完ソースは asyncomplete-lsp.vim が自動登録する。
let g:asyncomplete_auto_popup = 1
let g:asyncomplete_auto_completeopt = 1

" Tab / Shift-Tab で補完候補を選択し、候補がなければスニペットをジャンプする。
imap <expr> <Tab>
      \ pumvisible() ? "\<C-n>" :
      \ vsnip#jumpable(1) ? "\<Plug>(vsnip-jump-next)" : "\<Tab>"
imap <expr> <S-Tab>
      \ pumvisible() ? "\<C-p>" :
      \ vsnip#jumpable(-1) ? "\<Plug>(vsnip-jump-prev)" : "\<S-Tab>"
