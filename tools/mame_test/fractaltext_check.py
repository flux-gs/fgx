#!/usr/bin/env python3
"""fractaltext_check -- fractal -t draws the Mandelbrot set in the cells.

`fractal -t --once' draws the home view on the screen and exits: every row
but the last two is the picture, the next is the status line, and the shell
takes the last.  The status line names the type and the real step in Q9
(`step N'); the home view is centered on -0.5+0i with the imaginary step
twice the real one, so the cell over a value c is
    x = (Re c + 0.5) / step + cols/2,  y = Im c / (2 step) + rows/2
with values in Q9 (512 = 1.0) and rows the picture's rows.

Checked, on the screen rows the console's VT_TOP_ROW gives:
  - the status line reads `mandel' and `step N' and fits the width, and
    when --once is the last thing the test ran (no `fractal:' line below
    it) it is the screen's second-last row: nothing scrolled;
  - when the test's explorer runs zoomed once (`fractal: mandel ... step M'
    on the screen), M is half the home step N;
  - the cell over c = -0.2+0i, inside the main cardioid, is the interior
    color, and the cells over c = 0.6+0i and -2.2+0i, outside, are not it;
  - the picture holds more than sixteen distinct backgrounds on a 256-color
    display -- more than the SHR's whole palette -- and at least three on
    the SHR's, which folds to four a row;
  - for a test run on the card, card.png holds more than sixteen colors.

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
    need = ("char", "bg", "toprow", "bufrows", "visrows")
    if any(not mem.get(k, {}).get("hex") for k in need):
        print("fractaltext: INCONCLUSIVE: a memory region is missing")
        return 2
    char = bytes.fromhex(mem["char"]["hex"])
    bg = bytes.fromhex(mem["bg"]["hex"])
    word = lambda k: int.from_bytes(bytes.fromhex(mem[k]["hex"])[:2], "little")
    top, nbuf, vis = word("toprow"), word("bufrows"), word("visrows")

    def ring(y):                        # screen row -> ring row
        return (top + y) % nbuf

    def text(y):
        o = ring(y) * cols
        return "".join(chr(b & 0x7F) if 32 <= (b & 0x7F) < 127 else " "
                       for b in char[o:o + cols])

    def back(x, y):
        return bg[ring(y) * cols + x]

    srow = next((y for y in range(vis) if "mandel" in text(y)
                 and "step" in text(y)), None)
    fails = []
    if srow is None:
        print("fractaltext: FAIL no status line with `mandel' and `step'")
        return 1
    m = re.search(r"step (\d+)", text(srow))
    step = int(m.group(1)) if m else 0
    rows = srow                         # picture rows 0 .. srow-1
    if len(text(srow).rstrip()) >= cols:
        fails.append("the status line fills the width")
    last = not any("fractal:" in text(y) for y in range(srow + 1, vis))
    if last and srow != vis - 2:
        fails.append(f"the status line is on row {srow}, want {vis - 2}: "
                     f"the picture scrolled")
    for y in range(vis):
        z = re.search(r"fractal: mandel at .*, step (\d+)", text(y))
        if z and step and int(z.group(1)) * 2 != step:
            fails.append(f"zoomed once, the step is {z.group(1)}, want "
                         f"{step // 2}")
    if step <= 0:
        fails.append(f"status line has no step: {text(srow).strip()!r}")
    else:
        def cell(re_q9, im_q9):
            x = (re_q9 + 256) // step + cols // 2
            y = im_q9 // (2 * step) + rows // 2
            return back(x, y)
        inside = cell(-102, 0)
        for c, q9 in (("0.6+0i", 307), ("-2.2+0i", -1126)):
            if cell(q9, 0) == inside:
                fails.append(f"the cell over {c} is the interior's color "
                             f"{inside}")
        colors = {back(x, y) for y in range(rows) for x in range(cols)}
        want = 17 if cols == 160 else 3
        if len(colors) < want:
            fails.append(f"{len(colors)} distinct backgrounds, want {want}")
    png = pathlib.Path(path).with_name("card.png")
    if cols == 160:
        if not png.exists():
            fails.append("no card.png")
        else:
            from PIL import Image
            im = Image.open(png).convert("RGB")
            n = len(set(getattr(im, "get_flattened_data", im.getdata)()))
            if n < 17:
                fails.append(f"card.png has {n} colors, want more than 16")
    if fails:
        print("fractaltext: FAIL " + "; ".join(fails))
        return 1
    print(f"fractaltext: PASS ({cols} columns, step {step}, "
          f"{len(colors)} backgrounds, the set's interior where it belongs)")
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1] if len(sys.argv) > 1 else "dump.json"))
