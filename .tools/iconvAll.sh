#!/usr/bin/env bash
# Convert files matching glob patterns from one encoding to another.
# Defaults: SJIS -> UTF8. Each file is converted via a temporary file and is
# left unchanged if conversion fails.
# Usage: iconvAll.sh [OPTIONS] PATTERN [PATTERN...]
#        iconvAll.sh --help
set -u

PROGNAME=$(basename "$0")

# Defaults
FROMCODE='SJIS'
TOCODE='UTF8'

usage() {
	cat <<EOF
Usage: $PROGNAME [OPTIONS] PATTERN [PATTERN...]
Convert files matching PATTERN from FROMCODE to TOCODE with iconv.

Options:
  -h, --help             Show this help and exit
  -f, --from-code CODE   Source encoding (default: SJIS)
  -t, --to-code CODE     Destination encoding (default: UTF8)
EOF
}

while [ $# -gt 0 ]; do
	case "$1" in
		-h|--help)
			usage
			exit 0
			;;
		-f|--from-code)
			if [ $# -lt 2 ]; then
				echo "$PROGNAME: option requires an argument -- $1" >&2
				exit 1
			fi
			FROMCODE=$2
			shift 2
			;;
		--from-code=*)
			FROMCODE=${1#*=}
			shift
			;;
		-t|--to-code)
			if [ $# -lt 2 ]; then
				echo "$PROGNAME: option requires an argument -- $1" >&2
				exit 1
			fi
			TOCODE=$2
			shift 2
			;;
		--to-code=*)
			TOCODE=${1#*=}
			shift
			;;
		--)
			shift
			break
			;;
		-?*)
			echo "$PROGNAME: illegal option -- $1" >&2
			usage >&2
			exit 1
			;;
		*)
			break
			;;
	esac
done

if [ $# -eq 0 ]; then
	echo "$PROGNAME: too few arguments" >&2
	echo "Try '$PROGNAME --help' for more information." >&2
	exit 1
fi

files=()
for pattern in "$@"; do
	if [ -f "$pattern" ]; then
		files+=("$pattern")
	else
		while IFS= read -r match; do
			if [ -n "$match" ]; then
				files+=("$match")
			fi
		done < <(compgen -G "$pattern" || true)
	fi
done

if [ ${#files[@]} -eq 0 ]; then
	echo "$PROGNAME: no files matched" >&2
	exit 1
fi

status=0
for f in "${files[@]}"; do
	tmp="${f}.tmp.$$"
	if iconv -f "$FROMCODE" -t "$TOCODE" < "$f" > "$tmp" && mv -- "$tmp" "$f"; then
		echo "Converted: $f"
	else
		rm -f -- "$tmp"
		echo "$PROGNAME: failed to convert: $f" >&2
		status=1
	fi
done

exit "$status"
