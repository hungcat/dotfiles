#!/bin/sh
# Install dotfiles on Unix-like systems by creating symbolic links in $HOME.
# - Links top-level dotfiles, except Git metadata and .config itself.
# - Links entries under .config (for example nvim) individually.
# - Existing symlinks are replaced; other files require confirmation.
# Usage: sh ./install.sh

SCRIPT_DIR=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)
DOTFILES_DIR=$SCRIPT_DIR
HOME_DIR=${HOME:?HOME is not set}
MYFUNCTIONS="$DOTFILES_DIR/.tools/myfunctions"

if [ ! -f "$MYFUNCTIONS" ]; then
	echo "Cannot find $MYFUNCTIONS" >&2
	exit 1
fi
. "$MYFUNCTIONS"

# Create a symbolic link. Existing links are replaced; other files and
# directories are replaced only after confirmation.
link_file() {
	src=$1
	dst=$2
	if [ -L "$dst" ]; then
		ln -vnsf "$src" "$dst"
	elif [ -e "$dst" ]; then
		confirm "Replace $dst to symbolic link?" || return 0
		rm -rf "$dst"
		ln -vnsf "$src" "$dst"
	else
		mkdir -p "$(dirname -- "$dst")"
		ln -vnsf "$src" "$dst"
	fi
}

# Link top-level dotfiles (excluding git metadata and .config).
for src in "$DOTFILES_DIR"/.[!.]* "$DOTFILES_DIR"/..?*; do
	[ -e "$src" ] || [ -L "$src" ] || continue
	file=${src##*/}
	case "$file" in
		.git|.gitignore|.gitmodules|.gitattributes|.config) continue ;;
	esac
	link_file "$src" "$HOME_DIR/$file"
done

# Link entries under .config (e.g. nvim) without replacing ~/.config itself.
if [ -d "$DOTFILES_DIR/.config" ]; then
	if [ ! -e "$HOME_DIR/.config" ]; then
		mkdir -p "$HOME_DIR/.config"
	fi
	if [ -d "$HOME_DIR/.config" ] && [ ! -L "$HOME_DIR/.config" ]; then
		for src in "$DOTFILES_DIR"/.config/.[!.]* "$DOTFILES_DIR"/.config/..?* "$DOTFILES_DIR"/.config/*; do
			[ -e "$src" ] || [ -L "$src" ] || continue
			file=${src##*/}
			link_file "$src" "$HOME_DIR/.config/$file"
		done
	else
		echo "Skipping $HOME_DIR/.config entries (it is a symlink)."
	fi
fi
