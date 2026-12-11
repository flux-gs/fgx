#!/usr/bin/env python3
"""conquiet_check -- a console that is not on screen draws nothing.

The test writes to /dev/ttyv1 while the first console is on screen: a red
background, the alternate screen (Con_Clear) and a scroll inside a region
(Con_ScrollRegionUp).  None of it may reach the SHR.

Three verdicts, all required:
  1. conpaint_check.py's comparison: every character the first console's
     CharBuf shows has ink under it, and the pixels carry at most one inked
     cell the buffer does not account for (the cursor).
  2. Fewer than 10% of the SHR's bytes are $AA: the red background (SGR 41,
     palette slot 2) fills a cell with $AA in 640 mode.
  3. After CSI ?25l, no AttrBuf cell of the 25 rows on screen carries the
     inverse bit (bit 5) the drawn cursor sets.

Exit 0 = pass, 1 = fail, 2 = inconclusive.
"""
import json
import pathlib
import sys

sys.path.insert(0, str(pathlib.Path(__file__).resolve().parent))
import conpaint_check  # noqa: E402

RED_FILL = 0xAA
RED_LIMIT = 0.10
COLS, VIS_ROWS, BUF_ROWS = 80, 25, 100
ATTR_INVERSE = 0x20


def main(path):
    rc = conpaint_check.main(path)
    mem = json.loads(pathlib.Path(path).read_text()).get("memory", {})
    shr = mem.get("shr", {}).get("hex")
    if not shr:
        print("conquiet: INCONCLUSIVE: no shr region in the dump")
        return 2
    shr = bytes.fromhex(shr)
    red = shr.count(RED_FILL) / len(shr)
    if red >= RED_LIMIT:
        print(f"conquiet: FAIL: {red:.0%} of the SHR is the red background")
        return 1
    if rc != 0:
        print("conquiet: FAIL: the SHR no longer shows the first console")
        return rc
    attr = mem.get("vc0attr", {}).get("hex")
    top = mem.get("toprow", {}).get("hex")
    if not attr or not top:
        print("conquiet: INCONCLUSIVE: no vc0attr or toprow region")
        return 2
    attr = bytes.fromhex(attr)
    top = int.from_bytes(bytes.fromhex(top)[:2], "little")
    inv = []
    for v in range(VIS_ROWS):
        ring = (top + v) % BUF_ROWS
        row = attr[ring * COLS:(ring + 1) * COLS]
        inv += [(v, c) for c, a in enumerate(row) if a & ATTR_INVERSE]
    if inv:
        print(f"conquiet: FAIL: the cursor is drawn after ?25l at {inv[:3]}")
        return 1
    print(f"conquiet: PASS ({red:.1%} red)")
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1]))
