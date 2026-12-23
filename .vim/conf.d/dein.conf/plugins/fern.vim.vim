" Fern settings.
" ドットファイルも表示し、.git と .DS_Store は除外する（旧ファイル管理設定の移植）。
let g:fern#default_hidden = 1
let g:fern#default_exclude = '^\%(\.git\|\.DS_Store\)$'

" Fern の既定の s は選択項目を開くが、グローバルの s プレフィックス
" マッピング（sf のトグルなど）と衝突する。Fern バッファでも sf を効かせるため、
" バッファローカルの s を解除する。開く操作は o / l / Enter などで行える。
augroup fern_my_settings
  autocmd!
  autocmd FileType fern silent! nunmap <buffer> s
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
