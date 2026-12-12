#!/usr/bin/env python3
"""fgxmon40_check -- FGXmon turns 80-column text on and puts 40 back.

Bit 7 of RD80VID ($C01F), read while the 40-column menu is up, while FGXmon is
open and after Esc has returned to the menu: off, on, off.  The other bits are
the keyboard latch.  Exit 0 = pass, 1 = fail, 2 = inconclusive.
"""
import json
import pathlib
import sys

WANT = (("rd80_menu", 0), ("rd80_open", 1), ("rd80_back", 0))


def main(path):
    regs = json.loads(pathlib.Path(path).read_text()).get("memory", {})
    got = []
    for name, _ in WANT:
        hexes = "".join(str(regs.get(name, {}).get("hex", "")).split())
        if not hexes:
            print(f"fgxmon40: INCONCLUSIVE: no {name} in the dump")
            return 2
        got.append(int(hexes[:2], 16) >> 7)
    ok = got == [w for _, w in WANT]
    print(f"fgxmon40: {'PASS' if ok else 'FAIL'} (80-column text in the menu, "
          f"in FGXmon, in the menu again: {got}; want [0, 1, 0])")
    return 0 if ok else 1


if __name__ == "__main__":
    sys.exit(main(sys.argv[1]))
