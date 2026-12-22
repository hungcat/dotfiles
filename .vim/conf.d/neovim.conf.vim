" about terminal
if !g:myconf.isWin
  tnoremap <ESC> <C-\><C-n>
  autocmd BufWinEnter,WinEnter term://* startinsert
  autocmd BufLeave term://* stopinsert
endif

" terminal true color
set termguicolors

" CUI (Neovim の clipboard は unnamed / unnamedplus のみ)
"set clipboard+=unnamedplus

" ssh接続中はマウス無効化
if !g:myconf.isWin && (!exists('$DISPLAY') || $TERM=~'^\(xterm\|vt\)')
  set mouse=""
endif

if g:myconf.isWin
  " using miniconda3 (set only when the interpreter exists)
  let s:python3_host = 'C:/tools/miniconda3/envs/neovim3/python.exe'
  if executable(s:python3_host)
    let g:python3_host_prog = s:python3_host
  endif
endif
