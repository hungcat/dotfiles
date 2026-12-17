
" set vimfiler as default explorer
let g:vimfiler_as_default_explorer = 1

" sorts directories as top
let g:vimfiler_directory_display_top = 1
" set default mode as safe mode
let g:vimfiler_safe_mode_by_default = 1
" follow current directory 
let g:vimfiler_enable_auto_cd = 1


" Use trashbox.
" Windows only and require latest vimproc.
if g:myconf.isWin && !has('nvim')
  let g:unite_kind_file_use_trashbox = 1
endif


let g:vimfiler_tree_leaf_icon = " "
let g:vimfiler_tree_opened_icon = ' '
let g:vimfiler_tree_closed_icon = ' '
let g:vimfiler_file_icon = '- '
let g:vimfiler_marked_file_icon = '✓ '
let g:vimfiler_readonly_file_icon = '✗ '
let g:vimfiler_ignore_pattern = '^\%(\.git\|\.DS_Store\)$'


" my explorer
"command! VimFilerMyExplorer VimFiler -buffer-name=explorer -split -simple -winwidth=28 -no-quit
"command! VimFilerMyExplorer VimFiler -buffer-name=explorer -split -explorer -winwidth=28 -no-quit
"command! VimFilerMyExplorer VimFiler -buffer-name=explorer -split -explorer -winwidth=28 -no-quit -status
"command! VimFilerMyExplorer VimFilerExplorer -buffer-name=explorer -split -winwidth=30 -no-quit -status
command! VimFilerMyExplorer VimFilerExplorer -buffer-name=explorer -split -winwidth=30 -no-quit -status -find

augroup vimfiler
    autocmd!

    " Don't let <CR> enter the directory but let it open the directory
    "autocmd FileType vimfiler nmap <buffer> <CR> <Plug>(vimfiler_expand_or_edit)

    " Automatically open vimfiler on start
    "autocmd VimEnter * VimFilerExplorer

    " If no files are specified, open vimfiler
    "autocmd VimEnter * if !argc() | VimFiler | endif

    " press sf to return before buffer
    "autocmd FileType vimfiler nmap <silent><buffer>sf <C-w><C-p>
    
    " press sf to close explorer
    autocmd FileType vimfiler nmap <silent><buffer>sf <Plug>(vimfiler_close)

augroup END

" key mapping
nnoremap <silent>sf :VimFilerMyExplorer<CR>

