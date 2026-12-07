#!/bin/sh
# forward.sh -- IPv4 forwarding between two Uthernet II cards, on the wire.
#
# One machine cannot show this.  A packet the stack forwards came in by one
# card from somewhere and leaves by the other for somewhere else, so there have
# to be two other machines, and run.py boots one.  This starts three at once:
#
#	fwdnear  10.77.0.2 --- 10.77.0.1 wz0  fwdrouter  wz1 10.77.1.1 --- 10.77.1.2  fwdfar
#
# The router has cards in slots 1 and 2.  Each host has one card and the router
# as its default route, and the near host sends five echoes to the far one.
# Neither host has a route to the other's network but through the router, so
# an answer is a request the router took in on wz0 and sent on wz1 and a reply
# it took in on wz1 and sent on wz0.  `ttl=254' is the needle: the far host
# sends its reply at 255 and one router takes one off.
#
# NOT IN THE GATE.  The three machines find each other on the host's network:
# MAME's network device has to carry frames between its instances, as Ample's
# vmnet does.  Nothing asks a DHCP server for anything -- each machine's
# /etc/netstart is staged with its address in it -- and the addresses are on
# networks of their own, so what the LAN sees is ARP for hosts it does not have.
#
# The three manifests skip unless FGX_FORWARD_RIG is set, which is this
# script's doing: any one of them alone is a test of nothing.  The router and
# the far host only wait, for longer than the near host takes; their own
# assertions are that they came up as configured and were still up at the end.
#
# Usage: tools/mame_test/forward.sh        (run.py's environment, as for any test)
cd "$(dirname "$0")/../.." || exit 2
FGX_FORWARD_RIG=1
export FGX_FORWARD_RIG
log=${TMPDIR:-/tmp}/fgx_forward.$$
mkdir -p "$log" || exit 2
for t in fwdrouter fwdfar fwdnear
do
	python3 tools/mame_test/run.py --headless --no-state --fresh $t >"$log/$t.log" 2>&1 &
done
wait
rc=0
for t in fwdrouter fwdfar fwdnear
do
	echo "== $t"
	grep -E 'screen |passed|failed|[Ss]kipped' "$log/$t.log"
	grep -q '^1 passed, 0 failed' "$log/$t.log" || rc=1
done
[ $rc = 0 ] && echo "forward: ok" || echo "forward: FAILED (logs in $log)"
exit $rc
