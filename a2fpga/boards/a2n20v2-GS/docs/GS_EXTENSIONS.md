# A2N20v2-GS Graphics and DOC Extensions

The lean A2N20v2-GS build provides HDMI graphics, the Apple speaker, and an
independent ES5503-compatible DOC. SuperSprite/F18A, Mockingboard, and the
Super Serial Card are disabled by default.

All extension registers use slot 3 device space. This matches the Video
Overlay Card convention and the ROM 00/01 requirement that A2N20v2-GS be
installed in slot 3. Because operating-system slot drivers can also access
this range, the A2FPGA extension window is locked and electrically silent by
default, apart from a four-byte identity signature.

## Locked extension-window protocol

The indexed, enhanced-text, VOC, attribute, and alternate card-DOC registers
at `$C0B0-$C0BF` do not respond until software writes this exact key to
`$C0BE`:

```text
$C0BE <- $00    ; idempotent: close a previously open window
$C0BE <- $A2
$C0BE <- $5A
$C0BE <- $C3    ; extension access is now enabled
```

The initial zero is ignored when the window is already locked. If it was
open, the zero is delivered to indexed status first—disarming enhanced-text
E1 capture—and then closes it. A partial key expires after 4096 54MHz logic
clocks.

While locked, the card:

- drives only the identity signature: reads of `$C0B0-$C0B3` return
  `$41 $32 $46 $47` (`A2FG`), and every other read from `$C0B0-$C0BF` is
  left undriven;
- ignores writes to indexed, VOC, and alternate card-DOC registers;
- ignores the enhanced-text `$C800-$CFFF` aperture;
- disables private E0/E1 color and attribute capture; and
- retains already-latched display state and drains already-accepted SDRAM
  work.

### Read-only detection

Software identifies the card without writing to slot 3: read `$C0B0-$C0B3`
with 8-bit loads, read them again, and accept the card only if both reads
return exactly `A2FG`. A single byte is not enough, because a floating bus
returns video data. Only after a match should software send the unlock key.
While the window is open, `$C0B0-$C0B3` are the ordinary registers, so a
probe made with the window left open reports the card absent; close it (or
press Reset) before probing again.

Write `$00` to `$C0BE` to close the window. Any later extension operation must
send the full key again. Software must close it before every ProDOS MLI call,
firmware/slot operation, or return to the operating system. Apple Reset also
closes it unconditionally.

The motherboard IIgs DOC window at `$C03C-$C03F` is independent. Native DOC
observation, when enabled at build time, does not require this key; only the
alternate card-DOC window at `$C0B8-$C0BB` is guarded.

All register descriptions and examples below assume the window has already
been unlocked.

## Operating-system driver guide

This section is for an operating system that owns the card for its whole
uptime, such as a console driver. `CARDID.SYSTEM` (`software/a2fpga_tests/src/
cardid.s`) is the reference probe and `CONSOLE.SYSTEM` (`console.s`) the
reference console exerciser.

**Detection** (never writes to slot 3 unless the card is present):

1. With 8-bit loads, read `$C0B0-$C0B3` twice. Both passes must return
   `A2FG` exactly. Anything else: no card; stop.
2. Disable interrupts, send the unlock key (`$C0BE <- $00,$A2,$5A,$C3`).
3. Set the register-file index to `$0000` and read the identity block:
   format version at `$0004`, then the build timestamp, feature bitmap and
   mode table. Use the table offset (`$0005`), mode count (`$000F`) and entry
   size (`$0010`) rather than constants, and skip fields you don't know.
4. Re-enable interrupts. Keep the window open or close it (`$C0BE <- $00`).

A probe made while the window is already open (for example after reloading a
driver without a Reset) sees ordinary registers at `$C0B0-$C0B3` and reports
the card absent. Close the window, or press Reset, before probing again.

**Interrupts.** Everything the card does is reached through multi-access
sequences: the unlock key, index-then-data register access, and the four
cell bytes. Run each sequence with interrupts disabled (`spltty()` or `SEI`),
or make sure no interrupt handler touches the card. The unlock key also
expires after about 76 µs (4096 clocks at 54 MHz), which an interrupt handler
could exceed. Use 8-bit accesses: a 16-bit load or store of `$C0BD` also
touches `$C0BE`. Use only plain absolute or long `LDA`/`STA` on `$C0BD`:
read-modify-write instructions such as `INC`, `ASL` or `TSB` both read and
write it, advancing the index twice.

**Leaving the window open.** A resident OS may keep the window open for its
whole uptime. Close it before anything that might access slot 3's device
space (`$C0B0-$C0BF`) or `$C800-$CFFF`, such as launching other software,
calling slot-3 firmware, or rebooting. SmartPort calls to other slots do not
touch it. Apple Reset always closes the window and returns HDMI to normal IIgs
video.

**Console use.**

- Select a text format by writing `$C0B0` (for example `$8B` for 80x45 with
  page 0 shown and drawn). A mode numbered 8 or above in the mode table is an
  extended mode: write its number to `$010A`, then enable format `111`
  (`$8F`). Mode 8 is 160x45 in 8x16 cells at 1x. Load the 256-entry palette at
  index `$0200`. An
  xterm 256-color table quantized to RGB444 is in
  `software/a2fpga_tests/src/xterm256.inc`.
- Clear the screen through the streaming port (`$C0B2`), or with the cell
  fill where feature bit 13 is set, then use the single-cell write for every
  later update: set `CELL_COL`/`CELL_ROW` once and write four bytes per
  character. A run of identical cells -- the blank end of a line -- is one
  cell and a fill.
- Map terminal attributes to cell flag bits: bold 3, underline 4, inverse 5,
  blink 6. Colors are the cell's foreground and background indices.
- Scroll the whole screen by advancing `SCROLL_ORIGIN` and clearing the new
  bottom screen row, with one cell and a fill where the card has it.
  A partial-screen scroll region turns its rows' row-map entries where the
  card has the row map; without it, rewrite those rows.
- Move the cursor with `CURSOR_COL`/`CURSOR_ROW`; `CURSOR_CTL` sets enable,
  blink and block/underline shape.
- Load a font through the register file's font ports, not the E1 aperture:
  `$1000` for the 8-row font (feature bit 11), `$2000` for the 16-row font
  that 8x16 cells use (feature bit 12).
- Do not use the E1 upload aperture (`$C0BE` writes `$80-$E0`) for the
  console. It redirects writes to `$E1:2000-$9FFF`, which is the IIgs's own
  SHR screen memory, so an OS that keeps an SHR console there would lose it.
- To go back to SHR, write `$48` to `$C0B0`. The card keeps showing ordinary
  IIgs video and nothing needs to be restored.
- Card vertical blank is `$C0BE` bit 2. Origin, cursor and page changes take
  effect there.

## Apple IIgs Reset recovery

The physical Apple IIgs Reset signal is the unconditional escape from every
card video extension. Reset closes the C0B guard, clears indexed,
enhanced-text, progressive, VOC, and enhanced-attribute enables, and
asynchronously removes extension RGB from the HDMI source selection. The
normal IIgs video path is therefore selected even if an application never
executes its cleanup code.

Framebuffer SDRAM ownership returns to the legacy path transactionally. Any
single read or write already accepted before Reset keeps its response route
until the completion pulse arrives; queued and unissued extension work is
discarded. This prevents a delayed SDRAM response from reaching the wrong
client while still allowing the IIgs text display to refill promptly. Keeping
USB-C connected does not change this behavior because it is driven by the
IIgs Reset signal, not by FPGA power cycling.

## Indexed and enhanced-text 720p framebuffer

The 640x360 indexed renderer and five enhanced-text formats share two private
SDRAM pages, a writable 256-entry RGB444 palette, and the `$C0B0-$C0BE`
registers below. Two additional text-cell pages can be composited over either
indexed graphics page. A writable 256-glyph font is shared by direct text and
the overlay. The HDMI transmitter runs at 1280x720p60. Requested formats,
test-pattern state, and display pages are committed during vertical blanking;
the CPU may update hidden draw pages without disturbing visible pages.

| Register | Purpose |
|---|---|
| `$C0B0` | Format, test-pattern, and page control |
| `$C0B2` | Indexed-pixel or text-byte streaming write port |
| `$C0B3` | Streaming byte pointer bits 7:0 |
| `$C0B4` | Streaming byte pointer bits 15:8 |
| `$C0B6` | Indexed pointer high bits, blitter/overlay commands, or text-aperture control |
| `$C0B7` | Register-file index bits 7:0 |
| `$C0BC` | Register-file index bits 15:8 |
| `$C0BD` | Register-file data; each access advances the index (see [Register file](#register-file)) |
| `$C0BE` | Queue/blitter/HDMI-VBL status; writes control the enhanced-text E1 planar aperture |

`$C0B0` contains:

| Bit | Meaning |
|---|---|
| 7 | Enable the selected indexed or enhanced-text renderer |
| 6 | Display the built-in 256-color test pattern instead of page contents |
| 5 | Requested display page |
| 4 | CPU draw page |
| 3 | Auto-increment the streaming byte pointer after `$C0B2` writes |
| 2:0 | Framebuffer format |

The format field is:

| `$C0B0[2:0]` | Format |
|---|---|
| `000` | 640x360 indexed |
| `001` | 40x24 enhanced text |
| `010` | 80x24 enhanced text |
| `011` | 80x45 enhanced text |
| `100` | 640x360 indexed (alias of `000`) |
| `101` | 120x67 enhanced text |
| `110` | 240x135 enhanced text |
| `111` | Extended: the mode `$010A` names (8 = 160x45 enhanced text, 8x16 cells) |

For bus-fault containment, writes that set bit 7 are accepted only when bit 3
is also set, and format `111` only while `$010A` holds a valid extended mode
and bit 6 (test pattern) is clear, so a stray `$FF` or `$EF` is refused even
while a driver has armed it. All documented enabling values meet that rule. A malformed enabling value is converted to the safe reset value
`$48`; this prevents likely stale-address values from the adjacent DOC window,
such as `$E1` or `$A0`, from taking over HDMI output.

`$C0B6` depends on the currently selected format:

| Format | `$C0B6` interpretation |
|---|---|
| Indexed `000`/`100` | values `$00-$03` set streaming pointer bits 17:16; `10PD1FFF` controls the text overlay; other values with bit 7 set select the blitter command page |
| Enhanced text | bits 7:2 select a 2KiB aperture bank, bit 1 arms the `$C800-$CFFF` write aperture, and bit 0 is streaming pointer bit 16 |

Selecting a text format forces streaming pointer bit 17 to zero; every text
page is smaller than 128KiB. The streaming pointer is bounded by the selected
format and writes the draw page selected by `$C0B0[4]`. Reads are not yet
implemented; reading `$C0B2` returns the last byte written.

While unlocked, `$C0BE[7]` reports a full 16-entry write queue, bit 6 reports
an active SDRAM write, bit 5 reports an active blitter command, bit 4 reports
a rejected/malformed blitter command, bit 3 reports that `$C0B2` is in blitter
packet mode, bit 2 reports the card's own 1280x720 HDMI vertical blank, bit 1
reports that an upload byte was dropped, and bit 0 reports that at least one
byte is queued. Bit 2 is independent of the IIgs `$C019` raster: it is clear
for HDMI rows 0-719 and set for blanking rows 720-749. To cross one card frame
boundary, wait for bit 2 clear, then set, then clear. Software must not reveal,
flip, or retire a page until bits 6, 5, and 0 are all clear. It must treat bits
4 or 1 as an operation failure. Both error indications remain sticky until
software writes `$01` to `$C0BE`.

`$C0BE` reads are always status; its other write meanings are described under
[E1 planar text upload](#write-only-e1-planar-aperture). A zero write also
closes the extension guard, so software must send the unlock key again before
polling status or selecting another plane.

The control register resets to `$48` on either FPGA/device reset or Apple IIgs
system reset: extension output off, test pattern armed, streaming
auto-increment enabled, and indexed format `000` selected. The palette reset
value is a 3:3:2 RGB color cube expanded to RGB444, so all 256 indices are
immediately useful. Palette changes are live rather than frame-latched.

### Register file

Identity, capabilities, console controls and the palette sit behind three
ports. `$C0B7` and `$C0BC` hold a 16-bit index (both read back); every read
or write of `$C0BD` accesses the register at that index and then advances it.
Use 8-bit accesses only: a 16-bit `LDA $C0BD` also reads `$C0BE`, which does
not advance the index but returns status in the high byte.

| Index | R/W | Contents |
|---|---|---|
| `$0000-$0003` | R | `$41 $32 $46 $47` (`A2FG`) |
| `$0004` | R | Interface format version, `$01` |
| `$0005` | R | Offset of the mode table, `$18` |
| `$0006-$000C` | R | Gateware build timestamp, packed BCD `YY YY MM DD hh mm ss` (zero under MAME) |
| `$000D-$000E` | R | Feature bitmap, low byte first (below) |
| `$000F` | R | Number of text modes |
| `$0010` | R | Bytes per mode-table entry, `$06` |
| `$0011-$0017` | R | Reserved, `$00` |
| `$0018+6n` | R | Mode entry n: mode number, columns, rows, cell width, cell height, mode flags |
| other `$00xx` | R | `$00` |
| `$0100` | R/W | `CURSOR_COL`, screen column |
| `$0101` | R/W | `CURSOR_ROW`, screen row |
| `$0102` | R/W | `CURSOR_CTL`: bit 0 enable, bit 1 blink, bit 2 shape (0 block, 1 underline) |
| `$0103` | R/W | `SCROLL_ORIGIN`: memory row shown at the top of the screen |
| `$0104` | R/W | `CELL_COL`, screen column for single-cell writes |
| `$0105` | R/W | `CELL_ROW`, screen row for single-cell writes |
| `$0106-$0109` | R/W | `CELL_B0-B3`, the four cell bytes; writing `$0109` stores the cell (below) |
| `$010A` | R/W | Extended format: the extended mode an enabling write of format `111` shows (`$08` = 160x45); `$00` refuses it. Reached by setting the index (`$0109` wraps to `$0106`); cleared by Apple Reset |
| `$010B` | R/W | `CELL_FILL` bits 7:0 |
| `$010C` | R/W | `CELL_FILL` bits 15:8; writing it starts a fill (below) |
| `$0200+2n` | W | Palette entry n, packed RGB444 bits 7:0 (`GB`) |
| `$0400+n` | R/W | Row map entry n, bits 5:0: the memory row ring row n shows (n < 64) |
| `$0201+2n` | W | Palette entry n, bits 11:8 (`R`) in bits 3:0; commits the entry |
| `$1000-$17FF` | W | 8-row font: byte `glyph*8 + row`, a visible bitmap row with the leftmost pixel in bit 7 (see [Writable 256-glyph font](#writable-256-glyph-font)) |
| `$2000-$2FFF` | W | 16-row font: byte `glyph*16 + row`, in the same form, for 8x16 cells |

Feature bitmap bits: 0 cell attributes, 1 hardware cursor, 2 hardware scroll,
3 single-cell write, 4 writable font, 5 text overlay, 6 640x360 indexed,
7 indexed blitter, 8 640x400/640x360 progressive SHR, 9 attribute SHR, 10
card DOC, 11 register-file font port, 12 16-row font port, 13 cell fill,
14 row map. Mode-table flags: bit 0 cell attributes, bit 1 cursor, bit 2
hardware scroll available in that mode. A driver should read the entry size
and table offset rather than assume them, so later formats can append
fields.

Loading the whole palette is: index `$0200`, then 256 pairs of `GB`, `R`
bytes to `$C0BD`. Palette reads return `$00`.

**Single-cell write.** Set `CELL_COL` and `CELL_ROW`, then write the four
cell bytes to `CELL_B0-B3`. Writing `CELL_B3` stores the cell in the CPU draw
page (`$C0B0[4]`), advances `CELL_COL`, and returns the index to `CELL_B0`,
so following characters on the same row need only four writes each. A cell
outside the current text format's grid (or any cell while an indexed format
is selected) is dropped and sets `$C0BE[1]`. The row is a screen row: the
card adds the latest written `SCROLL_ORIGIN`.

**Cell fill** (feature bit 13). Writing `CELL_FILL_HI` repeats the last
stored cell `CELL_FILL` times from the current (`CELL_COL`, `CELL_ROW`) on,
across row ends and through the scroll origin, stopping after the last
screen row. Store one cell, then write the count of the cells after it: a
row clear is one cell and a fill of `columns - 1`, a page clear one cell at
(0,0) and a fill of `columns * rows - 1`. The card writes the cells itself,
taking the write queue only when no bus write or blitter write wants it, so
a fill never drops a bus write. `$C0BE[0]` stays set until the fill ends;
wait for it to clear before the next single-cell write, scroll-origin change
or streaming write, or the fill can overwrite them. `CELL_COL` is not moved
by a fill. A count of zero, or a start outside the grid, does nothing.

**Row map** (feature bit 14). Each ring row below 64 -- a screen row after
`SCROLL_ORIGIN` -- shows the memory row its entry at `$0400+n` names; ring
rows from 64 on show themselves. The map is identity after reset and Apple
Reset. Scanout, single-cell writes and the cell fill all go through it, so
a partial-screen scroll region moves by rewriting its rows' entries one
place along -- the row that leaves at one end becoming the row revealed at
the other, which is then cleared -- instead of rewriting every cell of the
region. A map entry takes effect at once, not at vertical blank. Wait for
`$C0BE[0]` to clear before changing an entry while a fill may be running.

**Hardware scroll.** Direct enhanced text treats each text page as a ring
of rows. Screen row `r` shows memory row `(r + SCROLL_ORIGIN) mod rows`. An
origin change takes effect at the next card vertical blank, together with
page flips; an origin at or beyond the current format's row count acts as
zero. A full-screen scroll is: advance `SCROLL_ORIGIN` by one (wrapping at the
row count), then clear the new bottom screen row with single-cell writes.
Single-cell writes use the latest written origin immediately, so the cleared
row is the old top row, which may stay visible for up to one frame; wait for
`$C0BE[2]` before clearing if that matters. Streaming (`$C0B2`) and aperture
writes address memory rows directly. The origin applies to both pages and
does not affect the text overlay.

The reserved SDRAM byte ranges are:

| Range | Contents |
|---|---|
| `$680000-$6B83FF` | Indexed/enhanced-text page 0 reservation (230400 bytes) |
| `$6C0000-$6F83FF` | Indexed/enhanced-text page 1 reservation (230400 bytes) |
| `$740000-$75FA3F` | Text-overlay cell page 0 (maximum 129600 bytes) |
| `$760000-$77FA3F` | Text-overlay cell page 1 (maximum 129600 bytes) |

### 640x360 indexed mode

The indexed format stores one 8-bit palette index per source pixel. It repeats
every source pixel and source row exactly twice, so 640x360 fills the complete
16:9 active picture without fractional scaling. Each pixel can select any of
256 simultaneously programmed colors from the 4096-color RGB444 space.

The byte-pointer range is 0 through 230399 and corresponds to row-major
`y*640+x`. For a first hardware test, write `$C8` to `$C0B0`. For a normal
page-0 upload, set the pointer to zero, write 230400 pixel indices through
`$C0B2`, drain the queue, then write `$88` to reveal the page. To draw page 1
while page 0 remains visible use `$98`; after the upload drains, flip to page 1
with `$A8`.

#### Card-side indexed blitter

The indexed formats include a byte blitter that operates directly on either
private 640x360 page. It supports solid rectangle fill, opaque copy, and
transparent-key copy. A one-pixel-high or one-pixel-wide fill is a horizontal
or vertical line; four fills form an outlined rectangle. Copies within one
page automatically choose forward or backward traversal, so overlapping
rectangles have `memmove` semantics.

The blitter is available only while indexed format `000` or `100` is enabled.
It does not use `$C0B0[4]` for its page selection. Instead, the command byte
names both pages explicitly:

| `$C0B6` command bits | Meaning |
|---|---|
| 7 | Blitter command page |
| 6 | Start the loaded command |
| 5 | Destination page |
| 4 | Source page; ignored by fill |
| 3:0 | `1` fill, `2` copy, `3` transparent-key copy |

First write `$80` to `$C0B6`. This enters blitter packet mode and resets the
packet byte index to zero. The next 13 writes to `$C0B2` have this layout:

| Packet bytes | Little-endian field |
|---:|---|
| 0-1 | Destination x |
| 2-3 | Destination y |
| 4-5 | Width |
| 6-7 | Height |
| 8-9 | Source x; ignored by fill |
| 10-11 | Source y; ignored by fill |
| 12 | Fill palette index or transparent palette-index key |

While packet mode is active, `$C0B2` does not write framebuffer memory or
advance the streaming pointer. Reading `$C0B6` returns bit 7 set, blitter busy
in bit 6, sticky command error in bit 5, and the saturated packet byte count
in bits 3:0. Writing `$00-$03` to `$C0B6` exits packet mode and restores the
normal indexed pointer-high interpretation.

Start values are:

| Operation | Page 0 destination | Page 1 destination |
|---|---:|---:|
| Fill | `$C1` | `$E1` |
| Copy from page 0 | `$C2` | `$E2` |
| Copy from page 1 | `$D2` | `$F2` |
| Transparent copy from page 0 | `$C3` | `$E3` |
| Transparent copy from page 1 | `$D3` | `$F3` |

Width and height must be nonzero, and the complete source and destination
rectangles must fit within 640x360. The blitter rejects rather than clips an
invalid command and sets `$C0BE[4]`. A command is also rejected if the packet
does not contain exactly 13 bytes, the prior command is still active, or the
indexed renderer is not enabled. Write `$01` to `$C0BE` before retrying to
clear both blitter and upload errors.

Scanout reads take priority. Blitter writes wait for room in the existing
16-entry write queue and are never intentionally dropped. Copy currently
performs one SDRAM read per source pixel, favoring a small, predictable
implementation over maximum bulk-copy speed. Poll `$C0BE[5]` until clear and
then drain bits 6 and 0 before flipping or exposing the destination page.
Apple Reset cancels unissued work but still retires any already-accepted SDRAM
read or write before returning the memory ports to normal IIgs video.

A page-1 clear to palette index `$12` is:

```text
$C0B0 <- $98              ; indexed enabled, draw page 1
$C0B6 <- $80              ; reset blitter packet
$C0B2 <- $00,$00          ; destination x = 0
$C0B2 <- $00,$00          ; destination y = 0
$C0B2 <- $80,$02          ; width = 640
$C0B2 <- $68,$01          ; height = 360
$C0B2 <- $00,$00,$00,$00  ; unused source x/y
$C0B2 <- $12              ; fill palette index
$C0B6 <- $E1              ; start fill to page 1
wait until $C0BE bits 6,5,0 are clear; reject bits 4 or 1
```

`COLOR360.SYSTEM` provides a physical blitter exercise. After its two
procedural pages appear, press `B` to build keyed rectangles on the hidden
page using fill, same-page copy, and transparent-key copy, then flip that page
into view.

`BLITDEMO.SYSTEM` is the sustained-throughput demonstration. It builds a
layered background in page 1, displays page 0, and moves up to 32 outlined
rectangles by restoring their old bounds from page 1 and issuing two fills per
object. Its `F` key replaces the dirty-rectangle restores with one complete
230400-byte page-1-to-page-0 copy per frame, and `V` toggles pacing against
the card's `$C0BE[2]` HDMI VBL rather than the independent IIgs `$C019` VBL.

### Enhanced text modes

An enhanced-text page is a row-major array of little-endian 32-bit cells.
Cell `(column,row)` begins at byte
`4 * (row * columns_per_row + column)`:

| Byte | Contents |
|---:|---|
| 0 | Apple screen code |
| 1 | Foreground palette index |
| 2 | Background palette index |
| 3 | Glyph flags: bit 0 raw glyph, bit 1 transparent overlay background, bit 2 enable glyph column 7, bit 3 bold, bit 4 underline, bit 5 inverse, bit 6 blink, bit 7 reserved |

Foreground and background are independent eight-bit indices into the same
writable 256-entry RGB444 palette as indexed graphics. Thus every cell may
select any foreground and any background color from the current 256-color set.
The hardware normally displays Apple 7x8 glyphs. Flag bit 2 enables the stored
eighth column in 8-pixel-wide cells; it has no effect on the centered 40x24
and 80x24 geometries, whose cells are physically seven pixels wide.

With flag bit 0 clear, the renderer retains its stable nonflashing Apple
screen-code mapping. With bit 0 set, byte 0 directly selects one of the 256
stored glyphs. Raw screen codes `$40-$5F` select the 32 MouseText glyphs.
Existing cells remain compatible because a zero flags byte selects the prior
mapping.

The attribute bits apply to direct text and the overlay alike:

- **Bold** (bit 3) draws each glyph pixel and the pixel to its right.
- **Underline** (bit 4) lights glyph rows 6 and 7 across the cell. Two rows
  keep it visible in 240x135, whose scaling drops one source row in three but
  never two adjacent rows.
- **Inverse** (bit 5) swaps the foreground and background indices.
- **Blink** (bit 6) hides the cell's lit pixels, bold and underline included,
  for half of a cycle of about 1.07 seconds (64 frames).

The hardware cursor (`CURSOR_COL`, `CURSOR_ROW`, `CURSOR_CTL` in the
[register file](#register-file)) is drawn by the renderer in direct text only;
moving it never rewrites cells. A block cursor swaps the cell's colors (so a
block cursor on an inverse cell shows normal colors); an underline cursor
lights glyph rows 6 and 7 in the foreground color. With the blink bit set it
is shown for half of a cycle of about 0.53 seconds (32 frames). Cursor
position and shape take effect at the next card vertical blank.

#### Text over indexed graphics

While indexed format `000` or `100` is selected, writes matching
`10PD1FFF` at `$C0B6` configure an independent text overlay:

| Command bit | Meaning |
|---|---|
| 5 (`P`) | Requested overlay display page |
| 4 (`D`) | Overlay draw/upload page |
| 2:0 (`FFF`) | One of the five enhanced-text format encodings |

Bit 3 is the command marker. Thus `$8B` selects 80x45 overlay page 0 for both
display and drawing, `$9B` draws page 1 while displaying page 0, `$AB`
displays page 1 while drawing page 0, and `$BB` selects page 1 for both.
`$8F` disables the overlay. Exact `$80` remains the blitter packet reset, and
blitter start bytes `$C0-$FF` are unchanged. Overlay display state is
VBL-latched independently from the indexed graphics page.

Overlay cells use the same 32-bit layout and geometries as direct enhanced
text but reside in the two separate SDRAM ranges above. They are uploaded
through the planar E1 targets after the overlay format/draw page is selected;
the direct `$C800` and `$C0B2` paths continue to address direct-text or indexed
graphics memory. If flag bit 1 is set and a glyph pixel is clear, the indexed
pixel underneath passes through. With bit 1 clear, the cell's background
palette index is opaque. Foreground glyph pixels are always opaque. Direct
enhanced-text mode always uses its background byte and ignores flag bit 1.

The overlay is a live compositor rather than a one-time stamp. A program can
leave its cell page unchanged while the blitter fills or copies the indexed
page underneath it. Scanout gives the graphics row first priority, then fetches
the corresponding overlay cell row, and finally services blitter reads.

#### Writable 256-glyph font

An operating system writes the font through the register file (feature bit
11): set the index to `$1000 + glyph*8 + row` and write rows to `$C0BD`, which
advances the index, so a whole font is one index and 2,048 writes. The 16-row
font that 8x16 cells (160x45) draw from is separate and written the same way at
`$2000 + glyph*16 + row` (feature bit 12), 4,096 writes for all 256 glyphs. At
power-on it holds the 8-row font with every row doubled. Each byte is
the row as fonts are usually kept, the visible pixels set and the leftmost in
bit 7; the card reverses and inverts it into the stored form below. This path
leaves the IIgs's own memory alone, unlike the E1 aperture that follows, which
captures writes to `$E1:2000-$27FF` and so overwrites the top of the SHR
screen there.

Writing exact value `$E0` to `$C0BE` maps E1 `$2000-$27FF` to the shared 2KiB
font RAM:

```text
font byte address = glyph_index * 8 + glyph_row
```

Each byte stores one eight-pixel row with bit 0 at the left. Font storage is
active-low, matching the IIgs character ROM; upload the complement of the
desired visible bitmap. Bit 7 is displayed only when cell flag bit 2 enables
the eighth column. `$00` disarms capture and closes the extension guard just
as it does for cell-plane targets.

The font starts with the card's built-in IIgs character set when the FPGA is
configured. Uploads are global and immediately affect direct text plus both
overlay pages; Apple Reset disables capture but does not rewrite the font.

| Format | Page bytes | HDMI geometry |
|---|---:|---|
| 40x24 | 3,840 | 7x8 glyphs scaled 20/7 horizontally and 3x vertically into the stock Apple II 800x576 window at HDMI `(240,72)` through `(1039,647)` |
| 80x24 | 7,680 | 7x8 glyphs scaled 10/7 horizontally and 3x vertically; the same 800x576 window |
| 80x45 | 14,400 | 640x360 8x8-cell field expanded exactly 2x to fill 1280x720 |
| 120x67 | 32,160 | 960x536 8x8-cell field centered in a 960x540 virtual canvas, then mapped to 1280x720; three HDMI rows remain above and below |
| 240x135 | 129,600 | 1920x1080 8x8-cell field mapped to the complete 1280x720 picture |
| 160x45 | 28,800 | 1280x720 8x16-cell field at 1x; underline and the underline cursor use glyph rows 14-15 |

The 120x67 renderer maps an HDMI coordinate to its virtual source with
`floor((3*d+1)/4)` and removes the two virtual top-border rows. The 240x135
renderer uses the endpoint-preserving down-map `floor((3*d+1)/2)`. The first
mapping repeats selected source pixels; the second deterministically omits
source pixels while reducing 1920x1080 to 1280x720. Both retain the ordinary
row-major cell layout in memory.

#### Write-only `$C800-$CFFF` aperture

Enhanced text can be uploaded through `$C0B2`, but the raw aperture is much
faster for IIgs block moves. While a text format is enabled, setting
`$C0B6[1]` makes writes in `$E0:C800-$CFFF` update the selected draw page:

```text
page byte address = ($C0B6[7:2] * 2048) + (bus address - $C800)
```

The six-bit bank field covers the complete 128KiB address span needed by the
largest text format. Writes beyond the selected format's page length are
ignored. The aperture is raw and write-only: it does not depend on a slot-ROM
latch or `IOSTROBE`, and the card never drives reads from `$C800-$CFFF`. It
must therefore be armed only around the intended transfer. Disable interrupts
before arming it, use `(bank << 2) | $02` in `$C0B6`, copy the bounded block,
write `$00` to `$C0B6` immediately afterward, restore interrupts, and drain
`$C0BE`. This prevents an interrupting firmware access in that address range
from becoming text data.

A safe first-page sequence is:

```text
$C0B0 <- $C9/$CA/$CB/$CD/$CE ; format 1/2/3/5/6, diagnostic visible
select draw page with $C0B0[4]
for each bounded block:
    disable interrupts
    $C0B6 <- (2KiB bank << 2) | $02
    copy bytes to $E0:C800-$CFFF
    $C0B6 <- $00              ; disarm before interrupts or other work
    restore interrupts
    wait for $C0BE bits 6 and 0 to clear; reject bit 1
$C0B0 <- same value with bit 6 clear
wait across a video-frame boundary
```

The built-in diagnostic remains the full-screen indexed color pattern even
when a text format is selected. Keeping it visible during an initial upload
prevents uninitialized text memory from appearing.

#### Write-only E1 planar aperture

Enhanced text also has a faster planar upload path. It maps writes to
`$E1:2000-$9FFF` directly into selected fields of the existing 32-bit cells;
it does not allocate another framebuffer. The selected draw page still comes
from `$C0B0[4]`.

`$C0BE` remains the status register on reads. Writes select the E1 target:

| Write to `$C0BE` | E1 byte at offset `n` updates | Valid byte count |
|---:|---|---:|
| `$80` | character byte of cell `n` | `cell_count` |
| `$90` | even `n`: foreground; odd `n`: background of cell `floor(n/2)` | `2 * cell_count`, through 120x67 only |
| `$A0` | bits 7:4: 4-bit foreground; bits 3:0: 4-bit background of cell `n` | `cell_count` |
| `$B0` | 8-bit foreground of cell `n` | `cell_count` |
| `$C0` | 8-bit background of cell `n` | `cell_count` |
| `$D0` | glyph-flags byte of cell `n` | `cell_count` |
| `$E0` | writable-font byte `n` | 2,048 |
| `$00` | disarm E1 text capture | — |
| `$01` | disarm and clear the write-drop counter | — |

Only the exact values in the table arm a plane. Other writes disarm capture,
so writing a previously read queue-status value back cannot accidentally
select a target.

The packed `$A0` target zero-extends both nibbles, so it selects palette
indices `$00-$0F`. It is the compact attribute representation intended for
240x135. To retain independent 8-bit foreground and background indices in
240x135, upload three 32,400-byte planes instead: `$80`, `$B0`, and `$C0`.
The paired `$90` target is deliberately rejected in 240x135 because its
64,800-byte plane cannot fit in the 32KiB E1 window.

| Format | Cells | Character/packed/FG/BG last address | Paired FG/BG last address |
|---|---:|---:|---:|
| 40x24 | 960 | `$E1:23BF` | `$E1:277F` |
| 80x24 | 1,920 | `$E1:277F` | `$E1:2EFF` |
| 80x45 | 3,600 | `$E1:2E0F` | `$E1:3C1F` |
| 120x67 | 8,040 | `$E1:3F67` | `$E1:5ECF` |
| 240x135 | 32,400 | `$E1:9E8F` | not supported |

A complete lower-resolution page therefore needs three bytes per cell
(character plus paired foreground/background), instead of four. Compact
240x135 needs two bytes per cell, half the raw-cell traffic. Full-color
240x135 uses three bytes per cell.

Arm only around a bounded transfer. After every block, disarm and close the
window with `$00`, send the unlock key again, and wait for `$C0BE` bits 6 and
0 to clear; bit 1 means the transfer failed. E1 capture is also disarmed
automatically when enhanced text is disabled or on Apple Reset.

This aperture uses the IIgs E1 SHR address range as a transport. The card
suppresses its ordinary SHR and attribute-palette observers while text capture
is armed, including the 240x135 overlap at `$E1:9E00-$9E8F`, but the writes
still change the IIgs's real E1 RAM. A ProDOS application that plans to return
to its caller must preserve and restore `$E1:2000-$9FFF`. Clear `$C0B1` before
enabling enhanced text so stale VOC attribute ownership is not requested.

A compact 240x135 upload is:

```text
$C0B1 <- $00                   ; ordinary indexed/text ownership
$C0B0 <- $CE/$DE              ; diagnostic visible, draw page 0/1
$C0BE <- $01                  ; disarm and clear prior drops
$C0BE <- $80
copy 32,400 character bytes to $E1:2000-$9E8F
$C0BE <- $00                  ; disarm and close extension window
unlock $C0BE again
drain $C0BE and reject bit 1
$C0BE <- $A0
copy 32,400 packed FG4/BG4 bytes to $E1:2000-$9E8F
$C0BE <- $00                  ; disarm and close extension window
unlock $C0BE again
drain $C0BE and reject bit 1
```

When direct enhanced text is selected, the cell targets use `$C0B0[4]` and
the normal text pages. When indexed graphics and a valid overlay format are
selected, the same targets instead use `$C0B6`'s overlay draw page and the
separate overlay pages. The `$E0` font target is global.

For direct-text animation, leave `$C0B0[5]` on the visible page, select the other draw page
with bit 4, upload and drain it, disarm `$C0B6`, then change bit 5 to request
the completed page and bit 4 to select the next hidden page. The hardware
commits the new display page at vertical blanking.

For a normal exit, disarm `$C0B6`, disarm `$C0BE`, reopen only long enough to
drain all accepted writes and write `$48` to `$C0B0`, then close the guard
again before calling ProDOS or restoring the launcher's video state. Restore
any E1 RAM saved for planar uploads only after capture is disarmed. Physical
Apple IIgs Reset also clears both apertures and returns HDMI to the normal
IIgs path even when USB-C keeps the FPGA powered.

`TEXTMODE.SYSTEM` exercises the E1 planar interface without asset files. It
preserves the host E1 page in fast-RAM bank 2, starts in 80x45, and uses paired
8-bit foreground/background uploads for modes 1-4 and compact packed
attributes for mode 5. It also uploads a `$D0` flags plane and displays the
complete 32-glyph MouseText bank on row 2. Keys `1` through `5` select the
formats, Space rebuilds the hidden page and flips it, and Escape drains writes,
disarms capture, restores E1, and returns to normal IIgs video.

`OVERLAY.SYSTEM` demonstrates the compositor and writable font. It builds a
640x360 background with card-side fills, uploads one transparent 80x45 cell
page and a custom eight-pixel glyph, then animates another blitter rectangle
under the unchanged text. Space hides/shows the overlay, `F` replaces the
custom glyph live, and Escape drains the card, restores the E1 transport
window, and returns to ProDOS.

## 640x400 and full-screen 640x360 progressive SHR

HDMI output remains progressive in all of these modes. The card holds two
private SHR capture pages. Each contains independent pixel data, SCBs, and
palettes at the normal SHR offsets:

| Bank offset | Contents |
|---|---|
| `$2000-$9CFF` | 200 SHR pixel rows, 160 bytes per row |
| `$9D00-$9DC7` | 200 scan-control bytes |
| `$9E00-$9FFF` | 16 palettes |

The mode and both 360-line crop positions are committed together during HDMI
vertical blanking, preventing a partial frame from mixing layouts or crop
positions.

| `$C0BF[2:0]` | Mode | Output row mapping |
|---|---|---|
| `000` | VOC automatic | Alternating 400 only when `$C0B1[5:4]=11` and `$C0B5[7]=1`; otherwise standard SHR |
| `001` | Alternating 400 | even output row `2n` = page 0 row `n`; odd output row `2n+1` = page 1 row `n` |
| `010` | Stacked 400 | output rows 0-199 = page 0 rows 0-199; rows 200-399 = page 1 rows 0-199 |
| `011` | Standard | normal 200-line SHR from the IIgs-selected page (`$E1`, or `$E0` when `PAGE2` is set) |
| `101` | Alternating 360 | even output row `2n` = page 0 row `crop0+n`; odd output row `2n+1` = page 1 row `crop1+n` |
| `110` | Stacked 360 | output rows 0-179 = page 0 rows `crop0..crop0+179`; rows 180-359 = page 1 rows `crop1..crop1+179` |

The standard path follows the IIgs `PAGE2` soft switch. The progressive
alternating/stacked modes use the explicit page 0/page 1 mappings above and do
not reinterpret `PAGE2`.

Both pages upload through the normal `$E1:2000-$9FFF` SHR window. This avoids
writing `$E0`, which aliases bank `$00` slow RAM on the IIgs and can overwrite
a running ProDOS program. `$C0B1[5:4]` selects the card capture target:

| `$C0B1[5:4]` | E1 write capture target |
|---|---|
| `00` | page 1 (normal E1 SHR capture) |
| `01` | private page 0 |
| `11` | page 1; also requests VOC alternating display when `$C0B5[7]=1` |

A complete upload sequence is:

```text
$C029 <- $40       ; IIgs linearized SHR addressing, display still off
$C0B1 <- $14       ; select page 0 and enable aperture-only capture
copy image 0 to $E1:2000-$9FFF
$C0B1 <- $04       ; select page 1, retaining aperture-only capture
copy image 1 to $E1:2000-$9FFF
$C0B1 <- $3D       ; VOC layout/linearization, retaining aperture-only capture
$C0BF <- $01/$02   ; alternating or stacked output
$C029 <- $81       ; enable SHR
```

The final physical E1 contents and the normal shadow copy are page 1, because
that page is uploaded last. `$C0B1` bit 2 enables aperture-only capture: direct
E0/bank-00 writes are ignored by private page 0, while an explicitly redirected
E1 upload still reaches it. The bit resets clear, so direct E0 capture remains
compatible with existing software. New software should set bit 2 and use the
E1 aperture whenever its program or working data occupies bank `$00`.

The progressive renderer honors the standard per-scanline SCB bit 7. A
320-mode row decodes two four-bit pixels per byte and doubles them to 640
logical output pixels; a 640-mode row decodes four two-bit pixels per byte and
emits all 640 individually, using the IIgs' four position-selected color
groups. Mixed 320/640 pages therefore work in the 200-, 360-, and 400-line
layouts. Enhanced attribute mode deliberately applies only to 320-mode rows;
SCB-640 rows retain their normal IIgs interpretation. The separate private
indexed framebuffer is the existing path for 640x360 with an unrestricted
eight-bit/256-color index at every pixel.

VOC-compatible alternating mode can therefore be selected with:

```text
$C0BF <- $00       ; enable automatic/VOC interpretation
$C0B1 <- $39       ; E0/E1 layout plus main-bank linearization
$C0B5 <- $80       ; request 400-line layout
```

`$C0B1` bit 3 asks the FPGA's page 0 capture RAM to use the VOC linearized
write layout. The normal IIgs `$C029` linearization state is also honored.
Bit 2 is intentionally clear in the legacy `$39` sequence above; use `$3D`
after E1-aperture uploads. Writing `$02` to `$C0BF` selects the stacked layout
directly.

The normal 200-line path retains the Apple-timed framebuffer. The 400-line
paths render each source row into one of two dual-clock RGB444 line buffers,
then scale the 640x400 picture to a centered 853x600 HDMI rectangle. Horizontal
mapping is `floor((3*x+1)/4)`; vertical mapping is `floor(2*y/3)`. The producer
may replace a parity buffer only after HDMI has advanced to the opposite source
row. Completed rows carry frame and row tags across the clock boundary, and a
late or stale row displays the border instead of partial data.

The 360-line modes use the same conventional SHR page layout and E1 upload
path. Each page contributes 180 selectable rows from its 200-row image:

| Register bits | Purpose |
|---|---|
| `$C0BF[7:3]` | page 0 crop start, clamped to 0-20 |
| `$C0B5[4:0]` | page 1 crop start, clamped to 0-20 |
| `$C0BF[2]` | select full-screen 360-line geometry when the low bits select alternating or stacked |

For example, centered alternating output uses `$C0B5=$8A` and `$C0BF=$55`;
centered stacked output changes only `$C0BF` to `$56`. The renderer produces a
640x360 logical image, then repeats every source pixel and row exactly twice to
fill the complete 1280x720 HDMI active picture. There are no side or top/bottom
borders in this geometry.

### Enhanced 256-color SHR attributes

Enhanced attribute mode preserves the conventional packed 320-mode color
plane and adds one packed four-bit palette selector per source pixel:

```text
normal color byte: [ color0 | color1 ]
attribute byte:    [  pal0  |  pal1  ]
palette index 0 = (pal0 << 4) | color0
palette index 1 = (pal1 << 4) | color1
```

The resulting spatial color resolution is 320x360 in the cropped alternating
layout: 320 independently indexed source pixels per output row and 360
independent rows. Each source pixel is doubled horizontally into the 640x360
progressive frame, which is then scaled 2x in both dimensions for 1280x720
HDMI. This is therefore not 640 independent attribute pixels across. The
separate indexed framebuffer provides true 640x360 eight-bit pixel resolution.

The attribute page therefore has the familiar 160-byte row stride and occupies
exactly 32,000 bytes for 200 rows. Its high nibble applies to the first source
pixel and its low nibble to the second. Each resulting eight-bit index selects
one of the page's existing 256 RGB444 palette entries, so any 320-mode pixel
can use any of 256 colors from the IIgs' 4096-color space. Color-fill mode
repeats the complete eight-bit index. A scanline whose SCB selects 640 mode
retains ordinary 640-mode interpretation and ignores attributes.

`$C0B1` extends the existing page/upload control without changing its low six
bits:

| Bit | Meaning |
|---|---|
| 7 | Enable enhanced attributes for 320-mode progressive SHR rows |
| 6 | Route E1 `$2000-$9CFF` writes to the selected attribute page |
| 5:4 | Page target/layout, unchanged |
| 3 | Page-0 linearization, unchanged |
| 2 | Aperture-only color capture, unchanged |

During a bit-6 upload, the same writes are suppressed from the normal color
capture RAM. The two private attribute pages occupy these reserved SDRAM byte
ranges:

| Range | Contents |
|---|---|
| `$700000-$707FFF` | page 0 packed attributes |
| `$708000-$70FFFF` | page 1 packed attributes |

Normal palette writes remain at `$E1:9E00-$9FFF`. The card observes those
writes while `$C0B1[5:4]` selects page 0 or page 1 and updates a synchronous,
page-banked palette cache. No second palette API is required. Palette changes
are live rather than frame-latched; animation software that needs a tear-free
wholesale palette change should perform it during vertical blanking.

A complete enhanced upload based on the ordinary E1 aperture is:

```text
$C029 <- $40       ; linearized SHR addressing, display off
$C0B1 <- $14       ; normal color/palette page 0
copy page 0 to $E1:2000-$9FFF
$C0B1 <- $04       ; normal color/palette page 1
copy page 1 to $E1:2000-$9FFF
$C0B1 <- $54       ; packed attribute page 0
copy 32000 bytes to $E1:2000-$9CFF
$C0B1 <- $44       ; packed attribute page 1
copy 32000 bytes to $E1:2000-$9CFF
$C0B1 <- $BD       ; enhanced, alternating layout, linearized/aperture protected
$C0B5 <- $8A       ; centered page-1 crop
$C0BF <- $55       ; centered alternating 360
$C029 <- $81       ; enable SHR
```

The display cache prefetches the following attribute row while rendering the
current row. Its linear SDRAM layout is intentionally suitable for future
card-side rectangle fill, copy, transparent blit, and paired
color-plus-attribute drawing primitives.

`ATTR360.SYSTEM` generates two normal color pages, two attribute pages, and
two visibly different 256-entry palette banks without asset files. `T` or
Space toggles `$C0B1` between `$BD` enhanced output and `$3D` ordinary SHR;
`1`/`2` select alternating/stacked 360-line layouts and Escape restores text.

`software/a2fpga_tests/tools/convert_attr360.py` crops an arbitrary input to
the 640x360 display aspect, compresses it to the non-square 320x360 SHR storage
grid, builds a shared 256-entry RGB444 palette, and splits each eight-bit pixel
index between four 32 KiB containers. `ATTRPIC.C0/C1` are conventional SHR pages
whose packed pixel nibbles hold index bits 3:0 and whose palette tails contain
the same 256 colors. `ATTRPIC.A0/A1` hold index bits 7:4 in the first 32,000
bytes; their final 768 bytes are zero container padding. Even and odd source
rows occupy physical rows 10-189 of page 0 and page 1 respectively.

`ATTRPIC.SYSTEM` offers the checked-in `ATTRPIC` gothic first-person set or
the `GRAFFITI` set, then stages the selected four containers in fast-RAM banks
2 and 3 while
preserving the launcher's exact `NEWVIDEO` byte. Every ProDOS OPEN, READ, and
exact-reference CLOSE returns before capture is enabled. A second phase copies
the staged planes through the E1 aperture using paced 65816 emulation-mode
256-byte slices and performs no further file call.
Attribute transfers cover exactly `$E1:2000-$9CFF`; their zero container
padding never reaches the palette window. This diagnostic does not preserve
the host E1 SHR page, which contains the final attribute upload when Escape
retires the renderer and returns to the ProDOS text launcher. `T` or Space
toggles the high-nibble attribute plane for a direct 256-color/16-color
comparison; `1`/`2` selects alternating/stacked 360-line output.

### Paired ii-pix 640x360 images

The alternating 360-line mode also provides a useful image-file convention.
Start with a 320x360 source image, place its even rows in physical rows 10-189
of page 0, and place its odd rows in physical rows 10-189 of page 1. Each file
remains a conventional 32 KiB 320-mode SHR screen:

```text
logical row 2n     = IIPIX360.E0 physical row 10+n
logical row 2n+1   = IIPIX360.E1 physical row 10+n
```

Running ii-pix independently on the two pages gives the complete image two
independent sets of 16 SCB-selected palettes, or 32 palette sets total. The
restriction within a row is unchanged: one SCB selects one 16-color palette.
Padding rows 0-9 and 190-199 with the nearest visible row keeps ii-pix from
spending palette capacity on unused black borders.

`software/a2fpga_tests/tools/convert_iipix360.py` implements this split and
generates an exact card-output preview. `IIPIX360.SYSTEM` loads the resulting
`IIPIX360.E0` and `IIPIX360.E1` files through the E1 aperture and selects the
centered alternating setting (`$C0B5=$8A`, `$C0BF=$55`). Its physical loader
stages both files in fast-RAM bank 2 and exact-closes them while preserving the
launcher's `NEWVIDEO` byte. Only then does it copy each staged page through
four paced 256-byte absolute-long E1 stores per 1 KiB group. Consequently no
ProDOS file call occurs after capture starts, and the final display and Escape
paths have no open handles to clean up.

All 360 or 400 source rows therefore fit in one progressive HDMI frame without
an unsafe multi-bit crossing between the 54 MHz renderer and 74.25 MHz pixel
clock. These modes do not preserve mid-scanline beam racing. The separate
640x360 indexed path also uses exact 2x scaling over the full 1280x720 picture.

## Independent 128K DOC

The motherboard IIgs GLU remains at `$C03C-$C03F`. A2N20v2-GS does not mirror
that window by default, so reads and writes there continue to address only the
motherboard DOC. The card DOC has its own guarded GLU-compatible window:

| Address | Register |
|---|---|
| `$C0B8` | Sound control/status |
| `$C0B9` | Sound RAM or DOC data |
| `$C0BA` | Address pointer low |
| `$C0BB` | Address pointer high |

The control/status bits are:

| Bit | Meaning |
|---|---|
| 7 | Read-only busy flag for a pending card sound-RAM read |
| 6 | `1` = sound RAM, `0` = DOC registers |
| 5 | Auto-increment the 16-bit pointer after data access |
| 4 | CPU sound-RAM bank: `0` = lower 64K, `1` = upper 64K |
| 3:0 | Card DOC output volume |

Bit 4 normally extends only the card window and does not alter native GLU
behavior. It is also exposed through the native window in an explicitly
enabled standalone/replacement build.
For oscillator playback, bit 6 in that oscillator's DOC resolution/table-size
register (`$C0-$DF`) selects the same lower or upper 64K waveform bank. Thus
the CPU upload bank and every oscillator's playback bank are independently
selectable.

### Basic 128K hardware test

1. Halt the card oscillators and select sound RAM without auto-increment.
2. Set control to `$4F`, point `$C0BA/$C0BB` at a test offset, and write a byte
   to `$C0B9`. This writes the lower 64K.
3. Set control to `$5F`, use the same pointer, and write a different byte. This
   writes the upper 64K.
4. Repeat each bank selection and read `$C0B9`. If bit 7 of `$C0B8` is set,
   poll until it clears and read `$C0B9` again. The two values must remain
   different.
5. Program an oscillator through the DOC-register mode, then toggle bit 6 of
   its `$C0-$DF` resolution/table-size register. Waveforms placed at the same
   16-bit offset in the two banks should alternate without changing the table
pointer.

### Native versus alternate GLU address selection

The DOC address behavior is controlled by three independent top-level build
parameters:

| Parameter | Default | Effect |
|---|---:|---|
| `ENSONIQ_NATIVE_WINDOW_ENABLE` | `0` | Card observes writes at the IIgs `$C03C-$C03F` GLU window |
| `ENSONIQ_NATIVE_READ_ENABLE` | `0` | Card also drives reads at `$C03C-$C03F` |
| `ENSONIQ_SLOT_WINDOW_ENABLE` | `1` | Card reads and writes at `$C0B8-$C0BB` |

The defaults provide a fully independent card DOC. Enabling the native window
while leaving native reads disabled makes native writes update the card DOC as
well, but all card reads still use `$C0B8-$C0BB`; this is the safe mirrored-write
configuration on a real IIgs. A standalone/replacement build can enable native
reads and disable the slot window, making the card DOC listen only at the four
standard IIgs locations.

**Do not enable native reads in a physical IIgs with its motherboard GLU
active.** Both devices would drive the data bus at `$C03C-$C03F`. The native
read option is intended for non-IIgs hosts, a motherboard-DOC-disabled test
fixture, or a future replacement configuration. When native reads are enabled,
the card's bit-4 128KiB upload-bank extension is available through that window
as well.

For sequential uploads use `$6F` for the lower bank or `$7F` for the upper
bank; those values enable RAM access and pointer auto-increment at full volume.
