#!/bin/sh
# SPDX-License-Identifier: LicenseRef-zsh-1992
# FGX-Provenance: zsh 2.3.1, vendor/zsh-2.3.1/src/buildzsh, whose signals.h and
#   .c.pro rules these are.
#
# mkheaders.sh OUTDIR -- the files zsh's buildzsh and makefile generate:
#
#   NAME.pro    each source file's function prototypes, by the two sed
#               commands of the makefile's .c.pro rule
#   signals.h   the signal names and messages, in number order, from FGX's
#               <signal.h>
#
# buildzsh takes the signal names, in number order, from `csh -fc "kill -l"';
# here they are read from signal.h, and given buildzsh's messages.
set -eu
export LC_ALL=C
OUT=$1
ZSRC=vendor/zsh-2.3.1/src
for t in awk sed; do
  command -v "$t" >/dev/null || { echo "mkheaders: required tool '$t' not on PATH" >&2; exit 2; }
done
mkdir -p "$OUT"

for c in "$ZSRC"/*.c; do
  b=$(basename "$c" .c)
  sed -n '/\/\*\*\/$/{N;s/^\([^(]*\).*\/\*\*\/.\(.*\)/\1 DCLPROTO((\2))/p;}' "$c" |
    sed -e 's/;/,/g' -e 's/,))$/));/' -e 's/(({))$/((void));/' > "$OUT/$b.pro"
done

awk '
$1 == "#define" && $2 ~ /^SIG[A-Z0-9]*$/ && $3 ~ /^[1-9][0-9]*$/ {
	if (sig[$3] == "") {
		sig[$3] = substr($2, 4, 20)
		if (max < $3 + 0 && $3 < 60) max = $3 + 0
	}
}
function stopped(what) {
	print "#ifdef USE_SUSPENDED"
	printf "\t\"suspended%s\",\n", what
	print "#else"
	printf "\t\"stopped%s\",\n", what
	print "#endif"
}
END {
	m["HUP"] = "hangup"; m["INT"] = "interrupt"; m["QUIT"] = "quit"
	m["ILL"] = "illegal instruction"; m["TRAP"] = "trace trap"
	m["IOT"] = "IOT instruction"; m["ABRT"] = "abort"
	m["EMT"] = "EMT instruction"; m["FPE"] = "floating point exception"
	m["KILL"] = "killed"; m["BUS"] = "bus error"
	m["SEGV"] = "segmentation fault"; m["SYS"] = "bad system call"
	m["PIPE"] = "broken pipe"; m["TERM"] = "terminated"
	m["PWR"] = "power fail"; m["VTALRM"] = "virtual time alarm"
	m["CONT"] = "continued"; m["ALRM"] = "alarm"
	m["USR1"] = "user signal 1"; m["USR2"] = "user signal 2"
	m["CHLD"] = "death of child"; m["IO"] = "i/o ready"
	m["PROF"] = "profile signal"; m["WINCH"] = "window size changed"
	m["XCPU"] = "cpu limit exceeded"; m["XFSZ"] = "filesize limit exceeded"
	print "/* signals.h */"
	printf "#define SIGCOUNT %d\n\n#ifdef GLOBALS\n\n", max
	print "char *sigmsg[SIGCOUNT+2] = {"
	print "\t\"done\","
	for (i = 1; i <= max; i++) {
		n = (sig[i] == "") ? i "" : sig[i]
		if (n == "STOP") stopped(" (signal)")
		else if (n == "TSTP") stopped("")
		else if (n == "TTIN") stopped(" (tty input)")
		else if (n == "TTOU") stopped(" (tty output)")
		else if (n in m) printf "\t\"%s\",\n", m[n]
		else printf "\t\"SIG%s\",\n", n
	}
	print "\tNULL\n};\n"
	print "char *sigs[SIGCOUNT+4] = {"
	print "\t\"EXIT\","
	for (i = 1; i <= max; i++)
		printf "\t\"%s\",\n", (sig[i] == "") ? i "" : sig[i]
	print "\t\"ZERR\","
	print "\t\"DEBUG\","
	print "\tNULL\n};\n"
	print "#else\n"
	print "extern char *sigs[SIGCOUNT+4],*sigmsg[SIGCOUNT+2];\n"
	print "#endif"
}' toolchain/include/signal.h > "$OUT/signals.h"

n=$(cat "$OUT"/*.pro | wc -l)
[ "$n" -ge 500 ] || { echo "mkheaders: $n prototypes (expected >= 500)" >&2; exit 2; }
n=$(grep -c '^#define SIGCOUNT 3[01]$' "$OUT/signals.h" || true)
[ "$n" -eq 1 ] || { echo "mkheaders: signals.h has no SIGCOUNT of 30 or 31" >&2; exit 2; }
