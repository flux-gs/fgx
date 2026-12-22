#!/usr/bin/env python3
"""The console font's power-on contents, from Apple's character set.

The font RAM holds 256 glyphs x 16 rows.  At power-on it is the first 256
characters of hdl/video/video.hex with every row doubled, so the 160x45 mode
is usable before a driver uploads a font of its own.

Writes:
  hdl/video/enhanced_text_font16.hex   simulation: 4096 bytes, one glyph a line
and prints the INIT_RAM_00..3F parameters of the two Gowin SDPB blocks that
hold it (glyphs $00-$7F, then $80-$FF).  Gowin maps address zero to the
least-significant byte of each 256-bit constant, so each 32-byte run is
written reversed.

  --check   compare the constants with indexed_framebuffer_720p.sv.
"""
import pathlib
import re
import sys

ROOT = pathlib.Path(__file__).resolve().parents[1]
FONT8 = ROOT / "hdl/video/video.hex"
FONT16 = ROOT / "hdl/video/enhanced_text_font16.hex"
FB = ROOT / "hdl/video/indexed_framebuffer_720p.sv"


def read_hex(path):
    return [int(tok, 16) for tok in path.read_text().split()]


def init_lines(block, indent):
    assert len(block) == 2048
    out = []
    for i in range(64):
        run = block[i * 32:(i + 1) * 32]
        value = "".join(f"{b:02X}" for b in reversed(run))
        out.append(f"{indent}.INIT_RAM_{i:02X}(256'h{value}),")
    out[-1] = out[-1].rstrip(",")
    return out


def main():
    font8 = read_hex(FONT8)[:2048]
    font16 = []
    for g in range(256):
        for r in range(8):
            row = font8[g * 8 + r]
            font16 += [row, row]
    if "--check" in sys.argv:
        want = re.findall(r"\.INIT_RAM_[0-9A-F]{2}\(256'h[0-9A-F]{64}\)",
                          FB.read_text())
        got = [ln.strip().rstrip(",") for block in (font16[:2048], font16[2048:])
               for ln in init_lines(block, "")]
        print("gen_font16_init: %s" % ("ok" if want == got else "FAIL"))
        return want != got
    FONT16.write_text("".join(
        " ".join(f"{b:02X}" for b in font16[g * 16:(g + 1) * 16]) + "\n"
        for g in range(256)))
    print(f"wrote {FONT16.relative_to(ROOT)}")
    for name, block in (("lo", font16[:2048]), ("hi", font16[2048:])):
        print(f"// text_font16_{name}_bram")
        print("\n".join(init_lines(block, "        ")))
    return 0


if __name__ == "__main__":
    sys.exit(main())
