" Automatically generate tags at the project root and keep them updated on save.
" Requires Exuberant Ctags or Universal Ctags (ctags).
let g:gutentags_ctags_executable = 'ctags'
" Keep the hidden tag file name used before moving from vim-tags.
let g:gutentags_ctags_tagfile = '.tags'
" Project root markers (default markers such as .git are appended automatically).
let g:gutentags_project_root = ['.tags', 'tags', 'Makefile', 'GNUmakefile', 'GNUMakefile']
