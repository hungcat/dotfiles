#!/bin/sh
# Remove symbolic links created by install.sh.
# Only links pointing into this repository are removed; regular files and
# directories in $HOME are never touched.
set -u

SCRIPT_DIR=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)
DOTFILES_DIR=$SCRIPT_DIR
HOME_DIR=${HOME:?HOME is not set}

unlink_from_repo() {
	dst=$1
	if [ ! -L "$dst" ]; then
		return 0
	fi
	target=$(readlink "$dst") || return 0
	case "$target" in
		"$DOTFILES_DIR"/*)
			if rm -f -- "$dst"; then
				echo "Removed: $dst"
			else
				echo "Failed to remove: $dst" >&2
				return 1
			fi
			;;
		*)
			echo "Skipped (not pointing to repository): $dst -> $target"
			;;
	esac
	return 0
}

status=0

for src in "$DOTFILES_DIR"/.[!.]* "$DOTFILES_DIR"/..?*; do
	[ -e "$src" ] || [ -L "$src" ] || continue
	file=${src##*/}
	case "$file" in
		.git|.gitignore|.gitmodules|.gitattributes|.config) continue ;;
	esac
	unlink_from_repo "$HOME_DIR/$file" || status=1
done

if [ -d "$DOTFILES_DIR/.config" ] && [ -d "$HOME_DIR/.config" ] && [ ! -L "$HOME_DIR/.config" ]; then
	for src in "$DOTFILES_DIR"/.config/.[!.]* "$DOTFILES_DIR"/.config/..?* "$DOTFILES_DIR"/.config/*; do
		[ -e "$src" ] || [ -L "$src" ] || continue
		file=${src##*/}
		unlink_from_repo "$HOME_DIR/.config/$file" || status=1
	done
fi

if [ "$status" -eq 0 ]; then
	echo "Uninstall complete."
fi
exit "$status"
