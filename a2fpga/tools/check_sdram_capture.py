#!/usr/bin/env python3
"""Check that SDRAM read data is captured in the I/O cells.

usage: tools/check_sdram_capture.py <board>_post_route.sdf

The SDC cannot constrain the path from the SDRAM's data pins to the first
register, so the timing report says nothing about it.  Routed through the
fabric it takes a different time in every build, against a margin of a
nanosecond or two.  This fails unless every IO_sdram_dq pin feeds exactly one
register over a net of MAX_NET ns or less at the slow corner: that is what an
I/O-cell register looks like in the delay file.

Write the delay file by adding "set_option -gen_sdf 1" before "run all" in
gw_sh; it lands in impl/pnr/.
"""
import collections
import re
import sys

MAX_NET = 0.5

if len(sys.argv) != 2:
    sys.exit(__doc__)
text = open(sys.argv[1]).read().replace("\\", "")
nets = collections.defaultdict(list)
for bit, sink, slow in re.findall(
        r"\(INTERCONNECT IO_sdram_dq\S*?(\d+)\S*iobuf\]?/O (\S+) "
        r"\([\d.]+:[\d.]+:([\d.]+)\)", text):
    nets[int(bit)].append((float(slow), sink))
if sorted(nets) != list(range(32)):
    sys.exit("FAIL: found %d of 32 SDRAM data inputs in the delay file" % len(nets))
bad = {b: v for b, v in nets.items() if len(v) != 1 or max(v)[0] > MAX_NET}
slow, bit = max((max(v)[0], b) for b, v in nets.items())
print("slowest SDRAM data net: bit %d, %.2f ns; %d of 32 bits not captured in "
      "the I/O cell" % (bit, slow, len(bad)))
sys.exit("FAIL" if bad else 0)
