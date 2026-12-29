#!/bin/sh
# https.sh -- wget(1) by https in MAME: the card's TLS is cardmcud's, on this Mac, and so is the
# server.  MAME has to be one with a2fpga/emulation's card, as $MAME; the network is as for
# nfsdrop.  With A2FPGA_MCU_LOSS=15 in the environment one answer of the card's in 15 is lost or
# damaged, and everything has to be as good.  NOT IN THE GATE.
cd "$(dirname "$0")/../.." || exit 2
d=build/httpsfake
A2FPGA_TLS=${TMPDIR:-/tmp}/fgx_tls.$$
export A2FPGA_TLS
make -s -C a2fpga/mcu -j8 build/cardmcud || exit 2
[ -f $d/roots ] || python3 tools/mame_test/httpsfake.py --make $d || exit 2
python3 tools/mame_test/httpsfake.py --serve $d --socket "$A2FPGA_TLS" --mcu a2fpga/mcu/build/cardmcud >$d/log 2>&1 &
i=0
while [ ! -S "$A2FPGA_TLS" ] && [ $i -lt 50 ]; do sleep 0.1; i=$((i + 1)); done
python3 tools/mame_test/run.py --fresh --no-state https
rc=$?
kill $! 2>/dev/null
exit $rc
