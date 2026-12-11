#!/usr/bin/env python3
"""altkeep_check -- the screen an alternate-screen session leaves is back.

The test prints L1 .. LN, so the screen has scrolled and its rows sit
anywhere in the console's ring, then runs a session in the alternate screen
(?1049h) that clears it (CSI 2 J) and scrolls it with lines A1 ...; then
?1049l.  The rows on screen afterwards, read through VT_TOP_ROW, must hold the
L lines as they were: consecutive, ending at LN, nearly a screen of them,
and no line of the session's (A or B lines).  Every fifth L line is bold red
on blue: its first cell has AttrBuf's bold bit, foreground 1 and background
4, so each of the four arrays the save copies is held to it.  At 160
columns the screen must also have wrapped the ring's end (VT_TOP_ROW plus
the rows on screen past the ring's rows), so the copy's second part ran.

Exit 0 = pass, 1 = fail, 2 = inconclusive.
"""
import json
import pathlib
import re
import sys

ROOT = pathlib.Path(__file__).resolve().parents[2]


def main(path):
    name = pathlib.Path(path).parent.name.removeprefix("fgx_test_")
    man = json.loads((ROOT / "tools/mame_test/tests" / f"{name}.json").read_text())
    cols = man.get("console_cols", 80)
    last = int(re.search(r"head -(\d+)", man["post_commands"][0]).group(1))
    mem = json.loads(pathlib.Path(path).read_text()).get("memory", {})
    if any(not mem.get(k, {}).get("hex") for k in ("char", "toprow", "bufrows",
                                                   "visrows", "attr", "fg",
                                                   "bg")):
        print("altkeep: INCONCLUSIVE: a memory region is missing")
        return 2
    char = bytes.fromhex(mem["char"]["hex"])
    attr, fg, bg = (bytes.fromhex(mem[k]["hex"]) for k in ("attr", "fg", "bg"))
    word = lambda k: int.from_bytes(bytes.fromhex(mem[k]["hex"])[:2], "little")
    top, nbuf, vis = word("toprow"), word("bufrows"), word("visrows")
    rows, offs = [], []
    for y in range(vis):
        o = ((top + y) % nbuf) * cols
        offs.append(o)
        rows.append("".join(chr(b & 0x7F) if 32 <= (b & 0x7F) < 127 else " "
                            for b in char[o:o + cols]).rstrip())
    ls = [int(m.group(1)) for r in rows if (m := re.fullmatch(r"L(\d+)", r))]
    alts = [r for r in rows if re.fullmatch(r"[AB]\d+", r)]
    fails = []
    if alts:
        fails.append(f"{len(alts)} alternate-screen lines on the main screen")
    if not ls or ls[-1] != last:
        fails.append(f"the L lines end at {ls[-1] if ls else None}, want "
                     f"L{last}")
    gaps = [b for a, b in zip(ls, ls[1:]) if b != a + 1]
    if gaps:
        fails.append(f"the L lines skip before {gaps[:5]}")
    if len(ls) < vis - 6:
        fails.append(f"{len(ls)} L lines on a {vis}-row screen")
    for y, r in enumerate(rows):
        m = re.fullmatch(r"L(\d+)", r)
        if m and int(m.group(1)) % 5 == 0:
            o = offs[y]
            if not attr[o] & 0x10 or fg[o] != 1 or bg[o] != 4:
                fails.append(f"{r} is attribute {attr[o]:#04x} fg {fg[o]} bg "
                             f"{bg[o]}, want bold, 1 on 4")
                break
    if cols == 160 and top + vis <= nbuf:
        fails.append(f"the screen (top {top}, {vis} rows) did not wrap the "
                     f"{nbuf}-row ring: the copy's second part never ran")
    if fails:
        print("altkeep: FAIL " + "; ".join(fails) + f" (top {top}, rows "
              f"{[r[:6] for r in rows]})")
        return 1
    print(f"altkeep: PASS (L{ls[0]}..L{ls[-1]} on screen after the "
          f"alternate screen, top {top})")
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1] if len(sys.argv) > 1 else "dump.json"))
