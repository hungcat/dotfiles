" Neovim entry point.
" Load the shared Vim configuration from the repository (or from ~/.vim
" when this directory is linked into ~/.config/nvim or %LOCALAPPDATA%\nvim).
let s:vimrc = simplify(fnamemodify(expand('<sfile>'), ':p:h') . '/../../.vim/vimrc')
if !filereadable(s:vimrc)
  let s:vimrc = expand('~/.vim/vimrc')
endif
execute 'source' fnameescape(s:vimrc)
