
" Custom commands.
" Rsp/Ev/Rv open files or reload $MYVIMRC; E/W/WQ use suda.vim (Unix only).

" my commands
" ----------------------

command! -complete=file -nargs=1 Rsp rightbelow vsplit <args>
if exists('$MYVIMRC') && $MYVIMRC != ""
  command! Ev Rsp $MYVIMRC
  command! Rv source $MYVIMRC
endif

if has('unix')
  function! s:SudaWriteAndQuit() abort
    SudaWrite
    quit
  endfunction

  command! E SudaRead
  command! W SudaWrite
  command! WQ call <SID>SudaWriteAndQuit()
endif
