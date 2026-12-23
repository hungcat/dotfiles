" fzf.vim settings.
" 一覧ウィンドウは下部に 40% で表示する。
let g:fzf_layout = { 'down': '~40%' }

" fzf.vim の BufDelete 自動コマンドは、Fern のビューアが一時的にバッファを
" 削除したときに未登録キーを remove() して v:errmsg に E716 を残す。
" キーが存在するときだけ削除する安全な処理へ差し替える。
function! s:RemoveFzfBuffer(bufnr) abort
  if exists('g:fzf#vim#buffers') && has_key(g:fzf#vim#buffers, a:bufnr)
    call remove(g:fzf#vim#buffers, a:bufnr)
  endif
endfunction

function! s:FixFzfBuffersAutocmd(afile) abort
  if fnamemodify(a:afile, ':t') !=# 'fzf.vim'
        \ || !exists('#fzf_buffers#BufDelete')
    return
  endif
  autocmd! fzf_buffers BufDelete
  autocmd fzf_buffers BufDelete * call <SID>RemoveFzfBuffer(expand('<abuf>'))
endfunction

augroup MyFzfBuffersFix
  autocmd!
  autocmd SourcePost * call <SID>FixFzfBuffersAutocmd(expand('<afile>'))
augroup END

if exists('g:loaded_fzf_vim')
  call s:FixFzfBuffersAutocmd('fzf.vim')
endif
