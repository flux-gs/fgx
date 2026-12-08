#!/bin/sh
# SPDX-License-Identifier: BSD-2-Clause
# release_notes.sh vX.Y.Z [CHANGELOG.md] -- print the description of that
# version's GitHub release.
#
# The summary is the paragraph under the version's heading in CHANGELOG.md,
# which `release.sh --summary' writes; a section without one gives the same
# description less that paragraph.
set -eu
tag="${1:?usage: release_notes.sh vX.Y.Z [CHANGELOG.md]}"
cl="${2:-$(dirname "$0")/../CHANGELOG.md}"
v="${tag#v}"
url="https://github.com/${GITHUB_REPOSITORY:-flux-gs/fgx}"

date="$(awk -v h="[$v]" '$1 == "##" && $2 == h { print $4; exit }' "$cl")"
[ -n "$date" ] || { echo "release_notes.sh: no [$v] section in $cl" >&2; exit 1; }
summary="$(awk -v h="[$v]" '
	$1 == "##" && $2 == h { f = 1; next }
	f && /^(## |### |- )/ { exit }
	f && NF' "$cl" | paste -sd' ' -)"

# GitHub's anchor for the heading `## [X.Y.Z] - DATE'.
anchor="$(printf '%s' "$v" | tr -d .)---$date"

echo "Bootable 32 MB hard-disk image for the Apple IIgs: \`fgx-$v.fs\`."
echo
[ -z "$summary" ] || printf '%s\n\n' "$summary"
echo "Every change since the previous release: [CHANGELOG.md]($url/blob/$tag/CHANGELOG.md#$anchor)."
echo
echo "FGX is under the BSD 2-Clause license; the components under other terms are listed in [LICENSE]($url/blob/$tag/LICENSE) and [docs/PROVENANCE.md]($url/blob/$tag/docs/PROVENANCE.md)."
