#!/bin/sh

SCRIPT_DIR=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)
MYFUNCTIONS="$SCRIPT_DIR/.tools/myfunctions"

if [ ! -f "$MYFUNCTIONS" ]; then
	echo "Cannot find $MYFUNCTIONS" >&2
	exit 1
fi
. "$MYFUNCTIONS"

BEFORE_DIR=$(pwd)

cd "$SCRIPT_DIR" || exit 1

if gitRemain; then
	echo "No update."
else
	git status
	confirm "Commit and push these files?"
	if [ $? = 0 ]; then
		printf "Please input commit message : "
		read -r msg

		git add --all
		git commit -m "$msg"
		git push origin master
	fi
fi

cd "$BEFORE_DIR" || exit 1
