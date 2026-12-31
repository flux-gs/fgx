#!/usr/bin/env bash
# SPDX-License-Identifier: BSD-2-Clause
# make_games.sh IMAGE DIR... -- the disk with the games, games(5).
#
# Each DIR is a game, with its files as they are to be on the disk: `title', a
# line for its button on fdm(8)'s panel; `start', the script that play(6) runs;
# and whatever those want.  /etc/rc knows the disk by /.fgxgames, and mounts it on
# /usr/fgx/lib/games.  FGX itself has no game that needs this: the disk is made by
# whoever has the games.
set -eu
[ $# -ge 2 ] || { echo "usage: make_games.sh IMAGE DIR..." >&2; exit 2; }
IMG=$1; shift
FGXFS="$(cd "$(dirname "$0")" && pwd)/fgxfs.py"

cmds=$(mktemp) && mark=$(mktemp) && trap 'rm -f "$cmds" "$mark"' EXIT
date '+%Y-%m-%d' > "$mark"
printf 'put\t%s\t/.fgxgames\n' "$mark" > "$cmds"
kb=0
for dir in "$@"; do
	dir=$(cd "$dir" && pwd)
	name=$(basename "$dir")
	for f in title start; do
		[ -s "$dir/$f" ] || { echo "make_games: $dir has no $f" >&2; exit 2; }
	done
	printf 'mkdir\t/%s\n' "$name" >> "$cmds"
	(cd "$dir" && find . -mindepth 1 -type d | LC_ALL=C sort) | while read -r d; do
		printf 'mkdir\t/%s\n' "$name/${d#./}"
	done >> "$cmds"
	(cd "$dir" && find . -type f ! -name '.*' | LC_ALL=C sort) | while read -r f; do
		mode=644
		[ -x "$dir/$f" ] && mode=755
		printf 'put\t%s\t/%s\t%s\n' "$dir/${f#./}" "$name/${f#./}" "$mode"
	done >> "$cmds"
	kb=$((kb + $(du -sk "$dir" | cut -f1)))
done

# Their files, a sixteenth more for indirect blocks and the inodes; whole megabytes.
size=$(( (kb * 17 / 16 / 1024 + 1) * 1024 ))
[ "$size" -le 32000 ] || size=32000
rm -f "$IMG"
python3 "$FGXFS" mkfs "$IMG" --size "$size" > /dev/null
python3 "$FGXFS" batch "$IMG" < "$cmds" > /dev/null
python3 "$FGXFS" fsck "$IMG" | tail -1
