" Fugitive mappings using :Git commands (no legacy commands required).

nnoremap [fugitive]  <Nop>
nmap <space>g [fugitive]
nnoremap <silent> [fugitive]s :Git<CR><C-w>T
nnoremap <silent> [fugitive]a :Git add %<CR>
nnoremap <silent> [fugitive]c :Git commit -v<CR>
nnoremap <silent> [fugitive]b :Git blame<CR>
nnoremap <silent> [fugitive]d :Git diff<CR>
nnoremap <silent> [fugitive]m :Git merge<CR>
