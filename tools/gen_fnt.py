#!/usr/bin/env python3
"""Produce FGX FGXF v1 font files (.FNT).

An FGXF file is a 48-byte header and a glyph block whose form the header's
cell height (byte 6) decides:
  8   95 glyphs of 8 rows, ASCII $20-$7E: 760 bytes, 808 in all.  The
      console's own line-drawing glyphs complete it.
  16  126 glyphs of 16 rows: ASCII $20-$7E, then the DEC line-drawing set's
      31 glyphs for $60-$7E: 2,016 bytes, 2,064 in all.  For a display with
      8x16 cells.
A row is one byte, the leftmost pixel in bit 7.

Sources:
  --from-s   path/to/font_xxx.s      label pulled via --label (Font_XXX_ASCII)
  --from-c   path/to/fontNxM.c       Baron Williams column-oriented .c; width
                                     from --col-width
  --from-raw path/to/raw760.bin      raw 760-byte glyph block
  --from-bdf path/to/font.bdf        an 8x16 BDF font, glyphs by Unicode code
                                     point; one it lacks comes from
                                     --fallback-bdf, and each so taken is
                                     listed.  Writes the 16-row form.
  --emit-s PATH --s-label NAME       also the glyph block as Merlin32 DFB
                                     lines under NAME (a module's copy)

Header metadata (CLI):
  --name "Display Name"        16-byte field
  --author "Someone"           16-byte field
  --license "MIT"              8-byte field
  --cell-width N               1-byte field (informational)
  --cell-height N              1-byte field (informational, default 8)

Output:
  -o path/to/OUT.FNT
"""
import argparse
import pathlib
import re

MAGIC = b"FGXF"
VERSION = 1
HEADER_SIZE = 48
GLYPHS_SIZE = 760
FILE_SIZE = HEADER_SIZE + GLYPHS_SIZE  # 808

def pad(s, n):
    b = s.encode("latin-1")
    if len(b) > n:
        raise SystemExit(f"field value {s!r} too long (max {n} bytes)")
    return b + b"\x00" * (n - len(b))

def from_s(path, label):
    lines = pathlib.Path(path).read_text().splitlines()
    start = None
    end = None
    for i, line in enumerate(lines):
        stripped = line.strip()
        if stripped == label:
            start = i
            continue
        if start is not None:
            # End when a new label starts (another Font_*) or a banner comment.
            if re.match(r"^[A-Za-z_][A-Za-z0-9_]*\s*$", stripped) and stripped != label:
                end = i
                break
            if stripped.startswith(";====") or stripped.startswith(";----"):
                end = i
                break
    if start is None:
        raise SystemExit(f"label {label} not found in {path}")
    if end is None:
        end = len(lines)
    out = []
    for line in lines[start + 1:end]:
        s = line.strip()
        if not s.startswith("DFB"):
            continue
        for tok in s[3:].split(","):
            tok = tok.strip()
            if not tok:
                continue
            assert tok.startswith("$"), tok
            out.append(int(tok[1:], 16) & 0xFF)
    if len(out) != GLYPHS_SIZE:
        raise SystemExit(f"{label}: expected {GLYPHS_SIZE} bytes, got {len(out)}")
    return bytes(out)

def from_c(path, col_width):
    text = pathlib.Path(path).read_text()
    m = re.search(r"\{(.*?)\}\s*;", text, re.DOTALL)
    if not m:
        raise SystemExit(f"initializer not found in {path}")
    body = re.sub(r"//.*", "", m.group(1))
    body = re.sub(r"/\*.*?\*/", "", body, flags=re.DOTALL)
    nums = re.findall(r"0x[0-9A-Fa-f]+|-?\d+", body)
    vals = []
    for n in nums:
        if n.lower().startswith("0x"):
            vals.append(int(n, 16) & 0xFF)
        else:
            vals.append(int(n) & 0xFF)
    if len(vals) != 95 * col_width:
        raise SystemExit(f"expected {95*col_width} source bytes, got {len(vals)}")
    out = bytearray(95 * 8)
    for ch in range(95):
        cols = vals[ch*col_width:(ch+1)*col_width]
        for r in range(8):
            byte = 0
            for c, col in enumerate(cols):
                if (col >> r) & 1:
                    byte |= 1 << (7 - c)
            out[ch*8 + r] = byte
    return bytes(out)

# The DEC Special Graphics set's $60-$7E as Unicode (VT100: ESC ( 0).
DEC_GRAPHICS = (
    0x25C6, 0x2592, 0x2409, 0x240C, 0x240D, 0x240A, 0x00B0, 0x00B1,
    0x2424, 0x240B, 0x2518, 0x2510, 0x250C, 0x2514, 0x253C, 0x23BA,
    0x23BB, 0x2500, 0x23BC, 0x23BD, 0x251C, 0x2524, 0x2534, 0x252C,
    0x2502, 0x2264, 0x2265, 0x03C0, 0x2260, 0x00A3, 0x00B7)


def read_bdf(path):
    """{code point: 16 rows}, each glyph placed in its font's cell."""
    glyphs, enc, bbx, rows = {}, None, None, None
    fw = fh = fx = fy = None
    for line in pathlib.Path(path).read_text(encoding="latin-1").splitlines():
        f = line.split()
        if not f:
            continue
        if f[0] == "FONTBOUNDINGBOX":
            fw, fh, fx, fy = map(int, f[1:5])
            if (fw, fh) != (8, 16):
                raise SystemExit(f"{path}: cell {fw}x{fh}, want 8x16")
        elif f[0] == "ENCODING":
            enc = int(f[1])
        elif f[0] == "BBX":
            bbx = tuple(map(int, f[1:5]))
        elif f[0] == "BITMAP":
            rows = []
        elif f[0] == "ENDCHAR":
            w, h, x, y = bbx
            cell = [0] * 16
            top = (fh + fy) - (y + h)            # rows above the glyph's box
            for i, r in enumerate(rows):
                v = int(r, 16) >> (len(r) * 4 - 8) if len(r) > 2 else int(r, 16)
                if 0 <= top + i < 16:
                    cell[top + i] = (v >> x) & 0xFF
            glyphs[enc] = cell
            rows = None
        elif rows is not None:
            rows.append(f[0])
    return glyphs


def from_bdf(path, fallback):
    """The 16-row block: ASCII, then the line-drawing set."""
    main, extra = read_bdf(path), read_bdf(fallback) if fallback else {}
    out, taken = bytearray(), []
    for cp in list(range(0x20, 0x7F)) + list(DEC_GRAPHICS):
        if cp in main:
            out += bytes(main[cp])
        elif cp in extra:
            out += bytes(extra[cp])
            taken.append(f"U+{cp:04X}")
        else:
            raise SystemExit(f"U+{cp:04X} is in neither font")
    if taken:
        print(f"from {fallback}: {' '.join(taken)}")
    return bytes(out)


def emit_s(path, label, glyphs, cell_h, note):
    lines = [f"; GENERATED by tools/gen_fnt.py -- do not edit.  {note}",
             f"{label}"]
    for g in range(0, len(glyphs), cell_h):
        row = ",".join(f"${b:02X}" for b in glyphs[g:g + cell_h])
        lines.append(f"                DFB     {row}")
    pathlib.Path(path).write_text("\n".join(lines) + "\n")


def from_raw(path):
    data = pathlib.Path(path).read_bytes()
    if len(data) != GLYPHS_SIZE:
        raise SystemExit(f"{path}: expected {GLYPHS_SIZE} bytes, got {len(data)}")
    return data

def main():
    ap = argparse.ArgumentParser()
    src = ap.add_mutually_exclusive_group(required=True)
    src.add_argument("--from-s", metavar="PATH")
    src.add_argument("--from-c", metavar="PATH")
    src.add_argument("--from-raw", metavar="PATH")
    src.add_argument("--from-bdf", metavar="PATH")
    ap.add_argument("--fallback-bdf", metavar="PATH")
    ap.add_argument("--emit-s", metavar="PATH")
    ap.add_argument("--s-label", default="FontGlyphs16")
    ap.add_argument("--label", help="label name for --from-s")
    ap.add_argument("--col-width", type=int, help="source column count for --from-c")
    ap.add_argument("--name", required=True)
    ap.add_argument("--author", required=True)
    ap.add_argument("--license", required=True)
    ap.add_argument("--cell-width", type=int, required=True)
    ap.add_argument("--cell-height", type=int, default=8)
    ap.add_argument("-o", "--output", required=True)
    args = ap.parse_args()

    if args.from_s:
        if not args.label:
            raise SystemExit("--label required with --from-s")
        glyphs = from_s(args.from_s, args.label)
    elif args.from_c:
        if not args.col_width:
            raise SystemExit("--col-width required with --from-c")
        glyphs = from_c(args.from_c, args.col_width)
    elif args.from_bdf:
        glyphs = from_bdf(args.from_bdf, args.fallback_bdf)
        args.cell_height = 16
    else:
        glyphs = from_raw(args.from_raw)

    header = (
        MAGIC
        + bytes([VERSION, args.cell_width, args.cell_height, 0])
        + pad(args.name, 16)
        + pad(args.author, 16)
        + pad(args.license, 8)
    )
    assert len(header) == HEADER_SIZE, len(header)

    out_path = pathlib.Path(args.output)
    out_path.parent.mkdir(parents=True, exist_ok=True)
    out_path.write_bytes(header + glyphs)
    print(f"wrote {out_path} ({HEADER_SIZE + len(glyphs)} bytes)")
    if args.emit_s:
        emit_s(args.emit_s, args.s_label, glyphs, args.cell_height,
               f"{args.name}, {args.license}")

if __name__ == "__main__":
    main()
