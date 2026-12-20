#!/bin/sh
# Review changes, then stage, commit, and push the current branch to origin.
# Aborts when there are no changes or no commit message is entered.
# Usage: ./pushDotfiles.sh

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
	cd "$BEFORE_DIR" || exit 1
	exit 0
fi

git status
if confirm "Commit and push these files?"; then
	printf "Please input commit message : "
	IFS= read -r msg
	if [ -z "$msg" ]; then
		echo "Aborted: commit message is empty." >&2
		cd "$BEFORE_DIR" || exit 1
		exit 1
	fi

	branch=$(git rev-parse --abbrev-ref HEAD)
	if [ -z "$branch" ] || [ "$branch" = "HEAD" ]; then
		echo "Aborted: cannot determine the current branch." >&2
		cd "$BEFORE_DIR" || exit 1
		exit 1
	fi

	git add --all &&
		git commit -m "$msg" &&
		git push origin "$branch"
	status=$?
	if [ "$status" -ne 0 ]; then
		echo "Commit or push failed." >&2
		cd "$BEFORE_DIR" || exit 1
		exit "$status"
	fi
fi

cd "$BEFORE_DIR" || exit 1
