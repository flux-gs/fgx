#!/bin/sh
# SPDX-License-Identifier: BSD-2-Clause
# release_notes.sh vX.Y.Z [CHANGELOG.md] -- print the description of that
# version's GitHub release.
# release_notes.sh main [COMMIT] -- print the description of the rolling
# `main-latest' pre-release, whose newest image is COMMIT's (default HEAD).
#
# A version's summary is the paragraph under its heading in CHANGELOG.md,
# which `release.sh --summary' writes; a section without one gives the same
# description less that paragraph.  The rolling pre-release has no section:
# its summary is the title of each pull request merged since the last
# version, read from the merge commits, so it needs the history and the tags.
set -eu
tag="${1:?usage: release_notes.sh vX.Y.Z [CHANGELOG.md] | main [COMMIT]}"
if [ "$tag" = main ]; then
	url="https://github.com/${GITHUB_REPOSITORY:-flux-gs/fgx}"
	sha="$(git rev-parse "${2:-HEAD}" | cut -c1-7)"
	last="$(git describe --tags --match 'v[0-9]*' --abbrev=0 "$sha")"
	# A merge's subject names the branch and its body starts with the pull
	# request's title.  The merge of a release branch is the release itself.
	merged="$(git log --first-parent --merges --reverse --format='%s%x09%b' "$last..$sha" |
		sed -n '/from [^ ]*\/release\/v/d; s/^Merge pull request \(#[0-9]*\) from [^	]*	\(.*\)$/- \2 (\1)/p')"

	echo "Bootable 32 MB hard-disk images for the Apple IIgs, built from the newest ${MAIN_KEEP:-3} commits on \`main\`.  The newest is \`fgx-main-$sha.fs\`.  \`fgx-shows-main-$sha.fs\` is a second disk with the pictures and music of the shows, which only a machine with an A2FPGA card can run."
	echo
	if [ -n "$merged" ]; then
		printf 'Merged since [%s](%s/releases/tag/%s):\n\n%s\n\n' "$last" "$url" "$last" "$merged"
		echo "Every change since then: [$last...$sha]($url/compare/$last...$sha)."
	else
		echo "Nothing has been merged since [$last]($url/releases/tag/$last)."
	fi
	echo
	echo "These builds are not tested: the emulator tests need an Apple IIgs ROM and do not run in CI.  For a tested image, take the release, [$last]($url/releases/tag/$last)."
	echo
	echo "FGX is under the BSD 2-Clause license; the components under other terms are listed in [LICENSE]($url/blob/$sha/LICENSE) and [docs/PROVENANCE.md]($url/blob/$sha/docs/PROVENANCE.md)."
	exit 0
fi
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

echo "Bootable 32 MB hard-disk image for the Apple IIgs: \`fgx-$v.fs\`.  \`fgx-shows-$v.fs\` is a second disk with the pictures and music of the shows, which only a machine with an A2FPGA card can run."
echo
[ -z "$summary" ] || printf '%s\n\n' "$summary"
echo "Every change since the previous release: [CHANGELOG.md]($url/blob/$tag/CHANGELOG.md#$anchor)."
echo
echo "FGX is under the BSD 2-Clause license; the components under other terms are listed in [LICENSE]($url/blob/$tag/LICENSE) and [docs/PROVENANCE.md]($url/blob/$tag/docs/PROVENANCE.md)."
