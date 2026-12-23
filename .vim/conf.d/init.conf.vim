" init.conf.vim
" Shared configuration values used across conf.d scripts.

let g:myconf = {}

let g:myconf.cache = substitute(fnamemodify(
      \ empty($XDG_CACHE_HOME) ? '~/.cache' : $XDG_CACHE_HOME
      \ , ':p'), '\(/\|\\\)$', '', '')

let g:myconf.isWin = has('win32') || has('win64')

" Windows の設定
if g:myconf.isWin
  " set shell=C:\WINDOWS\system32\cmd.exe
endif

" Make the shared .vim runtime files (filetype.vim, ftplugin/, after/)
" available to both Vim and Neovim on all platforms. Unix Vim already includes
" ~/.vim and ~/.vim/after, but Unix Neovim and Windows installations may not,
" so add them when missing instead of duplicating runtimepath entries.
let s:vim_dir = substitute(fnamemodify(expand('~/.vim'), ':p'), '\\', '/', 'g')
let s:vim_dir = substitute(s:vim_dir, '/\+$', '', '')
if !isdirectory(s:vim_dir)
  let s:vim_dir = substitute(fnamemodify(expand('<sfile>'), ':p:h:h'), '\\', '/', 'g')
endif
let s:rtp = split(&runtimepath, ',')
if index(s:rtp, s:vim_dir) < 0
  call insert(s:rtp, s:vim_dir)
endif
if index(s:rtp, s:vim_dir . '/after') < 0
  call add(s:rtp, s:vim_dir . '/after')
endif
let &runtimepath = join(s:rtp, ',')

" Use English interface.
language message C

" Disable gzip/tar/zip built-ins if needed.
"let g:loaded_gzip              = 1
"let g:loaded_tar               = 1
"let g:loaded_tarPlugin         = 1
"let g:loaded_zip               = 1
"let g:loaded_zipPlugin         = 1

" Disable built-in plugins that are not used in this configuration.
let g:loaded_rrhelper          = 1
let g:loaded_2html_plugin      = 1
let g:loaded_vimball           = 1
let g:loaded_vimballPlugin     = 1
let g:loaded_getscript         = 1
let g:loaded_getscriptPlugin   = 1
let g:loaded_netrw             = 1
let g:loaded_netrwPlugin       = 1
let g:loaded_netrwSettings     = 1
let g:loaded_netrwFileHandlers = 1
