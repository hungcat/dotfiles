" vim-lsp settings (Vim only; Neovim uses nvim-lspconfig).
let g:lsp_diagnostics_enabled = 1
let g:lsp_diagnostics_echo_cursor = 1
let g:lsp_diagnostics_signs_enabled = 1
let g:lsp_document_highlight_enabled = 1
let g:lsp_completion_documentation_enabled = 1
let g:lsp_semantic_enabled = 1

" Find the nearest parent directory containing one of the markers.
" Markers ending with '/' or '\' are directories; markers containing '*' or '?'
" are matched as glob patterns.
function! MyConfLspRoot(markers) abort
  let l:path = expand('%:p')
  let l:dir = fnamemodify(l:path, ':h')
  while !empty(l:dir)
    for l:marker in a:markers
      if l:marker =~# '[?*]'
        if !empty(globpath(l:dir, l:marker, 1, 1))
          return l:dir
        endif
      elseif l:marker =~# '[/\\]$'
        if isdirectory(l:dir . '/' . substitute(l:marker, '[/\\]$', '', ''))
          return l:dir
        endif
      elseif filereadable(l:dir . '/' . l:marker)
        return l:dir
      endif
    endfor
    let l:parent = fnamemodify(l:dir, ':h')
    if l:parent ==# l:dir
      break
    endif
    let l:dir = l:parent
  endwhile
  return fnamemodify(l:path, ':h')
endfunction

if executable('clangd')
  au User lsp_setup call lsp#register_server({
        \ 'name': 'clangd',
        \ 'cmd': {server_info->['clangd']},
        \ 'root_uri': {server_info->lsp#utils#path_to_uri(MyConfLspRoot(['compile_commands.json', 'compile_flags.txt', '.git/']))},
        \ 'allowlist': ['c', 'cpp'],
        \ })
endif

if executable('gopls')
  au User lsp_setup call lsp#register_server({
        \ 'name': 'gopls',
        \ 'cmd': {server_info->['gopls']},
        \ 'root_uri': {server_info->lsp#utils#path_to_uri(MyConfLspRoot(['go.mod', 'go.work', '.git/']))},
        \ 'allowlist': ['go'],
        \ })
endif

if executable('typescript-language-server')
  au User lsp_setup call lsp#register_server({
        \ 'name': 'typescript-language-server',
        \ 'cmd': {server_info->['typescript-language-server', '--stdio']},
        \ 'root_uri': {server_info->lsp#utils#path_to_uri(MyConfLspRoot(['tsconfig.json', 'jsconfig.json', 'package.json', '.git/']))},
        \ 'allowlist': ['javascript', 'javascriptreact', 'typescript', 'typescriptreact'],
        \ })
endif

if executable('pyright-langserver')
  au User lsp_setup call lsp#register_server({
        \ 'name': 'pyright',
        \ 'cmd': {server_info->['pyright-langserver', '--stdio']},
        \ 'root_uri': {server_info->lsp#utils#path_to_uri(MyConfLspRoot(['pyproject.toml', 'setup.py', 'setup.cfg', 'requirements.txt', '.git/']))},
        \ 'allowlist': ['python'],
        \ })
endif

if executable('rust-analyzer')
  au User lsp_setup call lsp#register_server({
        \ 'name': 'rust-analyzer',
        \ 'cmd': {server_info->['rust-analyzer']},
        \ 'root_uri': {server_info->lsp#utils#path_to_uri(MyConfLspRoot(['Cargo.toml', '.git/']))},
        \ 'allowlist': ['rust'],
        \ })
endif

if executable('jdtls')
  au User lsp_setup call lsp#register_server({
        \ 'name': 'jdtls',
        \ 'cmd': {server_info->['jdtls']},
        \ 'root_uri': {server_info->lsp#utils#path_to_uri(MyConfLspRoot(['pom.xml', 'build.gradle', 'build.gradle.kts', '.git/']))},
        \ 'allowlist': ['java'],
        \ })
endif

if executable('csharp-ls')
  au User lsp_setup call lsp#register_server({
        \ 'name': 'csharp-ls',
        \ 'cmd': {server_info->['csharp-ls']},
        \ 'root_uri': {server_info->lsp#utils#path_to_uri(MyConfLspRoot(['*.sln', '*.csproj', '.git/']))},
        \ 'allowlist': ['cs'],
        \ })
endif
