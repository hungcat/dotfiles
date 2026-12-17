
" my commands
" ----------------------

command! -complete=file -nargs=1 Rsp rightbelow vsplit <args>
if exists('$MYVIMRC') && $MYVIMRC != ""
  command! Ev Rsp $MYVIMRC
  command! Rv source $MYVIMRC
endif

command! E e sudo:%
command! W w sudo:%
command! WQ wq sudo:%
