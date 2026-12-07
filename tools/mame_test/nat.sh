#!/bin/sh
# nat.sh -- address translation on an outside interface, on the wire.
#
# Like forward.sh, and for its reason: what is translated came in by one card
# from one machine and leaves by the other for another.  This starts three:
#
#	natnear  10.77.0.2 --- 10.77.0.1 wz0  natrouter  wz1 10.77.1.1 --- 10.77.1.2  natfar
#	(inside)                                   nat                    (outside)
#
# The router has cards in slots 1 and 2 and `nat' on wz1 (ifconfig(8)).  The
# inside host has the router as its default route.  THE OUTSIDE HOST HAS NO
# ROUTE BUT TO ITS OWN NETWORK, so it cannot answer 10.77.0.2 and without the
# translation nothing here comes back at all: forward.sh's far host has a
# default route for exactly that.  The inside host sends five echoes, fetches
# two pages from the outside host's httpd and asks its ntpd for its peers, so
# ICMP, TCP and UDP each go out as from 10.77.1.1 and have an answer given
# back.  The outside host's httpd log is the other half: it names its client,
# and the client it names is the router.
#
# NOT IN THE GATE, for forward.sh's reason: the three machines find each other
# on the host's network.  Nothing asks a DHCP server for anything, and the
# addresses are on networks of their own.
#
# The three manifests skip unless FGX_NAT_RIG is set, which is this script's
# doing: any one of them alone is a test of nothing.
#
# Usage: tools/mame_test/nat.sh            (run.py's environment, as for any test)
cd "$(dirname "$0")/../.." || exit 2
FGX_NAT_RIG=1
export FGX_NAT_RIG
log=${TMPDIR:-/tmp}/fgx_nat.$$
mkdir -p "$log" || exit 2
for t in natrouter natfar natnear
do
	python3 tools/mame_test/run.py --headless --no-state --fresh $t >"$log/$t.log" 2>&1 &
done
wait
rc=0
for t in natrouter natfar natnear
do
	echo "== $t"
	grep -E 'screen |passed|failed|[Ss]kipped' "$log/$t.log"
	grep -q '^1 passed, 0 failed' "$log/$t.log" || rc=1
done
[ $rc = 0 ] && echo "nat: ok" || echo "nat: FAILED (logs in $log)"
exit $rc
