" Fern settings.
" ドットファイルも表示し、.git と .DS_Store は除外する（旧ファイル管理設定の移植）。
let g:fern#default_hidden = 1
let g:fern#default_exclude = '^\%(\.git\|\.DS_Store\)$'

" Fern バッファ内のルートディレクトリをシステム上の親へ移動する。
" 見かけ上のルート（例: カレントディレクトリ）でもファイルシステムの
" 上位ディレクトリがあればそこへ移動し、元のディレクトリを選択する。
function! s:fern_up() abort
  let helper = fern#helper#new()
  let root = helper.sync.get_root_node()
  if root is# v:null || empty(root._path)
    return
  endif
  let current = root._path
  let parent = fnamemodify(current, ':h')
  if empty(parent) || parent ==# current
    return
  endif
  let reveal = substitute(fnamemodify(current, ':p'), '[\\/]\+$', '', '')
  execute printf(
        \ 'Fern %s -drawer -width=40 -reveal=%s',
        \ fnameescape(parent),
        \ fnameescape(reveal),
        \)
endfunction

" Fern の既定の s は選択項目を開くが、グローバルの s プレフィックス
" マッピング（sf のトグルなど）と衝突する。Fern バッファでも sf を効かせるため、
" バッファローカルの s を解除する。開く操作は o / l / Enter などで行える。
" ~ は Fern バッファ内でホームディレクトリへ移動する。
" o はファイルなら開き、ディレクトリなら l と同じ動作にする。
" h は一つ上のディレクトリへ移動する。
augroup fern_my_settings
  autocmd!
  autocmd FileType fern silent! nunmap <buffer> s
  autocmd FileType fern nnoremap <buffer><silent> ~ :<C-u>Fern ~ -drawer -width=40<CR>
  autocmd FileType fern nmap <buffer><nowait> o <Plug>(fern-action-open-or-expand)
  autocmd FileType fern nnoremap <buffer><silent> h :<C-u>call <SID>fern_up()<CR>
augroup END

" Windows の Neovim では fnamemodify() がスラッシュ区切りのパスを返し、
" fern が絶対パスとして認識できないため、バックスラッシュに依存しない形へ補正する。
if g:myconf.isWin && fnamemodify('.', ':p') =~# '^\a:/'
      \ && !empty(globpath(&runtimepath, 'autoload/fern/fri/from.vim'))
  " autoload スクリプトを先に読み込んでから関数を上書きする。
  call fern#fri#from#path('/')
  function! fern#fri#from#filepath(path) abort
    let path = substitute(a:path, '\\', '/', 'g')
    if path =~# '^\a:/'
      let path = '/' . path
    endif
    return fern#fri#from#path(path)
  endfunction
endif
