" スニペット (vim-vsnip) 共通設定
" <C-k> でスニペットを展開し、プレースホルダを順にジャンプする。
imap <expr> <C-k> vsnip#available(1) ? '<Plug>(vsnip-expand-or-jump)' : '<C-k>'
smap <expr> <C-k> vsnip#available(1) ? '<Plug>(vsnip-expand-or-jump)' : '<C-k>'
