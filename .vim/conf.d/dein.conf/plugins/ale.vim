" ALE settings (migrated from the previous syntax checker).
" Linters: C/C++ use the compiler, Go uses govet (+ golangci-lint if installed),
" Python uses flake8 if installed.
let g:ale_linters = {
      \ 'c': ['cc'],
      \ 'cpp': ['cc'],
      \ 'go': ['govet', 'golangci-lint'],
      \ 'python': ['flake8'],
      \ }
let g:ale_c_cc_executable = 'gcc'
let g:ale_cpp_cc_executable = 'g++'
let g:ale_c_cc_options = '-std=c11 -Wall -Wextra -Wno-unused-parameter -Winit-self -Wfloat-equal'
let g:ale_cpp_cc_options = '-std=c++11 -Wall -Wextra -Wno-unused-parameter -Winit-self -Wfloat-equal'

" ファイルを開いただけではチェックせず、保存時にチェックする。
let g:ale_lint_on_enter = 0
let g:ale_lint_on_save = 1
let g:ale_lint_on_text_changed = 'never'
let g:ale_lint_on_insert_leave = 0
let g:ale_lint_on_filetype_changed = 0

" 署名・ロケーションリスト表示
let g:ale_set_signs = 1
let g:ale_open_list = 1
let g:ale_keep_list_window_open = 0
let g:ale_list_window_size = 6

" ステータスラインにエラー・警告数を表示する
function! MyAleStatusLine() abort
  if !exists('g:loaded_ale')
    return ''
  endif
  let l:counts = ale#statusline#Count(bufnr(''))
  if l:counts.total == 0
    return ''
  endif
  return printf('E:%d W:%d', l:counts.error + l:counts.style_error,
        \ l:counts.warning + l:counts.style_warning)
endfunction

set statusline+=%#warningmsg#
set statusline+=%{MyAleStatusLine()}
set statusline+=%*
