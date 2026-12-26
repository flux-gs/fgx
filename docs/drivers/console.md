# FGX Console

The console is an 80x25 VT100-style text terminal drawn on the IIgs Super
Hi-Res (SHR) screen in 640-pixel mode. It has a 100-row cell ring per
console, ANSI colour folded onto the four colours a 640-mode row can show,
loadable bitmap fonts, and four virtual consoles (Option-1 to Option-4). The
fourth can be shown on a Second Sight card instead of the SHR screen, and an
A2FPGA card can replace the SHR screen for all four: a 160x45 console in 8x16
cells on its HDMI output (80x45 on gateware without that mode), with 256
colors.

**The columns are a run-time value.** A primary display registers 80 or 160
(`Con_SetPrimary`); `_Con_SetCols` sets the stride (`_Con_RowBytes`), and the
cell arrays stay 8,000 bytes, so the ring is 100 rows of 80 or 50 of 160
(`_Con_BufRows`, each console's `VT_BUF_ROWS`).  A registration that widens
the rows lays each console out again (`_Con_Restride`): its screen becomes
rows 0.. of the new ring through a 3,600-byte relay at `CON_RELAY` (`$F080`
in the console bank), the rest blank, the scrollback dropped.  The tab-stop
map (`VT_TAB_STOPS`) is 20 bytes, a bit for each of 160 columns.

Where the addresses live: [memory-map.md](../memory-map.md) (rest-of-OS
banks, bank `$01`) and [kernel-banks.md](../kernel-banks.md) (the far bank,
its jump-table slots and the `$F900` boot-font block). This page does not
repeat their tables.

---

## Where the code lives

| Piece | Files |
|---|---|
| Console engine (far kernel bank) | `src/kernel/far/console/*.s` |
| Public EQUs, VT state layout, attribute byte, mode descriptor | `include/console.s` |
| Buffer and font-table addresses | `include/memmap.s` (`DUM $030000` block, `CON_PREEXP_*`) |
| Console direct-page cells (`_conScratch*`, `_conTmp*`, `_conFontPtr`, `_conFontStage`) | `include/dpmap.s` |
| Per-VC state block (`CON_VC_STATE`, `VCS_*`, `NVC`) | `src/kernel/far/far.s` |
| tty lines `/dev/console`, `/dev/ttyv1-3`, VC registry, switch drain, border colour | `src/kernel/ttyv.s` |
| Keyboard poll into `_kKbdRing`, Option-N switch request | `src/kernel/toolbox.s` (`_HBTickTask`) |
| Console syscalls | `src/kernel/syscall.s` |
| Boot console (firmware COUT, before `Con_Init`) | `src/kernel/boot_console.s` |
| Boot font staging | `src/boot/stage2.s` |
| Second Sight back end | `src/modules/sscon/sscon.s` |
| The primary display (`Con_SetPrimary`), A2FPGA card module | `src/kernel/far/console/console_backend.s`, `src/modules/a2fcon/a2fcon.s`, `include/a2fpga.s` |
| `.FNT` tools | `tools/gen_fnt.py`, `tools/gen_all_fonts.sh`, `src/userland/font/font.c` |

The engine files in `src/kernel/far/console/`:

| File | Role |
|---|---|
| `console_init.s` | `Con_Init`, `Con_Clear`, `Con_RepatchBank`, SCB and palette install, PreExp font builders, `_Con_PaletteData` |
| `console_mode.s` | `_Con_ModeTable` (one entry, 640 mode) and `Con_InitMode` |
| `console_char.s` | `Con_PutChar`, `Con_CR`, line feed, index, reverse index, deferred wrap |
| `console_buffer.s` | ring-row arithmetic (`_Con_RingOffset`, `_Con_LogicalRowFromVp`) |
| `console_render.s` | `Con_RenderRow`, `Con_RenderAll`, `_Con_RenderCell` |
| `console_scroll.s` | `Con_ScrollRegionUp`, `Con_ScrollRegionDown` |
| `console_vt.s` | `Con_Write`, `Con_WriteBuf`, `Con_VtReset`, the parser state machine, `Con_Beep` |
| `console_vthandler.s` | CSI / ESC handlers |
| `console_vtcolor.s` | SGR to cell colour, `_Con_FgSlot` / `_Con_BgSlot` |
| `console_color.s` | `Con_SetFg`, `Con_SetBg` |
| `console_altscreen.s` | `Con_EnterAltScreen`, `Con_ExitAltScreen` |
| `console_font.s` | `Font_DEC_Graphics` (the 31 DEC Special Graphics glyphs, compiled in) |
| `console_font_loader.s` | `Con_LoadFontFromFile`, `Con_RevertToDefault`, `_Con_GlyphsFromBoot` |
| `console_set.s` | `Con_RebuildFontCache` |
| `console_switch.s` | `Con_SwitchVC`, `Con_EnterVC` / `Con_LeaveVC`, `Con_SaveVCState` / `Con_LoadVCState` |
| `console_backend.s` | `Con_SetBackend`: hands the pixel sites to a module |
| `console_bankpatch.s` | `_ConBankPatchTbl`, maintained by hand (see its header) |
| `console_kbd.s` | `Con_PollKey`, `Con_GetKey` |

The core kernel reaches the engine through far jump-table slots
(`KFAR_CON_*` in `include/kfar.s`); kernel-banks.md lists them.

---

## Memory

| What | Where | Source of truth |
|---|---|---|
| Cell buffers: `CON_CHARBUF`, `CON_ATTRBUF`, `CON_FGBUF`, `CON_BGBUF` (8,000 B each: 100 rows x 80, or 50 x 160), alt-screen snapshots `CON_ALT_CBUF/ABUF/FGBUF/BGBUF` (one screen, up to 160 x 45, each) and the re-layout relay `CON_RELAY` | one bank per console; VC 0's is rest-of-OS +0 | `include/memmap.s`, `REST_CONSOLE_BANK_OFF` (`include/kernel.s`) |
| Pre-expanded fonts: 16 regular variants at `CON_PREEXP_REG_BASE`, 16 bold at `CON_PREEXP_BOLD_BASE`, `CON_PREEXP_NEW_STRIDE` = 2016 B each | rest-of-OS +1, shared by all consoles | `include/memmap.s`, `REST_FONTS_BANK_OFF`, `_kFontsBank` |
| VT state, mode descriptor, alt-screen save words, per-VC blocks | far-bank statics | `include/console.s` (`VT_*` offsets), `src/kernel/far/far.s` |
| Runtime font glyph block (760 B) | kernel heap, `Kmalloc(M_FONT)` at `Con_Init` | `include/memmap.s` (console font comment) |
| 16-row font block (2,016 B), for a primary display with 8x16 cells | kernel heap, `Kmalloc(M_FONT)` at the first such load | `CON_FONT16_PTR` (`src/kernel/far/far.s`) |
| Boot font (whole `.FNT` file) | far bank `$F900` | `KFAR_BOOT_FONT` (`include/kfar.s`) |
| SHR pixels, SCBs, palettes | bank `$01` `$2000-$9FFF`, shadowed to `$E1` | `CON_SHR_BASE` = `$012000` (`include/console.s`) |

**The console bank is found at run time.** `memmap.s` assembles the cell
buffers at `$030000` and the font tables at `$040000`, but those are
assembly-time addresses. At boot `main.s` derives `_kConsoleBank` and
`_kFontsBank` from `_restBaseBank + REST_*_OFF`. `Con_RepatchBank`
(`console_init.s`) stores the bank in `_kConsoleBank` and rewrites every
baked `$03` operand bank byte listed in `_ConBankPatchTbl`: the
`STAL`/`LDAL CON_*BUF` sites (operand+3) and the `MVN $03,$03` sites (both
bank bytes). Font-table accesses load `_kFontsBank` instead (`_cfp`-marked
`LDAL`). A virtual-console switch calls `Con_RepatchBank` again with the
incoming console's bank. It is not ISR-safe, which is why switches are drained
at a safe point (below).

---

## How a character reaches the screen

1. **Write.** A tty write on `/dev/console` or `/dev/ttyvN` goes through the
   2.11BSD tty discipline in the tty bank. Upstream `cnwrite`
   (`vendor/2.11BSD/usr/sys/pdp/cons.c`) is `l_write` and nothing else. FGX
   adds a write bracket (`_Vc_WriteEnter` in `ttyv.s` -> `Con_EnterVC` /
   `Con_LeaveVC`), because one engine serves four framebuffers and a write
   to a console that is not on screen must be pointed at that console's bank.
   Output bytes reach `Con_Write`. Kernel log lines go to `Con_PutChar` once
   `_kernLogMirror` is set (`src/kernel/log.s`).
2. **Parse.** `Con_Write` (`console_vt.s`) runs the byte through the VT
   parser. Printables go to `Con_PutChar`, controls and sequences go to the
   handlers.
3. **Store.** `Con_PutChar` writes the code into `CON_CHARBUF`, the flags
   into `CON_ATTRBUF`, and `VT_FG` / `VT_BG` into `CON_FGBUF` / `CON_BGBUF`.
   Right-margin wrap is deferred (xterm `xn`, `VT_PENDING_WRAP`). CR and LF
   are separate operations. ONLCR in the tty layer turns a bare LF into
   CR+LF.
4. **Render.** `_Con_RenderCell` paints the one cell; `Con_RenderRow` paints
   a row. For each cell the renderer folds the fg and bg colour indexes to
   palette slots, makes a 4-bit variant `(bgslot<<2)|fgslot` (nibbles swapped
   for reverse), picks the regular or bold table, and copies 8 pre-expanded
   words to `$01:2000 + row*1280`. Runs of identical (attr, fg, bg) skip the
   decode, and blank cells skip the glyph loads. Underline ORs a fill word onto
   scanline 7.
5. **Display.** Bank `$01` is the SHR shadow. `_ConfigureHardware`
   (`src/kernel/main.s`) clears SHADOW bit 3 so writes to `$01:2000-$9FFF`
   reach `$E1`. `_Shadow_InhibitUnused` then ORs in `$07` to stop shadowing
   the text and hi-res pages. NEWVIDEO is set to `$81`.

All 200 SCBs are set to `$80` (640 mode, palette 0) by `_Con_InitSCBs`.

**Render gate, `VT_RENDER_STATE`** (`include/console.s`): 0 = immediate,
1 = a console write is open, 2 = a full-screen scroll is pending, 3 =
suspended. `Con_RenderRow` and `_Con_RenderCell` skip pixel work at 2 and 3;
at 2 they record the topmost row skipped (`VT_DIRTY_LO`). The cell ring is
always updated.
- 1 is set by `Con_WriteArm` when `_Vc_WriteEnter` opens a write to the
  console on screen, drawn by the SHR or by the primary display (not a
  module's console of its own, `sscon`), and cleared by `Con_WriteDone`
  from `_Vc_WriteLeave`. A full-screen scroll at 1 or 2 counts the row
  (`VT_PEND_ROWS`) instead of moving the pixels and leaves 2.
  `_Con_FlushPending` pays it off: one `MVN` moves the rows still on screen up
  by the count (the primary display moves its own, by its ScrollUp once for
  each row), then every row from the topmost exposed or dirty row down is
  rendered (a screenful or more renders all of them). `Con_WriteDone` leaves
  a pending scroll pending, so the next write's scrolls add to it and a program
  that writes one line per `write(2)` moves the pixels once for several lines.
  `_Vc_WriteLeave` starts a clock on it (`_Con_StampScroll`, `_kConPendTick`),
  and `_Con_DrainScroll` -- at every syscall return and in swtch's idle loop,
  beside `_Tty_DrainOutPend` -- calls `Con_DrainPending` once it is
  `CON_SCROLL_TICKS` (6, 100 ms) old, so the screen is current within that of
  the last write with no console read needed. The three other pixel writers
  flush before they touch the screen: `Con_Clear`, a partial-region
  `Con_ScrollRegionUp` and `Con_ScrollRegionDown`. Tests `conscroll` and
  `conpaint` hold the pixels to the CharBuf (flux-gs/fgx#27).
- 3 is set by `SYS_SCREEN_CTL` claim (`_Sys_ScreenCtl`, `syscall.s`) while
  a task owns the SHR screen. It is cleared on release or when the owner dies
  (`process.s`). It is also used by `Con_EnterVC` while a background console is
  written. A full-screen `Con_ScrollRegionUp` taken at 3 skips its pixel
  `MVN`; the cell ring has already moved, and the release's `Con_RenderAll`
  repaints it.

**Back end.** Five sites touch pixels: `Con_RenderRow`, `_Con_RenderCell`,
`Con_Clear`, `Con_ScrollRegionUp` and `Con_ScrollRegionDown`. Each tests
`_conBackendOn` and, when a module has registered through `SYS_KCALL`
`KSVC_CONBACKEND` (`Con_SetBackend`), JSLs the module's routine instead.
`console_backend.s` documents the hook ABI.

---

## Calling convention

On entry to a `Con_*` routine: native mode, `MX %00` unless the routine's
header says otherwise (`Con_Write` takes any M/X and saves P), D = the kernel
direct page (`include/dpmap.s`; not page 0), and `DBR` = the far bank (the far
jump-table wrappers set it). Registers are clobbered unless
a return value is documented. `Con_Write` clobbers A, X and Y.

The console renders at interrupt time for keyboard echo. So a routine must
not hold a value in the shared console DP cells across anything that can
sleep. That is why the font loader keeps its descriptor in far-bank statics
(`_conFontFd`, see `console_font_loader.s`).

---

## VT100 / ANSI emulation

The parser in `console_vt.s` is a subset of Paul Williams' VT500 state
machine, with states `VT_S_*` in `include/console.s`. Parameters (up to 16),
intermediates and the CSI private marker live in `CON_VT_STATE`. Parser state
persists across writes, so a sequence may be split anywhere. The terminal type
in `/etc/ttys` is `vt100`.

| Class | Handled |
|---|---|
| C0 | BEL (`Con_Beep`, Ensoniq), BS, HT (to the next set tab stop), LF, CR, SO/SI (G1/G0 into GL). Other controls are ignored. |
| ESC | `7` `8` (DECSC/DECRC), `D` (IND), `M` (RI), `E` (NEL), `c` (RIS), `H` (HTS), `( 0`/`( B` and `) 0`/`) B` (G0/G1 = DEC Special Graphics / US-ASCII) |
| CSI | `A B C D` (cursor), `H f` (CUP), `G` (CHA), `J` (ED), `K` (EL), `m` (SGR), `s u` (save/restore), `r` (DECSTBM), `S T` (SU/SD), `g` (TBC), `h l` with `?7` (DECAWM), `?25` (DECTCEM), `?1049` (alt screen); `8 ]` (Linux: current pair becomes the default). `n` (DSR) and `c` (DA) are accepted and ignored, because no reply path exists. |
| SGR | 0, 1, 4, 5, 7, 22, 24, 25, 27, 30-37, 39, 40-47, 49, 90-97, 100-107, and 38/48 in `;5;n` and `;2;r;g;b` form, folded to 16 colours as Linux `vc_t416_color` does. The colon forms are rejected by the parser. |

The cursor is an inverse block drawn by `Con_ShowCursor` and removed by
`Con_HideCursor`. They track the ring row (`VT_CURS_SAVED_RROW`), so a scroll
in between does not strand the block.

**Alt screen** (`?1049h` / `?1049l`, `console_altscreen.s`) saves the
cursor and colour state and the 25 rows starting at ring row 0 (char, flags,
fg, bg). It clears the screen, and restores both on exit. It is one level
deep. Ring rows 25..99 are not saved, so an alt session that scrolls overwrites
scrollback.

### Colour model

A cell holds an **ANSI colour index**, 0..15 in ECMA-48 order, for both fg and
bg. SGR 0/39/49 resolve to the console's default pair `VT_DEF_COLOR`. The
pair starts as 7 on 0 and is replaced by `CSI 8 ]`. SGR 5 (blink) is iCE
colour: it sets the background's bright bit. Each display maps the index
itself:

- **SHR, 640 mode.** A 640-mode row has four cell-addressable colours, so
  `_Con_FgSlot` / `_Con_BgSlot` (`console_vtcolor.s`) fold the 16 onto palette
  0's slots: 0 = blue `$0009` (blue; black as background), 1 = grey `$0CCC`
  (black/white as foreground), 2 = red `$0E00` (red, yellow, magenta),
  3 = green `$00D0` (green, cyan). A bright colour folds with its base colour.
  A cell whose fg and bg fold to the same slot is invisible. Bold selects
  the bold PreExp table. Reverse swaps the slots. Underline is drawn.
- **Second Sight card.** It shows all 16 colours as the VGA attribute
  `bg<<4|fg`, with code page 437 glyphs (sscon).
- **A2FPGA card.** With a primary display that shows 256 colors
  (`_conColors256`), SGR 38;5;n and 48;5;n keep n and the RGB forms take the
  nearest entry of xterm's 6x6x6 cube, so the cells hold 0-255; blink is
  attribute bit 0 rather than the bright background.  `VT_SGR_FLAGS` bits 4
  and 5 mark a `$FF` in `VT_SGR_FG`/`VT_SGR_BG` as color 255, not the default.

The attribute byte (`CON_ATTRBUF`) carries flags only: bit 4 bold, 5
inverse, 6 underline, 7 DEC graphics glyph (`include/console.s`).

`_Con_PaletteData` (`console_init.s`) is copied by `_Con_InstallPalettes`
into all 16 SHR palettes, but every SCB selects palette 0 and no console code
changes an SCB. `SYS_SETPAL` rewrites palette 0's fg slots (1/5/9/13) or bg
slots (0/4/8/12) to a 12-bit RGB value. `SYS_BORDER` sets the border nibble of
`$E0C034` and keeps the clock-control high nibble. Every `$C034` write does a
read-modify-write.

---

## Fonts

**Format: FGXF v1** (`tools/gen_fnt.py`, `console_font_loader.s`).

| Offset | Size | Field |
|---|---|---|
| 0 | 4 | magic `FGXF` |
| 4 | 1 | version (1) |
| 5 | 1 | cell width (advisory in 640 mode) |
| 6 | 1 | cell height: the mode's `CM_CellHpx` (8), or 16 while the primary display's cells are 16 rows high (its table's +23); else `FGXF_ERR_WRONG_MODE` |
| 7 | 1 | flags (0) |
| 8 | 16 | name |
| 24 | 16 | author |
| 40 | 8 | licence |
| 48 | 760 | cell height 8: 95 printable ASCII characters (`$20-$7E`) x 8 scanlines, one byte per scanline |
| 48 | 2,016 | cell height 16: the 95 ASCII characters and then the 31 DEC Special Graphics glyphs, x 16 scanlines |

An 8-row file is 808 bytes, and its 31 DEC Special Graphics glyphs are not in
it: they come from the compiled-in `Font_DEC_Graphics` and are shared by every
8-row font. Glyph index = 95 + (char - `$60`).  A 16-row file is 2,064 bytes
and carries its own.

**Loading.**
- At boot, stage 2 reads `/lib/fonts/default.fnt` from the boot volume and
  writes the whole file into the far bank at `KFAR_BOOT_FONT`
  (`src/boot/stage2.s`). `Con_Init` validates it in place
  (`_Con_GlyphsFromBoot`), so console init reads no disk. A failure halts
  with a message on the boot console.
- `Con_RebuildFontCache` (`console_set.s`) pre-expands the 1-bit glyphs into
  the 16 regular and 16 bold variants in the fonts bank. Bold is synthesized
  by OR-ing each glyph byte with itself shifted right one pixel
  (`_Con_BuildBoldPreExpFontForVariant`).
- `SYS_FONTLOAD` (57) -> `Con_LoadFontFromFile` reads a `.FNT` into the heap
  glyph block, rebuilds the cache and repaints.  A 16-row font goes to its
  own block (`CON_FONT16_PTR`) and to the primary display alone
  (`_conFont16On`); the SHR's 8-row font and cache are unchanged.  The
  display's Font hook is told which it gets: Y bit 15 a 16-row block, Y bit
  14 the console's default, which a display may show as its own -- a2fcon
  shows Spleen in 8x16 cells and doubles any other 8-row font's rows. `_Sys_FontStoreBasename`
  (`syscall.s`) records the basename (lowercased, extension stripped) in
  `CurrentFontName`. `SYS_FONTREVERT` (58) -> `Con_RevertToDefault` goes back
  to the staged boot block and clears the name. `SYS_FONTNAME` (59) copies the
  name out.
- libfgx wrappers: `fontload`, `fontrevert`, `fontname`
  (`toolchain/include/fgx.h`, `toolchain/lib/libfgx_c/libfgx.c`).
- `font(1)` (`src/userland/font/font.c`): `font` lists `/lib/fonts` and
  marks the active face, `font NAME` loads `NAME.fnt`, and `font default`
  reverts. Names are case-sensitive because the root is UFS.  A font whose
  cells the display cannot show is refused, and `font` says so.

**Shipped faces** (`disk_src/lib/fonts/`): `default.fnt` (a committed binary
with no remaining source), `bold.fnt` (from
`src/drivers/console/fonts/font_bold.s`).  `tools/gen_all_fonts.sh`
regenerates `bold.fnt`.  `spleen.fnt`, 8x16, is built by `tools/gen_fnt.py
--from-bdf` (the `fntbdf` edge) from `vendor/spleen` and, for eleven
line-drawing glyphs, `vendor/terminus`; it ships under the SIL OFL 1.1 with
`spleen.license` (docs/PROVENANCE.md, "Fonts").

---

## Virtual consoles

| VC | Key | tty line | Device |
|---|---|---|---|
| 0 | Option-1 | `tty[0]` | `/dev/console` |
| 1 | Option-2 | `tty[3]` | `/dev/ttyv1` |
| 2 | Option-3 | `tty[4]` | `/dev/ttyv2` |
| 3 (`VC_CARD`) | Option-4 | `tty[6]` | `/dev/ttyv3` |

`NVC` = 4 (`far.s`). `/etc/ttys` runs `/bin/sh` on the console and `getty`
on ttyv1-3.

- **Banks.** `_kVcBank[i]` (`memmap.s`, core bank) is each console's cell
  bank. VC 0's is `_kConsoleBank`. The others are allocated with `Bank_Alloc`
  on the line's first write (`_Vc_EnsureBank`, `ttyv.s`). A line left `off`
  never gets a bank, and Option-N for it does nothing.
- **State.** Each VC has a 128-byte block in `CON_VC_STATE`. It holds the
  `CON_VT_STATE` bytes up to `VCS_VT_LEN` ($5A: parser, SGR, cursor, scroll
  region, tab stops, ring pointers, colour), the alt-screen save words and
  flags. `VT_RENDER_STATE` and the fields after it are global and are not
  swapped.
- **Switching.** The heartbeat swallows Option-1..4 and posts
  `_kVcSwitchReq` (`toolbox.s`). The switch repatches bank operands, so it is
  drained at a safe point (`_Vc_DrainSwitch`, `ttyv.s`). The drain calls
  `Con_SwitchVC`: save the outgoing state, repatch to the incoming bank, load
  its state, repaint.
- **Programs that have the whole screen.** A program takes the screen with
  `screen_ctl(2)` (`_screenOwner`), and the keys work nevertheless, as on
  FreeBSD (vt(4)). What becomes of it is `src/kernel/tty/screen.s`:

  | The program | When another console is chosen | When its own is chosen again |
  |---|---|---|
  | knows nothing of consoles | sleeps from the end of its next system call | goes on; on the card it finds another mode set (`card_lost()`) and draws anew |
  | asked to be told, `screen_ctl(4)` | gets SIGUSR1, stops drawing, says so with `screen_ctl(5)`, and runs on | gets SIGUSR1 again and draws |
  | asked, and does not answer for 2 seconds | sleeps like the first | goes on |
  | cannot be left, `screen_ctl(6)` | keeps the screen; the key is dropped | |

  Only `cardflash` is of the last kind. `windowserver` is of the second, so
  what runs in the windows goes on, a network connection too, and is on the
  screen when the workspace is. `screen_ctl(5)` answers 0 when nobody wants
  another console any more. Each console may have a program of its own; two
  that use the card cannot run at once (`/tmp/LCK..card`).

  On an A2FPGA card pictures and text lie in different memory, so a picture
  stays as it was, and the console sets its own mode and colors
  (`_A2_Take`). Without a card the console draws over the picture: the 32 KB of
  the SHR are kept in the console's bank, in the place of the alternate screen
  (`_Far_ConCardVideo`, `far.s`), and copied back.

  The switch is made at the end of a system call or at a safepoint of compiled
  code. Machine code that runs in a circle without either stops it, as it stops
  every other process.
- **Border.** The SHR border shows which console has the keyboard: blue,
  dark green, purple, orange for VC 0-3 (`_vcBorderTbl`, `ttyv.s`).
- **The Second Sight card.** `/etc/rc` loads `sscon`
  (`src/modules/sscon/sscon.s`). If it finds a card, it mirrors VC 3's ring
  into the card's Host Text buffer in bank `$E0` and registers as VC 3's back
  end. A full-screen scroll then moves the card's `start_line` instead of
  copying pixels. With a card, Option-4 moves only the keyboard
  (`_kVcFocus`), and the SHR screen keeps showing its console. Without a card,
  VC 3 is a fourth SHR console. Design notes:
  `docs/history/plans/2026-09-18-second-sight-console-plan.md`.
- **The A2FPGA card: the primary display.** `/etc/rc.local` loads `a2fcon`
  (a2fcon(4)). With a card that answers at `$C0B0` it registers through
  `KSVC_CONPRIMARY` (`Con_SetPrimary`, far slot 92), and every console then
  draws through it instead of the SHR, the one on screen only: a console not
  on screen is suspended (render state 3) as it is on the SHR. The table is
  the five back-end routines plus Cursor (`+15`) and Font (`+18`), then the
  columns and rows (`+21`, `+22`). On registration the row count becomes the
  display's (`_Con_SetVisRows`); each console with a bank is re-laid out
  (`Con_ApplyGeometry`, far slot 93) and each console line gets the size with
  SIGWINCH (`_Tty_SetWinSzSig`, as TIOCSWINSZ does it). A full-screen scroll
  moves the card's `SCROLL_ORIGIN`; a region is drawn again from the ring. A
  console write defers its full-screen scrolls on the card as on the SHR (render
  state 2, above): measured in MAME, `cat` of a 21 KB file takes 4.6 s on the
  card against 4.8 s on the SHR, and `ls -lR /usr/man` 8.1 s against 12.0 s.
  `_kCardC0B0` is the card's console mode for the code that shows the IIgs's
  own video meanwhile: `Con_CardVideo` (far slot 94) for a `SYS_SCREEN_CTL`
  claim and the console's screen restore, and `cda.mod`'s SaveAll and
  RestAll patches for the Desk Manager's menu.

---

## Scrolling

The ring has `CON_BUF_ROWS` = 100 rows. `VT_TOP_ROW` is the ring row shown on
screen row 0, and `VT_BUF_ROWS` is the ring size.

- **Full-screen scroll up** (region = rows 0..24): `Con_ScrollRegionUp`
  advances `VT_TOP_ROW`, so the cells need not move. It then moves the pixels
  up one 1280-byte character row with `MVN` in bank `$01` (or counts the row
  while a console write is open, or skips it while a task owns the screen, see
  the render gate). Last, it clears and renders the bottom row. A DECSC-saved
  row inside the region moves up with it.
- **Partial regions** (DECSTBM, `VT_SR_TOP`/`VT_SR_BOT`) and **scroll down**
  (`Con_ScrollRegionDown`, reached from RI at the top and from SD) cannot use
  the ring advance, since rows outside the region would move with it.  They
  copy the region's cells a row at a time (`_Con_ShiftRegionUp`/`Down`, with
  `_Con_CopyRingRow` in `console_buffer.s`), move the pixels with `MVN`/`MVP`,
  and clear the revealed row, so a later full repaint shows the same screen
  (apple/fgx#535, test `scrollrgn`).
- Off-screen ring rows are not viewable: there is no scrollback-paging
  entry point.

---

## Before the console exists: the boot console

`src/kernel/boot_console.s` provides `_BootCon_Init` and `_BootCon_PutChar`.
They print one character at a time through firmware COUT on the 80-column text
screen, by way of the bank-0 `CoutTramp` thunk in `src/boot/loader.s`. There is
no scrolling, colour, cursor control or escape handling. `main.s` calls
`_BootCon_Init` early in `FGX_Entry`. The boot console is used for
pre-`Con_Init` halts (including a bad boot font), the `PANIC` path
(`jumptable.s`), and the module jump-table slot `SYS_CONPUTCHAR` ($00:0350).

The kernel log fills its ring before the console exists. `_BootScreen`
(`main.s`) calls `KFAR_CON_INIT`, replays the ring onto the SHR console and
then sets `_kernLogMirror`, so later log lines are mirrored live.

---

## Tests

`tools/mame_test/run.py` reads the live console's `charbuf` through
`_kConsoleBank` (and any VC's through `_kVcBank`) into `screen_text`. Most
screen assertions therefore check the cell ring, not the pixels. Tests worth
knowing, all in `tools/mame_test/tests/`:

| Test | What it holds |
|---|---|
| `smoke.json` | The gate: boot to a prompt, run `ls /`, read the listing off the console |
| `conpaint.json` | The SHR pixels match the CharBuf cell for cell at idle (`conpaint_check.py`). This is the one test that checks the pixels. |
| `coninv.json` | Per-cell fg/bg buffers survive scrolling |
| `fontload.json` | `font bold` loads and `font` marks it active from the kernel's `CurrentFontName` |
| `vivc.json` | vi draws a full screen on VC 1, read from `_kVcBank[1]` |
| `vccurstype.json` | Typing at a VC's login prompt keeps the cursor |
| `sscon.json`, `ssconscroll.json`, `ssansi.json`, `ss4focus.json` | Second Sight back end: VC 3 on the card, ring mirroring through scroll, 16 colours and CP437, Option-4 focus |
| `a2fcon.json`, `a2fconhand.json`, `a2fconclaim.json`, `a2fconcda.json` | The A2FPGA card (ccc-ample MAME, `MAME=...`): 45 rows and SIGWINCH, 256 colors, the cursor and the font on the card's picture; the IIgs's video for an SHR claim and the Desk Manager's menu |
| `conquiet.json` | A console not on screen draws nothing; `?1049` is the alternate screen; DECTCEM hides the cursor |
| `frotzscreen.json` | A full-screen program with a fixed status window over a scrolling region |

See [testing.md](../testing.md) for running them.

---

## Gotchas

- `$E0C034` is border colour (low nibble) plus clock control (high nibble).
  Always read-modify-write it.
- `console_bankpatch.s` is maintained by hand. A new `STAL`/`LDAL CON_*BUF`
  or `MVN $03,$03` site needs a `_kcbNNN`/`_kcmNNN` label and a table entry.
  A missing entry leaves a bank byte at its assembled value, and the boot shows
  it (wrong-bank glyphs or a blank screen).
- `VT_RENDER_STATE` has a load-bearing zero pad at `$5B`, because core-bank
  readers take the cell 16-bit (`include/console.s`).
