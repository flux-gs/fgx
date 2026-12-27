#!/usr/bin/env bash
# SPDX-License-Identifier: BSD-2-Clause
# make_shows.sh [image] -- the disk with the shows' pictures, motion and music.
#
# What disk_src/usr/fgx/lib/shows holds is the whole of the volume.  /etc/rc knows
# the disk by /.fgxshows, and mounts it where the programs look, shows(5).
set -eu
cd "$(dirname "$0")/.."
IMG="${1:-disk/fgxshows.fs}"
FROM=disk_src/usr/fgx/lib/shows

cmds=$(mktemp) && ver=$(mktemp) && trap 'rm -f "$cmds" "$ver"' EXIT
git describe --tags --match 'v*' --always > "$ver" 2>/dev/null || echo unknown > "$ver"
printf 'put\t%s\t/.fgxshows\n' "$ver" > "$cmds"
(cd "$FROM" && find . -mindepth 1 -type d | sort) | while read -r d; do
	printf 'mkdir\t/%s\n' "${d#./}"
done >> "$cmds"
(cd "$FROM" && find . -type f ! -name '.*' ! -name '_FileInformation.txt' | sort) | while read -r f; do
	printf 'put\t%s\t/%s\n' "$FROM/${f#./}" "${f#./}"
done >> "$cmds"
grep -q '\.dat$' "$cmds" || { echo "make_shows: nothing in $FROM -- run ninja" >&2; exit 2; }

# Its files, an eighth more for their indirect blocks and for one more show, and the
# inodes; in whole megabytes.
kb=$(du -sk "$FROM" | cut -f1)
size=$(( (kb * 9 / 8 / 1024 + 1) * 1024 ))
rm -f "$IMG"
python3 tools/fgxfs.py mkfs "$IMG" --size "$size" > /dev/null
python3 tools/fgxfs.py batch "$IMG" < "$cmds" > /dev/null
python3 tools/fgxfs.py fsck "$IMG" | tail -1
