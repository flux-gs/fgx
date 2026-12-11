#!/usr/bin/env python3
"""fgxdash_check -- the dashboard's panels, their frames and their numbers.

The test leaves `fgxdash 2' running, in the alternate screen (VT_TOP_ROW 0),
when the dump is taken.  On the screen:
  - each panel's title: SYSTEM, CPU, MEMORY, PROCESSES, and at 160 columns
    FILESYSTEMS and USERS too;
  - the first panel's corner, column 0 of row 0, an `l' marked as a
    line-drawing glyph (AttrBuf bit 7);
  - fgxdash itself among the processes, and at 160 columns sh too (80x25
    has room for the five busiest only);
  - at 160 columns, a filesystem mounted on `/';
  - MEMORY's physical figure equal to fgxfetch's, which the test ran just
    before: its `used / total KiB used' line is on the main screen the
    alternate screen saved (CON_ALT_CBUF, the console bank's $8000);
  - at least eight colors, the text's and the bars' together;
  - CPU idle above 0.0%: the dashboard waits its interval after each
    display, as systat's alarm does, so it does not keep the processor
    busy itself.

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
    mem = json.loads(pathlib.Path(path).read_text()).get("memory", {})
    if any(not mem.get(k, {}).get("hex") for k in ("char", "attr", "fg", "bg",
                                                   "saved")):
        print("fgxdash: INCONCLUSIVE: a memory region is missing")
        return 2
    char, attr, fg = (bytes.fromhex(mem[k]["hex"]) for k in ("char", "attr", "fg"))
    nrows = 45 if cols == 160 else 25
    rows = ["".join(chr(b & 0x7F) if 32 <= (b & 0x7F) < 127 else " "
                    for b in char[r * cols:(r + 1) * cols]) for r in range(nrows)]
    screen = "\n".join(rows)
    fails = []
    titles = ["SYSTEM", "CPU", "MEMORY", "PROCESSES"]
    if cols == 160:
        titles += ["FILESYSTEMS", "USERS"]
    for t in titles:
        if f" {t} " not in screen:
            fails.append(f"no {t} panel")
    if chr(char[0] & 0x7F) != "l" or not attr[0] & 0x80:
        fails.append(f"the corner is {chr(char[0] & 0x7F)!r} attribute "
                     f"{attr[0]:#04x}, not a line-drawing `l'")
    for p in ("fgxdash", "sh") if cols == 160 else ("fgxdash",):
        if not re.search(r"\b%s\b" % p, screen):
            fails.append(f"no {p} among the processes")
    if cols == 160 and not re.search(r"^ *. / +\w+ +\d+ KB", screen, re.M):
        fails.append("no filesystem mounted on /")
    def kb(label):
        m = re.search(label + r"\D*?(\d+) KB", screen)
        return int(m.group(1)) if m else None
    phys, used, free = kb("physical"), kb("in use"), kb("free")
    saved = "".join(chr(b & 0x7F) if 32 <= (b & 0x7F) < 127 else " "
                    for b in bytes.fromhex(mem["saved"]["hex"]))
    ff = re.search(r"(\d+) / (\d+) KiB used", saved)
    if None in (phys, used, free):
        fails.append(f"MEMORY: physical {phys}, in use {used}, free {free}")
    elif not ff:
        fails.append("no fgxfetch memory line on the saved main screen")
    elif int(ff.group(2)) != phys:
        fails.append(f"MEMORY: physical {phys} KB, fgxfetch says "
                     f"{ff.group(2)} KiB")
    idle = re.search(r"idle\D*?(\d+\.\d)%", screen)
    if not idle:
        fails.append("no CPU idle figure")
    elif float(idle.group(1)) <= 0.0:
        fails.append(f"CPU idle {idle.group(1)}%: the dashboard never waits")
    bg = bytes.fromhex(mem["bg"]["hex"])
    colors = ({fg[r * cols + c] for r in range(nrows) for c in range(cols)
               if chr(char[r * cols + c] & 0x7F) != " "}
              | {bg[r * cols + c] for r in range(nrows) for c in range(cols)})
    if len(colors) < 8:
        fails.append(f"{len(colors)} colors, want 8")
    if fails:
        print("fgxdash: FAIL " + "; ".join(fails))
        return 1
    print(f"fgxdash: PASS ({cols} columns: {', '.join(titles)}; physical "
          f"{phys} KB as fgxfetch says; idle {idle.group(1)}%; "
          f"{len(colors)} colors)")
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1] if len(sys.argv) > 1 else "dump.json"))
