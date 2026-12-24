# phase0.sh -- the Genesis-recomp Phase 0 measurements on a real IIgs.
# Run from the A2FPGA card's console as root:   sh /root/phase0.sh
# Every result is appended to /root/gxbench.csv (copy it off with
#   python3 tools/fgxfs.py cat IMAGE /root/gxbench.csv > hw.csv).
# On a real machine the times are the machine's own: no model is needed.
G=/usr/fgx/bin/gxbench
echo "== phase 0: timers"
$G t
echo "== CPU workload (checksums must be 0e26a70c for 20 units)"
$G c 20 0
$G c 20 1
$G c 200 0
$G c 200 1
echo "== transfers"
/testbin/busrate b >> /root/gxbench.csv
$G x null 2000 0
$G x stream 200 256
$G x stream 50 1024
$G x stream 12 4096
$G x stream8 400 256
$G x stream8 100 1024
$G x stream8 25 4096
$G x regs 400 64
$G x regs 100 512
$G x reads 400 64
$G x reads 100 512
$G x sprrun 400 1
$G x sprrun 200 16
$G x sprrun 60 80
$G x sprrun 30 160
$G x sprrun 20 256
$G x sprscat 400 1
$G x sprscat 100 16
$G x sprscat 20 80
$G x sprscat 10 160
$G x sprscat 6 256
$G x pattern 200 256
$G x pattern 60 1024
$G x pattern 30 2048
$G x fill 200 16
$G x fill 100 64
$G x fill 20 360
$G x copy 100 64
$G x copy 30 256
$G x overlap 100 64
$G x overlap 30 256
$G x keycopy 100 64
$G x keycopy 30 256
$G x vbl 120 0
$G x scroll 400 0
$G x palette 400 16
$G x palette 50 256
$G x audioraw 200 368
$G x audioraw 100 735
$G x audio 200 368
echo "== frame loop, one cost at a time (10 s each)"
$G f 600 0 0 0 0 0 0
$G f 600 80 100 0 0 0 0
$G f 600 160 100 0 0 0 0
$G f 600 256 100 0 0 0 0
$G f 600 80 25 0 0 0 0
$G f 600 80 50 0 0 0 0
$G f 600 80 50 0 23 0 0
$G f 600 80 50 0 23 768 0 1
$G f 600 80 50 0 23 768 368 1 16
$G f 600 80 50 1 23 768 368 1 16
$G f 600 80 50 0 23 2048 368 8 16
$G f 600 160 50 0 23 768 368 1 16
echo "== look, then press q: 15, 16, 17 sprites of 64x64 on one line"
echo "   expect 15, 16 and 16 colored blocks (the 17th is dropped)"
$G o 15 60
$G o 16 60
$G o 17 60
echo "== look, then press q: the geometry card, 1x boxed and 2x cropped"
$G g 0 60
$G g 1 60
echo "== ten-minute soak (press q to stop early)"
$G f 36000 80 50 0 23 768 368 1 16
echo "== the same with a background job"
(while true; do ls -lR / > /dev/null; done) &
BG=$!
$G f 3600 80 50 0 23 768 368 1 16
kill $BG
sync
echo "== done: /root/gxbench.csv"
