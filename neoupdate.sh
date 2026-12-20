#!/usr/bin/env bash

# Update all dein.vim plugins in a headless Vim/Neovim session.
# (The script name is kept for backwards compatibility.)

if [ -z "${HOME:-}" ]; then
	echo "HOME is not set." >&2
	exit 1
fi

# Detect vimrc path.
VIMRC=$HOME/.vimrc
if [ ! -e "$VIMRC" ]; then
	VIMRC=$HOME/.vim/vimrc
	if [ ! -e "$VIMRC" ]; then
		echo "No vimrc." >&2
		exit 1
	fi
fi

if command -v vim >/dev/null 2>&1; then
	EDITOR=vim
elif command -v nvim >/dev/null 2>&1; then
	EDITOR=nvim
else
	echo "Neither vim nor nvim was found in PATH." >&2
	exit 1
fi

echo 'Start dein update.'

if [ "$EDITOR" = vim ]; then
	vim -N -u "$VIMRC" -U NONE -i NONE -V1 -e -s \
		-c "try | call dein#update() | finally | qall! | endtry" 2>&1
else
	nvim --headless -u "$VIMRC" -i NONE \
		-c "try | call dein#update() | finally | qall! | endtry" 2>&1
fi
status=$?

if [ "$status" -ne 0 ]; then
	echo "Plugin update failed (exit $status)." >&2
	exit "$status"
fi

echo 'Done.'
