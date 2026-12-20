" Neovide settings

" Font
" PlemolJP Console NF is the primary font; fall back to Noto Sans JP and Consolas
" when a glyph is missing.
set guifont=PlemolJP\ Console\ NF,Noto\ Sans\ JP,Consolas:h11

" Mouse and clipboard
set mouse=a
set clipboard&
set clipboard^=unnamedplus

" Window
let g:neovide_remember_window_size = v:true
let g:neovide_hide_mouse_when_typing = v:true
