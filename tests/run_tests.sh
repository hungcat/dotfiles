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
		docs/install.md docs/vim.md docs/tools.md docs/development.md \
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
	check "docs/install.md exists" test -s "$REPO_DIR/docs/install.md"
	check "docs/vim.md exists" test -s "$REPO_DIR/docs/vim.md"
	check "docs/tools.md exists" test -s "$REPO_DIR/docs/tools.md"
	check "docs/development.md exists" test -s "$REPO_DIR/docs/development.md"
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
	check "dein checks missing plugins on startup" file_contains "$REPO_DIR/.vim/conf.d/dein.conf.vim" "if has('vim_starting') && dein#check_install()"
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
	check "vim-fugitive enables legacy commands" file_contains "$fugitive" "let g:fugitive_legacy_commands = 1"
	check "vim-fugitive uses valid Gcommit command" file_contains "$fugitive" ":Gcommit -v<CR>"
	check "vim-fugitive has no Gcommit-v typo" file_not_contains "$fugitive" "Gcommit-v"
	check "vimfiler ignore pattern escapes dots" file_contains "$vimfiler" "let g:vimfiler_ignore_pattern = '^\\%(\\.git\\|\\.DS_Store\\)\$'"
	check "vimfiler trashbox is guarded by OS/nvim check" file_contains "$vimfiler" "if g:myconf.isWin && !has('nvim')"

	missing_targets=$(sed -n "s/.*source_plugin_conf('\([^']*\)').*/\1/p" \
		"$REPO_DIR"/.vim/conf.d/dein.conf/*.toml | sort -u |
		while IFS= read -r name; do
			if [ ! -f "$REPO_DIR/.vim/conf.d/dein.conf/plugins/$name" ]; then
				printf '%s\n' "$name"
			fi
		done)
	check "all source_plugin_conf targets exist" test -z "$missing_targets"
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
