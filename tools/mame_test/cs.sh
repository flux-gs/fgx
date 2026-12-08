#!/bin/sh
# cs.sh -- an Uthernet (CS8900A) beside an Uthernet II (W5100), on the wire.
#
# The Uthernet's driver is the network modules' own (src/kernel/bsdnet/net/
# if_cs.c): the card has no interrupt and the kernel's boot scan does not know
# it.  One machine with one card shows it attach and take a lease (cscard).
# This shows frames crossing between the two chips, in a router that has one of
# each and to a host that has only the Uthernet.  It starts three machines:
#
#	csnear  10.77.0.2 --- 10.77.0.1 wz0  csrouter  cs0 10.77.1.1 --- 10.77.1.2  csfar
#	(Uthernet)            (Uthernet II)            (Uthernet)        (Uthernet II)
#
# The near host sends five echoes to the far one and fetches two pages from its
# httpd, one of 24 KB.  What the near host sends leaves by a CS8900A and enters
# the router by its W5100; the router sends it on by its CS8900A; and the
# answers come back the other way.  So each chip's driver receives and sends
# both on a host and in a router, and the large page puts some twenty full
# frames through each.
#
# NOT IN THE GATE, for forward.sh's reasons: the three machines find each other
# on the host's network, and nothing asks a DHCP server for anything.
#
# The three manifests skip unless FGX_CS_RIG is set, which is this script's
# doing: any one of them alone is a test of nothing.
#
# Usage: tools/mame_test/cs.sh        (run.py's environment, as for any test)
cd "$(dirname "$0")/../.." || exit 2
FGX_CS_RIG=1
export FGX_CS_RIG
log=${TMPDIR:-/tmp}/fgx_cs.$$
mkdir -p "$log" || exit 2
for t in csrouter csfar csnear
do
	python3 tools/mame_test/run.py --headless --no-state --fresh $t >"$log/$t.log" 2>&1 &
done
wait
rc=0
for t in csrouter csfar csnear
do
	echo "== $t"
	grep -E 'screen |passed|failed|[Ss]kipped' "$log/$t.log"
	grep -q '^1 passed, 0 failed' "$log/$t.log" || rc=1
done
[ $rc = 0 ] && echo "cs: ok" || echo "cs: FAILED (logs in $log)"
exit $rc
