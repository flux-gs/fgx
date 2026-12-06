#!/bin/sh
# SPDX-License-Identifier: BSD-2-Clause AND MIT
# FGX-Provenance: pdksh 5.2.14 as ported to 2.11BSD,
#   vendor/pdpsrc/bsd/ksh/siglist.sh, whose sed expression and row rules
#   these are, under that port's LICENSE.txt.
# mkheaders.sh OUTDIR -- the two files ksh's makefile generates:
#
#   emacs.gen.out   the editing functions' numbers and declarations, by the
#                   vendored emacs-gen.sh from emacs.c
#   siglist.out     the rows of trap.c's sigtraps[], one per signal number,
#                   from siglist.2bsd.in and FGX's <signal.h>
#
# siglist.out is made here and not by the vendored siglist.sh, which sorts
# with `sort +4n', a form current sort(1) does not take, and preprocesses all
# of sh.h to learn the signal numbers.  The rows are the same: the signals
# FGX defines, in numeric order, the first name listed for a number winning,
# and a `Signal N' row for a number with no name.
set -eu
export LC_ALL=C
OUT=$1
KSRC=vendor/pdpsrc/bsd/ksh
for t in awk sed sort cc; do
  command -v "$t" >/dev/null || { echo "mkheaders: required tool '$t' not on PATH" >&2; exit 2; }
done
mkdir -p "$OUT"

sh "$KSRC/emacs-gen.sh" "$KSRC/emacs.c" > "$OUT/emacs.gen.out"

{ echo '#include <signal.h>'
  sed -e '/^[	 ]*#/d' -e '/^[	 ]*$/d' \
      -e 's/^[	 ]*\([^ 	][^ 	]*\)[	 ][	 ]*\(.*[^ 	]\)[ 	]*$/#ifdef SIG\1\
QwErTy SIG\1 \1 \2\
#endif/' "$KSRC/siglist.2bsd.in"
} | cc -E -nostdinc -Itoolchain/include -x c - \
  | sed -n 's/^QwErTy //p' \
  | awk '{ printf "%d %d %s", $1, NR, $2; for (i = 3; i <= NF; i++) printf " %s", $i; printf "\n" }' \
  | sort -n -k1,1 -k2,2 \
  | awk 'BEGIN { last = 0 }
	{ n = $1
	  if (n > 0 && n != last) {
	    while (++last < n)
	      printf "    { %d , NULL, \"Signal %d\" },\n", last, last
	    mess = $4; for (i = 5; i <= NF; i++) mess = mess " " $i
	    printf "    { %d , \"%s\", \"%s\" },\n", n, $3, mess
	  }
	}' > "$OUT/siglist.out"

n=$(grep -c '^#define XFUNC_' "$OUT/emacs.gen.out" || true)
[ "$n" -ge 40 ] || { echo "mkheaders: emacs.gen.out has $n functions (expected >= 40)" >&2; exit 2; }
n=$(grep -c '^    { [0-9]' "$OUT/siglist.out" || true)
[ "$n" -ge 20 ] || { echo "mkheaders: siglist.out has $n signals (expected >= 20)" >&2; exit 2; }
