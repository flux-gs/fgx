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

The indexed, enhanced-text, and alternate card-DOC registers
at `$C0B0-$C0BF` do not respond until software writes this exact key to
`$C0BE`:

```text
$C0BE <- $00    ; idempotent: close a previously open window
$C0BE <- $A2
$C0BE <- $5A
$C0BE <- $C3    ; extension access is now enabled
```

`$C0B1`, `$C0B5` and `$C0BF`, the VOC registers of other builds, are the
[microcontroller's mailbox](#the-microcontrollers-mailbox).

The initial zero is ignored when the window is already locked, and closes it
if it was open. A partial key expires after 4096 54MHz logic
clocks.

While locked, the card:

- drives only the identity signature: reads of `$C0B0-$C0B3` return
  `$41 $32 $46 $47` (`A2FG`), and every other read from `$C0B0-$C0BF` is
  left undriven;
- ignores writes to indexed and alternate card-DOC registers; and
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

The DOC copy's output follows the system volume, bits 3-0 of the Sound Control
register: the whole sum of the oscillators is scaled by (volume + 1) / 16 and
then limited to 16 bits, so at volume `$F` eight oscillators at full volume and
amplitude on one side reach the limit.  The speaker and the copy are added in
18 bits and limited, so a loud peak clips rather than wrapping.

**Unified or split** (`$00F0`, read/write).  Bit 0 clear, the power-on
state, is unified: the DOC copy follows every write to the native GLU at
`$C03C-$C03F`.  Bit 0 set is split: the copy ignores the native window and is
a second DOC, reached only through `$C0B8-$C0BB`, while the motherboard DOC
plays through the motherboard's outputs alone.  Apple Reset keeps the bit.
Switching does not copy sound RAM.

**DOC counters** (`$00E0-$00EF`, read-only, free-running).  The card holds a
copy still while the index is in `$00E0-$00EF`, so the bytes read in one pass
belong together; leave the range (read `$0000`) before the next pass.

| Index | Size | Count |
|---|---|---|
| `$00E0` | 4 | Wave-data fetches the DOC copy made from sound RAM |
| `$00E4` | 4 | Fetches that missed their slot and played `$80` instead |
| `$00E8` | 1 | Sound-RAM writes the GLU's queue dropped |
| `$00E9` | 4 | Mix updates whose sum reached the output's limit at volume `$F` |
| `$00ED` | 3 | Mix updates, one per scan of the oscillators |

`cardsound(1)` reads them.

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
space (`$C0B0-$C0BF`), such as launching other software,
calling slot-3 firmware, or rebooting. SmartPort calls to other slots do not
touch it. Apple Reset always closes the window and returns HDMI to normal IIgs
video.

**Console use.**

- Take the text mode from the mode table. A mode numbered 8 or above is an
  extended mode: write its number to `$010A`, then enable format `111` (`$8F`
  in `$C0B0`, with page 0 shown and drawn). This build has one, mode 8,
  160x45 in 8x16 cells at 1x. Load the 256-entry palette at index `$0200`. An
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
- Load a font through the register file's font port, `$2000` (feature bit 12).
- To go back to the IIgs's own screen, write `$48` to `$C0B0`. The card has
  kept its copy of that screen up to date, and nothing needs to be restored.
- Card vertical blank is `$C0BE` bit 2. Origin, cursor and page changes take
  effect there.

## Apple IIgs Reset recovery

The physical Apple IIgs Reset signal is the unconditional escape from every
card video extension. Reset closes the C0B guard, clears the
display enable, and asynchronously removes extension RGB from the HDMI source selection. The
normal IIgs video path is therefore selected even if an application never
executes its cleanup code.

A read or write the memory accepted before Reset still finishes; queued and
unissued work is discarded. Keeping USB-C connected changes none of this: the
IIgs Reset signal drives it, not FPGA power cycling.

## Text and pixels at 720p

A writable 256-entry RGB444 palette and the `$C0B0-$C0BE` registers below
serve three displays: 160x45 text in 8x16 cells with a writable 256-glyph font,
640x360 pixels of 256 colors with two tile layers and 256 sprites, and 1280x720
pixels of 256 colors. Text can be laid over either picture, and a pointer over
that. Each has two pages of its own in SDRAM. The HDMI
transmitter runs at 1280x720p60. Requested formats, test-pattern state, and
display pages are committed during vertical blanking; the CPU may update hidden
draw pages without disturbing visible pages. While neither is enabled, HDMI
shows the IIgs's own screen.

| Register | Purpose |
|---|---|
| `$C0B0` | Format, test-pattern, and page control |
| `$C0B2` | Indexed-pixel or text-byte streaming write port |
| `$C0B3` | Streaming byte pointer bits 7:0 |
| `$C0B4` | Streaming byte pointer bits 15:8 |
| `$C0B6` | Streaming byte pointer high bits, or blitter commands |
| `$C0B7` | Register-file index bits 7:0 |
| `$C0BC` | Register-file index bits 15:8, or data (see the wide port in [Register file](#register-file)) |
| `$C0BD` | Register-file data; each access advances the index (see [Register file](#register-file)) |
| `$C0BE` | Queue/blitter/HDMI-VBL status; writes open and close the window and clear errors |

`$C0B0` contains:

| Bit | Meaning |
|---|---|
| 7 | Show the selected format instead of the IIgs's screen |
| 6 | Display the built-in 256-color test pattern instead of page contents |
| 5 | Requested display page |
| 4 | CPU draw page |
| 3 | Auto-increment the streaming byte pointer after `$C0B2` writes |
| 2:0 | Framebuffer format |

The format field is:

| `$C0B0[2:0]` | Format |
|---|---|
| `000` | 640x360 indexed |
| `100` | 640x360 indexed (alias of `000`) |
| `111` | Extended: the mode `$010A` names (8 = 160x45 text, 8x16 cells; 9 = 1280x720 pixels) |
| others | Not in this build; an enabling write is refused |

For bus-fault containment, writes that set bit 7 are accepted only when bit 3
is also set, and format `111` only while `$010A` holds a valid extended mode
and bit 6 (test pattern) is clear, so a stray `$FF` or `$EF` is refused even
while a driver has armed it. Any other enabling value is converted to the safe reset value
`$48`; this prevents likely stale-address values from the adjacent DOC window,
such as `$E1` or `$A0`, from taking over HDMI output.

`$C0B6` depends on the currently selected format:

| Format | `$C0B6` interpretation |
|---|---|
| Pixels `000`/`100`, and `111` as 1280x720 | values `$00-$0F` set streaming pointer bits 19:16; values with bit 7 set select the blitter command page |
| `111` as text | bit 0 is streaming pointer bit 16 |

A write to `$C0B6` in the text format clears streaming pointer bits 19:17. The
streaming pointer is bounded by what it writes: in the text format the text page
`$C0B0[4]` selects, and in the pixel formats what `STREAM_TARGET` names. Reads are not yet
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

**The wide port** (feature bit 15). An index written with bit 14 set makes
`$C0BC` a data port as well, until `$C0B7` is next written: a 16-bit store to
`$C0BC` then writes two registers in a row, low byte first. An accelerator
waits for the IIgs's bus once a store and not once a byte, so a long run costs
little more than half. Bit 14 is not part of the index, and `$C0BC` reads back
with it while the port is open. Write `$C0B7` at the end of a run, with
interrupts off from the index to there: a driver that finds the port open and
writes `$C0B7`, then `$C0BC`, closes it, but one that wrote `$C0BC` first would
write data. The SD card's registers (`$0500`) are not reached through it.

| Index | R/W | Contents |
|---|---|---|
| `$0000-$0003` | R | `$41 $32 $46 $47` (`A2FG`) |
| `$0004` | R | Interface format version, `$01` |
| `$0005` | R | Offset of the mode table, `$18` |
| `$0006-$000C` | R | Gateware build timestamp, packed BCD `YY YY MM DD hh mm ss` (zero under MAME) |
| `$000D-$000E` | R | Feature bitmap, low byte first (below) |
| `$000F` | R | Number of text modes |
| `$0010` | R | Bytes per mode-table entry, `$06` |
| `$0011` | R | Second feature byte: 0 text over pixels, 1 pointer, 2 1280x720, 3 tile layers, 4 sprites, 5 microcontroller mailbox, 6 SD card, 7 cells |
| `$00E0-$00EF` | R | The DOC copy's counters, low byte first (below; zero under MAME) |
| `$00F0` | R/W | Bit 0: the DOC copy is split from the native GLU (below) |
| `$0012` | R | Third feature byte: 0 the rows' effects and maps of 32 columns, 1 the wires from the sound, 2 the living layer, 3 the page's place and sprites at 1280x720, 4 the blitter's table, 5 the SD card's sectors straight to the card's memory, 6 the movable page, 7 which sprites meet |
| `$0013` | R | Fourth feature byte: 0 the middle of the picture three times as large |
| `$0014-$0017` | R | Reserved, `$00` |
| `$0018+6n` | R | Mode entry n: mode number, columns, rows, cell width, cell height, mode flags |
| other `$00xx` | R | `$00` |
| `$0100` | R/W | `CURSOR_COL`, screen column |
| `$0101` | R/W | `CURSOR_ROW`, screen row |
| `$0102` | R/W | `CURSOR_CTL`: bit 0 enable, bit 1 blink, bit 2 shape (0 block, 1 underline) |
| `$0103` | R/W | `SCROLL_ORIGIN`: memory row shown at the top of the screen |
| `$0104` | R/W | `CELL_COL`, screen column for single-cell writes |
| `$0105` | R/W | `CELL_ROW`, screen row for single-cell writes |
| `$0106-$0109` | R/W | `CELL_B0-B3`, the four cell bytes; writing `$0109` stores the cell (below) |
| `$010A` | R/W | Extended format: the extended mode an enabling write of format `111` shows (`$08` = 160x45 text, `$09` = 1280x720 pixels); `$00` refuses it. Reached by setting the index (`$0109` wraps to `$0106`); cleared by Apple Reset |
| `$010B` | R/W | `CELL_FILL` bits 7:0 |
| `$010C` | R/W | `CELL_FILL` bits 15:8; writing it starts a fill (below) |
| `$010D` | R/W | `TEXT_OVER`, in the pixel formats: bit 0 shows the text page over the picture, bit 1 is the text page shown, bit 2 the one drawn on |
| `$0120-$0124` | W | Pointer: x low, x high, y low, y high, then `POINTER_CTL` (R/W): bit 0 show, bit 1 shape. Writing the last takes all five |
| `$0130` | R/W | `STREAM_TARGET`, what `$C0B2` writes in the pixel formats: 0 the draw page, 1 the tiles, 2 layer A's map, 3 layer B's map, 4 the cell layers' maps, 5 the cells, 6 tiles 2,048 to 4,095, 7 the living layer, 8 the movable page |
| `$0131` | R/W | Where the movable page begins for the blitter's reads, in steps of 32 KB (below) |
| `$0132` | R/W | Where it begins for what the blitter and `$C0B2` write |
| `$0134-$0137` | W | The probe: across and down in 1280x720 pixels, each low byte then high. Writing the last takes all four, for the next frame |
| `$0138` | R | How many pairs of sprites met in the frame that was shown last; 255 is that many or more |
| `$0139-$013A` | R | The sprite that was at the probe in it, and that one's group; group 0: none |
| `$0140-$0147` | W | Layer B's scroll x and y, then layer A's, each low byte then high; `$0148` takes them |
| `$0148` | R/W | `LAYERS`: bit 0 bitmap, 1 layer B, 2 layer A, 3 sprites, 4 layer C (with cells), 5 the living layer in layer A's place |
| `$0149` | W | Any value shows the sprite table as it now is |
| `$0150-$0157` | W | The cells' window: left, right, top, bottom, each low byte then high; right and bottom are the first pixel outside |
| `$0158-$0163` | W | Where layers B, A and C start, 4 bytes each (below) |
| `$0164` | R/W | `CELLS`: bit 0 layers of 24x28 cells, 1 layer A averages, 2 maps of 32 columns. Writing it takes `$0150-$0163` |
| `$0168-$016B` | W | The rows' effects: pan, low byte then high; the sine's phase; its step from a row to the next |
| `$016C` | R/W | `LINES`: bit 0 each row moved by its table, 1 each row's own color for index 0, 2 the sound's picture in place of the sine, 3 no waves but what the wires make. Writing it takes `$0168-$016B` |
| `$0170` | R/W | `LIVE`: bit 0, the living layer lives |
| `$0171` | W | What is beyond the living layer's edges, a cell |
| `$0172` | R/W | `WIRES`: bit 0, the wires from the sound are on |
| `$0173` | W | The sound's picture: bits 2:0 how large, 7:4 how many turns of the oscillators to a sample, less one |
| `$0174-$0177` | W | The oscillators in it, a bit each, low byte first |
| `$0178-$017D` | W | The page's place: across, down, and the first row below, each low byte then high |
| `$017E` | R/W | `PAGE_AT`: bit 0 the page is shown from that place, 1 the page shown below, 2 no sprites there, 3 the middle of the picture three times as large, 7:4 the margins in 8 pixels. Writing it takes `$0178-$017D` |
| `$0600-$06FF` | W | The blitter's table: entry b is what byte b becomes |
| `$0180-$01FF` | W | The living layer's materials, 8 bytes each (below) |
| `$0800-$0FFF` | W | The pointer's two shapes: `shape*1024 + row*32 + column` |
| `$3000-$37FF` | W | The sprite table, 8 bytes a sprite |
| `$3800-$39FF` | R | The pairs of sprites that met, 2 bytes each: the one in front, the one behind |
| `$8000-$8B3F` | W | The rows' table, 8 bytes a row (below) |
| `$8C00-$8ECF` | W | The rows' colors, 2 bytes a row: `GB`, then `R`, which stores both |
| `$9000-$90FF` | W | What the materials make of each other (below) |
| `$9100-$917F` | W | The living layer's 16 sources, 8 bytes each (below) |
| `$9200-$92FF` | W | The 32 wires, 8 bytes each; bytes 3 and 7 store the four up to them (below) |
| `$0200+2n` | W | Palette entry n, packed RGB444 bits 7:0 (`GB`) |
| `$0400+n` | R/W | Row map entry n, bits 5:0: the memory row ring row n shows (n < 64) |
| `$0201+2n` | W | Palette entry n, bits 11:8 (`R`) in bits 3:0; commits the entry |
| `$2000-$2FFF` | W | Font: byte `glyph*16 + row`, a visible bitmap row with the leftmost pixel in bit 7 (see [Writable font](#writable-font)) |

Feature bitmap bits: 0 cell attributes, 1 hardware cursor, 2 hardware scroll,
3 single-cell write, 4 writable font, 6 640x360 indexed, 7 indexed blitter,
10 card DOC, 11 font written through the register file, 12 16-row font port, 13 cell fill,
14 row map, 15 wide port. Bits 5 (text overlay), 8 and 9 belong to other builds and read
0; bit 11 also named an 8-row font port at `$1000` there. Mode-table flags: bit 0 cell attributes, bit 1 cursor, bit 2
hardware scroll available in that mode. A driver should read the entry size
and table offset rather than assume them, so later formats can append
fields.

Loading the whole palette is: index `$0200`, then 256 pairs of `GB`, `R`
bytes to `$C0BD`. Palette reads return `$00`.

**Single-cell write.** Set `CELL_COL` and `CELL_ROW`, then write the four
cell bytes to `CELL_B0-B3`. Writing `CELL_B3` stores the cell in the CPU draw
page (`$C0B0[4]`), advances `CELL_COL`, and returns the index to `CELL_B0`,
so following characters on the same row need only four writes each. A cell
outside the current text format's grid (or any cell in a pixel format without
`TEXT_OVER`) is dropped and sets `$C0BE[1]`. The row is a screen row: the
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

**Hardware scroll.** Each text page is a ring of rows. Screen row `r` shows memory row `(r + SCROLL_ORIGIN) mod rows`. An
origin change takes effect at the next card vertical blank, together with
page flips; an origin at or beyond the current format's row count acts as
zero. A full-screen scroll is: advance `SCROLL_ORIGIN` by one (wrapping at the
row count), then clear the new bottom screen row with single-cell writes.
Single-cell writes use the latest written origin immediately, so the cleared
row is the old top row, which may stay visible for up to one frame; wait for
`$C0BE[2]` before clearing if that matters. Streaming writes
(`$C0B2`) address memory rows directly. The origin applies to both pages.

Word addresses in the card's SDRAM, two of everything that has two pages:

| Words | Contents |
|---|---|
| `$1D0000`, `$1D4000` | Text pages, 7,200 words |
| `$1A0000`, `$1B0000` | 640x360 pages, 57,600 words |
| `$040000`, `$080000` | 1280x720 pages, 230,400 words |
| `$0C0000` | 2,048 tiles of 64 words |
| `$0E0000`, `$0E0800` | Layer A's and layer B's maps, 2,048 words |
| `$0E2000` | The cell layers' maps, B, A and C, 8,192 words each |
| `$100000` | 1,024 cells of 256 words |
| `$140000` | Tiles 2,048 to 4,095, for sprites |
| `$160000` | The living layer, 14,400 words |

These stretches nothing uses, in any mode: `$01A000-$03FFFF` (608 KB),
`$0E8000-$0FFFFF` (384 KB), `$164000-$19FFFF` (960 KB), `$1BE100-$1CFFFF` (287 KB)
and `$1D6000-$1FFFFF` (672 KB). At 1280x720 the cells, their maps, the living layer
and the 640x360 pages are not shown either, so that all from `$0E8000` to `$1CFFFF`
is free but for the sprites' high tiles, 3.6 MB. The movable page reaches them.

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

**Three times as large** (`$0013` bit 0). With `PAGE_AT` bit 3 set, whatever its
other bits say, every pixel of the 640x360 picture is shown three times across and
down, not twice, and of the picture only the middle: rows 60 to 299, and columns
107 to 532, with one pixel of a column more at each side. A 320x200 picture in the
middle of the page is 960x600 on the screen in place of 640x400. Nothing else
changes: the page, the layers, the sprites and the windows keep their places, and
the painter has half as much time again for a line. It is taken in vertical
blanking and put away, as the rest of `$0178-$017E` is, by a change of format. On
a card that cannot do it the bit reads back as 0. The text over the picture and the
pointer are as large as ever; the probe's place is still twice the picture's own,
and the rows' colors go by the lines of the screen, two to a color. At 1280x720 the
bit does nothing.

### 1280x720 mode

Write `$09` to `$010A`, then `$8F` to `$C0B0` (`$AF` shows page 1, `$9F` draws on
it). A pixel is one byte, at `y*1280+x`, so the pointer runs from 0 through
921,599. The layers are not shown over it; sprites, text and the pointer can be.

**Sprites at 1280x720** (`$0012` bit 3). With `LAYERS` bit 3 set the sprite table
is shown over the page, its places in 1280x720 pixels, with every mode. A line
shows 40 tile rows of them, 640 pixels, not 64; past that the highest numbers
are left out. All are in front, whatever their depth. The page is shown whether
or not `LAYERS` bit 0 is set.

### The page's place

With `PAGE_AT` bit 0 set (`$0012` bit 3), in either pixel format, the picture page
is shown from the pixel (across, down) on, and past its right and lower edges it
goes on from its left and upper ones. A program that scrolls draws only what
comes into view, over what has gone out of it. Across must be less than the
page's width and down less than its height.

The rows from "the first row below" on are not part of that: they show the page
that bit 1 names, row by row as it lies, which is a place for a panel; with bit 2 set no sprite is
shown there. Above them,
bits 7:4 leave so many times 8 pixels dark at each side, over the layers and the
sprites as well, and what is being drawn there is not seen. The place changes at
vertical blank.

### The movable page

With `$0012` bit 6 the card has one more page, which is never shown and lies
anywhere in its memory: `$0131` says where it begins for what is read, `$0132` for
what is written, each in steps of 32 KB (8,192 words), 0 to 255. Its rows are as
long as the format's, 1,280 or 640 bytes, and there are 819 of them, or 1,024.

- **The blitter** takes it in place of page 0 or 1 where bit 15 of the packet's y
  is set: in the destination's y the page at `$0132`, in the source's the one at
  `$0131`. The command's bit for that page is not looked at then. A move within it
  has `memmove` semantics if both registers are the same.
- **`$C0B2`**, and the SD card's sectors, go there with `STREAM_TARGET` 8, at the
  picture's pointer, 0 through 1,048,575.

A step of 32 KB is not a whole number of rows; five are 128 rows of 1280. The two
registers go back to 0 with a change of format. A command takes them as it starts,
so they may be written for the next one while it works; what goes through `$C0B2`
has to be out of the queue first.

### Text and the pointer over a picture

`TEXT_OVER` lays the 160x45 text page over either pixel format, with its cursor,
scroll origin and row map. Cell writes and fills work as they do in the text
format, on the text page bit 2 names. A cell whose flag bit 1 is set shows the
picture where its background would be; any other is opaque.

The pointer is a 32x32 picture of palette indices, index 0 see-through, drawn
over everything. Its place is of its top left corner on the 1280x720 screen in
either format, signed, so it can be part off an edge. It is also shown over the
text format.

**A change of format puts all of this away**: `$010D`, `POINTER_CTL`, `$0130` and
`$0140-$0177` go back to their power-on values when a write to `$C0B0` changes
its bits 7 or 2-0, or between the two extended formats. Set them after it. The
pointer's shapes, the sprite table, the tiles and the maps are kept.

### Tile layers and sprites

In the 640x360 formats the picture is painted back to front: the bitmap, layer B,
sprites marked as behind, layer A, the other sprites. `LAYERS` says which are
shown; with no bitmap, what nothing covers is palette index 0.

A tile is 16x16 palette indices, 256 bytes in rows, index 0 see-through. Tile n
is at stream address `n*256` with `STREAM_TARGET` 1. Tile 0 always counts as
empty.

A map is 64x64 entries of two bytes, in rows, so a layer is 1024x1024 pixels and
wraps round. Entry `(column,row)` is at stream address `2*(row*64+column)`:

| Bits | |
|---|---|
| 10:0 | Tile |
| 14 | Flip across |
| 15 | Flip down |

The scroll is the pixel of the layer at the screen's top left corner. It is taken
by the write to `LAYERS`, so both layers move together.

A sprite is 1 to 4 tiles each way, the tiles one after another in rows:

| Byte | |
|---:|---|
| 0-1 | x, signed, in 640x360 pixels |
| 2-3 | y, signed |
| 4 | First tile, bits 7:0 |
| 5 | Bits 2:0 first tile bits 10:8; 3 behind layer C, with cells; 4 behind layer A; 3 and 4 both behind layer B; 5 flip down; 6 flip across; 7 show |
| 6 | Bits 1:0 width less one, 3:2 height less one, in tiles; 4 first tile bit 11; 6:5 its group, for which sprites meet (below) |
| 7 | Mode: bits 1:0 how its pixels are put down (below); for mode 3, bits 7:4 a hue, and bits 3 and 2 what to OR into the shade (8 and 1) |

Where two meet the lower number is in front.

A sprite's mode treats an index as 16 hues of 16 shades, the hue in the high
four bits. Only its see-through pixels (index 0) are skipped; each other pixel
does this to the one under it, which is what the bitmap, the layers and the
sprites behind have already made:

| Mode | The pixel shown |
|---:|---|
| 0 | The sprite's pixel (as before; a table written with 0 here is unchanged) |
| 1 | Shadow: the one under, its shade halved: `(under & $F0) \| (under & $0F) / 2` |
| 2 | Average: the sprite's hue, the mean of the two shades: `(spr & $F0) \| ((spr & $0F) + (under & $0F)) / 2` |
| 3 | Recolour: the hue in bits 7:4, the sprite's shade: `(byte7 & $F0) \| (spr & $0F)`, with 8 ORed in if bit 3 is set and 1 if bit 2 is. The first gateware with modes ignores bits 3:2 |

These are OpenTyrian's darken, blend and filter blitters, so a palette laid out
as 16 ramps of 16 makes them shadows, translucency and hit flashes. A line can show 64 tile rows of
sprites; past that the highest numbers are left out. The table is written a byte
at a time and shown whole: the card copies it during the next vertical blank
after a write to `$0149`, so wait for that blank to begin and to end before
changing the table again.

The layers, scrolls, sprite table and pointer change at vertical blank.

Only sprites can use tiles 2,048 to 4,095, which are at stream address
`(n-2048)*256` with `STREAM_TARGET` 6. A sprite of several tiles must not cross
from tile 2,047 to 2,048. Every tile a sprite uses must have been written,
if only with zeros: tile 2,048 is not empty of itself, as tile 0 is.

### Which sprites meet

With `$0012` bit 7 the card says which sprites lie over each other, by the pixels that
can be seen of them. A sprite is of group 1, 2 or 3 (bits 6:5 of its byte 6), or of
none, 0, as in a table that knows nothing of this: then it is not there for it, which is
for shadows and lights. Two meet if a pixel of the one covers a pixel of the other and
their groups differ. It works with every mode, in 640x360 and in 1280x720.

The pairs of a frame are ready a few microseconds after its vertical blank begins, and
stay until the next one does: `$0138` says how many, and pair n is at `$3800 + 2n`, the
sprite in front (the lower number) and then the one behind. A program reads them at the
blank, before it changes the table, whose numbers they are.

- Of several sprites under a pixel only the nearest is known.
- A pair can be in the list more than once.
- Where many lie in one heap, a pair that shares only a few pixels in the whole frame
  can be missing. In the test with 40 sprites on 70x50 pixels none with more than 6 was.
- What a layer covers, what is off the screen or in the margins, and what is left out of
  a line that has too many sprites does not meet anything.

**The probe** is one place of the screen. `$0139` says which sprite was the front one
there, of those that have a group: what the mouse points at, or whether a shot is in
something.

### Layers of cells

With `CELLS` bit 0 set the layers are made of 24x28 cells in place of tiles, and
there are three. They are painted, back to front: the bitmap, sprites behind B,
layer B, sprites behind A, layer A, sprites behind C, layer C, the other sprites.
The layers and the sprites show only inside the window; the bitmap shows
everywhere.

A cell is 28 rows of 32 bytes, of which the first 24 are its pixels, index 0
see-through. Cell n is at stream address `n*1024` with `STREAM_TARGET` 5. There
are 1,024; cell 0 is empty.

A layer's map is 1,024 rows of 16 entries of two bytes, low byte first, the cell
in bits 9:0. With `STREAM_TARGET` 4, entry `(column,row)` is at
`32768*k + 32*row + 2*column`, where k is 0 for layer B, 1 for A and 2 for C. A
whole level fits, so that to scroll is to say where the window starts:

| Byte | |
|---:|---|
| 0 | Pixel across in the first cell, 0-23 |
| 1 | The first cell's column, 0-15, or 0-31 with maps of 32 |
| 2 | The first cell's row, bits 7:0 |
| 3 | Bits 1:0 the row's bits 9:8; bits 7:3 the pixel down in the first cell, 0-27 |

`CELLS` bit 1 makes layer A average with what is under it, as a sprite of mode 2
does.

`CELLS` bit 2 makes the maps 512 rows of 32 entries, 768 pixels across, for a
picture that moves sideways: entry `(column,row)` is then at
`32768*k + 64*row + 2*column`.

### The rows' effects

With `LINES` bit 0 set each of the picture's 360 rows has the cell layers
somewhere of its own. A program writes a table once and then sends pan and phase,
three bytes, a frame. For row r, a layer is moved by

    wave   = (amplitude * sine(phase + step*r)) >> 10      sine: -127 to 127, 256 steps round
    across = ((rate * pan) >> 6) + wave                    pan: 0 to 65,535
    down   = the row's down, and half of wave if flags bit 7 is set

in pixels: what it shows at x is what would have been at x + across. Each `>>`
rounds down. The row's 8 bytes at `$8000 + 8*r`:

| Byte | |
|---:|---|
| 0, 1, 2 | The rate of layer B, of A and of C, signed |
| 3 | Down, bits 7:0 |
| 4 | Flags: bit 0 down's sign; 1, 2, 3 layer B, A, C takes down; 4, 5, 6 layer B, A, C takes the wave; 7 the wave moves it down too |
| 5 | The amplitude, 0 to 255. Writing it stores the row |
| 6, 7 | Not used |

Rates that grow from row to row make a floor in perspective; a down of minus twice
the distance from a shore makes a reflection, and a wave on it, water. The table
and the colors are used as they are written, and a frame may show some of a
change; pan, phase and `LINES` change at vertical blank. A change of format keeps
the table and the colors, but puts `LINES` away.

With `LINES` bit 1 set a pixel of index 0 shows its row's color, from `$8C00 + 2*r`,
in place of palette entry 0: a sky of up to 360 colors that uses none of the
palette's. That is any pixel, text's background too.

These are OpenTyrian's backgrounds, and a line has the clocks for all three with
64 tile rows of sprites over them.

### The living layer

With `LAYERS` bit 5 set, 320x180 cells are shown in layer A's place, each as two
pixels by two. A cell is a byte and a palette index: its high nibble says which
of 16 materials it is, and so its hue, and its low nibble is its shade. Index 0
is see-through. The layer does not scroll; the window, `CELLS` bit 1 and the
sprites' depths treat it as they do layer A. It is written through `$C0B2` with
`STREAM_TARGET` 7, a row after another, while `LIVE` is 0.

While `LIVE` is 1 the card works out four steps of the cells' lives every frame,
with nothing sent. In each, the layer is taken as blocks of two by two, and each
block is worked out from its own four cells:

1. Of two cells one above the other, the heavier goes down. If neither can, one
   may slide down slantwise into a lighter one's place; if nothing falls, a
   material that flows may change places with nothing beside it.
2. Two cells of the block that touch are looked at, and each may become
   something else for having touched the other.
3. One cell of the four grows older.

The next step's blocks lie one cell off, so what falls freely falls four cells a
frame. Material 0 is nothing: it has a weight too, and what is lighter rises.

A material's 8 bytes at `$0180 + 8*m`:

| Byte | Meaning |
|---:|---|
| 0 | Bits 3:0 its weight; 4 it moves; 5 it slides; 6 it flows |
| 1 | Bits 3:0 how readily it moves: n + 1 times in 16 |
| 2 | A new cell's shade: bits 3:0 the least, 7:4 which bits of a random number are added |
| 3 | How fast it ages: so many times in 256, each frame, its shade is one less |
| 4 | Bits 3:0 the material it becomes after shade 0 |
| 5-7 | Not used |

What material `a` becomes where it touches `b` is at `$9000 + 16*a + b`: the new
material in the high nibble, and in the low one n, for one time in 2 to the
(15 - n); 0 is never. `b`'s side of it is at `$9000 + 16*b + a`.

A source puts cells in, at the beginning of every frame. Its 8 bytes at
`$9100 + 8*n`:

| Byte | Meaning |
|---:|---|
| 0-1 | Its left column, low byte first |
| 2 | Its top row |
| 3-4 | Its width and height |
| 5 | The cell it puts |
| 6 | How often: so many times in 256 for each place, each frame |
| 7 | Bit 0: over anything, not only over material 0. Bit 1: with a new cell's shade |

A frame's work takes the card at most half of the frame, at the lowest priority
for its memory, so it delays no line. A program cannot read the cells back.

### Wires from the sound

The card has its own copy of the Ensoniq, and can move the picture by it. For
each of the 32 oscillators it keeps a level from 0 to 255: the loudest that
sample times volume has been, falling away in some 40 ms. With `WIRES` bit 0 set
each of 32 wires works out a number from them in every vertical blank, and adds
it to something. Its 8 bytes at `$9200 + 8*n`:

| Byte | Meaning |
|---:|---|
| 0-3 | Which oscillators it hears, a bit each, low byte first: the loudest of them counts |
| 4 | What it moves (below) |
| 5 | By how much, signed: 64 is the level itself |
| 6 | Only what the level is above this |
| 7 | Bits 2:0 how slowly it falls again: 0 at once, else by 1/2 to the n of it a frame. Bit 7: it does not fall, but adds a 16th of itself every frame |

| Byte 4 | What it moves |
|---|---|
| `$10-$1F` | A hue's brightness: 64 doubles it, -64 makes it black. The rows' colors stay |
| `$20`, `$21` | `$0168`'s pan and the sine's phase |
| `$22` | The size of the rows' waves: 64 more doubles them. With `LINES` bit 3 set they have no size of their own |
| `$24-$29` | Layers B, A and C of cells: across and down each |
| `$30-$3F` | How often a source of the living layer gives |
| `$40-$4F` | Sprites 16n to 16n + 15, across |
| `$50-$5F` | The same, down |
| `$60-$6F` | The same: which picture, counted in pictures of the sprite's own size |

Wires that move the same thing add up. Everything is as the program set it plus
what the wires say, so with `WIRES` 0 all of it goes back.

With `LINES` bit 2 set the rows' waves are not a sine but the sound itself: 256
samples of the oscillators in `$0174-$0177`, taken every frame from where their
sum rises through 0. The step of `$016B` is then in 1/64 of a sample a row.

The palette is made anew from what was written, with the hues' brightness, in
every vertical blank; a color written shows from the next frame.

#### Card-side indexed blitter

The pixel formats include a blitter that operates directly on their pages, four
pixels at a time. It supports solid rectangle fill, opaque copy, and
transparent-key copy. A one-pixel-high or one-pixel-wide fill is a horizontal
or vertical line; four fills form an outlined rectangle. Copies within one
page automatically choose forward or backward traversal, so overlapping
rectangles have `memmove` semantics.

The blitter is available only while a pixel format is enabled, and works on that
format's pages.
It does not use `$C0B0[4]` for its page selection. Instead, the command byte
names both pages explicitly:

| `$C0B6` command bits | Meaning |
|---|---|
| 7 | Blitter command page |
| 6 | Start the loaded command |
| 5 | Destination page, unless bit 15 of its y names the movable page |
| 4 | Source page, likewise; ignored by fill |
| 3:0 | `1` fill, `2` copy, `3` transparent-key copy, `4` copy through the table |

First write `$80` to `$C0B6`. This enters blitter packet mode and resets the
packet byte index to zero. The next 13 writes to `$C0B2` have this layout:

| Packet bytes | Little-endian field |
|---:|---|
| 0-1 | Destination x |
| 2-3 | Destination y; bit 15 the movable page |
| 4-5 | Width |
| 6-7 | Height |
| 8-9 | Source x; ignored by fill |
| 10-11 | Source y; bit 15 the movable page; ignored by fill |
| 12 | Fill palette index or transparent palette-index key |

While packet mode is active, `$C0B2` does not write framebuffer memory or
advance the streaming pointer. Reading `$C0B6` returns bit 7 set, blitter busy
in bit 6, sticky command error in bit 5, and the saturated packet byte count
in bits 3:0. Writing `$00-$0F` to `$C0B6` exits packet mode and restores the
normal indexed pointer-high interpretation.

Start values are:

| Operation | Page 0 destination | Page 1 destination |
|---|---:|---:|
| Fill | `$C1` | `$E1` |
| Copy from page 0 | `$C2` | `$E2` |
| Copy from page 1 | `$D2` | `$F2` |
| Transparent copy from page 0 | `$C3` | `$E3` |
| Transparent copy from page 1 | `$D3` | `$F3` |
| Through the table from page 0 | `$C4` | `$E4` |
| Through the table from page 1 | `$D4` | `$F4` |

A copy through the table (`$0012` bit 4) makes each byte b into entry b of
`$0600-$06FF`. Copied so onto itself, a rectangle is darkened, tinted or put in
other colors; it takes about four times as long as a plain copy. Do not write the
table while one is under way.

Width and height must be nonzero, and the complete source and destination
rectangles must fit within the page. The blitter rejects rather than clips an
invalid command and sets `$C0BE[4]`. A command is also rejected if the packet
does not contain exactly 13 bytes, the prior command is still active, or the
indexed renderer is not enabled. Write `$01` to `$C0BE` before retrying to
clear both blitter and upload errors.

Scanout reads take priority. Blitter writes wait for room in the existing
16-entry write queue and are never intentionally dropped. Poll `$C0BE[5]` until clear and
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

### Text

A text page is a row-major array of 160x45 of little-endian 32-bit cells.
Cell `(column,row)` begins at byte
`4 * (row * 160 + column)`:

| Byte | Contents |
|---:|---|
| 0 | Apple screen code |
| 1 | Foreground palette index |
| 2 | Background palette index |
| 3 | Glyph flags: bit 0 raw glyph, bit 1 see-through background (over a picture), bit 2 enable glyph column 7, bit 3 bold, bit 4 underline, bit 5 inverse, bit 6 blink, bit 7 reserved |

Foreground and background are independent eight-bit indices into the same
writable 256-entry RGB444 palette as indexed graphics. Thus every cell may
select any foreground and any background color from the current 256-color set.
The hardware normally displays 7-pixel-wide glyphs, as Apple's are. Flag bit 2
enables the stored eighth column.

With flag bit 0 clear, the renderer retains its stable nonflashing Apple
screen-code mapping. With bit 0 set, byte 0 directly selects one of the 256
stored glyphs. Raw screen codes `$40-$5F` select the 32 MouseText glyphs.
Existing cells remain compatible because a zero flags byte selects the prior
mapping.

The attribute bits:

- **Bold** (bit 3) draws each glyph pixel and the pixel to its right.
- **Underline** (bit 4) lights glyph rows 14 and 15 across the cell.
- **Inverse** (bit 5) swaps the foreground and background indices.
- **Blink** (bit 6) hides the cell's lit pixels, bold and underline included,
  for half of a cycle of about 1.07 seconds (64 frames).

The hardware cursor (`CURSOR_COL`, `CURSOR_ROW`, `CURSOR_CTL` in the
[register file](#register-file)) is drawn by the renderer;
moving it never rewrites cells. A block cursor swaps the cell's colors (so a
block cursor on an inverse cell shows normal colors); an underline cursor
lights glyph rows 14 and 15 in the foreground color. With the blink bit set it
is shown for half of a cycle of about 0.53 seconds (32 frames). Cursor
position and shape take effect at the next card vertical blank.

#### Writable font

An operating system writes the font through the register file (feature bit
12): set the index to `$2000 + glyph*16 + row` and write rows to `$C0BD`, which
advances the index, so a whole font is one index and 4,096 writes. Each byte
is the row as fonts are usually kept, the visible pixels set and the leftmost
in bit 7. Uploads take effect at once; Apple Reset does not undo them. At
power-on the font is Apple's character set with every row doubled.

#### Page flips

Leave `$C0B0[5]` on the visible page, select the other draw page with bit 4,
write it and wait for `$C0BE` bits 6 and 0 to clear, then change bit 5 to
request the completed page and bit 4 to select the next hidden page. The
hardware commits the new display page at vertical blanking.

## The microcontroller's mailbox

The card can pass work to a far end on its UART pins: hashes, AES, PBKDF2,
X25519 and random numbers. What a request and an answer hold is in
`mcu/core/cardmcu.h`; the card moves bytes and checks them. The far end is
`mcu/host/cardmcud` on a computer at the card's USB port, or the card's BL616
with the firmware in `mcu/bl616`.

| Register | Read | Write |
|---|---|---|
| `$C0B1` | Next byte of the answer, 0 past its end | Next byte of the request, up to 2,048 |
| `$C0B5` | Bit 7 a byte of the answer waits, 6 the far end is there, 5 busy, 4 error, 3 an event waits, 2-1 zero, 0 one | `$01` send the request; `$02` drop both buffers and any error; `$04` drop the oldest event |
| `$C0BF` | Next byte of the oldest event, 8 in all, then the same again | |

Write `$02`, the request, then `$01`; wait for bit 5 to clear; then read while bit
7 is set. Bit 4 means a damaged answer, or none in 10 seconds. An answer can be
for an earlier request that was dropped: compare its first byte, the sequence
number, with the one sent.

These registers need no index, so they can be used between a driver's own
sequences, but with 8-bit accesses only: a 16-bit access to `$C0B0` or `$C0BE`
touches them too. They answer only while the window is open.

The far end can also send sound: 16 bits, two channels, 44,100 samples a second. The
card keeps 1,024 samples, asks for more as they are played, and adds them to the
Ensoniq's after its filter (`hdl/mcu/card_sound.sv`). It goes to HDMI alone. No
register has anything to do with it; Apple reset stops it. `mcu/PROTOCOL.md` has
what goes over the wire.

## The SD card

The Tang Nano 20K's SD card slot, as a disk. The card sends and checks the
checksums, reads ahead, and queues writes; it does not start the SD card: a
program does that, with raw bytes. `hdl/sd/sd_card.sv` has it, and
`$0011` bit 6 says it is there. The registers are in the register file:

| Index | Read | Write |
|---|---|---|
| `$0500` | As written | Bit 0 select the SD card, 2-1 clock (0: 422 kHz, 1: 13.5 MHz, 2: 27 MHz), 3 it is addressed by bytes, 4 it is set up |
| `$0501` | The byte that came back | A byte to the SD card |
| `$0502-$0505` | | The sector, low byte first |
| `$0506` | | `$01` read it, `$02` write it, `$04` finish everything, `$08` read `$0509`'s number of sectors to the card's memory |
| `$0507` | Bit 7 wait, 6 error, 3 a raw byte is on its way, 2 sectors or the card's own work not finished. The index stays here | |
| `$0508` | What the error was: 1 no answer, 2 refused, 3 no data in time, 4 an error instead of data, 5 checksum, 6 a write refused, 7 busy too long | |
| `$0509` | How many sectors are left | How many command `$08` is for, 0 for 256 |

**A sector.** Write the index `$0502`, the sector's four bytes and the command:
six writes, and the index is at the status. Read that until bit 7 is clear. If
bit 6 is set it went wrong; otherwise move 512 bytes through `$C0B2` and `$C0B3`,
either of them, so a 16-bit access takes two bytes in two bus cycles in a row.
From the command until the last byte those two addresses are not the picture's
streaming ports. The index is free again during the 512 bytes, and a program that
shares the card with an interrupt routine only has to keep interrupts off while it
uses the index. On an IIgs with a 15 MHz TransWarp GS a sector takes 1.1 ms either
way, whatever the loop looks like: 4 us for a 16-bit access and its load or store.

**Reads** open a stream that goes on into four buffers, so the next sector is there
when it is asked for; another sector costs about a millisecond. **Writes** go into a
queue of two and to the SD card in one stream while the sectors follow one another,
and are finished 20 ms after the last one, or by command `$04`. So the error of a
write shows at a later command's wait. The card gives up by itself after half a
second at most.

**To the card's memory** (`$0012` bit 5). Command `$08` reads up to 256 sectors in a
row and puts them where writes to `$C0B2` would go, by `STREAM_TARGET` and the picture's
pointer, without the IIgs. The picture is on, its pointer is a multiple of four and
not at the blitter's packet, and it moves on with the sectors. Write `$0509` first, then the
sector and the command as above, and read the status until bit 7 is clear: then the
last byte is on its way to the memory, behind whatever is written next. The IIgs is free
meanwhile, but `$C0B2`-`$C0B6` and `$0500-$0509` have to be left alone. After an error
the sectors before it are there, `$0509` says how many are missing, and the pointer is
where the next one goes. A sector takes 0.2 ms.

**Starting the SD card**, as `src/kernel/tty/mmc.c` in FGX does it: command `$04`
and wait, for a stream that somebody left open takes no raw bytes; control `$00`
and 10 bytes of `$FF`; control `$01`; CMD0, CMD8, CMD59, ACMD41 until it answers 0,
CMD58; control `$10`, with the clock and bit 3 if it is an SDSC card.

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
