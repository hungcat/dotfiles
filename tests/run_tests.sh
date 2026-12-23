#!/usr/bin/env bash
# Run repository self-tests without launching Vim or Neovim.
# Usage: bash tests/run_tests.sh  (or: make test)
# Exits with a non-zero status when any check fails.

set -u

REPO_DIR=$(CDPATH= cd -- "$(dirname -- "$0")/.." && pwd)

pass_count=0
fail_count=0

ok() {
	pass_count=$((pass_count + 1))
	printf 'ok %d - %s\n' "$((pass_count + fail_count))" "$1"
}

ng() {
	fail_count=$((fail_count + 1))
	printf 'not ok %d - %s\n' "$((pass_count + fail_count))" "$1"
}

# check <description> <command> [args...]
check() {
	local desc=$1
	shift
	if "$@"; then
		ok "$desc"
	else
		ng "$desc"
	fi
}

file_contains() {
	local file=$1
	local pattern=$2
	grep -Fq -- "$pattern" "$file"
}

file_not_contains() {
	local file=$1
	local pattern=$2
	! grep -Fq -- "$pattern" "$file"
}

no_match() {
	local pattern=$1
	local path=$2
	! grep -RFq -- "$pattern" "$path"
}

test_shell_syntax() {
	check "sh syntax: install.sh" sh -n "$REPO_DIR/install.sh"
	check "sh syntax: uninstall.sh" sh -n "$REPO_DIR/uninstall.sh"
	check "sh syntax: pushDotfiles.sh" sh -n "$REPO_DIR/pushDotfiles.sh"
	check "sh syntax: .tools/myfunctions" sh -n "$REPO_DIR/.tools/myfunctions"
	check "sh syntax: .tools/astow" sh -n "$REPO_DIR/.tools/astow"
	check "bash syntax: neoupdate.sh" bash -n "$REPO_DIR/neoupdate.sh"
	check "bash syntax: .tools/iconvAll.sh" bash -n "$REPO_DIR/.tools/iconvAll.sh"
	check "bash syntax: tests/run_tests.sh" bash -n "$REPO_DIR/tests/run_tests.sh"
}

test_line_endings() {
	local f
	for f in install.sh uninstall.sh pushDotfiles.sh neoupdate.sh \
		.tools/myfunctions .tools/astow .tools/makefile .tools/iconvAll.sh \
		.bashrc .bash_profile .bash_aliases .vimrc .gvimrc \
		.vim/vimrc .vim/gvimrc .vim/ginit.vim .vim/init.vim \
		.vim/conf.d/neovide.conf.vim .vim/conf.d/neovim.conf.vim \
		.vim/conf.d/dein_setup.conf.vim \
		.vim/conf.d/dein.conf/dein.toml .vim/conf.d/dein.conf/deinlazy.toml \
		.config/nvim/init.vim README.md .editorconfig \
		.latexmkrc \
		docs/install.md docs/vim.md docs/tools.md docs/development.md \
		docs/plugin-roadmap.md docs/external-tools.md \
		tests/run_tests.sh Makefile; do
		if LC_ALL=C grep -q $'\r' "$REPO_DIR/$f"; then
			ng "LF line endings: $f"
		else
			ok "LF line endings: $f"
		fi
	done

	if LC_ALL=C grep -q $'\r' "$REPO_DIR/install.bat"; then
		ok "CRLF line endings: install.bat"
	else
		ng "CRLF line endings: install.bat"
	fi
}

test_readme_and_project_files() {
	check "README.md exists" test -s "$REPO_DIR/README.md"
	check "README mentions install.sh" file_contains "$REPO_DIR/README.md" "install.sh"
	check "README mentions install.bat" file_contains "$REPO_DIR/README.md" "install.bat"
	check "README mentions uninstall.sh" file_contains "$REPO_DIR/README.md" "uninstall.sh"
	check "README mentions neoupdate.sh" file_contains "$REPO_DIR/README.md" "neoupdate.sh"
	check "README mentions pushDotfiles.sh" file_contains "$REPO_DIR/README.md" "pushDotfiles.sh"
	check "README mentions tests/run_tests.sh" file_contains "$REPO_DIR/README.md" "tests/run_tests.sh"
	check "README mentions .config/nvim" file_contains "$REPO_DIR/README.md" ".config/nvim"
	check "README mentions Neovide" file_contains "$REPO_DIR/README.md" "Neovide"
	check "README mentions dein" file_contains "$REPO_DIR/README.md" "dein"
	check "README links to docs/install.md" file_contains "$REPO_DIR/README.md" "docs/install.md"
	check "README links to docs/vim.md" file_contains "$REPO_DIR/README.md" "docs/vim.md"
	check "README links to docs/tools.md" file_contains "$REPO_DIR/README.md" "docs/tools.md"
	check "README links to docs/development.md" file_contains "$REPO_DIR/README.md" "docs/development.md"
	check "README links to docs/plugin-roadmap.md" file_contains "$REPO_DIR/README.md" "docs/plugin-roadmap.md"
	check "README links to docs/external-tools.md" file_contains "$REPO_DIR/README.md" "docs/external-tools.md"
	check "docs/install.md exists" test -s "$REPO_DIR/docs/install.md"
	check "docs/vim.md exists" test -s "$REPO_DIR/docs/vim.md"
	check "docs/tools.md exists" test -s "$REPO_DIR/docs/tools.md"
	check "docs/development.md exists" test -s "$REPO_DIR/docs/development.md"
	check "docs/plugin-roadmap.md exists" test -s "$REPO_DIR/docs/plugin-roadmap.md"
	check "docs/external-tools.md exists" test -s "$REPO_DIR/docs/external-tools.md"
	check "external-tools documents vim-gutentags" file_contains "$REPO_DIR/docs/external-tools.md" "vim-gutentags"
	check "external-tools documents suda.vim" file_contains "$REPO_DIR/docs/external-tools.md" "suda.vim"
	check "install.md documents ctags requirement" file_contains "$REPO_DIR/docs/install.md" "ctags"
	check "install.md documents plugin cache cleanup" file_contains "$REPO_DIR/docs/install.md" "使わなくなったプラグインのキャッシュ削除"
	check "vim.md documents :Git mappings" file_contains "$REPO_DIR/docs/vim.md" ":Git add %"
	check "vim.md documents Unix-only E/W/WQ" file_contains "$REPO_DIR/docs/vim.md" "has('unix')"
	check "roadmap marks Phase 6 complete" file_contains "$REPO_DIR/docs/plugin-roadmap.md" "- [x] Phase 6: 言語別プラグインの整理"
	check ".latexmkrc exists" test -s "$REPO_DIR/.latexmkrc"
	check "Makefile test target runs tests" file_contains "$REPO_DIR/Makefile" "bash tests/run_tests.sh"
	check ".editorconfig exists" test -s "$REPO_DIR/.editorconfig"
}

test_vim_config_files() {
	check ".vim/vimrc exists" test -f "$REPO_DIR/.vim/vimrc"
	check ".vim/gvimrc exists" test -f "$REPO_DIR/.vim/gvimrc"
	check ".vim/vimrc sources conf.d" file_contains "$REPO_DIR/.vim/vimrc" "/conf.d/"
	check ".vim/init.vim points to .vim/vimrc" file_contains "$REPO_DIR/.vim/init.vim" "/vimrc"
	check ".vim/ginit.vim points to .vim/gvimrc" file_contains "$REPO_DIR/.vim/ginit.vim" "/gvimrc"
	check ".vimrc points to .vim/vimrc" file_contains "$REPO_DIR/.vimrc" ".vim/vimrc"
	check ".gvimrc points to .vim/gvimrc" file_contains "$REPO_DIR/.gvimrc" ".vim/gvimrc"
	check ".config/nvim is a directory" test -d "$REPO_DIR/.config/nvim"
	check ".config/nvim is not a symlink" test ! -L "$REPO_DIR/.config/nvim"
	check ".config/nvim/init.vim exists" test -f "$REPO_DIR/.config/nvim/init.vim"
	check ".config/nvim/init.vim sources .vim/vimrc" file_contains "$REPO_DIR/.config/nvim/init.vim" "../../.vim/vimrc"
	check ".config/nvim/init.vim falls back to ~/.vim/vimrc" file_contains "$REPO_DIR/.config/nvim/init.vim" "expand('~/.vim/vimrc')"
	check ".vim/conf.d/neovide.conf.vim exists" test -f "$REPO_DIR/.vim/conf.d/neovide.conf.vim"
	check ".vim/vimrc loads Neovide config when g:neovide exists" file_contains "$REPO_DIR/.vim/vimrc" "if exists('g:neovide')"
	check "Neovide config sets guifont" file_contains "$REPO_DIR/.vim/conf.d/neovide.conf.vim" "set guifont="
	check "Neovide config enables clipboard" file_contains "$REPO_DIR/.vim/conf.d/neovide.conf.vim" "set clipboard^=unnamedplus"
	check "Neovide config remembers window size" file_contains "$REPO_DIR/.vim/conf.d/neovide.conf.vim" "g:neovide_remember_window_size"
	check "gvimrc uses valid guifont command" file_not_contains "$REPO_DIR/.vim/gvimrc" "Guifont!"
	check "dein setup avoids :! clone prompt" file_contains "$REPO_DIR/.vim/conf.d/dein_setup.conf.vim" "system('git clone https://github.com/Shougo/dein.vim ' . shellescape(a:dein_dir))"
	check "filetype detection enabled at startup" grep -q '^filetype plugin indent on' "$REPO_DIR/.vim/vimrc"
	check "syntax enabled at startup" grep -q '^syntax enable' "$REPO_DIR/.vim/vimrc"
	check "init.conf adds shared .vim to runtimepath" file_contains "$REPO_DIR/.vim/conf.d/init.conf.vim" "call insert(s:rtp, s:vim_dir)"
	check "init.conf adds .vim/after to runtimepath" file_contains "$REPO_DIR/.vim/conf.d/init.conf.vim" "call add(s:rtp, s:vim_dir . '/after')"
	check "dein checks missing plugins on startup" file_contains "$REPO_DIR/.vim/conf.d/dein.conf.vim" "if has('vim_starting') && dein#check_install()"
	check "dein recaches runtimepath after state rebuild" file_contains "$REPO_DIR/.vim/conf.d/dein.conf.vim" "call dein#recache_runtimepath()"
	check "dein saves state after runtimepath recache" file_contains "$REPO_DIR/.vim/conf.d/dein.conf.vim" "call dein#save_state()"
	check "old .vim/conf.d/vimrc is removed" test ! -e "$REPO_DIR/.vim/conf.d/vimrc"
	check "old .vim/conf.d/gvimrc is removed" test ! -e "$REPO_DIR/.vim/conf.d/gvimrc"
	check "backup .vim/conf.d/vimrc.bak is removed" test ! -e "$REPO_DIR/.vim/conf.d/vimrc.bak"
	check "backup .vim/conf.d/gvimrc.bak is removed" test ! -e "$REPO_DIR/.vim/conf.d/gvimrc.bak"
}

test_vim_plugin_config() {
	local dein_toml="$REPO_DIR/.vim/conf.d/dein.conf/dein.toml"
	local fugitive="$REPO_DIR/.vim/conf.d/dein.conf/plugins/vim-fugitive.vim"
	local vimfiler="$REPO_DIR/.vim/conf.d/dein.conf/plugins/vimfiler.vim"
	local missing_targets

	check "dein.toml does not use hook_source for non-lazy plugins" file_not_contains "$dein_toml" "hook_source"
	check "dein.toml registers vim-fugitive" file_contains "$dein_toml" "repo = 'tpope/vim-fugitive'"
	check "dein.toml uses hook_add for vim-fugitive" file_contains "$dein_toml" "hook_add = '''"
	check "vim-fugitive config exists" test -f "$fugitive"
	check "vim-fugitive legacy commands are not enabled" file_not_contains "$fugitive" "fugitive_legacy_commands"
	check "vim-fugitive uses :Git status mapping" file_contains "$fugitive" ":Git<CR><C-w>T"
	check "vim-fugitive uses :Git commit mapping" file_contains "$fugitive" ":Git commit -v<CR>"
	check "vim-fugitive has no legacy G commands" sh -c '! grep -Eq "Gstatus|Gwrite|Gcommit|Gblame|Gdiff|Gmerge" "$1"' sh "$fugitive"
	check "vim-fugitive has no Gcommit-v typo" file_not_contains "$fugitive" "Gcommit-v"
	check "fern config exists" test -f "$REPO_DIR/.vim/conf.d/dein.conf/plugins/fern.vim.vim"
	check "fern is registered in dein.toml" file_contains "$dein_toml" "repo = 'lambdalisue/fern.vim'"
	check "fern config is wired from TOML" file_contains "$dein_toml" "source_plugin_conf('fern.vim.vim')"
	check "fern config escapes ignore pattern dots" file_contains "$REPO_DIR/.vim/conf.d/dein.conf/plugins/fern.vim.vim" "let g:fern#default_exclude = '^\\%(\\.git\\|\\.DS_Store\\)\$'"
	check "fern config overrides filepath conversion on Windows Neovim" file_contains "$REPO_DIR/.vim/conf.d/dein.conf/plugins/fern.vim.vim" "function! fern#fri#from#filepath(path) abort"
	check "fern config normalizes Windows drive paths" file_contains "$REPO_DIR/.vim/conf.d/dein.conf/plugins/fern.vim.vim" "let path = substitute(a:path, '\\\\', '/', 'g')"
	check "fern buffer unmaps s so global sf toggle works" file_contains "$REPO_DIR/.vim/conf.d/dein.conf/plugins/fern.vim.vim" "autocmd FileType fern silent! nunmap <buffer> s"
	check "fern buffer maps ~ to home directory" file_contains "$REPO_DIR/.vim/conf.d/dein.conf/plugins/fern.vim.vim" "autocmd FileType fern nnoremap <buffer><silent> ~ :<C-u>Fern ~ -drawer -width=40<CR>"
	check "fern buffer maps o like l (open or expand)" file_contains "$REPO_DIR/.vim/conf.d/dein.conf/plugins/fern.vim.vim" "autocmd FileType fern nmap <buffer><nowait> o <Plug>(fern-action-open-or-expand)"
	check "fern buffer maps h to parent directory" file_contains "$REPO_DIR/.vim/conf.d/dein.conf/plugins/fern.vim.vim" "autocmd FileType fern nnoremap <buffer><silent> h :<C-u>call <SID>fern_up()<CR>"
	check "fzf.vim is registered in dein.toml" file_contains "$dein_toml" "repo = 'junegunn/fzf.vim'"
	check "fzf.vim config is wired from TOML" file_contains "$dein_toml" "source_plugin_conf('fzf-vim.vim')"
	check "fzf is registered in dein.toml" file_contains "$dein_toml" "repo = 'junegunn/fzf'"
	check "fzf core disables dein merging to avoid plugin/fzf.vim collision" awk '
		/repo = / { in_fzf = ($0 == "repo = '\''junegunn/fzf'\''") }
		in_fzf && /^merged = false$/ { found = 1 }
		/^\[\[plugins\]\]/ { in_fzf = 0 }
		END { exit !found }
	' "$dein_toml"
	check "fzf.vim guards BufDelete remove for missing buffers" file_contains "$REPO_DIR/.vim/conf.d/dein.conf/plugins/fzf-vim.vim" "if exists('g:fzf#vim#buffers') && has_key(g:fzf#vim#buffers, a:bufnr)"
	check "fzf.vim replaces its BufDelete autocmd safely" file_contains "$REPO_DIR/.vim/conf.d/dein.conf/plugins/fzf-vim.vim" "autocmd fzf_buffers BufDelete * call <SID>RemoveFzfBuffer(expand('<abuf>'))"
	check "sf maps to Fern drawer" file_contains "$REPO_DIR/.vim/conf.d/keymappings.conf.vim" "Fern . -drawer -width=40 -toggle"
	check "sb maps to fzf Buffers" file_contains "$REPO_DIR/.vim/conf.d/keymappings.conf.vim" "nnoremap sb :<C-u>Buffers<CR>"
	check "vimfiler config is removed" test ! -e "$REPO_DIR/.vim/conf.d/dein.conf/plugins/vimfiler.vim"
	check "old UI plugins are removed" no_match "vimfiler\|unite.vim\|denite.nvim\|vim-devicons\|neomru.vim\|tabpagebuffer.vim\|vimproc" "$REPO_DIR/.vim/conf.d"
	check "vim-quickrun does not use vimproc runner" file_not_contains "$REPO_DIR/.vim/conf.d/dein.conf/plugins/vim-quickrun.vim" "vimproc"
	check "vfiler alias uses Fern" file_contains "$REPO_DIR/.bash_aliases" "Fern ."
	check "ALE is registered in deinlazy.toml" file_contains "$REPO_DIR/.vim/conf.d/dein.conf/deinlazy.toml" "repo = 'dense-analysis/ale'"
	check "ALE config is wired from TOML" file_contains "$REPO_DIR/.vim/conf.d/dein.conf/deinlazy.toml" "source_plugin_conf('ale.vim')"
	check "ALE config exists" test -f "$REPO_DIR/.vim/conf.d/dein.conf/plugins/ale.vim"
	check "ALE uses gcc/g++ for C/C++" file_contains "$REPO_DIR/.vim/conf.d/dein.conf/plugins/ale.vim" "let g:ale_cpp_cc_executable = 'g++'"
	check "ALE configures Go linters" file_contains "$REPO_DIR/.vim/conf.d/dein.conf/plugins/ale.vim" "'govet'"
	check "syntastic config is removed" test ! -e "$REPO_DIR/.vim/conf.d/dein.conf/plugins/syntastic.vim"
	check "syntastic plugin is removed" no_match "syntastic" "$REPO_DIR/.vim/conf.d"
	check "nvim-cmp is registered" file_contains "$REPO_DIR/.vim/conf.d/dein.conf/nvim_deinlazy.toml" "repo = 'hrsh7th/nvim-cmp'"
	check "nvim-cmp config is wired" file_contains "$REPO_DIR/.vim/conf.d/dein.conf/nvim_deinlazy.toml" "source_plugin_conf('nvim-cmp.vim')"
	check "nvim-lspconfig is registered" file_contains "$REPO_DIR/.vim/conf.d/dein.conf/nvim_deinlazy.toml" "repo = 'neovim/nvim-lspconfig'"
	check "nvim-lspconfig config is wired" file_contains "$REPO_DIR/.vim/conf.d/dein.conf/nvim_deinlazy.toml" "source_plugin_conf('nvim-lspconfig.vim')"
	check "vim-lsp is registered" file_contains "$REPO_DIR/.vim/conf.d/dein.conf/deinlazy.toml" "repo = 'prabirshrestha/vim-lsp'"
	check "asyncomplete is registered" file_contains "$REPO_DIR/.vim/conf.d/dein.conf/deinlazy.toml" "repo = 'prabirshrestha/asyncomplete.vim'"
	check "vim-lsp config is wired" file_contains "$REPO_DIR/.vim/conf.d/dein.conf/deinlazy.toml" "source_plugin_conf('vim-lsp.vim')"
	check "asyncomplete config is wired" file_contains "$REPO_DIR/.vim/conf.d/dein.conf/deinlazy.toml" "source_plugin_conf('asyncomplete.vim')"
	check "vim-vsnip is registered" file_contains "$REPO_DIR/.vim/conf.d/dein.conf/dein.toml" "repo = 'hrsh7th/vim-vsnip'"
	check "vim-vsnip config is wired" file_contains "$REPO_DIR/.vim/conf.d/dein.conf/dein.toml" "source_plugin_conf('vsnip.vim')"
	check "old completion plugins are removed" no_match "deoplete\|neosnippet\|context_filetype\|vim-precious\|vim-marching\|neocomplete\|neocomplcache" "$REPO_DIR/.vim/conf.d"
	check "language servers are configured for Vim" file_contains "$REPO_DIR/.vim/conf.d/dein.conf/plugins/vim-lsp.vim" "typescript-language-server"
	check "language servers are configured for Neovim" file_contains "$REPO_DIR/.vim/conf.d/dein.conf/plugins/nvim-lspconfig.vim" "csharp_ls"
	check "nvim-lspconfig uses vim.lsp.config on Neovim 0.11+" file_contains "$REPO_DIR/.vim/conf.d/dein.conf/plugins/nvim-lspconfig.vim" "vim.lsp.config(server[1]"
	check "nvim-lspconfig uses vim.lsp.enable on Neovim 0.11+" file_contains "$REPO_DIR/.vim/conf.d/dein.conf/plugins/nvim-lspconfig.vim" "vim.lsp.enable(server[1])"
	check "nvim-lspconfig does not use legacy require('lspconfig')" file_not_contains "$REPO_DIR/.vim/conf.d/dein.conf/plugins/nvim-lspconfig.vim" "local lspconfig = require"
	check "language servers include Rust for Neovim" file_contains "$REPO_DIR/.vim/conf.d/dein.conf/plugins/nvim-lspconfig.vim" "rust_analyzer"
	check "language servers include Java for Vim" file_contains "$REPO_DIR/.vim/conf.d/dein.conf/plugins/vim-lsp.vim" "'java'"
	check "deinlazy registers vimtex" file_contains "$REPO_DIR/.vim/conf.d/dein.conf/deinlazy.toml" "repo = 'lervag/vimtex'"
	check "vimtex is pinned to v2.18 for Vim 9.1" file_contains "$REPO_DIR/.vim/conf.d/dein.conf/deinlazy.toml" "rev = 'v2.18'"
	check "deinlazy removes vim-latex" file_not_contains "$REPO_DIR/.vim/conf.d/dein.conf/deinlazy.toml" "vim-latex/vim-latex"
	check "vimtex config is wired from TOML" file_contains "$REPO_DIR/.vim/conf.d/dein.conf/deinlazy.toml" "source_plugin_conf('vimtex.vim')"
	check "vimtex uses latexmk pdfdvi mode" file_contains "$REPO_DIR/.vim/conf.d/dein.conf/plugins/vimtex.vim" "'_'        : '-pdfdvi'"
	check "vimtex disables compiler when latexmk is missing" file_contains "$REPO_DIR/.vim/conf.d/dein.conf/plugins/vimtex.vim" "let g:vimtex_compiler_enabled = executable('latexmk') ? 1 : 0"
	check "vim-rooter uses lcd" file_contains "$REPO_DIR/.vim/conf.d/dein.conf/plugins/vim-rooter.vim" "let g:rooter_cd_cmd = 'lcd'"
	check ".latexmkrc uses uplatex" file_contains "$REPO_DIR/.latexmkrc" "uplatex"
	check ".latexmkrc uses dvipdfmx" file_contains "$REPO_DIR/.latexmkrc" "dvipdfmx"
	check "emmet-vim config is wired from TOML" file_contains "$REPO_DIR/.vim/conf.d/dein.conf/deinlazy.toml" "source_plugin_conf('emmet-vim.vim')"
	check "vim-clang-format config is wired from TOML" file_contains "$REPO_DIR/.vim/conf.d/dein.conf/deinlazy.toml" "source_plugin_conf('vim-clang-format.vim')"
	check "vim-rooter config is wired from TOML" file_contains "$dein_toml" "source_plugin_conf('vim-rooter.vim')"
	check "vim-gutentags is registered in dein.toml" file_contains "$dein_toml" "repo = 'ludovicchabant/vim-gutentags'"
	check "vim-gutentags config is wired from TOML" file_contains "$dein_toml" "source_plugin_conf('vim-gutentags.vim')"
	check "vim-gutentags config exists" test -f "$REPO_DIR/.vim/conf.d/dein.conf/plugins/vim-gutentags.vim"
	check "vim-gutentags preserves .tags tagfile" file_contains "$REPO_DIR/.vim/conf.d/dein.conf/plugins/vim-gutentags.vim" "let g:gutentags_ctags_tagfile = '.tags'"
	check "vim-gutentags disables itself when ctags is missing" file_contains "$REPO_DIR/.vim/conf.d/dein.conf/plugins/vim-gutentags.vim" "let g:gutentags_enabled = executable(g:gutentags_ctags_executable) ? 1 : 0"
	check "vim-tags plugin is removed" file_not_contains "$dein_toml" "szw/vim-tags"
	check "vim-tags config is removed" test ! -e "$REPO_DIR/.vim/conf.d/dein.conf/plugins/vim-tags.vim"
	check "tagbar uses preservim repository" file_contains "$REPO_DIR/.vim/conf.d/dein.conf/deinlazy.toml" "repo = 'preservim/tagbar'"
	check "tagbar old repository is removed" file_not_contains "$REPO_DIR/.vim/conf.d/dein.conf/deinlazy.toml" "majutsushi/tagbar"
	check "suda.vim is registered in dein.toml" file_contains "$dein_toml" "repo = 'lambdalisue/suda.vim'"
	check "sudo.vim is removed" file_not_contains "$dein_toml" "vim-scripts/sudo.vim"
	check "E/W/WQ are defined only on Unix" file_contains "$REPO_DIR/.vim/conf.d/commands.conf.vim" "if has('unix')"
	check "E command uses SudaRead" file_contains "$REPO_DIR/.vim/conf.d/commands.conf.vim" "command! E SudaRead"
	check "W command uses SudaWrite" file_contains "$REPO_DIR/.vim/conf.d/commands.conf.vim" "command! W SudaWrite"
	check "old sudo URL commands are removed" file_not_contains "$REPO_DIR/.vim/conf.d/commands.conf.vim" "sudo:%"
	check "vim-clang-format is retained" file_contains "$REPO_DIR/.vim/conf.d/dein.conf/deinlazy.toml" "repo = 'rhysd/vim-clang-format'"
	check "vim-go is retained" file_contains "$REPO_DIR/.vim/conf.d/dein.conf/deinlazy.toml" "repo = 'fatih/vim-go'"
	check "tsuquyomi is removed" file_not_contains "$REPO_DIR/.vim/conf.d/dein.conf/deinlazy.toml" "tsuquyomi"
	check "old HTML syntax plugin is removed" file_not_contains "$REPO_DIR/.vim/conf.d/dein.conf/deinlazy.toml" "othree/html5.vim"
	check "old CSS syntax plugin is removed" file_not_contains "$REPO_DIR/.vim/conf.d/dein.conf/deinlazy.toml" "hail2u/vim-css3-syntax"
	check "old JavaScript syntax plugin is removed" file_not_contains "$REPO_DIR/.vim/conf.d/dein.conf/deinlazy.toml" "jelera/vim-javascript-syntax"
	check "old JavaScript libraries syntax plugin is removed" file_not_contains "$REPO_DIR/.vim/conf.d/dein.conf/deinlazy.toml" "othree/javascript-libraries-syntax.vim"
	check "old JavaScript indent plugin is removed" file_not_contains "$REPO_DIR/.vim/conf.d/dein.conf/deinlazy.toml" "jason0x43/vim-js-indent"
	check "commented OmniSharp plugin is removed" file_not_contains "$REPO_DIR/.vim/conf.d/dein.conf/deinlazy.toml" "OmniSharp/omnisharp-vim"
	check "commented vim-csharp plugin is removed" file_not_contains "$REPO_DIR/.vim/conf.d/dein.conf/deinlazy.toml" "OrangeT/vim-csharp"
	check "commented gocode plugin is removed" file_not_contains "$REPO_DIR/.vim/conf.d/dein.conf/deinlazy.toml" "nsf/gocode"
	check "vim-marching plugin is removed" file_not_contains "$REPO_DIR/.vim/conf.d/dein.conf/deinlazy.toml" "osyo-manga/vim-marching"
	check "obsolete vim-go plugin config is removed" test ! -e "$REPO_DIR/.vim/conf.d/dein.conf/plugins/vim-go.vim"
	check "unused auto-ctags plugin config is removed" test ! -e "$REPO_DIR/.vim/conf.d/dein.conf/plugins/auto-ctags.vim"
	check "neocomplcache plugin is removed" file_not_contains "$REPO_DIR/.vim/conf.d/dein.conf/deinlazy.toml" "neocomplcache.vim"
	check "neocomplete plugin is removed" file_not_contains "$REPO_DIR/.vim/conf.d/dein.conf/deinlazy.toml" "neocomplete.vim"
	check "vimshell plugin is removed" file_not_contains "$REPO_DIR/.vim/conf.d/dein.conf/deinlazy.toml" "vimshell"
	check "vim-bracketed-paste plugin is removed" file_not_contains "$REPO_DIR/.vim/conf.d/dein.conf/deinlazy.toml" "vim-bracketed-paste"
	check "mario plugin is removed" file_not_contains "$REPO_DIR/.vim/conf.d/dein.conf/deinlazy.toml" "mario"
	check "neoinclude plugin is removed" file_not_contains "$REPO_DIR/.vim/conf.d/dein.conf/deinlazy.toml" "neoinclude.vim"
	check "obsolete syntax plugins are removed" no_match "vim-jp/cpp-vim\|leafgarland/typescript-vim\|cespare/vim-toml\|PProvost/vim-ps1" "$REPO_DIR/.vim/conf.d/dein.conf"

	missing_targets=$(sed -n "s/.*source_plugin_conf('\([^']*\)').*/\1/p" \
		"$REPO_DIR"/.vim/conf.d/dein.conf/*.toml | sort -u |
		while IFS= read -r name; do
			if [ ! -f "$REPO_DIR/.vim/conf.d/dein.conf/plugins/$name" ]; then
				printf '%s\n' "$name"
			fi
		done)
	check "all source_plugin_conf targets exist" test -z "$missing_targets"
	unreferenced_configs=$(for f in "$REPO_DIR"/.vim/conf.d/dein.conf/plugins/*; do
		[ -e "$f" ] || continue
		name=${f##*/}
		if ! grep -RFq "source_plugin_conf('$name')" "$REPO_DIR"/.vim/conf.d/dein.conf/*.toml; then
			printf '%s\n' "$name"
		fi
	done)
	check "all plugin config files are referenced" test -z "$unreferenced_configs"
	check "no stale newvimfiles paths" no_match "newvimfiles" "$REPO_DIR/.vim"
}

test_toml_structure() {
	local failed=0
	local duplicates

	if command -v python3 >/dev/null 2>&1 && python3 -c 'import tomllib' >/dev/null 2>&1; then
		if python3 - "$REPO_DIR" <<'PY'
import glob
import os
import sys
import tomllib

repo = sys.argv[1]
for path in glob.glob(os.path.join(repo, ".vim/conf.d/dein.conf/*.toml")):
    with open(path, "rb") as f:
        tomllib.load(f)
PY
		then
			ok "dein TOML files parse with tomllib"
		else
			ng "dein TOML files parse with tomllib"
		fi
	else
		echo "skip - python3 tomllib is not available"
	fi

	duplicates=$(grep -h '^repo[[:space:]]*=' "$REPO_DIR"/.vim/conf.d/dein.conf/*.toml | sort | uniq -d)
	check "dein plugin repositories are not duplicated" test -z "$duplicates"

	if awk '
		/^\[\[plugins\]\]/ {
			if (in_block && !has_repo) {
				print "plugin block without repo near line " start_line > "/dev/stderr"
				failed = 1
			}
			in_block = 1
			has_repo = 0
			start_line = NR
			next
		}
		in_block && /^repo[[:space:]]*=/ { has_repo = 1 }
		/^\[\[/ && !/^\[\[plugins\]\]/ {
			if (in_block && !has_repo) {
				print "plugin block without repo near line " start_line > "/dev/stderr"
				failed = 1
			}
			in_block = 0
		}
		END {
			if (in_block && !has_repo) {
				print "plugin block without repo near line " start_line > "/dev/stderr"
				failed = 1
			}
			exit failed
		}
	' "$REPO_DIR"/.vim/conf.d/dein.conf/*.toml; then
		ok "every [[plugins]] block has a repo"
	else
		ng "every [[plugins]] block has a repo"
	fi
}

test_aliases_and_scripts() {
	check "vivim alias points to .vim/vimrc" file_contains "$REPO_DIR/.bash_aliases" 'alias vivim="vim $HOME/.vim/vimrc"'
	check "NeoBundle alias is removed" file_not_contains "$REPO_DIR/.bash_aliases" "00-neobundle.vim"
	check "home paths are not hardcoded in .bashrc" file_not_contains "$REPO_DIR/.bashrc" "/home/hungcat/"
	check "neoupdate.sh uses dein update" file_contains "$REPO_DIR/neoupdate.sh" "dein#update()"
	check "neoupdate.sh does not use NeoBundle" file_not_contains "$REPO_DIR/neoupdate.sh" "NeoBundle"
	check "neoupdate.sh supports Neovim fallback" file_contains "$REPO_DIR/neoupdate.sh" "nvim --headless"
	check "pushDotfiles.sh uses script directory" file_contains "$REPO_DIR/pushDotfiles.sh" 'SCRIPT_DIR='
	check "pushDotfiles.sh does not hardcode ~/dotfiles" file_not_contains "$REPO_DIR/pushDotfiles.sh" '$HOME/dotfiles'
	check "pushDotfiles.sh pushes the current branch" file_contains "$REPO_DIR/pushDotfiles.sh" "git rev-parse --abbrev-ref HEAD"
	check "pushDotfiles.sh does not hardcode origin master" file_not_contains "$REPO_DIR/pushDotfiles.sh" "origin master"
	check "iconvAll.sh uses bash shebang" file_contains "$REPO_DIR/.tools/iconvAll.sh" "#!/usr/bin/env bash"
	check "install.bat skips .gitattributes" file_contains "$REPO_DIR/install.bat" 'if "%name%"==".gitattributes"'
	check "install.bat links .config entries individually" file_contains "$REPO_DIR/install.bat" 'dir /b /a "%DOTFILES_DIR%.config"'
	check "install.bat links %LOCALAPPDATA%\\nvim" file_contains "$REPO_DIR/install.bat" 'call :link "%DOTFILES_DIR%.config\nvim" "%LOCALAPPDATA%\nvim"'
	check "install.bat creates directory junctions" file_contains "$REPO_DIR/install.bat" "mklink /J"
	check "install.bat falls back to hardlinks" file_contains "$REPO_DIR/install.bat" "mklink /H"
}

test_git_remain() {
	local tmp rc
	tmp=$(mktemp -d)

	git -C "$tmp" init -q
	git -C "$tmp" config user.email "test@example.com"
	git -C "$tmp" config user.name "Test"
	echo base > "$tmp/tracked.txt"
	git -C "$tmp" add tracked.txt
	git -C "$tmp" commit -qm init

	( . "$REPO_DIR/.tools/myfunctions"; cd "$tmp" || exit 1; gitRemain )
	rc=$?
	check "gitRemain returns 0 for clean repository" test "$rc" -eq 0

	echo new > "$tmp/untracked.txt"
	( . "$REPO_DIR/.tools/myfunctions"; cd "$tmp" || exit 1; gitRemain )
	rc=$?
	check "gitRemain detects untracked files" test "$rc" -eq 1
	rm -f "$tmp/untracked.txt"

	echo modified >> "$tmp/tracked.txt"
	( . "$REPO_DIR/.tools/myfunctions"; cd "$tmp" || exit 1; gitRemain )
	rc=$?
	check "gitRemain detects modified files" test "$rc" -eq 1
	git -C "$tmp" checkout -- tracked.txt

	rm -f "$tmp/tracked.txt"
	( . "$REPO_DIR/.tools/myfunctions"; cd "$tmp" || exit 1; gitRemain )
	rc=$?
	check "gitRemain detects deleted files" test "$rc" -eq 1

	rm -rf "$tmp"
}

test_confirm_and_utilities() {
	local tmp rc

	check "confirm accepts yes" sh -c '. "$1/.tools/myfunctions"; printf "y\n" | confirm "ok?" >/dev/null' sh "$REPO_DIR"
	check "confirm accepts uppercase Y" sh -c '. "$1/.tools/myfunctions"; printf "y\n" | confirm "ok?" >/dev/null' sh "$REPO_DIR"
	check "confirm rejects no" sh -c '. "$1/.tools/myfunctions"; ! printf "n\n" | confirm "ok?" >/dev/null' sh "$REPO_DIR"
	check "confirm treats EOF as no" sh -c '. "$1/.tools/myfunctions"; ! confirm "ok?" </dev/null >/dev/null' sh "$REPO_DIR"
	check "confirm re-prompts after invalid input" sh -c '. "$1/.tools/myfunctions"; printf "maybe\ny\n" | confirm "ok?" >/dev/null' sh "$REPO_DIR"

	if ! command -v iconv >/dev/null 2>&1; then
		echo "skip - iconv is not available"
		return
	fi

	tmp=$(mktemp -d)
	printf '\202\240\n' > "$tmp/sjis.txt"

	( cd "$tmp" && "$REPO_DIR/.tools/iconvAll.sh" -f SJIS -t UTF8 sjis.txt ) >"$tmp/out" 2>"$tmp/err"
	rc=$?
	check "iconvAll.sh converts a file" test "$rc" -eq 0
	check "iconvAll.sh writes UTF-8 content" sh -c 'printf "\343\201\202\n" | cmp -s - "$1"' sh "$tmp/sjis.txt"
	check "iconvAll.sh reports converted file" file_contains "$tmp/out" "Converted: sjis.txt"
	check "iconvAll.sh leaves no temporary files" sh -c 'test -z "$(find "$1" -name "*.tmp.*" -print)"' sh "$tmp"

	printf '\202\240\n' > "$tmp/sjis2.txt"
	( cd "$tmp" && "$REPO_DIR/.tools/iconvAll.sh" --from-code=SJIS --to-code=UTF8 'sjis2.txt' ) >"$tmp/out2" 2>"$tmp/err2"
	check "iconvAll.sh accepts --option=value syntax" sh -c 'printf "\343\201\202\n" | cmp -s - "$1"' sh "$tmp/sjis2.txt"

	check "iconvAll.sh --help exits successfully" sh -c '"$1" --help >/dev/null 2>&1' sh "$REPO_DIR/.tools/iconvAll.sh"
	check "iconvAll.sh fails without arguments" sh -c '! "$1" >/dev/null 2>&1' sh "$REPO_DIR/.tools/iconvAll.sh"
	check "iconvAll.sh fails for an unmatched pattern" sh -c '! "$1" "$2" >/dev/null 2>&1' sh "$REPO_DIR/.tools/iconvAll.sh" "$tmp/no-such-file-*.txt"

	rm -rf "$tmp"
}

test_install_script() {
	local tmp home rc
	home=$(mktemp -d)

	if ! ln -s "$REPO_DIR/.vimrc" "$home/.symlink_test" 2>/dev/null || [ ! -L "$home/.symlink_test" ]; then
		echo "skip - symbolic links are not supported in this environment"
		rm -rf "$home"
		return
	fi
	rm -f "$home/.symlink_test"

	mkdir -p "$home/.config"
	echo keep > "$home/.config/existing"

	( cd /tmp && HOME="$home" sh "$REPO_DIR/install.sh" </dev/null ) >"$home/install.out" 2>"$home/install.err"
	rc=$?
	check "install.sh exits successfully" test "$rc" -eq 0
	check "install.sh preserves existing ~/.config" grep -qx keep "$home/.config/existing"
	check "install.sh links ~/.vimrc" test -L "$home/.vimrc"
	check "install.sh links ~/.vim" test -L "$home/.vim"
	check "install.sh links ~/.config/nvim" test -L "$home/.config/nvim"
	check "install.sh links ~/.latexmkrc" test -L "$home/.latexmkrc"
	check "installed ~/.config/nvim provides init.vim" test -f "$home/.config/nvim/init.vim"
	check "~/.vimrc points to repository .vimrc" test "$(readlink "$home/.vimrc")" = "$REPO_DIR/.vimrc"
	check "~/.vim points to repository .vim" test "$(readlink "$home/.vim")" = "$REPO_DIR/.vim"
	check "~/.config/nvim points to repository .config/nvim" test "$(readlink "$home/.config/nvim")" = "$REPO_DIR/.config/nvim"
	check "install.sh does not link .git" test ! -e "$home/.git" -a ! -L "$home/.git"
	check "install.sh does not link .gitignore" test ! -e "$home/.gitignore" -a ! -L "$home/.gitignore"
	check "install.sh does not link .gitattributes" test ! -e "$home/.gitattributes" -a ! -L "$home/.gitattributes"

	( cd /tmp && HOME="$home" sh "$REPO_DIR/install.sh" </dev/null ) >"$home/install2.out" 2>"$home/install2.err"
	rc=$?
	check "install.sh can be run again" test "$rc" -eq 0
	check "existing ~/.config is preserved after rerun" grep -qx keep "$home/.config/existing"

	# uninstall.sh must only remove links pointing into this repository.
	echo external > "$home/external-file"
	rm "$home/.bashrc"
	ln -s "$home/external-file" "$home/.bashrc"

	( cd /tmp && HOME="$home" sh "$REPO_DIR/uninstall.sh" </dev/null ) >"$home/uninstall.out" 2>"$home/uninstall.err"
	rc=$?
	check "uninstall.sh exits successfully" test "$rc" -eq 0
	check "uninstall.sh removes ~/.vimrc link" sh -c '[ ! -e "$1" ] && [ ! -L "$1" ]' sh "$home/.vimrc"
	check "uninstall.sh removes ~/.vim link" sh -c '[ ! -e "$1" ] && [ ! -L "$1" ]' sh "$home/.vim"
	check "uninstall.sh removes ~/.config/nvim link" sh -c '[ ! -e "$1" ] && [ ! -L "$1" ]' sh "$home/.config/nvim"
	check "uninstall.sh preserves ~/.config directory" test -d "$home/.config"
	check "uninstall.sh preserves ~/.config/existing" grep -qx keep "$home/.config/existing"
	check "uninstall.sh keeps symlink not pointing into repository" sh -c '[ -L "$1" ] && [ "$(readlink "$1")" = "$2" ]' sh "$home/.bashrc" "$home/external-file"

	rm -rf "$home"
}

test_shell_syntax
test_line_endings
test_readme_and_project_files
test_vim_config_files
test_vim_plugin_config
test_toml_structure
test_aliases_and_scripts
test_git_remain
test_confirm_and_utilities
test_install_script

printf '\n%d passed, %d failed\n' "$pass_count" "$fail_count"
if [ "$fail_count" -ne 0 ]; then
	exit 1
fi
