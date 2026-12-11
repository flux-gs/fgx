#!/usr/bin/env python3
"""conquiet_check -- a console that is not on screen draws nothing.

The test writes to /dev/ttyv1 while the first console is on screen: a red
background, the alternate screen (Con_Clear) and a scroll inside a region
(Con_ScrollRegionUp).  None of it may reach the SHR.

Two verdicts, both required:
  1. conpaint_check.py's comparison: every character the first console's
     CharBuf shows has ink under it, and the pixels carry at most one inked
     cell the buffer does not account for (the cursor).
  2. Fewer than 10% of the SHR's bytes are $AA: the red background (SGR 41,
     palette slot 2) fills a cell with $AA in 640 mode.

Exit 0 = pass, 1 = fail, 2 = inconclusive.
"""
import json
import pathlib
import sys

sys.path.insert(0, str(pathlib.Path(__file__).resolve().parent))
import conpaint_check  # noqa: E402

RED_FILL = 0xAA
RED_LIMIT = 0.10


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
    print(f"conquiet: PASS ({red:.1%} red)")
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1]))
