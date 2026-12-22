#!/bin/sh
# sdiff_oracle.sh -- the expected outputs for the sdiff test, from the
# UPSTREAM program: vendor/SunOS-4.1.3/usr.bin/sdiff.c compiled for the host,
# unedited.  The shim only renames upstream's remove() (the host's stdio
# declares one) and gives its mktemp() a writable copy of the template.
# Writes tools/mame_test/fixtures/sdiff/o1..o5 and m.  Re-run after changing
# the fixtures; the FGX port must match these byte for byte.
set -e
R=$(cd "$(dirname "$0")/../.." && pwd)
F=$R/tools/mame_test/fixtures/sdiff
T=$(mktemp -d)
cat > "$T/shim.h" <<'SHIM'
#include <stdio.h>
#define remove sdiff_remove
#define mktemp sdiff_mktemp
char *sdiff_mktemp();
SHIM
cat > "$T/shim.c" <<'SHIM'
#include <stdlib.h>
#include <string.h>
#include <unistd.h>
char *sdiff_mktemp(char *t) { char *s = strdup(t); close(mkstemp(s)); return s; }
SHIM
cc -w -std=gnu89 -include "$T/shim.h" -o "$T/sdiff" \
    "$R/vendor/SunOS-4.1.3/usr.bin/sdiff.c" "$T/shim.c"
cd "$F"
"$T/sdiff" -w 80 a.txt b.txt > o1 || true
"$T/sdiff" -s -w 80 a.txt b.txt > o2 || true
"$T/sdiff" -l -w 80 a.txt b.txt > o3 || true
"$T/sdiff" -w 80 e.txt b.txt > o4 || true
"$T/sdiff" -w 80 a.txt a.txt > o5 || true
printf 'l\nr\nl\n' | "$T/sdiff" -o m -w 80 a.txt b.txt > /dev/null || true
rm -rf "$T"
ls -l o1 o2 o3 o4 o5 m
