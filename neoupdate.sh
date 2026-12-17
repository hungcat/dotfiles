#!/usr/bin/env bash

# Detect .vimrc path.
VIMRC=$HOME/.vimrc

if [ ! -e "$VIMRC" ]; then
	VIMRC=$HOME/.vim/vimrc
	if [ ! -e "$VIMRC" ]; then
		echo "No vimrc." >&2
		exit 1
	fi
fi

echo 'Start dein update.'

vim -N -u "$VIMRC" -U NONE -i NONE -V1 -e -s \
	-c "try | call dein#update() | finally | qall! | endtry" 2>&1

echo 'Done.'
