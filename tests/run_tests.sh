#!/usr/bin/env bash

set -u

REPO_DIR=$(CDPATH= cd -- "$(dirname -- "$0")/.." && pwd)

pass_count=0
fail_count=0

ok() {
	pass_count=$((pass_count + 1))
	printf 'ok %d - %s\n' "$pass_count" "$1"
}

ng() {
	fail_count=$((fail_count + 1))
	printf 'not ok %d - %s\n' "$fail_count" "$1"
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

test_shell_syntax() {
	check "sh syntax: install.sh" sh -n "$REPO_DIR/install.sh"
	check "sh syntax: pushDotfiles.sh" sh -n "$REPO_DIR/pushDotfiles.sh"
	check "sh syntax: .tools/myfunctions" sh -n "$REPO_DIR/.tools/myfunctions"
	check "sh syntax: .tools/astow" sh -n "$REPO_DIR/.tools/astow"
	check "bash syntax: neoupdate.sh" bash -n "$REPO_DIR/neoupdate.sh"
	check "bash syntax: .tools/iconvAll.sh" bash -n "$REPO_DIR/.tools/iconvAll.sh"
}

test_line_endings() {
	local f
	for f in install.sh pushDotfiles.sh neoupdate.sh \
		.tools/myfunctions .tools/astow .tools/makefile .tools/iconvAll.sh \
		.bashrc .bash_profile .bash_aliases; do
		if LC_ALL=C grep -q $'\r' "$REPO_DIR/$f"; then
			ng "LF line endings: $f"
		else
			ok "LF line endings: $f"
		fi
	done
}

test_vim_config_files() {
	check ".vim/vimrc exists" test -f "$REPO_DIR/.vim/vimrc"
	check ".vim/gvimrc exists" test -f "$REPO_DIR/.vim/gvimrc"
	check ".vim/vimrc sources conf.d" file_contains "$REPO_DIR/.vim/vimrc" "/conf.d/"
	check ".vim/init.vim points to .vim/vimrc" file_contains "$REPO_DIR/.vim/init.vim" "/vimrc"
	check ".vim/ginit.vim points to .vim/gvimrc" file_contains "$REPO_DIR/.vim/ginit.vim" "/gvimrc"
	check ".vimrc points to .vim/vimrc" file_contains "$REPO_DIR/.vimrc" ".vim/vimrc"
	check ".gvimrc points to .vim/gvimrc" file_contains "$REPO_DIR/.gvimrc" ".vim/gvimrc"
	check "old .vim/conf.d/vimrc is removed" test ! -e "$REPO_DIR/.vim/conf.d/vimrc"
	check "old .vim/conf.d/gvimrc is removed" test ! -e "$REPO_DIR/.vim/conf.d/gvimrc"
	check "backup .vim/conf.d/vimrc.bak is removed" test ! -e "$REPO_DIR/.vim/conf.d/vimrc.bak"
	check "backup .vim/conf.d/gvimrc.bak is removed" test ! -e "$REPO_DIR/.vim/conf.d/gvimrc.bak"
}

test_vim_plugin_config() {
	local dein_toml="$REPO_DIR/.vim/conf.d/dein.conf/dein.toml"
	local fugitive="$REPO_DIR/.vim/conf.d/dein.conf/plugins/vim-fugitive.vim"
	local vimfiler="$REPO_DIR/.vim/conf.d/dein.conf/plugins/vimfiler.vim"

	check "dein.toml does not use hook_source for non-lazy plugins" file_not_contains "$dein_toml" "hook_source"
	check "dein.toml registers vim-fugitive" file_contains "$dein_toml" "repo = 'tpope/vim-fugitive'"
	check "dein.toml uses hook_add for vim-fugitive" file_contains "$dein_toml" "hook_add = '''"
	check "vim-fugitive config exists" test -f "$fugitive"
	check "vim-fugitive enables legacy commands" file_contains "$fugitive" "let g:fugitive_legacy_commands = 1"
	check "vim-fugitive uses valid Gcommit command" file_contains "$fugitive" ":Gcommit -v<CR>"
	check "vim-fugitive has no Gcommit-v typo" file_not_contains "$fugitive" "Gcommit-v"
	check "vimfiler ignore pattern escapes dots" file_contains "$vimfiler" "let g:vimfiler_ignore_pattern = '^\\%(\\.git\\|\\.DS_Store\\)\$'"
	check "vimfiler trashbox is guarded by OS/nvim check" file_contains "$vimfiler" "if g:myconf.isWin && !has('nvim')"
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
	check "pushDotfiles.sh uses script directory" file_contains "$REPO_DIR/pushDotfiles.sh" 'SCRIPT_DIR='
	check "pushDotfiles.sh does not hardcode ~/dotfiles" file_not_contains "$REPO_DIR/pushDotfiles.sh" '$HOME/dotfiles'
	check "iconvAll.sh uses bash shebang" file_contains "$REPO_DIR/.tools/iconvAll.sh" "#!/usr/bin/env bash"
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

test_install_script() {
	local tmp home rc check_link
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

	rm -rf "$home"
}

test_shell_syntax
test_line_endings
test_vim_config_files
test_vim_plugin_config
test_toml_structure
test_aliases_and_scripts
test_git_remain
test_install_script

printf '\n%d passed, %d failed\n' "$pass_count" "$fail_count"
if [ "$fail_count" -ne 0 ]; then
	exit 1
fi
