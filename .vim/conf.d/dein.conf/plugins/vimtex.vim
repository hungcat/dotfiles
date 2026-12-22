" VimTeX settings for Japanese documents (uplatex + dvipdfmx).
" latexmk reads compiler commands from ~/.latexmkrc (linked from .latexmkrc).
" Disable the compiler when latexmk is unavailable: VimTeX otherwise emits a
" warning on every TeX buffer, and its stacktrace helper currently triggers
" E128 on Vim/Neovim when the warning is logged.
let g:vimtex_compiler_enabled = executable('latexmk') ? 1 : 0
let g:vimtex_compiler_method = 'latexmk'
let g:vimtex_compiler_latexmk_engines = {
      \ '_'        : '-pdfdvi',
      \ 'pdfdvi'   : '-pdfdvi',
      \ 'pdflatex' : '-pdf',
      \ 'luatex'   : '-lualatex',
      \ 'lualatex' : '-lualatex',
      \ 'xelatex'  : '-xelatex',
      \}
let g:vimtex_compiler_latexmk = {
      \ 'continuous' : 1,
      \}
" The viewer defaults to SumatraPDF on Windows when it is in PATH.
" On other platforms VimTeX uses the general viewer.
