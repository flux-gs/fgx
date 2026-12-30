# Changelog

All notable changes to FGX, a port of 2.11BSD to the Apple IIgs.  Format:
[Keep a Changelog](https://keepachangelog.com); versions:
[SemVer](https://semver.org).  See docs/VERSIONING.md.

## [2.6.0] - 2026-12-30

This release adds a graphical login panel and a boot screen, USB game controllers (PlayStation 5, Xbox and most other gamepads), https for wget, and pictures, music, games and shows for the A2FPGA card, with a second disk for the shows. The A2FPGA card needs the firmware files of this release for all of that. Programs that were compiled for FGX 2.5 have to be compiled again: the ABI is now 3.

### Build

- The system disk is filled by one process, in 12 seconds for 231
  make_ufsboot.sh ran fgxfs.py once for each of some 450 files, and each run
  started Python and opened the image again. The commands are now collected and
  given to `fgxfs.py batch`, which does them all to one open volume. The image is
  the same but for the times of symbolic links.


### Changed

- fcc: denser code, and the bugs OpenTyrian found
  Wrong code, each with a fixture in tests/M47: a struct local initialized
  from an expression stored one word; sizeof *a of a multi-dimensional array
  was the element's size; an unsigned char times or shifted by a constant
  stayed unsigned; unsigned long literals were signed; #if had 32-bit
  arithmetic.  libc: calloc's product and fread/fwrite's counts past 32767.

- fgx_dyn: --order says where a packed program's functions go
  A TransWarp GS holds one copy per address modulo 32 KB, so functions that
  run every tick and share low address bits reload each other, at about 0.5 us
  a miss on a real 10 MHz machine.  --order FILE, or "order" in a program's
  manifest entry, names the functions that open each bank of a program linked
  with --pack; the rest are packed after them by size.

- fcc: sizeof a row of a 2-D member reached through a pointer to an array
  `sizeof((*p)[0].text[0])' on `char text[90][37]' was 4, the pointer the row
  decays to, where every other spelling gave 37.  The row's size is the step of
  the subscript that names it.  OpenTyrian's data cubes had no room on a line
  for a word of more than three letters.  846 tests pass, and one more.

- libc: memcpy of more than 32 KB
  Its count runs down in Y until Y is negative, so a copy that starts there
  moved one word and stopped.  memset has done larger ones in two parts.

- fcc: a byte member past 255 bytes of frame is stored where it is
  The address of such a slot was worked out after A was made eight bits wide, so
  its high half was lost and the byte went elsewhere in the frame, silently:
  `struct r x = { p, n, 0 }' in a function with a large array left x's last
  member as it was.  OpenTyrian took its saved games to be invalid.  Nothing in
  libc or the static libraries was compiled that way.  848 tests pass.

- fcc: sizeof an array reached through a parenthesized operand
  `sizeof((s).buf)' was 4, the pointer the array decays to, and
  `sizeof((p)->m[1])' an element: the operand was built as an expression, which
  keeps neither.  A macro that parenthesizes its argument writes these, and
  OpenTyrian's string type put its tag byte at [3] and looked for it at [15], so
  its settings file came out as junk.  Such operands are now sized from their
  declarations.  A row of a 2-D array parameter, `q[1]', was an element's size
  with or without the parentheses; that too.  849 tests pass.

- fcc: a struct-valued ?: with an arm `*p'
  A struct value is its address, but the arm was built as a load, so
  `x = c ? *p : a[i]' took the struct's first word for the address and copied
  from there, silently; `c ? *p : *q' was refused.  The arm is the pointer now,
  and arms of different struct types are an error.  OpenTyrian's fade to white
  ended yellow.  850 tests pass.

- fcc: a local array indexed by what a pointer points to
  `small[p[x]]' took the element's bank from _fcc_ptr+2, where reading p[x] had
  left p's, and read that bank instead of the stack's; `small[p[x]] += v' read
  and wrote there.  The bank is staged again when the index has used the cell, as
  it already was for a pointer base, and `*q' counts as using it.  OpenTyrian's
  levels lost their backgrounds.  No other fixture's code changed.  851 tests
  pass.

- kernel: SYS_SOUND_TICK runs the DOC's owner on the 60 Hz tick
  A program that plays music has to be called 50 or 60 times a second. ntpplay
  sets a DOC oscillator to interrupt it, and each such interrupt goes through the
  ROM's whole dispatch, about 750 cycles and as many bytes of code. The heartbeat
  comes at that rate anyway: sound_tick (137) claims the DOC, as sound_claim (86)
  does, and has the heartbeat call a routine of the caller's.
  
  The call is a far slot that is an RTL, or a JML to the routine: 17 cycles a
  tick when there is none. The routine goes when its owner exits or is killed,
  with the rest of what sound_claim undoes, and at an exec's commit, because the
  bank it is in is freed then. The far bank's table had one slot left and has
  eight more. The core had ten bytes left: the call sites are paid for by handlers
  sharing the end that answers 0.
  
  Sound_StopDoc sets up the bell's oscillators and its wave again. It zeroed all
  volumes and nothing set them after, so the bell was silent from the first
  program that had claimed the DOC to the next boot.
  
  soundtick, in /testbin, counts the calls and execs and exits with it on.

- fcc: a two-dimensional array is a pointer to its rows, in parameters too
  K&R A.7.1 makes an array in an expression a pointer to its first element, and
  A.8.6.2 says what that is for `long a[3][4]': "arrays are stored by rows".  So
  `a + 1' is 16 bytes on, `*a' is the first row and `**a' its first long.  fcc
  did that for `a[i][j]' and little else, and was silent about the rest:
  
    The name of such an array, or a member that is one, was a pointer to the
    element.  `a + 1' was 4 bytes on, and `**a' read, and `**a = x' stored,
    through whatever the array's first bytes made as a pointer.
  
    `*p', p a pointer to an array, was a load of the row's first bytes, with the
    same end for `**p', `*(*(p + i) + j)' and `q = *p++'.
  
    A.10.1 makes a parameter declared as an array a pointer to its element, here
    a row.  Old-style definitions forgot the inner dimensions, so `char p[][4]'
    was a char *, and so was `A p[]', A an array typedef, in both styles.  An
    ANSI `char p[][4]' was indexed rightly but `p + 1' was one byte on.
  
    `&sa[i].m[j]' and `&p->q->m[j]' were j elements on, not j rows.
  
    A member that is an array of pointers, one `->' away, was loaded and not
    converted: `p->names + 1'.
  
    `unsigned p[][4]' as a parameter, and `p->s.u[i]', compared as signed.
  
  All of these now have the pointer to a row that `T (*p)[N]' has had, from one
  rule (ast_ptr_to_array), and every way to write such a parameter goes through
  one reader (parse_row_param).  `long p[][4]', `char *p[][4]' and
  `T (*p)[N]' are new as parameters.  Rows of an odd number of bytes, which were
  refused, have their own size.  Arrays of four dimensions and more are still
  only indexed rightly, and docs/fcc-known-issues.md says so.
  
  No program, library or module of FGX's own compiles differently.  7,674
  combinations of declaration, element type and operation give the right answer
  on FGX; of the 2,691 that compiled in a first version of that list, 1,488 had
  not.
  
  The runtime oracle also takes the five fixtures the last commits added.

- fcc: no frame base in a function that never reads it
  Every function pushed the caller's _fcc_fb, set it to its own frame and
  pulled the old one back at each return: 26 clocks and 9 bytes a call.
  Only `&local' reads it; locals and parameters are n,S. A pass over the
  finished text now takes it out of a function that has no such read and
  moves the parameters down by the two bytes no longer pushed.
  
  With nothing left that needs S in A, a frame of one or two words whose
  stack guard is off is pushed with PHA and pulled with PLX, and the
  callee-saved words come back through X. A keeps the return value, so
  the TAY and TYA around the teardown go. A function with callee-saved
  words and several returns frees its locals in the shared tail.
  
  A callee that leaves _fcc_fb alone preserves it, so objects from before
  and after this change link and run together.
  
  stack_check.py follows the new shapes and checks more than it did: the
  pushes of a prologue against FRAMESIZE, and at every return that what is
  pulled is what was pushed, each band word into its own register.
  
  FCC_NO_FRAMES=1 leaves the frames as they were.

- fcc: settle frame gates in the peephole, and four rules they had hidden
  A parameter access and the stack guard are written as DO .. ELSE .. FIN
  on the frame size, for the assembler to choose. The size is in the text
  by the time the peephole runs, so the choice is made there, first, and
  every pattern after it reads straight code.
  
  New rules:
  - a constant that goes through a stride at run time, as the 0 of
    player[0].x did, is folded, and LDA #n / CLC / ADC #sym with it
  - an operand is used where it is, not copied to _fcc_tmp_b with A kept
    in X meanwhile
  - two operands that change places through _fcc_tmp_b do it in two
    instructions
  - x > 0 is BMI and BEQ, not a subtraction from 0 with its overflow
  
  A file with __asm in it gets the _fcc_tmp_b rules too: a block is judged
  by whether it reads the cell before it writes it, not by its labels.
  
  824 of 824 scored fixtures give their exit codes on FGX in MAME.

- stack_check: an __asm block may write a table through S
  A table in bank 0 is written fastest with PHA and read fastest with PLA.
  The line that moves S to it says `; fccstk away', the one that puts it
  back `; fccstk back'. Between them pushes are not the frame's; an n,S
  operand, a call, a return, or a branch to where S is the stack is an
  error.

- fcc, fgx_dyn: --dp, a program's busiest globals in the direct page
  $10 to $6D of a task's direct page are free. A dynamic program can name
  the globals that go there, one file for the compiler and the linker (a
  manifest record's "dp"). They cost a byte and a clock less to name, and
  a pointer is read through in place: p->x is LDY #n / LDA [p],Y with no
  copy of p in a far-pointer register.
  
  fcc refuses what cannot live there: an array, a global whose address is
  taken, one with an initialiser, or one of another size than its line.

- fcc: --dp, an __asm label @x is not the global x
- fcc: an object in the data bank is read without a pointer to it
  A member of a global struct or of an element of a global array was
  reached by building its 24-bit address in a far-pointer register, with
  PHB / PHB / PLA for a bank the data bank register already holds. Where
  the register does no more than that before it is free, a constant
  address is now named (LDA player+216) and a computed one goes through X
  (TAX / LDA: 2,X in place of 29 clocks and 12 bytes).
  
  The emitter says at each return of a function that gives back no pointer
  that _fcc_fpr0 is free, which this and the pass over promoted pointers
  both need to know.
  
  A function with no locals kept its frame base once the conditionals
  around the stack guard were settled early: fixed, with a unit test.
  
  824 of 824 scored fixtures give their exit codes on FGX in MAME.

- netprobe7: np7_jump takes a local's address again
  Its setjmp test counts on the function that jumps having set _fcc_fb to
  a frame of its own. The address of a parameter does not take that any
  more, and a function with no other use for it now leaves _fcc_fb alone;
  the address of a local does.

- srcdepth_loud: the kill comes after =V246 now, not about =V205
  bsh's frames are smaller, so a sourced script goes deeper before the
  stack guard kills it, as loudly and by the same detector as before. The
  marker the test looks for had scrolled off; it is =V23 now.

- fcc: --dp, no direct-page global after an __asm block has moved D
  Between TCD and PLD such a name is some other page's cell. OpenTyrian's
  check of the Ensoniq had D on the I/O page and counted its errors there.

- a2fpga, cardsound: the card counts what its Ensoniq copy does
  The card plays a copy of the IIgs's DOC over HDMI from its own copy of
  sound RAM in the card's SDRAM.  doc5503.sv now counts the wave-data
  fetches it makes, the ones that miss their oscillator's slot and play
  $80 in place of the sample (osc_handle_data's timeout), the scans of
  the oscillators, and the scans whose left or right sum reaches the
  output's limit after the GLU's doubling (|sum| of 2^17 and up).  With
  sound_glu's existing count of dropped sound-RAM writes they are read
  through the register file at $00E0-$00EF, low byte first; the card
  holds a copy still while the index is in that range, so one pass reads
  one moment.  MAME's model answers zero there, as for the build stamp.
  
  cardsound(1) reads them twice, the given seconds apart, and prints the
  change and the totals.  It reads with card_get, interrupts off, so it
  cannot come between the console driver's index and data accesses.
  
  Measured on an A2N20v2 card in a IIgs with a 15.4 MHz TransWarp GS,
  ntpplay playing beyond2k.ntp, the console idle and then scrolling
  ls -lR /usr: 22,156,830 fetches, 0 late, 0 dropped writes, 0 clipped
  scans.  Logic 60% (12,334 of 20,736), BSRAM 24 of 46, timing met.

- a2fpga: the Ensoniq copy follows the system volume, and starts notes as the DOC does
  Four faults in the card's DOC copy, found by reading the sound path
  against MAME's es5503.cpp and the IIgs Hardware Reference.
  
  The level.  The mix was the sum's bits 17:3, doubled again in the GLU,
  so four oscillators at full volume and amplitude on one side reached
  the 16-bit limit and were clipped flat, and the system volume, bits
  3-0 of the Sound Control register ("$0 is low volume, $F is high
  volume", Hardware Reference p. 105), did nothing: the code that used it
  was commented out.  doc5503 now hands the scan's whole 24-bit sums to
  the GLU, which scales them by (volume + 1) / 16 and shifts by 7 before
  limiting, so at $F eight such oscillators reach the limit, at half the
  old level.  MAME's apple2gs applies the volume to the speaker only;
  the card follows the Hardware Reference.  The clip counter at $00E9
  counts against the new limit at volume $F (|sum| of 2^18 and up).
  
  The speaker.  top.sv added the speaker's 4,096 and the Mockingboard to
  the DOC copy in 16 bits, so a loud peak with the speaker on wrapped to
  the opposite extreme, a crack.  The sum is now taken in 18 bits and
  limited.
  
  Key on.  A CPU write to an oscillator's control register cleared its
  accumulator whenever the halt bit was 0, so rewriting the control byte
  of a playing note (its channel, its mode) restarted the waveform: a
  click.  es5503.cpp clears it only when a halted oscillator is started,
  `(control & 1) && !(data & 1)'; the card now does the same, comparing
  with a copy of the 32 control registers kept from every write to them.
  
  A CPU halt in swap mode.  es5503.cpp runs halt_osc when the CPU halts
  a running oscillator with mode bit 0 set, and halt_osc, for an
  oscillator whose mode was swap, starts its partner: halt bit cleared,
  accumulator zeroed.  The card ignored the case; it now does that, in
  the next free cycle after the write.  ntpplay halts every oscillator
  before it reprograms it, so it meets neither of the last two.
  
  On an A2N20v2 card in a IIgs (15.4 MHz TransWarp GS), ntpplay playing
  beyond2k.ntp: 22,214,099 fetches, 0 late, 0 dropped, 0 clipped; the
  console, crypto(4) and the SD root unchanged.  Logic 61% (12,518 of
  20,736), BSRAM 24 of 46, timing met.

- a2fpga: an Ensoniq oscillator at resolution 7 reaches the end of its table
  The accumulator mask shifted 1 by (1'd1 + curr_res_w), whose width is
  that of its widest operand, three bits: at resolution 7 the sum 8 wrapped
  to 0 and the mask kept only the low 16 of the accumulator's 24 bits.  The
  accumulator never reached its overflow bit (17 + resolution), so a
  one-shot oscillator never halted and a free-running one looped a fraction
  of its table.  Resolution 7 is the setting for a 32K table played a
  sample per scan.
  
  The operands are now 9 and 4 bits.  iverilog, old against new, for
  resolutions 0-7: 01ffff 03ffff ... 7fffff agree, and 7 gives ffffff where
  it gave 00ffff.

- doc128: play 128K from the A2FPGA card's Ensoniq
  The card's DOC copy has two 64K banks of sound RAM, reached through its
  own GLU window at $C0B8-$C0BB: control bit 4 picks the bank the CPU
  writes, and bit 6 of an oscillator's table-size register the bank it
  plays.  doc128 checks that the banks hold different bytes at one
  address, fills both, and plays them as four 32K one-shot tables, each
  on a left and a right oscillator (4-11), starting each when the one
  before halts.  With no file it plays an eight-note scale, 16K a note,
  notes 5-8 in the upper bank; a file is 8-bit unsigned samples at
  26320 Hz, up to 128K.  -6 keeps everything in the lower bank, as a IIgs
  must, and the scale plays notes 5-8 twice.  The bell's wave in page 0
  and the oscillator count ($E1) are put back after.
  
  On the real card (firmware 40e0d8b1) the banks read $55 and $AA, all four
  blocks halt, and the scale climbs eight notes; -6 repeats the top four.

- a2fpga, cardsound: the Ensoniq copy is unified with the IIgs's or split
  Bit 0 of the register file's $00F0 gates the native GLU window in
  sound_glu.  Clear, the power-on state, the copy follows every write to
  $C03C-$C03F and plays the IIgs's sound over HDMI, as before.  Set, it
  ignores them and is a second DOC, reached only through the card's window
  at $C0B8-$C0BB, while the IIgs's DOC plays through the motherboard's
  outputs alone.  Apple Reset keeps the bit; switching copies no sound RAM.
  
  cardsound split and cardsound unified set it, and cardsound prints the
  state.  The register-file testbench checks the bit's power-on value,
  write, read-back, and survival of Apple Reset.  Logic 61% (12,495 of
  20,736), BSRAM 24 of 46, timing met.

- doc128: -s plays a stereo file, a side to each bank
  The left samples go to the lower bank and the right to the upper, and the
  two 32K blocks of each side play together on a left and a right
  oscillator: 64K a side, 2.5 s at 26320 Hz.  With -6 the same 2.5 s must
  fit one bank, as on a IIgs: each side is averaged to half the samples,
  left at $0000 and right at $8000, and played at 13160 Hz (frequency 256).
  
  On the real card both play to the end: a car passing left to right
  (-12 dB to +11 dB across the clip) and a ping-pong rally.

- doc128: the DOC chains the blocks itself, and nothing else plays
  Each side now plays its 32K blocks on a swap pair, oscillators 4/5 left
  and 6/7 right.  When a block ends the DOC starts the partner on the next
  at once; the program loads the block after that into the oscillator that
  halted, as swap if another follows and one-shot if it is the last.  The
  blocks had been started one by one from a polling loop, and the gap
  between one halting and the next starting was heard as a click at each
  32K boundary of a steady tone.
  
  Oscillators found running are halted first and left halted.  They had
  been restored at the end, and one that had been running then played the
  new sound RAM at its own pitch, heard as a high note after the last
  block.
  
  On the real card a 440 Hz tone, stereo, stereo with -6, and the scale
  all play to the end.

- a2fpga: a testbench for two oscillators fetching from one table
  Two one-shot oscillators, left and right, play the same 32K sine table a
  byte a scan (frequency 512, resolution 7) from a memory that answers each
  fetch after 3 to 17 clocks, varying.  Every scan's left and right sums
  must be the table's next byte times the volume; one oscillator alone runs
  first as a control.  doc5503 passes: 3,000 scans each, none wrong.

- doc128: leave the oscillator count alone, and set the frequency from it
  doc128 set $E1 to 32 oscillators, for a 26320 Hz scan and frequency 512,
  and wrote the old value back at the end; on a card left at 18 ($E1 =
  $22) that raised the scan rate from 26,320 to about 44,700 Hz at the last
  moment.  It now reads $E1 and sets the frequency from the scan rate,
  894886 Hz / (oscillators + 2): 512 at 32 oscillators, 301 at 18.  $E1 is
  changed, and put back, only when fewer than 8 oscillators are enabled.

- a2fpga: an HDMI audio sample is taken whole, after it has settled
  The 44.1 kHz samples cross from the 27 MHz audio clock to the pixel
  clock with a hold-and-toggle handshake, and the payload and the toggle
  changed on the same audio edge.  The pixel side takes the payload
  through the same two-flop chain as the toggle, so on seeing the toggle it
  could take a word still in transition, some bits from the old sample and
  some from the new.  The path is a false path, so nothing timed it; on the
  real card it hit the right channel, heard as static and a lower level on
  a steady tone.  The toggle now flips one audio clock after the payload.
  
  Located on the real card with temporary taps on the register file: the
  sound block's left and right outputs and the samples handed to HDMI read
  the same levels (peaks about +-3,100 on both sides), so the damage came
  after them; and with left and right swapped at the HDMI word, the static
  followed the right channel's data.  With this change the static is gone
  and both channels sound equal.  Logic 61% (12,591 of 20,736), BSRAM 24
  of 46, timing met.

- doc128: set 32 oscillators again, for a sample a scan
  With the oscillator count left as found (18 on this card) the frequency
  was 301, not a whole number of samples a scan: the DOC repeated and
  skipped samples unevenly, heard as high harmonics on a steady sine in
  both channels.  doc128 again sets $E1 to 32 oscillators (26320 Hz) and
  frequency 512, and puts $E1 back at the end.  This reverts 0618f611.

- doc128: what follows a short file is silence, not the scale
  load() chose between the generated scale and the file by fd < 0, and set
  fd to -2 at the end of the file, so every chunk after the end was filled
  with the scale instead of $80.  A 128,968-byte file left its last 2,104
  samples, 80 ms, playing notes 7 and 8: heard as a short high note at the
  end.  The choice is now made once, by whether a file was given.

- ntpplay: play at the Control Panel's volume, not at $F
  eng_doc_bringup wrote $0F to the firmware's System Volume at $E100CA,
  replacing the Control Panel's setting until the next restart, and every
  write to the GLU control register carried volume $F: master_vol was set
  to $0F at song start, and nine writes used constants ($20, $2F, $6F,
  $00), among them the sound interrupt's $00, which left the volume at 0
  between ticks.  master_vol now starts from $E100CA's low nibble, and all
  fifteen writes to $C03C carry it; the arrow keys still raise and lower it
  from there.  A card that follows the volume, as the A2FPGA card's
  Ensoniq copy does, had played every song at full level.

- ensoniqplay: play at the Control Panel's volume, not at $F
  eng_doc_bringup wrote $0F to the firmware's System Volume at $E100CA,
  and all twenty writes to the GLU control register carried volume $F
  (the CTL_RAM/CTL_REG_INC/CTL_REG constants and literal $2F/$6F, with $00
  in the sound interrupt).  sys_vol now holds $E100CA's low nibble, the
  constants are the mode bits alone, and every write ORs sys_vol in.
  ensoniqplay, ensoniqplaystereo, ensoniqplaystream, ensoniqplaywav16 and
  ensoniqplaybig pass in MAME.

- ntpplay, ensoniqplay: the starting volume is the Control Panel's, from Battery RAM
  The volume was read from $E100CA, which on a ROM 03 IIgs reads $00 under
  FGX whatever the Control Panel says, so both players started silent.  It
  is now Battery RAM parameter $1E, "User volume" (Toolbox Reference vol 1,
  Table 14-3), read with ReadBParam (Misc Tool $0C03) as the kernel reads
  $21 in sim.s; on the real IIgs, with the Control Panel at 0, it reads 0.
  ensoniqplay's MAME tests (ensoniqplay, -stereo, -stream, -wav16, -big)
  pass.

- ntpplay, ensoniqplay: give the ROM's sound interrupt the volume in use
  The ROM's sound interrupt dispatcher sets the GLU volume from the System
  Volume at $E100CA before it calls the handler at $E1002C, and again when
  the handler returns.  Both players took their volume from Battery RAM and
  wrote it to $C03C alone, so where $E100CA held another value the volume
  changed at every sound interrupt.  With $E100CA at 0 and the player at 8,
  a streamed 440 Hz tone on the A2FPGA card's Ensoniq copy was nine times
  louder for 1.8 ms at each refill, a harsh buzz.
  
  Both now write $E100CA with the volume they play at, and ntpplay's arrow
  keys change it too.  Captured on an IIgs with $E100CA set to 0 first,
  8,192 of 8,192 scans of the streamed tone equal the computed output.

- a2fpga: a halted Ensoniq oscillator keeps its place, as the DOC's does
  Measured on a IIgs's DOC, 12 trials of each: an oscillator halted with
  $01 goes on from the byte it had reached when it is started again, and
  one halted with $03 (halted, one-shot) starts at the first byte of its
  table.  The card's copy cleared the accumulator at every start, as MAME
  does.  Its oscillators then stood at other places than the DOC's, and a
  player that refills a buffer on the DOC's interrupts wrote over the half
  the card was still playing: distortion over HDMI and not from the IIgs.
  
  The start now leaves the accumulator alone; the scan already clears it
  for an oscillator halted in one-shot mode.  doc_halt_position_tb checks
  both halts, and doc_pair_fetch_tb halts with $03 to start its tables
  from the top.

- ntpplay, ensoniqplay: halt an oscillator with $03, so it starts from the top
  The DOC keeps the place of an oscillator halted with $01, and the next
  start goes on from there; a halt with $03 (halted, one-shot) clears it.
  Both players halted with $01.  A streamed sound is two oscillators, one
  playing a 512-byte buffer and a silent one that times its refills, and
  they started out of step by whatever the last sound had left, so a
  refill could write over the half still playing.
  
  haltreg and haltosc write $01 and then $03, and the loops over all 32
  oscillators do the same.  Captured on an IIgs, a 440 Hz tone streamed by
  ensoniqplay just after ntpplay had 971 of 8,192 scans wrong, each the
  sample 512 places ahead; with the change none are.

- ntpplay: stop a track's note before its buffer takes the next one
  A streamed note begins by copying 512 bytes of its sample into the
  track's buffer in sound RAM.  The track's last note went on playing from
  that buffer during the copy, about 1.3 ms of the new sample at the old
  note's pitch in front of each note.  Both of the track's oscillators are
  now halted first.
  
  Seen on an IIgs with an A2FPGA card: captured from beatbox.ntp, every
  scan before and after a note's start equals the sample data exactly, and
  the 35 scans in front of it did not.

- ntpplay, ensoniqplay: a signal stops the sound and returns its memory
  SIGINT, SIGHUP and SIGTERM now end playback through the usual teardown.
  Both players hold their samples in Memory Manager blocks from
  SYS_MM_ALLOC, which the kernel does not free when a program dies, so
  each one that was killed kept some 300 KB until the next restart; after
  several, ntpplay could not load its samples and played silence.
  
  ntpplay also sleeps between ticks rather than yielding in a loop: its
  song runs from the sound interrupt and the foreground only reads keys.
  
  In MAME, three songs stopped by SIGTERM each exit 0 and the next one
  gets its memory.

- ntpplay: stop a streamed note's sample oscillator when the note is over
  A streamed note plays on two oscillators, a silent timer and the sample
  beside it.  Two paths stopped only the timer, and the sample oscillator
  went on repeating its 512-byte buffer as a low buzz until the track's next
  streamed note:
  
  - a note placed in sound RAM, starting on a track whose last note was
    streamed.  The oscillator count was overwritten before it was read, so
    the old note's second oscillator was never stopped.
  - a one-shot sample reaching its end.  The timer now runs on for the two
    halves of the buffer still to be played, and then both are halted.
  
  NinjaTracker+ (interrupt_stream_noloop) stops only the timer at the end of
  a one-shot; this differs from it on purpose.
  
  In beatbox.ntp the leftover sound was there 1 percent of the time on the
  right at the start, and all of the time from about four minutes in.

- ntpplay: refill a stream buffer in half the time
  The refill runs in the sound interrupt with interrupts off, and a busy song
  asks for about 300 a second.  The copy is now unrolled 32 bytes a pass and
  stores through the direct page at $C000, as NinjaTracker+'s stream_copy
  does (which unrolls all 256).
  
  One refill, stock 2.8 MHz in MAME: 2.1 ms before, 1.08 ms after.

- ntpplay: a streamed one-shot does not run on into the next instrument
  A refill always copies 256 bytes, so the last one of a one-shot sample also
  took up to 255 bytes of the instrument after it, heard as a short burst at
  the end of the note.  Each streamed instrument is now padded in the pool
  with silence ($80) to a multiple of 256.  Looped instruments already carry
  256 spare bytes after the loop in the file.

- doc128(1): the program's name is plain text, not broken underlining
- kernel: a sound player no longer keeps other programs from running
  Programs can share bank-0 stack addresses: the scheduler parks a sleeper's
  stack to run another program at the same place.  The task that owns the DOC
  was never parked, because its sound interrupt writes its data bank.  So a
  program placed over a player's stack did not run until the song ended, and
  whoever waited for it waited too: with a song playing in the background, ps,
  date or a login hung.
  
  A park moves only the bank-0 stack and direct page, which a sound interrupt
  handler does not use; it runs on the firmware's stack.  The data banks move
  only in Img_Swap, between a process and its fork's copy.  Uimg_Evictable now
  refuses the DOC's owner only while another member of its image group has a
  bank home (Img_Copied).
  
  Three redundant instruction sequences beside it are gone, which pays for the
  test in the core bank: 57,167 bytes of 57,168.
  
  New test: ntpplaybg.

- mame_test: capture entries carry the time, and do not touch the I/O space
  An entry has "us", the emulated time; the frame number is 16.7 ms coarse.
  
  The snapshot of the direct page read 256 bytes at D.  With D at $C000 those
  are the soft switches, and the read of $C0E9 turned a drive's motor on: the
  machine ran at 1 MHz from then on, and the timings with it.

- init, login: a shell starts with SIGTSTP ignored
  A ^Z at the console stopped the Bourne shell with the command it was
  waiting for.  That shell has no job control and init is its parent, so
  nothing continued it: the console was dead until somebody sent it a
  SIGCONT from another line.
  
  2.11BSD ignores the signal in both places: init for its console shell
  (usr/sbin/init/init.c:295) and login(1) for every other
  (usr/bin/login/login.c:428).  A shell with job control sets its own.

- kernel: a continue drops a stop that is still pending
  A process stopped twice needed two SIGCONTs: the second stop was pending
  and took effect as soon as the first continue let it run.  2.11BSD's
  psignal clears it, `if (prop & SA_CONT) p->p_sig &= ~stopsigmask'
  (sys/kern_sig.c:240).
  
  _Kill_Apply sets the pending bit with an index instead of four copies of
  the same three instructions; the core bank has 32 bytes free, from 1.
  
  New test: shsusp, for this and for init's half.

- ntpplay: a second oscillator's interrupt is not lost with the ROM's
  The ROM's sound interrupt handler reads the DOC's $E0 twice, to prime the
  GLU's pipeline and for the value.  Where each read fetches, that takes two
  oscillators' interrupts and passes on one; the other is still in the
  pipeline, and the handler discarded it as its own priming read.  That voice
  then missed a refill, and its next ones went into the half being played.
  
  The handler now looks at that value first, and serves it when it is another
  oscillator's.  Where the GLU fetches once, the value is the ROM's again and
  nothing changes.  MAME as released fetches twice; whether the IIgs does is
  not established.
  
  beatbox.ntp's busy passages in MAME, 2.8 MHz: 3.9 to 5.9 percent of the
  refills missed before, none after.

- ntpplay: a note does not take the last one's refill for its own
  A note that replaces a streamed one on the same track restarts the same
  timer oscillator.  If the old note's interrupt was still pending -- the tick
  that starts the notes runs in the sound interrupt, for up to 14 ms -- it was
  served after the start: a refill went into the half being played, and the
  halves were the wrong way round for the whole of the new note.
  
  trigger_stream now halts the oscillators, takes the track's job away and
  serves what is pending, so the old request is dropped.  The other tracks'
  refills are served there too and no longer wait for every note of the tick.
  A tick that falls due meanwhile runs when the current one is over.
  
  Three busy passages of beatbox.ntp in MAME, 2.8 MHz, with the DOC's
  interrupts acknowledged as a IIgs does: 5 of 201 streamed notes had their
  first refill early before, none after.

- ntpplay: a time counter, keys on any terminal, and ^Z stops the song
  - While it plays, one line shows the time, the place in the order list and
    the row.
  - The keys are read from the standard input in CBREAK mode, without echo, so
    q, Esc and the arrows work in a telnet or ssh session too; SYS_POLLKEY
    answers a pty with no key.  A player that is not its terminal's foreground
    job leaves the keys alone, also under a shell without job control, where &
    gives it /dev/null.
  - ^Z under a shell with job control halts the sound with the player, and fg
    goes on from the same row.  Before, the interrupt played on.

- ntpplay: the time counter runs at the engine's 50 ticks a second
  The DOC has two slots a round besides its 32 oscillators, so oscillator 31
  interrupts 50.0 times a second and not 51.5; the time was 3 percent slow.

- ntpplay: a streamed note has its own instrument's volume, and more songs play
  - A streamed note took its volume and finetune from the instrument with its
    track's number.  A quiet instrument could play at full volume, or a little
    out of tune.
  - An instrument is streamed when its type says so (bit 3), not when its page
    is 0: that is also the first page of sound RAM.
  - A track's stream buffer is the two pages the file keeps for it.  They were
    taken from the top down, and a track whose pages met a sample was silent;
    that was so in one song of six in a collection of 4,241.
  - A pattern of more than 9 tracks ran over the pattern buffer.  Up to 16 are
    played now, and 64 instruments for 32; names up to 255 characters fit.
  - Versions 0 and 1 of the format are refused; they were read as version 2.

- ntpplay: a screen, a jukebox and a pause
  - On a terminal the player shows the song's title and make-up, a meter for
    each channel, a colored bar for each pitch, the instruments with those
    that play lit, and the time and place.  It uses all of the A2FPGA card's
    160x45 console and fits 80x24, telnet included.  -p, a pipe or the
    background give the plain lines.
  - More than one song, or a folder, is played in turn; n and p change the
    song.  A song that cannot be played is passed over.
  - Space pauses.  The volume carries over to the next song.
  - ntpplay(1).
  
  The engine only leaves each note's number and instrument for the screen,
  which is drawn in the foreground ten times a second, what changed of it.
  At 2.8 MHz in MAME no refill came early or late with it, at 160 columns or
  at 80.

- ntpplay: a folder opens a file selector
  `ntpplay /mnt' shows the folders and songs of /mnt.  Return opens a folder
  or plays a song and those after it, the first line plays them all, the left
  arrow goes to the folder above, and a letter to the next name with it.  The
  title, tracks and size of the song under the bar stand beside the list.  q
  in a song goes back to the list.  With -p or without a terminal a folder's
  songs are played in order of name, as before.
  
  An instrument without a name is shown as "sound 3".

- ensoniqplay test: a half-second tone is 29 or 30 ticks
  It is 30.0 long, so where in a tick it starts decides which is counted.

- ntpplaybg test: count the running player, not a word of the command
- ntpplay: the progress bar stays in its place at the end of a song
  After the last row the engine's position is one past the end, and the bar
  was drawn that much too long: over the volume and the line below it in a
  song of one position, where it was twice its length.
  
  A song whose jump goes past its end stops there.  It would have read a
  position left over from the song before.

- kernel: a SYS_SOUND_TICK routine goes when its task exits, whoever has the DOC
  _Exit_Core took the routine off only if the dying task still owned the DOC.
  SYS_SOUND_CLAIM gives the DOC to its caller and leaves the routine, so a
  program that had one on, lost the DOC to another, and exited left the
  heartbeat calling into banks it had given back, 60 times a second.
  
  Sound_Exit, in the far bank, now takes the dying task's routine off by its own
  pid, and then silences the DOC if that is the task's too.  It has the whole of
  the decision, which gives the core bank back 8 bytes.
  
  soundtick has the case: the claimer watches the count in the memory the
  routine's task has left.  Without the change it sees 30 calls in 30 ticks.

- fcc: a pointer kept over a safepoint, a comparison's skipped 0, and int results
  A pointer register was kept through a loop's safepoint.  _fcc_safepoint was
  taken for one of the runtime's helpers, which leave _fcc_fpr0..7 alone; it
  yields, and a signal's handler runs there, C that may use them all.  So in
  `while (n < 5) { sa[i].b += n; n++; }' the loop could go on reading and storing
  through the handler's pointer.  signal_in_loop takes a SIGALRM in such a loop.
  
  `ca[p < q]', p and q long long or long double, had no index when the answer was
  0: the 0 and the 1 were skipped to by `*+5', which the peephole does not see, so
  it made the `LDA #1 / TAX' at the end an `LDX #1' for one path only.
  `x + (p < q)' and `sa[p < q].b = v' went wrong the same way, and had before.
  There are labels now.  Without the blind skips the peephole also finds a few
  things to remove in 32 fixtures.
  
  The result of a comparison, && or || kept its operands' signedness, so
  `long l = -(x && 4294967295UL)' was 65535.  K&R A.7.9: "The type of the result
  is int"; A.7.10 has the same rules, and A.7.14 and A.7.15: "The result is int."
  `-uc' and `~uc', uc an unsigned char, were widened as unsigned; A.7.4.5 and
  A.7.4.6: "The type of the result is the type of the promoted operand."
  
  `#if -1 < 0xFFFF' was false.  0xFFFF is an unsigned int in an expression, but
  A.12.5 has "each integer constant is considered to be suffixed with L, so that
  all arithmetic is taken to be long or unsigned long".  Only a U suffix, or a
  value no long long holds, makes one unsigned there.
  
  857 tests pass, and the 36 fixtures whose code changed or is new give the right
  answer on FGX.

- ABI 3: programs and libc.so agree on the direct page
  The high words of a long long or long double operand, and _fcc_tmp_b, are in the
  direct page at $6E-$77 now, and libc.so's arithmetic reads them there.  A program
  of one compiler and a libc.so of the other bind by name and disagree: compiled
  before, one that uses long long stops for want of _fcc_q2; compiled now, with an
  older libc.so, it gets wrong answers and no error.  docs/userland-abi.md,
  section 9, has the shared libraries' binding contract among the things that
  change FGX_ABI_CURRENT.
  
  So it is 3.  The loader answers a program of ABI 2 with ENOEXEC, static ones
  too, and fgx_ld refuses to link the two.  Every program has to be compiled again.
  
  The expected output of the fixtures changes in the FGX2_MODE line and nowhere
  else.  The four programs the exec tests stage are stamped again, or they would be
  refused for their ABI and not for what each is there to show.

- a2fpga: sprites that shadow, average or recolour what is under them
  Byte 7 of a sprite's entry is its mode: cover as before (0), halve the low
  nibble of what is under it, average with it, or give it the entry's hue.
  The compositor reads what is under from a copy of the line buffer, 4 more
  block RAMs.
  
  card_layers_tb passes in Verilator at waits of 1, 2 and 14, and its new
  tests fail with the forwarding taken out.  The bitstream builds with no
  timing violations (clk_logic 74 MHz).  MAME's card does the same, all
  230400 pixels of gxbench's picture.  OpenTyrian uses it on a real card.

- mame_test: a slot card's screen beside each picture
  png_snaps also saves a card's own screen, as NAME_card.png.  The pc sampler
  falls back to one sample a frame when its coroutine never runs, where it
  wrote a total of 0 without a word.

- gxbench: what the A2FPGA card can draw in a frame
  The measurements for the Genesis recompilation plan, with the report in
  tools/gxbench/PHASE0.md, and the check of the sprite modes (gxbench m,
  modes_check.py).  The figures are MAME's; the real-machine runs have not
  been made.

- a2fpga: three layers of 24x28 cells, a window, and 4,096 tiles
  $0164 bit 0 makes the picture's layers of 24x28 cells: B, A and a third, C,
  each from a map of 1,024 rows of 16, so a whole level is on the card and a
  scroll is 4 bytes.  The layers and the sprites show only inside a window, and
  a sprite can go behind B, A or C.  $0130 has targets for the maps and the
  cells.  Without $0164 the picture is as it was.
  
  A sprite's tile number has a twelfth bit, for 2,048 more tiles that sprites
  alone can use.  $0011 bit 7 says all this is there.
  
  The strip list is now a plain bit array asked for as block RAM: as an array
  of structs Gowin made 4,600 registers of it and could not place them.
  
  card_layers_tb passes in Verilator at waits of 1, 2 and 14 (1,727 of a
  line's 2,400 clocks at worst with cells), and a2fpga_register_file_tb and
  picture_tb pass.  The bitstream builds with no timing violations (82 MHz
  where 54 is needed).  MAME's card does the same.  OpenTyrian runs on it
  and on a real card.

- a2fpga: a recoloured sprite can be brighter too
  Mode 3 gave a sprite another hue and kept its shades.  Tyrian's filter also
  ORs a value into the shade: 9 for ice and for the zinglon's flash.  Bits 3
  and 2 of the mode byte now OR in 8 and 1.
  
  card_layers_tb passes with random values of them, at waits of 1, 2 and 14.
  The bitstream has no timing violations.  OpenTyrian uses it on a real card.

- a2fpga: two register bytes in one 16-bit store
  An accelerator waits for the IIgs's bus once a store: about 2 us on a
  TransWarp GS, most of what it costs to send the sprite table.  An index
  written with bit 14 set makes $C0BC a data port as well, until $C0B7 is next
  written, so a 16-bit store to $C0BC is two registers in a row (feature bit
  15).  $C0BE, the other neighbour of $C0BD, is the window's lock.
  
  The SD card's copy of the index knows of it.  The card in MAME has it too.

- starfall(1): a flight to music, on the A2FPGA card's cells and sprite modes
  A minute and eight seconds, and again: a title, rocks, squadrons, a space
  station, a mothership and a jump.  It shows what the card's new gateware has:
  three layers of 24x28 cells, one of which averages with what is under it;
  sprites that darken, average, recolor and brighten; sprites behind the front
  layer; the 2,048 further tiles; and the 16-bit store, which sends the sprites'
  table two bytes at a time.
  
  The music is the IIgs's own Ensoniq's.  SYS_SOUND_TICK calls a short routine 60
  times a second that hands the DOC the registers written down for that tick, and
  its count is the clock the flight is drawn by.  Who is where at each tick, and
  every shot's sound, are in starfall.dat with the pictures.  tools/mkstarfall.py
  draws, composes and scripts all of it and uses no other source; it needs numpy
  and Pillow, so the file is committed, as cardshow's pictures are.
  
  It shows 53.7 pictures a second on an Apple IIgs with a TransWarp GS and an
  A2FPGA card.  In MAME that is 59.5 at 16 MHz, 54 at 7 and 28 at the stock speed;
  the console comes back, and silence, after a kill and after a kill -9.

- a2fpga: each row of the picture moves by its own rule, and has its own color
  With LINES bit 0 set, a table of 8 bytes for each of the 360 rows says how much
  of one number, pan, each cell layer moves across by there, how far down it
  looks, and how much of a sine wave moves it.  A program stores the table once
  and sends pan and the sine's phase each frame: five bytes for a floor in
  perspective, a reflection, water or hot air.
  
  With bit 1 a pixel of index 0 shows its row's color, from a second table: a sky
  of up to 360 colors that uses none of the palette's.
  
  CELLS bit 2 makes the layers' maps 512 rows of 32 cells, 768 pixels across, for
  a picture that moves sideways.  $0012 bit 0 says that all of this is there.
  
  Where the layers are on a row is worked out while the bitmap is painted, about
  60 clocks, and the same way with the effects off, in place of the counters.
  card_layers_tb has rows moved by tables of any numbers, over the maps' corners
  and with 64 strips of sprites on every line; none is late.  The build meets its
  timing, with 68% of the logic and 32 of 46 block RAMs.  It has not been on a
  card.  MAME's model does the same.

- starfall: the player is cardplay, and twice as fast
  What makes the sprites' table of the objects there are is assembly, and keeps a
  straight one's place in place of working it out from its age.  At 7 MHz in MAME
  starfall shows 59.9 pictures a second where it showed 54, with 65% of the time to
  spare; -v says how much.
  
  The program plays the file that has its name, so that a second show needs none
  of its own: how the layers move, the captions and what goes to the card when are
  in the file with the rest.  tools/cardplay.py is what the scripts that make the
  files share.

- moonmere(1): a tale of a lake, made of the card's rows' effects
  Sixty-seven seconds, and again: a castle whose lake is the far shore looked at
  upside down, each row moved by a sine wave; meadows whose rows go by at
  different speeds; a cave whose air shakes over the fire; and the lake again as
  its sky, a color for each row, turns to day.  A dragon of 21 sprites on one path
  goes through it, with its reflection.  The program sends the rows' effects as
  five bytes a picture.
  
  It is another file for the player that starfall has.  tools/mkmoonmere.py draws,
  composes and scripts it, and uses no other source.
  
  At 7 MHz in MAME it shows 59.6 pictures a second, with 52% of the time to spare.
  It needs the firmware of two commits ago, which has not been on a card.

- a2fpga: a layer that lives, and wires from the sound to the picture
  With LAYERS bit 5 set, layer A's place is taken by 320x180 cells that follow
  rules.  A cell is a byte: its hue is one of 16 materials, its shade how it looks
  and how old it is.  Tables say what each material weighs, whether it moves,
  slides and flows, what it ages into, and what any two that touch make of each
  other; 16 sources put cells in.  The card works out four steps of all 57,600
  cells a frame and is sent nothing: sand, water, fire and vines are a program's
  tables, not the card's.
  
  With WIRES bit 0 set, 32 wires go from the card's copy of the Ensoniq to the
  picture.  Each takes the loudest of the oscillators it is told to, and moves
  something by it every frame: a hue's brightness, a cell layer, the rows' waves,
  16 sprites or which picture they show, or how much a source of the living layer
  gives.  LINES bit 2 moves the rows by the sound's own wave in place of a sine.
  
  The rows' pan and all else stay as the program set them; the wires' numbers are
  added.  The palette is kept twice, as written and as shown, and the second made
  anew in each vertical blank, so a color written shows from the next frame.  The
  console's row map is in small RAMs now, and is written anew after a reset; that
  freed 1,084 cells of logic, without which this did not route in 13 minutes.
  
  The arithmetic is one C file, a2fpga_effects.ipp, which MAME's model runs and
  living_tb and sound_wires_tb hold the hardware to, bit for bit, with random
  tables, grids and sounds.  In picture_tb, with the SDRAM controller and every port
  busy, a pass over the living layer takes 417,000 of a frame's 900,000 clocks, at
  the lowest priority, and no line is late.  The build meets its timing, with 81%
  of the logic and 39 of 46 block RAMs.  It has not been on a card.

- genesis(1) and tinband(1): a world that lives in the card, and a band it moves by ear
  Genesis is the living layer: a mountain and a lake cut open, 320 by 180 grains.
  The program sends the land and the rules once, and then some 30 times in 72
  seconds which sources give what.  Rain fills the lake, trees grow and burn, lava
  flows and cools, and the lake runs down into the fire and boils; none of it is
  worked out beforehand.  The harp makes the rain and the drums the eruption, by
  the wires from the sound.
  
  Tinband is the wires alone: four robots, their lamps, speakers and crowd, and two
  arcs that are the bass's own wave.  A table of 32 wires, sent once, is all the
  animation there is; after that the player sends captions and the fades.
  
  Both are files for cardplay.  It sends where the layers are, and shows the sprite
  table anew, only when they are not as they were.  It keeps the living layer's beginning in memory to
  put it back each time round, a file says what of the card it needs, and captions
  have a dark color of the palette behind them, where the rows' colors showed
  through.  The time to spare that -v gives no longer overflows.
  
  At 7 MHz in MAME genesis shows 4,390 pictures in 4,440 ticks with 76% of the time
  to spare, and tinband 4,424 with 78%.  They need the firmware of the last commit,
  which has not been on a card.

- pinwheel(1): sprites that turn, from pictures drawn beforehand
  The card does not turn a sprite.  Here every angle is a picture of its own: one
  ship at 8, 16, 32 and 64 angles side by side, ships that point where they fly,
  wheels and pinions of which an eighth and a quarter of a turn are drawn, a rock
  that comes near in 80 steps, and coins.  It is a file for cardplay, and needs no
  more of the card than starfall does.
  
  The player has room for 512 frames of animations, which were 400.
  
  At 7 MHz in MAME it shows 1,189 pictures in 1,200 ticks with 66% of the time to
  spare.

- a2fpga: sprites over the 1280x720 page, a page that scrolls, and a table for the blitter
  The sprite table is shown over the 1280x720 page too, in all its modes.  A line
  of that page has 1,200 clocks and its own reads take 520, so it shows 40 tile
  rows of sprites where a 640x360 line shows 64: the longest comes to 1,013.
  
  In either format the page can be shown from any of its pixels on, round its
  edges, so that scrolling is to draw what comes into view.  The rows below a given
  one show the other page as it lies, and margins hide what is being drawn.
  
  The blitter's fourth command copies through a table of 256 bytes, which darkens
  or tints a rectangle where it is.  A byte at a time, for one block RAM.
  
  With the SDRAM controller and its nine ports busy no line is late and no write is
  lost.  The firmware builds with no setup or hold violation, 83% of the logic and
  40 of 46 block RAMs.  It has not been on a card.

- workspace(1): -s, a softer look
  Windows have round corners at the top, cut out of what can be seen of them, so
  that what is behind shows there.  The front window and the menus that are open
  cast shadows, which are sprites over the page: nothing under one is drawn again,
  and they go along when a window is dragged.  A menu that opens is glass: what it
  covers, copied through the blitter's table.
  
  Without -s, or without firmware that has sprites at 1280x720, all is as before.

- a2fpga: a panel below a page that scrolls can be without sprites
  PAGE_AT bit 2 keeps sprites off the rows that show the other page, in both
  formats.  A 1280x720 program has no window to clip them with, so that somebody at
  the foot of the view was drawn over the panel.
  
  The firmware builds with no setup or hold violation, 82% of the logic.  It has not
  been on a card.

- workspace(1): a glass menu that can be read, and shadows that keep up
  What is under a menu that opens is tinted three parts in four.  A window that
  comes to the front has its shadow before it is drawn, not after.

- drywell(1): a town seen at an angle, at 1280x720 and at 640x360
  The beginning of a role-playing game, to compare the card's two formats: the same
  town, people and view in both, and m goes from one to the other.  At 1280x720
  there are four times the dots; at 640x360 a layer of dust that averages with all
  of it.
  
  The view scrolls by the page's place.  What comes into it is drawn by the blitter
  from pictures on the other page, some 2,000 to a whole view.  People are sprites,
  and so is a wall while somebody is behind it.  Everything is modeled, lit and
  drawn by tools/mkdrywell.py, once for both formats.
  
  cardplay's Ensoniq code is now tune.c, which both programs use; tune_hit() plays a
  sound over the music.
  
  At 7 MHz in MAME it shows 2,791 pictures in 3,002 ticks, with the times it stops
  to change the format, and 38% of the time to spare.

- stack_check: PLP brings back the register widths
  A PHP keeps M and X with the rest of the status, and the PLP that pulls it puts
  them back.  The checker took the widths to be those of the last SEP, so that after
  an __asm block that ends in PLP a 16-bit push counted for one byte, and the
  function's end was reported as below its frame.  The new case of the self-test
  fails without this.

- workspace(1): a window with -s is dragged nearly as fast as one without
  It moves as one rectangle, and the dots behind its round corners are put right
  when it rests.  Its shadow goes along as it is, through the card's wide port, and
  is worked out anew only when something is to be left out of it.  A window that is
  in front already is not raised again.
  
  Nine drags of 20 steps in MAME at 7 MHz: 10.3 seconds before, 5.3 now, and 3.7
  without -s.

- a2fpga, /dev/crypto: things that move and collide, by the card's microcontroller
  Chipmunk2D 7 (MIT license, commit f2f3d662, its files unchanged) runs on the BL616,
  in single precision and 176 KB of its own.  Three requests: $A0 makes a new world,
  $A1 adds bodies, shapes, joints and motors, and $A2 pushes, turns and moves them on by
  up to 8 frames and answers with where each is, what broke and what hit hardest.  All
  are numbered, so that one sent again does nothing twice.  With "answer first" the
  card gives the last result at once and works on the next while the Apple draws.
  ABOUT has a bit for it.  PROTOCOL.md describes all of it.
  
  CIOCCARD passes $A0 to $AF, and ABOUT, for anybody: a game need not be root's.  The
  requests that write the card's programs stay the super-user's, and the driver's host
  test now tries every other number as an ordinary user.
  
  That test also failed for 3 random seeds in 10, by its own doing: the answer it
  means to lose could come late, or in time, and 8 spoiled in a row are a failure the
  driver is right to report.  It loses the one, and never spoils 8 running.
  
  MAME's card has the same code, and takes 5 ms for a frame.  The program for the BL616
  builds as 0.6 and passes check_firmware.sh; it has not run on a card.

- tumble(1): a crane, a bridge, five dolls and a drum, with real weight
  Four scenes for the card's Chipmunk2D: a crane's ball on a chain against a tower of
  crates, a truck on springs over a bridge of planks that can break, dolls with joints
  falling through turning paddles, and 50 shapes in a turning drum.  The arrows drive,
  1 to 4 choose.  The card works out where things are, and the Apple moves the sprites,
  which are drawn beforehand at 32 angles.
  
  tools/mktumble.py makes the scenes and pictures, and with --try runs a scene on
  the computer it is on.
  
  In MAME at 7 MHz the scenes show 766 to 780 pictures in 780 ticks, the drum the
  fewest, with 23% of the time to spare in it.

- tumble(1): a bar while it loads, and how long the microcontroller takes
  card_bar() in the programs' common card.c shows how much of something slow is done.
  Tumble has one for all of its start, and one for each change of scene.
  
  -v says for each scene how many pictures there were in how many ticks, without the
  loading, which it used to count.  -b times 600 steps of each scene with nothing
  drawn: in MAME, where a step is taken to be 5 ms and the wire is modeled, 8.7 to
  11.1 ms with the way there and back.

- a2fpga/mcu: the BL616 runs the world of things from RAM
  Chipmunk and phys.c are 50 KB, which ran from the flash through a cache of 32.  They
  are in RAM now, with libm, and compiled with -O3 and the processor's own square
  root.  126 KB of RAM is still free.  The program is 0.7.
  
  tumble -b on the IIgs, a step with the way there and back, 0.6 and 0.7: the yard
  15.5 and 12.1 ms, the bridge 8.2 and 6.2, the dolls 9.7 and 8.7, the drum 14.2 and
  11.8.  An empty request takes 1.8 in both.

- a2fpga, /dev/crypto: MP3 made into samples by the card's microcontroller
  minimp3 (CC0, commit 0dd168c4, unchanged) runs on the BL616 beside the world of
  things.  $B0 begins, $B1 takes a piece of the MP3 and gives samples, 8 bits or 16,
  one channel or both, all of the samples a second or fewer; the card goes on decoding
  after the answer.  ABOUT has a bit for it, and CIOCCARD passes both for anybody.
  
  A second of 44,100 Hz stereo at 320 kbit takes 12 million instructions.  The program,
  0.8, has 28 KB of stack in place of 8, and 50 KB of RAM are still free.  It passes
  check_firmware.sh and has not run on a card.

- mp3play(1): MP3 through the Ensoniq, decoded by the card
  It gives the card the file a piece at a time and ensoniqplay(1) what comes back:
  both channels in one, 8 bits, 22,050 samples a second for most files.  -b only times
  the decoding.  /usr/fgx/lib/moonmere.mp3 is something to play.
  
  In MAME 30 seconds of music are decoded in 12.6 at 16 MHz, and play with no underrun;
  at 7 MHz it takes 21.7, and the player runs dry 334 times.

- mmc(4): the SD card's driver leaves the microcontroller's answers alone
  Before each transfer it read two bytes at $C0B0 to see whether the card was locked.
  The second is $C0B1, the next byte of the mailbox's answer, and the read took it.  An
  answer that was waiting then failed its check, and was asked for again half a second
  later; eight in a row and the program had "Device not configured".  All that uses
  /dev/crypto beside the SD card had this, ssh too.  It reads the first byte alone.
  
  mp3sd plays an MP3 while cat reads the SD card, and fails without this.

- sched: a program that yields gives whoever is next a whole quantum
  The quantum ran on whatever a program did, so that one that yields once a picture,
  with nothing to do until the display's blank, was made to again in the middle of
  drawing, 15 times a second.  2.11BSD's roundrobin() has no such case: its programs
  sleep, and here one waits for a blank by looking.

- cardplay, drywell, tumble: others run while they wait, and while they load
  card_blank() takes the place of the loop that each of them had: it yields before it
  looks for the blank.  The loaders yield after each 4 KB.
  
  With a 320 kbit MP3 playing, from an SD card in MAME at 16 MHz, pinwheel shows 1,184
  pictures in 1,200 ticks, 724 before, and there is no gap in the MP3 while a show loads.
  
  cardplay's tables for objects and steps are smaller, 960 and 480: the largest show has
  912 and 416, and there is room for a heap again.

- a2fpga: sound from the microcontroller, 16 bits and two channels, over HDMI
  The BL616 sends blocks of 64 samples between its answers, and card_sound.sv asks for
  each as it plays them, 1,024 ahead, so that the two clocks need not agree.  It is added
  to the Ensoniq's past its filter.  It takes 178 of the wire's 200 KB a second.
  
  In the BL616's program, 0.9, what is sent goes out by interrupt, blocks from the
  interrupt that asks for them.  $B0 with 16 plays an MP3 so, resampled to 44,100 if it
  has to be, and as loud as is said.
  
  The FPGA's build: 0 violations, the least slack 0.73 ns with Route_Option 2, logic
  84 percent, CLS 95, BSRAM 42 of 46.  Neither program has run on a card.

- mp3play(1): over HDMI, and through the Ensoniq with -e
  The IIgs only sends the MP3, up to 40 KB a second.  On the IIgs itself the Ensoniq's
  way was too slow: 30 seconds of music took 47.
  
  In MAME what HDMI has is what the MP3 has, sample for sample, with drywell or pinwheel
  and their own music at the same time.  By itself a 320 kbit MP3 takes 38 percent of a
  16 MHz machine's time, and one of 128 kbit 15.

- mkfs(8): make a file system, from 2.11BSD
  The one on the image is made by the machine that builds it, and nothing on FGX could
  make another, on the rest of an SD card for one.  2.11BSD's mkfs.c, with the kernel's
  encoders for what goes to the disk.  It reads the last block before it writes any, for
  there is no label to know the size from, and the root is refused as mounted.

- mkfs(8): the manual's example is /data
- kernel: mm_alloc takes memory back from the buffer cache
  A program that read a few megabytes of its files and then asked for 64 KB was refused
  with over a megabyte free at the prompt before it began: the buffer cache had grown into
  what the Memory Manager had.  Bank_Alloc and _Kmalloc_Big ask the cache for a bank when
  they are refused and try again; SYS_MM_ALLOC now does too, until the cache has none to
  give.
  
  2.11BSD, sys/subr_rmap.c, malloc(): "else if (mp == coremap) { xuncore(size); goto
  again; }".

- run.py: a test's SD card can hold a second volume
  "sd_card" takes the path of one in place of true; it is /dev/mmc0b.

- mp3play(1): -s, to tell a program when the music is heard
  A byte goes to the file descriptor named, so that what plays it can begin on the beat.

- cardplay: an MP3 beside a show, more objects, and a bar while it loads
  - A show may name the MP3 it was made to, and -m gives any of them one.  mp3play(1) plays
    it over HDMI, and the show begins when it says that it is heard.
  - Up to 10,920 objects, 112 at once: they are in banks of their own, not the program's.
  - A bar shows how much of the file is in.
  - The memory is malloc's, here and in tumble and drywell.  It is a bank to itself without
    another 64 KB to find one in, and goes with the process however that ends; what
    mm_alloc gives stays taken after an interrupt.
  - "not enough memory" is said when that is what it is.

- cardplay: say at the end why an MP3 was not heard
  A show went on without its music and said nothing when mp3play(1) could not begin or
  gave up; what mp3play said went under the picture.  It is read from the pipe that tells
  when the music is heard, and printed when the console is back.

- fcc: a static local pointer's initializer can be an address
  `static struct step *s = steps;' was refused inside a function and taken outside of
  one.  K&R A.7.19: "Initializers must evaluate either to a constant or to the address of
  a previously declared external or static object plus or minus a constant", and A.8.7
  speaks of a static object wherever it is declared.  Both scopes now read it with the
  same function.  An automatic variable's address is still refused, and so is a global's
  that such a variable hides.

- fcc: p++->a
  A member, or an element, of what a pointer pointed to before it moved was read only
  with parentheses, (p++)->a, and (*p++).a not at all.  K&R A.7.3: "The operators in
  postfix expressions group left to right", and postfix-expression ++ is one, so the
  tokens are given the parentheses that change nothing, where the other equal spellings
  are brought together.

- cairn(1): a scene as the Infinity Engine's games have them, at 1280x720
  A painted area, a party of three that is sent about with the mouse, somebody who asks a
  riddle, and a fight with throws of the dice that can be stopped for orders.
  
  - The area is read from the engine's own kinds of files, a TIS, a WED and a search map,
    and two of the figures from BAMs, by tools/iefiles.py: GemRB's demo has them, and they
    are in vendor/gemrb-demo with their authors and license, CC BY-SA 4.0.
  - All 1600x1008 dots of it are on the card's two pages in blocks.  To scroll is to have
    the blitter change blocks about; nothing is read or sent for it.
  - People are sprites, and the stones they are behind are sprites over them.
  - Who goes somewhere he cannot see goes by points worked out beforehand.
  
  In MAME, playing by itself: 4,410 pictures in 4,500 ticks at 16 MHz, 2,669 in 3,601 at 7.

- The card's microcontroller listens to Bluetooth LE
  The BL616 has a radio, which no program for the card used.  "make radio" in
  a2fpga/mcu/bl616 makes one that does: requests $B8 and $B9 start and stop it
  and give the list of who is heard, with address, strength, maker and name
  (PROTOCOL.md, "The radio").  It only listens, unless it is told to ask for
  names.  MP3 and the world of things are not in it: with them it would not fit
  into the 256 KB that the updater takes.  It has 248,752 bytes.
  
  Of the SDK it takes the link layer and the radio's own library, without the
  Bluetooth host and without FreeRTOS: the controller handles one message at a
  call, so the main loop does it, and the port's functions, which are weak
  symbols, are ours.  The factory's trim values are read with plain loads from
  the copy that the chip makes of its eFuses as it starts, so the SDK's eFuse
  driver, which can write them, is not in the program.
  
  check_calls.py now refuses a program in which anything has the address of the
  eFuses' controller, or stores to the copy; both are tried on a spoiled
  listing each time.
  
  The radio is off until it is asked for, and goes off when nobody has asked for
  the list for a minute.  Starting it takes longer than a request may, so the
  main loop does it after the answer.
  
  core/radio.c is tested with two million malformed reports under the address
  and undefined-behavior sanitizers.  MAME's card makes up three senders.  Not
  run on a card yet.
  
  "make test" in a2fpga/mcu can run its tests side by side: 2 minutes 9 with
  -j8, 7 minutes 35 before.

- cardradio(1): who is heard of Bluetooth LE
  It starts the radio of the A2FPGA card's microcontroller, listens for 20
  seconds or as long as -t says, and lists the senders, the strongest first:
  address and its kind, dBm, how often, the maker and the name.  -a asks for
  names too; without it nothing is sent.  A name is any bytes that somebody
  sends, so what does not print comes out as a dot.
  
  It needs the microcontroller's radio program, and says so without it.

- The card's radio: keep the library's defaults, and get up again after a hang
  The first try on a card stopped the microcontroller as the radio started, and
  it did not answer until the power went.  wl_cfg_get() fills the parameters with
  the library's defaults, for the strengths and the calibration among others,
  and rf_start() cleared them all after it.  It does not any more.  That this
  was the cause is not shown yet.
  
  So that the next one tells: while the radio is on, a timer looks whether the
  main loop still comes by.  After four seconds without it, or at an exception,
  which the libraries' assertions are too, the place is kept in memory that the
  start does not clear, and the program starts again from its first instruction,
  as after an update of itself.  The chip is not reset, so the FPGA goes on.
  $B9 then answers with state 4 and the place, and cardradio(1) shows it.
  
  An update that is ordered turns the radio off first.

- The card's radio: rand() and srand() without a heap
  The Bluetooth controller's start calls srand(), and the C library's version
  takes its state from malloc().  This program has no heap, so it stopped at the
  library's assertion.  Two of our own take their place; nothing else in the
  program asks for a heap.
  
  Seen on a card: the radio itself starts now (step e0), and the guard works. It
  started the program again within seconds and cardradio(1) told where it had
  stopped, while the IIgs went on.

- The card's radio: it scans now
  Three things kept it from that.  The Bluetooth library in use, m0 in its name
  for no master, has no scanning at all; the one with it is 12 KB larger, and the
  program has 259,536 bytes of the 262,144 that there may be.  A command that is
  refused is an error at once now, not after two seconds.  And the controller asks
  whether it is inside of an interrupt, to know if the main loop needs to be told
  of work: the answer was always no.  It is the CPU's own interrupt level now.
  
  This chip has no factory value for its crystal's load.  The SDK's 36 is used, as
  the SDK does then, in place of what the chip starts with.
  
  cardradio -v shows, for each second, how often the radio interrupted and how far
  the receiver's samples spread, which tells a dead receiver from a quiet one;
  and what came spoiled is counted.
  
  On a card without an antenna: all commands are taken, the three advertising
  channels take turns, 34 interrupts a second, and the samples show bursts far
  above the noise.  No packet has been heard yet.

- cardmcu 0.10: an MP3 goes on while other programs run
  With a show on the screen the music stopped, and mp3play(1) ended with "Device
  not configured"; at any other activity it broke up.  Two faults in the
  microcontroller's program:
  
  The interrupt of its line made up to 15 blocks of sound at once when the store
  had run low.  Meanwhile the UART's 32 bytes filled up, 0.16 ms, and a request
  that was coming in lost some of its bytes.  It makes one block at a time now.
  
  And what takes the card's asking for sound, $C3, out of what comes in followed
  the frames by their length and never began anew.  After a loss it took the next
  request for the rest of the last one, and then took every $C3 out of its data,
  so the retries were spoiled as well.  With a real song and one loss, 9 of 100
  came to nothing in all of the driver's eight tries, and nearly all others lost
  the second as well.  After 2 ms without a byte it begins anew now, and the
  second try is good in 20,000 of 20,000.  cardlink_sift() is in core/, with a
  test that fails without this.
  
  The store for the MP3 is 44 KB in place of 24, 1.1 seconds of 320 kbit/s, and is
  moved up only when there is no more room behind it.
  
  The loss was seen on a card: beside starfall(1) with its sound, one answer of
  100 did not come, and none was ever wrong.  The new program has not run on one.

- mp3sd: read one file four times, not all of them nine
  There are more and larger files in /usr/fgx/lib than when the test was written,
  and reading them took longer than it may.

- cardmcu 0.11: sound goes on at full speed
  After some ten seconds an MP3 went on at half its speed, at the right pitch, and
  stayed so.  The card counts the blocks of sound that it has asked for and not
  got.  When its asking is lost it waits for that block for good, and has one
  less on order from then on; at nine or ten it runs dry with every request.  A
  model of both ends has sound for 40 to 70 of 100 then, and never again more.
  
  They were lost here: begin_sound() read the clock, and an interrupt after that
  could set the time of the last asking to one later than it.  The difference was
  taken for a long silence, and what was wanted was set to one block.  It has
  the interrupts off now while it decides.
  
  And whatever else may lose one: when the card has not asked for 4 ms it gets a
  block all the same, and takes it for one that it waits for.  In the model the
  sound goes on without a gap with 40 of them lost.  Blocks that were wanted
  when there were none are sent as soon as there are, without waiting for the
  next interrupt.
  
  That this was the cause on the card is not shown yet.

- cardmcu 0.12: four seconds of an MP3 ahead
  The microcontroller keeps 168 KB of the MP3 in place of 44.  64 of them are the
  memory that the SDK sets aside for a radio's buffers, which this program does
  not have, and 64 were the world of things': its store is 112 KB now, and the
  fullest world of its test takes less than half of that.  The MP3 is in a ring of
  two pieces, and what the decoder is at in a small one in front of it.
  
  The answer says that some is left to play as long as there is some of the MP3,
  and not only of the samples.

- crypto(4): CO_LATER, a request to the card that is not waited for
  1,800 bytes are on their way to the microcontroller for 9 ms.  CIOCCARD waited
  for the answer, and gave its turn away meanwhile, which beside a busy program
  cost 67 ms.  With CO_LATER it returns when the request has gone, and gives the
  answer of the last such.  The request stays with the driver until then, and
  goes again if there is no good answer; whoever comes next, for anything, takes
  the answer in first.  It is for an MP3's pieces, which the card knows by their
  number and so takes once.
  
  The driver's test on the Mac sends 40,000 bytes so, with other requests between
  them and one answer of four spoiled, and they arrive whole.

- mp3play(1): 320 kbit/s beside other programs
  Any ls or ps made it stutter.  Now a piece goes while the next is read, one after
  the other until the card is full, and again when there is room for eight.
  
  In MAME at 16 MHz, 20 seconds of 320 kbit/s beside a program that never rests:
  20.6 seconds, 35.8 before; at 7 MHz 31.2, and 43.6 before.  It takes 37 of 100
  of the processor's time at 16 MHz, and its priority is everybody's.
  
  With a card or a kernel from before it does as it did.

- cardmcu 0.13: an MP3 can be held back until the card is full
  With a bit in a piece's second byte the sound does not begin until the store is
  full, the last piece is there, or a piece comes without the bit.  The answer to a
  new MP3 for HDMI says how many KB the store has, by which a program knows that
  there is such a bit.

- mp3play(1), shows: fill the card first, with a bar
  mp3play sends what the card can hold, some 2 seconds' work, and then the music
  begins.  A bar shows it on a terminal; from the background it is a line.  The
  shows have their loading bar once more for it.
  
  Beside a show the pieces go one at a time and not in bursts, which made the
  picture jerk.  In MAME at 16 MHz a show with music of 128 kbit/s has 1,118
  pictures in 1,200 ticks, and 944 at 7 MHz.

- telnetd(8) is in /usr/libexec, as in 2.11BSD
  It was in /testbin, among the programs of the tests, though inetd(8) runs it on
  every machine.

- reimage.py: -u leaves the tests' files off the machine
  /testbin and /testdata are 4 MB of a disk of 31, for the tests in the emulator
  alone.  An update with -u does not send them, and removes them where they are;
  -t sends them as before.

- cardplay: load in pieces of 31 KB, straight to where they belong
  The shows read their files 4 KB at a time and copied each piece once more in
  the IIgs before it went to the card.  Now a piece goes from the file to its
  place, or to a bank and from there to the card with the loop unrolled.  In
  MAME at 16 MHz a show of 1.9 MB loads in 12.6 seconds from the disk and in 3.6 from
  the cache, a second and a half less each.

- a2n20v2-GS: sectors from the SD card straight to the card's memory
  Command 8 of $0506 reads $0509's number of sectors, up to 256, and puts them
  where writes to $C0B2 would go, four bytes at a time, without the IIgs.
  $0012 bit 5 says that it is there.  A sector takes 0.2 ms, against 1.1 ms for
  one that the IIgs fetches and as long again to send it back to the picture.
  
  The stream of reads goes on through it as it does from one ordinary read to
  the next.  An error in what was read ahead only ends the stream; one in what
  was asked for ends the command, and $0509 says how many sectors are missing.
  
  sd_card_tb.sv has it at a fast and at a slow memory, with an error ahead, a
  spoiled sector, the end of the SD card and a finish in the middle;
  picture_tb.sv has it coming in while everything is shown and the blitter
  copies.  17,612 of 20,736 logic elements, no timing violations.

- FIOCARD: a file's blocks from the SD card to the A2FPGA card's memory
  ioctl(2) on a file of the root on the SD card, for whole kilobytes: ufs_ioctl
  maps the blocks and mmc_io.s has the card fetch them by itself, to where the
  picture's pointer is.  The structure moves on with what was read, so that a
  program reads the rest with read(2) after an error, or on another disk, where
  the answer is ENOTTY.
  
  4.3BSD-Reno's vn_ioctl (kern/vfs_vnops.c) knows FIONREAD and FIONBIO for a
  regular file and answers ENOTTY to the rest; this one command goes on to the
  file system instead.  It is ufs_read's transfer past the buffer cache with
  another destination, and what the cache holds of the file is written first.

- Shows, drywell, tumble: load straight from the SD card
  card_load() puts a file's bytes into the card's memory: with FIOCARD where the
  file is on the card's SD card, and through a bank in pieces of 31 KB anywhere
  else.  The generators put every long chunk for the card at a multiple of 1,024
  of the file.  In the emulator at 7 MHz a show of 1.9 MB is there after 1.9 seconds
  instead of 12.6, and drywell after 2 instead of 15.
  
  drywell has a loading bar.

- reimage(8): the shows' directory may be on another disk
  The server says how much room the root needs and how much /usr/fgx/lib/shows
  does.  When that is a link to another file system each has to have its own;
  otherwise the root has to have both.

- Shows: their data is in /usr/fgx/lib/shows
  12.5 MB of pictures and music, by far the most of what is on the root, in one
  directory that can be a link to another disk: mkfs(8) has the commands.
  cairn no longer looks for a second copy in /data.

- vfs: a path through a symbolic link keeps its end
  lookup() took the slashes after a name off ni_pathlen before it knew whether
  the name was a link.  nexpand() then copied that many bytes from ni_next,
  which still points at the slash, and so left out the zero at the end: the
  path went on into whatever the process's buffer held from before.  On a fresh
  machine that is zeros.  After a longer path through a link it is the end of
  that one, and mkdir or open made a file of the wrong name, failed with
  ENAMETOOLONG, or the kernel panicked.
  
  4.3BSD-Reno (kern/vfs_lookup.c) takes them off at nextname, after the test for
  a link and its `bcopy(ndp->ni_next, cp + linklen, ndp->ni_pathlen)'.  So it is
  here now.

- mkfs(8): the commands that move the shows stop when the copy fails
- fsck: the last inode is one like the others
  pass1 stopped one short of imax, and so did the test of a directory entry,
  the search for lost+found, makeentry and allocino.  Passes 3 and 4, ginode()
  and the kernel all count imax as an inode, and mkfs(8) puts it on the free
  list.  With it in use, fsck called its directory corrupted and its blocks
  missing, and offered to salvage both.  2.11BSD's fsck has the same bounds
  (usr/sbin/fsck/pass1.c, dir.c, inode.c).

- write(2): an error after part of the data is reported
  A write that filled the disk half way returned the bytes that had fitted and
  no errno, so cp(1) printed the errno of an earlier call: "No such file or
  directory".  Now the count is preferred only to EINTR and EWOULDBLOCK, as in
  4.3BSD-Reno's write() (kern/sys_generic.c) and in the setjmp arm of 2.11BSD's
  rwuio(); any other error is the answer, whatever moved before it.

- exec: arguments and the environment are limited by their bytes
  An exec took 16 arguments and 16 variables at most, however short, so that rm
  with 16 names said "Argument list too long".  And a program's start-up copied
  the environment to 256 bytes of its own: what did not fit was left out without
  a word.
  
  The kernel now lays far pointers into the frame on the new stack, and argv and
  environ are the addresses of the two vectors there.  Nothing is copied and
  nothing counts.  2.11BSD does the same (usr/sys/sys/kern_exec.c, "copy back
  arglist"; usr/lib/libc/pdp/csu/crt0.s).  Strings and pointers together may take
  NCARGS, which is 5120 as on 2.11BSD, where it counts the strings alone; past
  that exec fails with E2BIG.  Each program's data is some 450 bytes smaller.
  
  main's arguments have their places where a caller pushes them, so crt0 leaves
  room for them above the frame.
  
  execl(3) and execlp(3) pass their own arguments as the vector, as
  usr/lib/libc/pdp/sys/execl.s does, and execvp(3)'s vector for a script is as
  long as it has to be.  xargs(1) puts 320 arguments in a batch in place of 15.
  
  The start-up files in src/userland/lib were in no program and are gone.

- cardusb(1), cardmcu 0.14: the card's USB port as a host
  The BL616's USB port can be a host for keyboards, mice and pads, straight or
  behind a hub.  It is off until a program asks for it; cardusb(1) does, and
  shows what the port says of what is plugged in, and each device's last report.
  Nothing uses them yet.  PROTOCOL.md has the requests, $BC to $BE.
  
  The host is the SDK's CherryUSB, without FreeRTOS: its one thread has a stack of
  its own and goes on when the main loop has nothing else to do.  A new program for
  the card stops the port first, for it writes to memory by itself.
  
  The memory comes from the world of things: its store is 68 KB in place of 112.
  The fullest world of its test takes 52.
  
  MAME's card makes up a keyboard and a pad.  The program has not run on a card.

- cardmcu 0.15: the USB port has its clocks
  board_overlay.c stands in for the SDK's board.c, which turns on the USB
  block's clock and the 480 MHz that the PLL makes for it.  Ours did neither,
  so the first access to one of the port's registers never ended: request $BC
  was answered, and nothing after it, until the card lost its power.
  
  usb_io_start() turns both on before the host starts, so they stay off until
  the port is asked for.  check_firmware.sh refuses a program that has the USB
  host and not its clock; it refuses 0.14.

- cardmcu 0.16: the USB host needs no heap
  CherryUSB asks for its queue and semaphores with malloc(), which in the SDK
  has no memory until board.c registers a heap; board_overlay.c registers none.
  So the host's thread was never made, and usb_io_work() went on with the stack
  at address 0: the processor trapped after the first request $BC.  This is what
  stopped 0.14 and 0.15 on the card; 0.15's clocks are needed after it.
  
  All that the host asks for is now static: a semaphore for each queue head, one
  queue, and the one buffer for a configuration, which is given back before the
  next device is read.  If there is no thread all the same, $BC says so.
  check_firmware.sh refuses malloc() without a heap.
  
  test/usb_on_elf.py runs the linked program against a made-up EHCI port with a
  hub, a keyboard, a mouse and a pad: 0.14 and 0.15 trap, 0.16 finds all of them.

- cardmcu 0.17: what was plugged in before the USB port started is found
  CherryUSB clears the EHCI's status after its reset and turns the interrupts on
  later, so a device that the port has noticed by then is never heard of again.
  look() asks the port every 100 ms, and tells the hub thread of a change that
  nobody has seen to.  It also puts the port's status and OTG registers in
  USBSAID's text whenever they change.
  
  test/usb_on_elf.py has the hub noticed at once, or later: 0.16 loses it.

- cardmcu 0.18: disks on the USB port are recognized
  CherryUSB's storage driver, for a look: how big a disk is, and its partitions
  or the file system that its first block names, in USBSAID's text.  Nothing
  writes to a disk: check_firmware.sh refuses a program with the driver's write
  in it.  Only the first unit of a card reader is asked.
  
  test/usb_on_elf.py has a disk too, and the run ends if it is told to do
  anything but be read.

- cardusb(1): room for the largest answer
  The microcontroller gives up to 2,048 bytes of the port's log at once, and an
  answer that does not fit is EINVAL.  With 1,024 bytes of room cardusb ended
  with "Invalid argument" as soon as a hub and two devices had been found.

- cardmcu 0.20: every card in a reader, and hubs that go on being heard
  A card reader is one device with a unit for each slot, and the storage driver
  asks the first only.  disk() asks all of them, with commands of its own, waits
  up to 5 seconds for a card that is not ready yet, and otherwise gives the
  reader's reason.  The driver's own commands, the write among them, are not in
  the program.
  
  CherryUSB asks a hub for its changed ports again only after a good answer.  On
  the card the first one was spoiled now and then (error -12), and nothing
  behind that hub was ever found.  look_at_hubs() has the thread look at the
  ports of each hub once a second when it has nothing else to do, which has the
  hub asked again as well.
  
  test/usb_on_elf.py has a reader with an empty slot and a slow card, and spoils
  the hub's first answer: 0.19 finds nothing behind the hub.

- cardmcu 0.21: mice on the USB port send events
  The card's mailbox has always kept eight events for FGX, and the only one sent
  was "I am here".  Event type 2 is now a mouse: what is held, and how far it
  went, for all mice together, at most every 15 ms.  A keyboard or a mouse is
  put into the boot protocol (HID 1.11, 7.2.6), whose reports are the same for
  every one; CherryUSB's own call for it always means interface 0.
  
  Four counts of a USB mouse are one, for they have about 1,000 to the inch, and
  FGX's speeds are made for the IIgs's 200; what is left over is kept.  The card
  drops an event it has no room for, so each has all that is held, and after a
  change of the buttons it is said once more.
  
  MAME's card keeps events too, and has a mouse that moves by a script.

- /dev/mouse: the mice on the A2FPGA card's USB port
  mouse.mod takes the card's events at the heartbeat, beside the ADB mouse's
  samples, and adds both up as one mouse: a button is down when either has it
  down.  The movement is the ADB mouse's seven bits, so mousespeed(1) holds for
  both.  Whether there is a card with a mailbox is found out at the start, and
  the registers are left alone while a2fcon(4) does not have the card.
  
  /etc/rc asks for the port with cardusb -s, which starts it and says nothing.

- conmouse(4): copy and paste with the mouse on the console
  While no program has /dev/mouse open its events are the console's.  mouse.mod
  calls conmouse.mod for them at the drain, where no task is inside the console;
  an open of the device calls it first, to put its pointer away.  There is no
  process for it, so nothing waits for one to run.
  
  On the A2FPGA card the pointer is the card's own, an arrow that the card lays
  over the text; on the SHR it is the cell it is in, inverted.  A drag, a word
  with a second click and a row with a third are copied when the button comes
  up; the middle or right button, or Option and a click, gives the copy to the
  line that has the keyboard, through the pty's door (kc_ptcinput), which says
  when there is no room and is asked again at the next tick.
  
  What is selected is in the pixels alone: Con_Mark turns a cell's attribute over
  while it is drawn and puts it back, and draws only the cells that change.
  Con_HideCursor, which every write goes through, takes the marks away first, so
  none is ever scrolled.
  
  The module is in ufsdir's bank, which is always there and had 19 KB left.
  Tests: conmouse and conmouse_drag on the card, conmouse_shr.

- /dev/mouse: a USB mouse goes two speeds lower than the one that is set
  At 5, where the machine starts, the pointer ran ahead of a USB mouse, and 3
  was right for it.  So from 3 up a card's sample is scaled by the row two
  below the one that mousespeed(1) has set, and never by less than that of 2;
  1 and 2, which have no acceleration, are what they are.  The ADB mouse keeps
  its speed.

- a2fcon: the card's scroll origin is set when the driver loads
  The card clears SCROLL_ORIGIN only at an Apple Reset, and reboot(2) is a jump to
  the ROM's start with no reset of the slots.  So after a restart the register had
  the last session's value while the driver counted from 0 and wrote the register
  at its first scroll.  The rows drawn before that scroll were left out of place on
  the screen, and text changed or went away when a cell was drawn again, which
  marking it with the mouse does.
  
  The test a2fconwarm restarts a scrolled console, marks the whole screen and lets
  it go: 23 rows of 45 changed before, none now.

- ps(1): 2.11BSD's options and listings, and every process
  ps has upstream's a, c, g, l, t, u, w, x and a process number, its rules for which
  processes are shown and its order, by terminal and then by number
  (vendor/2.11BSD/usr/bin/ps.c, main() and pscomp()).  Without options it shows the
  user's own processes that have a terminal; `ps ax' shows all.  The columns come
  from procs(2), which has had the owner, the terminal, the priority and the
  processor time.  Arguments, flags and wait channels are not in it, and ps(1)'s BUGS
  says so.
  
  The stack and heap figures ps has shown until now are `ps v', all of them `ps axv'.
  
  The list ended after 23 processes, of 32 there can be.  NPROCREC, the most procs()
  has, moves from top(1) to <fgx.h> for both.

- fsh(1): a small shell after zsh, the language
  `fsh -c' and `fsh < file': pipes, redirection, && and ||, for, while, until, if,
  ( ) and { }, variables, $( ), $(( )), braces, patterns, aliases, and the built-ins.
  A line becomes steps once, and one loop with one stack of frames walks them, so
  that nothing calls itself and the stack in bank 0 stays small.  Programs are
  started with vfork(2).
  
  tools/fsh_test.py runs 313 lines through it and through `zsh -f' on the host, or
  with --fgx through FGX's own fsh in MAME, and compares output and status.

- fsh(1): the editor, history, ^R, completion and job control
  A line editor with zsh's emacs keys, Up and Down by what is typed, ^R as zsh's,
  Tab for commands, files and variables, prompt strings, ~/.fshrc, ~/.fsh_history, and
  jobs: ^Z, &, fg, bg, jobs, kill %n, wait.  ^Z in a loop stops the whole loop; the
  rest of it is a second shell's, which fg or bg lets go on.
  
  The shell takes the terminal as csh does (vendor/2.11BSD/usr/bin/csh/sh.c, main()).
  tools/fsh_keys.py gives the same keys to zsh and to fsh on two terminals and
  compares the screens after each.

- linker: a program's empty arrays are not in its file
  fgx_dyn moves the arrays of 32 bytes or more that a program starts with empty to the
  end of its data segment, and fgx_ld counts the zeros at the end as bss, a field the
  format and the loader have always had.  Over 286 programs that is 1.0 MB of 6.6: term
  is 31 KB instead of 72, sed 38 instead of 69, vi 187 instead of 215.  The shared
  libraries are as they were; ld.mod reads no bss.
  
  The loader clears bss 32 bytes a turn, a third of the time a word a turn took.

- fsh(1): smaller, its page, and the figures beside tcsh
  The parser keeps places in src[] instead of pointers, and shared code is shared: 91 KB
  of code from 96.  tools/fsh_measure.py runs fsh, tcsh, zsh and sh in MAME at 7 MHz:
  
                                fsh    tcsh     zsh      sh
    first start               1.6 s   5.2 s   7.0 s   0.2 s
    start again               0.2 s   0.5 s   0.9 s   0.1 s
    20 x /bin/true            1.6 s   2.9 s   8.5 s   2.3 s
    a pipe of three, 5 times  2.0 s   3.0 s   7.6 s   2.7 s
    100 turns of a loop       1.0 s   9.9 s   3.8 s
    stack pages reserved         16      81      84      22
  
  tools/fsh_test.py also fails if a function of fsh calls itself.  /etc/shells has fsh.

- mv(1), libc: replacing a protected file no longer stops the machine
  mv onto an existing file its user may not write asks first, and passed the
  mode, an int, through query()'s pointer parameters. An int is half a pointer
  here, so the target's name was read from a wild address, by a strlen that
  runs in the shared library and is never preempted: the whole machine stood
  still, whatever the shell.
  
  mv now hands query() the mode as text, and prints an unknown file type with
  fprintf itself. Its errors carry the reason again, as 2.11BSD's Perror2 does:
  "mv: /tmp/mine: rename: Permission denied".
  
  The string functions that look for a NUL stop after one bank, which no string
  is longer than, so that a wild pointer costs a wrong answer and not the
  machine.

- kernel, libc: setpgrp(0, 0) leaves the process in no group
  As 2.11BSD's setpgrp() does (sys/kern_prot.c, "p->p_pgrp = uap->pgrp"). The
  kernel took a group of 0 to mean the process's own number, which is POSIX's
  setpgid(); that reading moves to libc's setpgid().
  
  A process takes the first terminal it opens as its controlling terminal only
  when it is in no group, so a shell in a workspace window had none: ps showed
  "?" for it and /dev/tty could not be opened there. The workspace test opens
  /dev/tty in a window.

- fsh(1): $status, zsh's other name for $?
- accounts: root has sh, fgx has fsh, and fgxt is new, with tcsh
  One account for each shell to try: fgx (fsh), fgxt (tcsh) and fgxz (zsh), all
  in wheel and staff. Root's shell is sh, which the first console starts
  without a login. The files read ahead at boot are fsh's instead of tcsh's.
  
  The dirperm test logs in as fgx: it answers the questions rm and mv ask about
  a file their user may not write, and reads the console past its first screen.

- kernel: 2.11BSD's scheduler, for a round robin
  A program that computes no longer holds up one that waits for a key. As in
  sys/kern_synch.c and sys/kern_clock.c: the heartbeat charges each tick to the
  running process (p_cpu); the priority is PUSER + p_cpu/16 + p_nice; what was
  used is forgotten by a share each second; and a process that a wakeup made
  runnable goes before all that compute.
  
  An interrupt or a sleep that is over has the running program give way at once,
  upstream's runrun. When the running program itself woke somebody, by writing to
  a pipe, a terminal or a socket, it keeps the rest of its quantum, where
  upstream has it give way too: a switch may move two stacks through bank 0 here,
  and `dd | cat | wc` took 26.2 s so, for 15.9 before and 18.1 now.
  
  40 bytes sent to a program and back, beside one that computes: 60 ticks, 158
  before; alone 51, 37 before.
  
  Nice values are kept as they are set, -20 to 20, where five made one level. ps
  and top show them and the priority. _Vm_Loadav moves to the far bank with the
  once-a-second work, and the write-only TCB_StackHandle goes, so the core bank
  has 79 bytes free for 10.

- workspace: the window server has its priority whoever starts it
  It asked for nice -10, which the kernel refuses to anyone but root. It is
  set-user-ID now, takes the priority and gives root up before it does anything
  else. What it draws is all the windows', so to the scheduler it is a program
  that computes, and beside a window that lists files it came last.
  
  A key and its echo beside seven other windows, one of them busy, started by an
  ordinary user: 117 ms beside one that computes, 164 before; 171 ms beside one
  that lists, 253 before. A window opens there in 215 and 225 ms, for 451 and
  770. (MAME, 7 MHz.)

- sshd(8): a program that ends at once does not hang its session
  `ssh -t host tty` could stay for ever. The server closes its own descriptor of
  the terminal after the fork; when the child had ended by then, that was the
  last close, and the last close of a terminal waits until its output is read,
  which was for the server to do. The child now starts when the server has closed
  the terminal.

- workspace: a terminal opens although a line is another user's
  A login gives its terminal line to its user, mode 620, and gives it back at the
  end. A machine that goes down in between comes up with the line still given
  away. For an ordinary user a window that got such a line closed at once, and
  every further one after it, since each took the first line that was free.
  
  /etc/rc gives the lines back, as 4.3BSD's does: chmod 666 /dev/tty[pqrs]*. And
  term passes over a line it may not open, as 2.11BSD's script(1) does.
  
  The workspace test runs as an ordinary user, with one line given away.

- ps(1), top(1): a nice value below 0 is shown as one
  fcc takes `signed char' for signed with --explicit-signed-char only.

- kernel: select(2) asks only the descriptors that may have news
  It asked every descriptor, once before it slept and again when it woke, as
  2.11BSD's selscan does, and a socket's answer comes through the whole network
  entry. For the window server with eight windows that was 25 ms a call, a third
  of the work of a typed key, and more with every window.
  
  What an object notes of the select that asked it, upstream's sb_sel, t_rsel and
  pt_selr, names the descriptor now and not only the process, and the kernel keeps
  a mark for each descriptor with such a note out: nothing to read, and it will
  say so when that changes. select passes over these. The mark goes with the
  wakeup, with another process's taking the note's place, and with the close. A
  driver that keeps no note is asked each time, as before.
  
  So every change that makes something readable has to wake its note. Two did not:
  TIOCSETN into CBREAK, by which an unfinished line can be read, and unp_drop of a
  datagram socket.
  
  select looks at NOFILE descriptors, 30, where it stopped at 24.
  
  A key and its echo beside seven idle windows: 83 ms, 108 to 128 before, and as
  with no other window; beside one that computes 84, 117 before. Nine sockets
  asked 100 times: 13 ticks, 52 before. (MAME, 7 MHz.)

- kernel: the C of the network, tty and far banks in cache order
  An accelerator's cache is direct-mapped: 32 KB in one-byte lines on the
  TransWarp GS, the slot given by the low 15 bits of the address.  Functions at
  the same offset throw each other out, in whatever banks they lie.
  
  tools/order_code.py writes a bank's C into one file, its functions in the
  order src/kernel/link/code_order.list names.  The order is the one with the
  fewest misses, found by moving functions about over traces of typing with
  eight windows open, of ls and of programs starting.
  
  Misses in a direct-mapped cache, from traces of the finished build in MAME:
  
                        32 KB        64 KB
    typing             -16 %        -19 %
    ls                  -1 %         -1 %
    starting programs   -2 %         -2 %
  
  At 1.2 us a miss that is about 11 % of the time of a typed key.  With an empty
  list the network banks are byte for byte what they were.
  
  fcc says `MX %00' once, at the top of a file, so a function moved to the front
  of a bank would be assembled with the register width of the assembly before
  it.  order_code.py says it before every function.

- nohup(1), nice(1): 2.11BSD's
  vendor/2.11BSD/usr/bin/nice.c and usr/usr.bin/nohup.sh.  nohup hands its
  arguments on as they are, where upstream's $* takes them apart at their
  blanks: nohup sh -c "a; b" &.

- console: the keys that change it work while a program has the screen
  Option-1 to Option-4 were dropped as long as a program had taken the screen
  with screen_ctl(2): in the workspace, in every game, in fractal(1).  They work
  now whatever is running, after FreeBSD's vt(4) (sys/dev/vt/vt_core.c), where a
  program that has the screen is told, and is left anyhow when it does not
  answer.
  
  A program that knows nothing of it sleeps at the end of its next system call
  until its console is shown again (tty/screen.s, _Scr_Hold).  On the A2FPGA card
  it finds another mode then and draws anew, which the games do already for the
  Desk Manager (card_lost()); tumble learns it.  SIGSTOP is not used, since the
  shell would see its job stopped and take the terminal.
  
  windowserver asks to be told, screen_ctl(4): SIGUSR1, and screen_ctl(5) when it
  has stopped drawing.  So the programs in the windows go on, and a network
  connection with them; what they draw is on the screen when the workspace is.
  Without an answer in 2 seconds it sleeps like the others.  cardflash cannot be
  left, screen_ctl(6).
  
  The card's pictures lie apart from its text and stay.  a2fcon sets the console's
  mode and colors again (_A2_Take), which also ends the wrong colors after a card
  program was killed with signal 9.  Without a card the console draws over the
  picture, so the 32 KB of the SHR are kept in the console's bank, in the place of
  the alternate screen, and come back.
  
  screen_ctl() returns the system call's answer.  The scanline handler no longer
  counts its calls, for room in the core bank.

- kernel: a program that was just woken does not wait for its place in bank 0
  Two programs whose stacks lie at the same addresses take turns there, and one
  that is READY kept them for three ticks at least, 50 ms, whoever wanted them.
  So a key on its way through the window system waited for that at every program
  that happened to lie where one computes.  The dwell is for two that compute
  and would swap at every switch.  A program with a sleep's priority (PWAKE) goes
  in at once; handing over copies the live bytes alone, one to four ms.
  
  A key and its echo beside a window that computes: 78 to 84 ms in six runs of
  six, where it was 84 or 143 to 148 by where the stacks had come to lie.
  dd | cat | wc: 16.0 s, 17.8 before.  (MAME, 7 MHz.)  Beside a window that lists
  files there is no difference to be seen, 123 to 188 ms in either case.

- update(8): no search through every file and buffer when nothing has changed
  update wakes once a second and has one block written.  To find it the kernel
  looked at every inode in memory, once for each UFS file system, and at every
  buffer, also when there was nothing to write: 19 ms a file system each second
  (MAME, 7 MHz).  One such step takes 3 ms now, 2.4 ms on an accelerated IIgs.
  
  2.11BSD's sync() passes over a file system whose fs_fmod is clear (sys/
  ufs_subr.c).  MNT_TOUCHED is that for the inodes: giving up an inode's lock sets
  it, and a step that finds nothing to write clears it.  bflush() counts the
  delayed buffers and returns when there is none.  sync(2) itself, a shutdown's
  and the one before a disk is taken away look at everything as before.

- tcp: a reader's window opens again before it is all but closed
  2.11BSD sends a window update when 35 % of the buffer has become free,
  `100 * adv / so->so_rcv.sb_hiwat >= 35' (netinet/tcp_output.c).  100 * adv is out
  of a 16-bit int's range from 328 bytes on, so the test said yes or no by chance
  and the sender waited for the two-segment rule.  4.3BSD-Reno's test (7.21) fits:
  `2 * adv >= so->so_rcv.sb_hiwat', half the buffer.

- kernel: a key or a frame interrupts a program that computes
  An interrupt that woke somebody made the running program give way only when it
  came while the program ran its own code.  In the middle of a system call, or
  when the work was left for the next safe point -- a terminal's echo, a received
  Ethernet frame -- whoever had been woken waited for the end of the quantum.
  Now a character for a terminal and a W5100's interrupt ask for the switch
  themselves, and so does whom _Tty_DrainOutPend wakes.
  
  swtch clears the request before it picks, 2.11BSD's `runrun = 0' (sys/
  kern_synch.c): one that was answered by the pick made the program chosen give
  way again at its first system call, for nobody.
  
  The 3200-color mode's interrupt handler moves to the far bank, to make room in
  the core bank.  Its picture is the same, pixel for pixel.

- pipe: bytes that move wake select(2) only when one has looked at a pipe
  Every read and write of a pipe woke every program asleep in select, which then
  looked at all its descriptors and slept again: the window system's programs, at
  each block of a pipeline somewhere else.  2.11BSD's sbwakeup() asks first, `if
  (sb->sb_sel) { selwakeup(...); sb->sb_sel = 0; }' (sys/uipc_socket2.c).  One mark
  serves all pipes here, since a pipe records no selector.

- exec: a program whose code is in memory starts sooner
  The load image that is kept with a cached text held the file's whole relocation
  table, and each start went through it to skip the entries that patch the code,
  which is most of them.  It holds only the others now.
  
  The stack of a new program is painted, and looked through at its end, to learn
  how much of it was used.  That is every word of the guard page still, where one
  touched word matters, and above it one word in 32 bytes.  ps(1)'s STK can be up
  to 30 bytes short.
  
  MAME at 7 MHz: sh -c : 138 ms, 165 before; true | cat 240, 262 before; tcsh -f
  -c : 540, 630 before; zsh -f -c : 1050, 1200 before.

- kernel: the window server keeps its place in bank 0
  When there is no room for a new program's stack, it is laid over that of a
  program that sleeps, and the two copy their stacks at every turn.  The search
  took the first sleeper from the top, and that is the window server, the first
  large program there is.  So each key could cost 7 to 10 ms of copying, by where
  the program typed into had come to lie.
  
  The first choice is now a sleeper that has not run for two seconds, which
  2.11BSD's sched() does for swapping: it kicks out the dead wood first, "processes
  asleep longer than maxslp+10" (sys/vm_sched.c).  swtch notes when a program was
  last chosen (TCB_RanTick, a word that was free).
  
  A key to a program in a window, with seven more windows open: 21 ms, 34 before
  (MAME, 7 MHz).

- fcc: a name that is an object and a function is refused
  `int turn; static void turn(int sig) { }' compiled, and what a later `turn' meant
  hung on how it was used.  windowserver took a signal's handler for a variable
  that way and died of the signal.  K&R 2nd ed., A.11.1: "Identifiers fall into
  several name spaces that do not interfere with one another ...  These classes
  are: objects, functions, typedef names, and enum constants; labels; tags ...".
  A function known only from the signatures of other files does not count.
  
  top(1) had one, its table `procs' beside the call procs(2).

- kernel: work done while no program runs is charged to none
  ps(1) and top(1) showed update(8) with 5 % of the processor of a quiet machine.
  It used 0.4 %.  The rest was the network's: 25 frames a second came in from a
  home network, nearly all of them for others, and looking at one and dropping it
  takes 2 ms.  The clock charged that to the program that had run last, which on a
  quiet machine is update, and the scheduler counted it as use as well.
  
  A tick is charged to a program only while there is one, 2.11BSD's `if (!noproc)
  u.u_ru.ru_stime++' (sys/kern_clock.c).  vmstat(8) shows such ticks as system
  time.

- a2fpga: a page that can lie anywhere in the card's memory
  3.4 MB of the card's 8 are used by nothing, in any mode, and neither the
  blitter nor the stream could reach them.  Now there is one more page, never
  shown: $0131 says where it begins for what is read, $0132 for what is written,
  in steps of 32 KB.  The blitter takes it for page 0 or 1 where bit 15 of a
  packet's y is set, which was refused before; $C0B2 and the SD card's sectors go
  there with STREAM_TARGET 8.  It has 819 rows of 1280 bytes, or 1,024 of 640.
  $0012 bit 6 says that it is there.
  
  The bench for the blitter does 800 random rectangles at each size, among pages
  0 and 1 and two places of the movable one.  The picture's bench streams to it, by
  the bus and by the SD card, and copies out of it and into it while everything is
  shown.  The register file's bench knows the third feature byte again.
  
  Logic 84 %, BSRAM 42 of 46, no timing violations.  The card for MAME has it too.

- workspace: the card keeps what a covered window shows
  What a program drew where its window was covered was lost, and it was asked for
  it again when the window came out: a terminal drew its text anew, letter by
  letter, or not at all while it was busy.
  
  Each window has a picture of its own now, in the card's memory that nothing else
  uses (the movable page, $0012 bit 6): what a program draws goes there, and from
  there to the screen as far as it can be seen.  A window that comes to the front, or
  back from the dock, is copied.  There is room for nine or ten terminals of 80 by
  24.  A window for which there is none, and all with a card that has no movable
  page, are drawn as before.
  
  A covered terminal is whole 2 frames after the click, 14 before.  A key and its
  echo take as long as they did; beside a window that lists files 45 and 103 ms for
  88 and 130.  (MAME, 7 MHz.)

- cairn: the cave
  What the riddler guards can be gone into: the second area of GemRB's demo
  (ar0110, CC BY-SA 4.0), 2624x1968 dots, with a camp, four who get up from their
  benches, and what was there before the mountain.  A click on its mouth leads in,
  one on the foot of the passage out again; the people of the area that is left stay
  as they are.
  
  Both areas are on the card at the same time, 1,471 blocks of 64x48.  They lie on
  page 1 and in the memory that nothing else uses, which the movable page reaches,
  and page 0 has a copy of what is seen.  A step of scrolling is one copy a block and
  no longer three.  The cave's blocks are read while the ring of stones is played, in
  slices as long as what a frame has left; who comes to the cave sooner sees how far
  that is.  Going in and out needs no loading then.
  
  At 16 MHz the game begins 10 s after the pictures' loading does and the cave is
  there 53 s later, with 47 pictures a second meanwhile.  At 7 MHz the cave has 53 a
  second.  (MAME.)
  
  cairn needs a card with the movable page ($0012 bit 6) now.  -c begins in the cave.
  Places are unsigned: 2,624 dots in sixteenths are more than an int.

- a2fpga: which sprites meet, and which one is at a place
  A sprite can be of one of three groups now (bits 6:5 of its byte 6).  While the
  painter reads what is under a dot it reads whose dot that is too, and when one of
  another group covers it the pair is written down (sprite_hits.sv).  The list is
  ready as the vertical blank begins: how many at $0138, the pairs at $3800.  A
  sprite of no group, as in every table so far, is not there for it.
  
  The probe is one place of the screen ($0134-$0137), and $0139 says which sprite was
  the front one there.  $0012 bit 7 says that the card can.
  
  The picture's bench has 12 scenes of 40 sprites against pairs worked out a dot at a
  time.  Nothing is found that is not there; spread out, nothing is missed; in a heap
  a pair that shares 6 dots or fewer can be.
  
  One block RAM more, 43 of 46; logic 87 %, no timing violations.  The card for MAME
  has it too.

- cardtiles: -c, balls that knock each other away
  The card says which sprites have met, and card_hits() reads it, for any program.
  Balls of three colors go on with each other's speed then; the fourth passes
  through all.  Test: cardhits.

- tail: a file of more than 32 KB has an end too
  tail printed nothing of it.  2.11BSD's tail.c (usr/ucb) reads into 16 KB on the
  PDP-11 and into 32 KB elsewhere, and read(2) returns an int: 32,768 is negative in
  FGX's, as it would be in the PDP-11's, and was taken for the file's end.  FGX
  takes the PDP-11's buffer.
  
  The text tools' test has a file of 45 KB, and what follows for find and patch.

- find: -ls prints an inode number of 16 bits
  The number is a short, as on the PDP-11, and was printed as a long, so that
  everything after it on the line was wrong.

- patch: the line numbers in its messages are right
  say(), fatal() and ask() took three longs for whatever they were given and handed
  them to printf: an int before a long came out as "Hunk #1 succeeded at 393216".
  They take their arguments by varargs(3).

- drywell: the dust goes on after nine minutes
  The time since boot was cut to an int, which is negative from 9 to 18 minutes
  after it and so on in turn.  The card was told of a dot 233 to 255 of a cell that
  has 24, and the dust of 640x360 lay in the wrong places and jumped.  Now the time
  goes round every 5,376 ticks, when the dust is where it was.

- cardmcu 0.22: a new program for the FPGA leaves the USB port on
  Every update stopped the USB port for good, and with it the mouse, until the card
  had lost its power.  Only a new program for the microcontroller itself is a reason
  to: the port writes to memory by itself.  That is where it is stopped now, and the
  new program starts it again when it is asked.
  
  usb_on_elf.py can be away for half a minute, as while the FPGA is written.  At 0.2,
  0.7, 1.3 and 2.2 seconds after the port's start everything is found all the same;
  at 3.5 a card reader that was asked if it is ready says no.

- workspace: the screen is black until the desktop is painted
  The window server set the card's mode first and then read its letters and painted,
  and for that second the screen had whatever was in the card's memory: another
  program's last picture, in the wrong colors.  Before it, while the socket was made,
  the card showed the IIgs's own screen.  The display is now the first thing it sees
  to, and has no colors until all is painted.  The same goes for coming back from
  another console.

- card: a program that ends gives the colors back after the screen
  card_close() put the console's colors back while the program's picture was still
  there: it was seen in them for a frame or two.  The console has the screen a little
  after screen_ctl(0) returns, so the colors wait for that, or half a second.

- cardtiles, tumble: nothing is seen before the first picture
  Both chose their mode while the card still held another program's picture.

- SO_DIRECT: a connected UDP socket's datagrams straight to and from its card
  A datagram's way through the network stack is a dozen functions in five banks.
  On a IIgs with an accelerator most of its price is that code's cache misses, and
  then the misses of the program whose code it put out.  OpenTyrian's network game
  sends one datagram and takes one or two 35 times a second: by a model of the
  TransWarp GS's cache, fitted to a real one, the stack took 16 ms of each 28.
  
  setsockopt(SO_DIRECT) on one connected UDP socket gives its send(2) and recv(2) a
  routine of their own beside the W5100's driver.  It fills in a header made when
  the option was set, and takes a frame that is the peer's out of the ring; what is
  not, or is out of the ordinary, goes the stack's way as before.  In MAME at 16
  MHz a send of 28 bytes is 0.3 ms for 2.2, an empty non-blocking receive 0.12 for
  0.55; for the game above, by the same model, 1.7 ms of each 28.
  
  While a card has such a socket its receive interrupt is off, the kernel's handler
  passes it by, and the drain leaves it alone as long as recv(2) looks in it and
  finds only its own.
  
  w5input no longer asks for another drain for each IP frame: it runs in one, and
  netintr looks at netisr when the cards' frames are in.
  
  It has run in MAME only, not on a card.

- udpdirect: the test for SO_DIRECT
  /testbin/udpdirect and its echo server on the host, tools/mame_test/udpecho.py.
  It wants an Uthernet II, so it is not in the gate.

- SO_DIRECT: select(2) asks the socket each time
  select passes over a descriptor that has said it has nothing, until the object
  wakes the note it was given.  Nobody wakes it for a datagram that waits in the
  card with its interrupt off, so a program that polls with select heard of one at
  the heartbeat's drain.  The mark is taken away again after the question.
  
  20 echoes that come late, looked for with a select that does not wait: 160 ticks
  before, 83 now, and 66 by way of the stack.

- kernel: 11 bytes of a message, for SO_DIRECT's cells
  With main the core bank had 12 bytes free, and SO_DIRECT takes 15.

- reimage(8): -u keeps the shows a machine has
  The files of the shows are about to leave the system's image, and what an image no
  longer has is removed.  A machine whose manifest names them has them on its root, or by
  a link on another disk.  They stay, and what is new in the fgxshows.fs beside the image
  is sent.  --self-test asks for each case.

- The shows' files are on a disk of their own, and the tests' not on the published one
  The root image is 32 MB, and of its 28 MB of files the pictures and music of the shows
  were 13 and what only the tests use 4.  3 MB were free.
  
  disk/fgxshows.fs holds the shows' files.  /etc/rc looks for it on sd1 to sd3 and mmc0b
  to d, knows it by /.fgxshows, and mounts it on /usr/fgx/lib/shows, read-only; where that
  is a symbolic link nothing is looked for.  Without a second disk this takes 1.4 seconds
  in MAME at 7 MHz.  A show that finds no file says where to read about it, shows(5).
  
  disk/fgxrelease.fs is the system without /testbin, /testdata and /root/big300.  CI
  publishes both, as fgx-X.Y.Z.fs and fgx-shows-X.Y.Z.fs, and for a commit on main as
  fgx-main-COMMIT.fs and fgx-shows-main-COMMIT.fs.  Free on the published system now:
  20.7 MB.
  
  A leftover file of a show is removed from the staging tree, as leftovers elsewhere are.

- cardmcu 0.23: game controllers on the USB port
  The first two DualSense or DualSense Edge controllers on the port are the
  players'.  What they do goes to FGX as events of two types, one with the
  buttons and the sticks, one with the triggers, the touch pad and the
  battery.  Each has all there is to say of its kind, goes when something
  changes, at most every 15 ms, once more 0.1 s later, and once a second while
  the controller is there: the card drops an event it has no room for, and FGX
  may have started since.  A button that goes down and up between two events is
  in the next one.
  
  A new request, $BF, says what a controller is to do: its two motors, its
  light bar, the player's lights, the mute button's light, and how hard L2 and
  R2 are to pull, where they give way, or that they buzz.  A rumble always ends
  by itself, after 4.25 seconds at most.  PROTOCOL.md, "Game controllers", has
  the bytes.
  
  Reports go to the controller by its interrupt endpoint, one at a time, and
  three times if the port refuses one.  Its firmware's version, two bytes of its
  feature report $20, says which of the two ways it has of being told to rumble.
  What the reports mean is known from Linux's hid-playstation.c and, for the
  triggers, from the comments of TriggerEffectGenerator.cs; the code is new.
  
  core/pad.c has no part of the chip in it.  test_pad runs 3,503 checks on it
  under the address and undefined-behavior sanitizers, and usb_on_elf.py now has
  a DualSense like the real one, at high speed and with its reports on the
  fourth interface: the linked program finds it, asks its version once, and
  stops a rumble of half a second after 500 ms.  MAME's card has one that does
  things by a script and says what it is told.
  
  224,608 bytes of 262,144.  The program has not run on a card.

- /dev/joy0 and joy1, joytest(1): the game controllers on the A2FPGA card
  joy(4) is NetBSD's device, from vendor/netbsd-4/sys/dev/ic/joy.c (joyopen,
  joyclose, joyread, joyioctl) and sys/sys/joystick.h: one open at a time, a
  read(2) that never waits and gives struct joystick, and its six ioctls.  Two
  ioctls are FGX's.  JOY_GETPAD has all of a controller, and with it the buttons
  that went down since the last call, so that a program which looks once for each
  picture misses none.  JOY_FEEL is the motors, the lights and the triggers.  The
  last close puts a controller back as it was, so none is left with a stiff
  trigger by a program that died.  An unknown ioctl is ENOTTY, 2.11BSD's, where
  NetBSD has ENXIO.
  
  mouse.mod takes the card's events out of its mailbox, and keeps the
  controllers' for cardmcu.mod, which has the devices.  One of which nothing is
  heard for 4 seconds counts as gone and holds no button.
  
  joytest(1) shows a controller as it is used and tries what it can do; -l
  prints a line for each change.  cardusb(1) says "controller" for one.
  
  The table of character devices has 44 places, for all 40 were taken.
  cardmcu.mod is in ufsdir.mod's bank now and conmouse.mod in the shared one:
  the shared bank had 2 KB left, and they have 6.5 and 7.2 now.
  
  The driver's test on the host, against the microcontroller's own code, takes a
  controller's report through to struct joypad and a struct joyfeel to the
  report that the controller gets, over a wire that spoils one answer in four.

- tumble(1) takes a game controller, and its blows are felt
  The cross of buttons or the left stick moves what the arrows move, which stops
  when it is let go; cross kicks, L1 and R1 change the scene, triangle begins it
  again and options ends it.  A blow of 100 or more of the microcontroller's
  units is a rumble, the harder the longer and the stronger, no more than one in
  8 ticks: 7 to 40 of them in 14 seconds, by the scene.
  
  src/userland/card/pad.c is for the other shows and for games: a look for each
  picture, with the left stick as the cross too, rumble, and the light bar.

- mknod(2) and mknod(8)
  The filesystem could make a device since its write path came, and nothing
  could ask it to: every device in /dev was made with the disk image.  The call
  is 4.3BSD-Reno's mknod (kern/vfs_syscalls.c) at 2.11BSD's number, 14, and
  refuses in upstream's order: not the super-user is EPERM, a name that is taken
  EEXIST, and a type that is not S_IFCHR or S_IFBLK EINVAL.  badsect(8)'s S_IFMT
  is not taken.
  
  It goes into the kernel by mkdir(2)'s way, whose mode now has its type in it:
  _Sys_Mkdir says S_IFDIR and falls into _Sys_Mknod, and vfs_mkdir makes what the
  type says.  With S_IFDIR mknod(2) therefore makes a whole directory, where
  2.11BSD leaves out . and .. .  mkdir's handler and unlink's share their end, so
  the core bank is one byte larger.
  
  mknod(8) is 2.11BSD's, and exits 1 when it fails.

- reimage(8): -u makes the devices that a newer image has
  A new device in /dev meant writing the whole disk, with every setting on it.
  The server now sends a line for one, and -u makes it with mknod(2), in place of
  an old one if there was.  The client says that it can, by a header.  A system
  without mknod(2) is sent everything else, with a line for the person that says
  which devices wait: the next -u, on the new system, brings them.
  
  Tried from the published image of the commit before to this one: 206 files and a
  restart, then the two devices; a third time there is nothing to do, and an
  edited /etc/motd is as it was.

- cardmcu 0.24: the world of things has room for tumble(1) again
  Since 0.14 three of tumble's four worlds ran out of memory on the card, in
  their first or second frame, and tumble ended with "Invalid argument".  0.14
  had cut the store from 112 to 68 KB for the USB port, and the worlds take 109,
  67, 77 and 113: the figure it went by came from a 64-bit machine with twice the
  store, where the same worlds take no more than 1.36 times as much.
  
  They take less now.  Pieces to 512 bytes are of every 16, where they were of a
  power of 2 or half as much again, and Chipmunk takes its lists a KB at a time
  in place of 4.  That makes 85, 40, 46 and 86 KB, and it stays there for 28
  minutes of play with keys at random.  The store is 96 KB, and the MP3 has 28
  less: 3.4 seconds of the densest in place of 4.1.
  
  test_phys has tumble's four worlds, and a 64-bit machine, MAME's card too, a
  store of 4/3 the BL616's: with the old size in that proportion it fails.
  test/phys_on_elf.py runs the same worlds in the program as it was linked: 0.23
  refuses the first, third and fourth, and 0.24 none.

- cardmcu 0.25: a mouse is found after a DualSense
  A mouse, a disk or a card reader that the port came to after a DualSense was
  refused: "Interface num 51 overflow", "enumerate fail".  CherryUSB's
  parse_config_descriptor() goes on for up to 9 bytes behind the end of what a
  device says of itself, for it adds up the length of the next piece and not of
  the one it has read, and all devices say it into one buffer.  A DualSense
  leaves the description of its loudspeaker there, and 34 bytes in, behind a
  mouse's 34 or a disk's 32, that is an interface 51.
  
  The buffer is cleared before every question to a device, in the lock that the
  library takes for each, which is ours.  A new program for the microcontroller
  met it at once, for the memory is as the old one left it; plugging a mouse in
  beside the controller would have too.
  
  usb_on_elf.py's DualSense says what the real one does of its loudspeaker, and
  the card reader behind it fails with 0.24.

- cardflash(8): the USB port goes on after an update of the microcontroller
  A new program for the card's microcontroller starts with its USB port off, as
  every start does, and only /etc/rc asked for it: the mouse was gone until the
  machine or cardusb(1) was started again.

- sh: continue goes on with the loop
  continue ended the loop, as break does.  sh/xec.c keeps what is to happen to
  the loops in execbrk: break stores loopcnt, continue -loopcnt, and the loops
  ask `execbrk<0` (TFOR, and TWH and TUN).  execbrk is a BOOL, which mode.h makes
  a char, signed on the PDP-11.  K&R 2.2: "Whether plain chars are signed or
  unsigned is machine-dependent, but printable characters are always positive."
  fcc's are unsigned, so that was never true.  defs.h: it is an INT; no other
  BOOL is compared so.
  
  /etc/rc looks for the disk of shows(5) with such a loop, and gave up at the first
  disk that could not be mounted.

- select(2): a blocked or an ignored signal does not end it
  A signal that was pending made select return EINTR, whether the program could be
  told of it or not.  One that was blocked made every select return at once, for
  ever.  2.11BSD's select1() sleeps with PCATCH (usr/sys/sys/sys_generic.c), and
  tsleep() asks CURSIG, which is `(p)->p_sig & ~(p)->p_sigmask'
  (usr/sys/h/signalvar.h).  _Sig_PendingActionable is that here, and read(2) and
  wait(2) ask it already.

- libc: a signal that sigprocmask lets in does not stay blocked after it
  A signal that came while it was blocked is delivered at the exit of the sigprocmask(2)
  that lets it in.  The handler's way out put back the mask that libc had written down,
  and sigprocmask writes the new one down after the call: so the kernel got the old one
  again, and the signal was blocked for good.
  
  The mask that is put back is now the kernel's own from before the handler, as
  2.11BSD's postsig() has it: `returnmask = p->p_sigmask' (usr/sys/sys/kern_sig.c).
  The call that asks for it blocks the handler's sa_mask as well, so a handler with one
  takes no more system calls than before, and any other one more.
  
  syslogd(8) blocks its alarm around every line it logs.  When the alarm came just
  then it was pending for good, there were no more -- MARK -- lines, and with select(2)
  returning at once syslogd took half of the processor.
  
  /testbin/sigmask has the cases: let in by SIG_SETMASK, SIG_UNBLOCK and sigsetmask, two at
  once with an sa_mask, and select with a blocked, an ignored and a caught signal.

- ninja: a tyrian target, and where its functions go
  OpenTyrian for FGX.  Its sources are not in this repository: they are looked
  for at vendor/opentyrian, and where that is missing gen.py leaves the target
  out and everything else builds as before.
  
  As it stands the target draws in software.  The game for the A2FPGA card is the
  same target with the flags that the port's fgx/harness/build_card.sh adds.
  
  link.order keeps the functions that run every tick from sharing addresses
  modulo 32 KB, for a TransWarp GS's cache.  It is a generated file: the port's
  fgx/harness/cache/relayout.sh searches for it from traces of the five demos, and
  any change to the game's code wants it searched again.

- tyrian: its busiest globals in the direct page, and a new link order
  dp.list has the 94 bytes of globals that cost most in a profile of the
  five demos. link.order is searched again for the code as it is now: a
  tick misses the TransWarp's cache 8,700 to 14,400 times, by demo, in the
  model of it, where it was 12,400 to 19,200.
  
  The address tables are regenerated for the compiler as it is now.

- tyrian: the network game, and the layout for main as it is now
  -DWITH_NETWORK and two more files: the game's packets, by SO_DIRECT, and the
  scripted flight its tests use.  The link order is searched again with them,
  main's libraries and the effects of the card's new gateware in it.

- tyrian: the layout again, with the loading from the SD card in it
- tyrian: the target builds the version for the card
  It drew in software, too slowly to play, and the card's flags came from a
  script in the port's repository. The program is the same as that script's,
  byte for byte. tu.list names the branch that is public, fgx-port.

- cardmcu 0.26, cardflash(8): the card's microcontroller can have a program of 512 KB
  It was 256.  In the BL616's flash nothing lies between the end of that and STAGE,
  at $100000.  A program refuses a file over its own limit, so one that is larger
  than 256 KB goes in only where 0.26 or later runs.

- cardmcu 0.27: TLS on the card
  One TLS session, the client's end, in the requests $B4 to $B7: 1.2 and 1.3, by
  Mbed TLS 3.6.5.  Whoever asks has the connection and carries the bytes; the card
  has the keys, the handshake and the certificates, and asks for a root by its name
  when it needs one.  A connection that breaks off is a failure and not an end.
  
  A handshake is 55 to 306 million instructions, some 0.2 to 1.2 seconds by count, and a
  request has 0.3.  So the session has a stack of its own, and Mbed TLS looks at the
  clock in its loops and goes back to the main loop every millisecond: the longest
  that it stayed away was 4.1 ms, counted in QEMU with seven servers.  Neither has
  been timed on the BL616.
  
  The memory, 96 KB, is that of the world of things, which only one of the two can
  have.  A world that nobody has asked for in 10 seconds gives way.  A session ends
  by itself after 30.
  
  The program is 360,720 bytes and wants 0.26 on the card before it.  The one with the
  radio has no TLS.
  
  test_tls.c has the memory, and sessions dropped in 400 places; test_tls.py whole
  ones with openssl's server, every request sent twice, and over a link that loses
  answers; tls_on_qemu.py the BL616's own code against real servers.

- a2fpga (MAME): the card's TLS is cardmcud's
  With A2FPGA_TLS=socket in the environment, requests $B4 to $B7 go to cardmcud -u socket
  and its answers are the card's, so that Mbed TLS need not be in MAME.
  A2FPGA_MCU_LOSS spoils them as it does the others.

- wget(1): URLs, and https by the A2FPGA card
  wget https://host/path fetches into a file, which gets its name once all of it is
  there; -O names it, and - is standard output.  It follows redirects, 10 at most, and
  from https to http only with -k; it reads chunks, and asks for 1.1 because there are
  servers that end a file of 1.0's by breaking off.  A file shorter than the server
  said, or a TLS session that ends without the server's saying so, is an error.
  wget host port /path does what it did.
  
  https needs the card's microcontroller with program 0.27.  ftls.c carries the bytes
  between the connection and the card, and looks up the roots that it asks for in
  /etc/ssl/roots, which tools/mkroots.py makes of curl's cacert.pem: Mozilla's 113 of
  December 3, 2026.  The certificate has to be for the host's name and in date;
  -k takes any.  The kernel is as it was.
  
  On an Apple IIgs a small page takes 2 to 4 seconds and 1,111,402 bytes 112.
  
  tumble(1) says so when https has the memory for its world.
  
  <netinet/in.h> has INADDR_NONE, as 2.11BSD's usr/sys/netinet/in.h does.
  
  tools/mame_test/https.sh has 12 cases with a server on the host, and the same over a
  link that spoils one of the card's answers in 15.

- wget(1): https waits for a card that is busy
  The card takes a game to be over 10 seconds after it was last heard of, and wget
  said "busy" and gave up in that time.  It asks again every 2 seconds, for 12.

- a2fpga: a read is answered at the start of phi0
  The bridge drives the Apple's data bus from soon after phi0 begins, with
  the byte it was given last.  The byte that is read was given to it 10 clocks
  into phi0, which with the filter on the phase clock is about 400 ns after
  phi0 rises, of 489.  Until then the bus had the read before's.  On an
  AppleSqueezer GS the signature A2FG was read as 41 73 76 47: each byte with
  the bits of the one before it.
  
  It is given at once now, some 240 ns after phi0 rises.  A byte that is not
  ready by then, as one of the sound memory, still comes at the old time, and
  only if it is another one.
  
  apple_bus_tb looks at the bus 260 ns after phi0 rises: 400 of its checks fail
  without the early answer, none with it.  0 timing violations, 89 % logic, 43
  of 46 BSRAM.

- fdm(8): a login panel on the card, for the console line of /etc/ttys
  A machine with an A2FPGA card can come up at a panel that asks for a name and
  a password, and give whoever logs in the desktop of workspace(1).  Until now
  the desktop was a command that somebody already logged in typed at a shell.
  
  fdm is what /etc/ttys names on the console's line in place of /bin/sh.  FGX's
  init is 2.11BSD's and has no run levels: what a line runs is what that file
  says, and a SIGHUP tells init that it has changed.  fdm starts a window server
  of its own and draws the panel in it.  A name is checked as login(1) checks
  it: root only on a line that is secure, and no account without a password.
  Then it writes the login to /etc/utmp, gives the line to the user, ends its
  server and becomes workspace, so init waits on one process and Log Out brings
  the panel back.  Without the card, or when its server does not come up, it
  becomes getty(8) and the console asks for a login in text.
  
  Two changes that it needed:
  
  windowserver -p makes /tmp/.ws its user's alone.  The password is typed to a
  window, and whoever could open one over it would be given it.
  
  init starts the console's command as a login shell -- the `-' before its
  name, SIGTSTP ignored, a record for root in /etc/utmp, /root -- only when
  the command is a shell that /etc/shells lists.  It did that for whatever the
  line named, so with fdm or getty(8) there, root was logged in before anybody
  had typed a name.  libc has no getusershell(); the file is read as
  initshells() in vendor/dropbear-2026.95/src/compat.c reads it, and without
  the file the shells are that file's /bin/sh and /bin/csh.
  
  Tests fdm and fdmnocard need a MAME with the card and are not in the gate.

- bootscreen(8): a picture on the card while /etc/rc runs
  On a machine that has the file /etc/bootscreen, rc starts bootscreen once the
  root file system can be written, and ends it at its own end.  In between the
  A2FPGA card shows FGX's mark, the version and a row of dots that move while
  the machine is alive.  The lines of a starting system are written under the
  picture all the same, and a key shows them for the rest of that start.  There
  is no picture during reimage(8), which says how far it is, and none without
  the card.  With fdm(8) on the console the panel is what comes next.
  
  Three things about it that are not plain from the source:
  
  bootscreen never ends before rc ends it, a key or not.  rc ends it by its
  process id, and on a starting machine that number is soon another program's.
  
  rc then waits for the card's lock to go, a second at a time, and not with
  `wait': sh's waits for every job in the background, and /etc/rc.local may
  have left some that never end.
  
  While the picture is up, bootscreen puts the console back to keys that come
  one at a time, four times a second.  When another program opens the console
  the line is as it was at boot again, where a key is shown and waits for
  RETURN, and rc opens it for each line that it writes; a key did nothing
  before this.  That is the kernel's to put right for every program that has
  the card, and this change does not.
  
  Test bootscreen needs a MAME with the card and is not in the gate.  Test fdm
  has /etc/bootscreen now, and its panel takes the card from the picture.

- rc: a lock on the card that outlived the machine is removed
  /tmp/LCK..card and /tmp/LCK..cardmcu hold the process id of the program that
  has the A2FPGA card or its microcontroller.  card_lock() takes over a lock
  whose process is gone, and refuses one whose number is a running program's
  or that it cannot read.  A machine switched off while a program had the card
  leaves the file behind, and at the next start either can be so: the few
  process ids of a starting machine are soon in use again, and a file that did
  not reach the disk whole is empty.  The window server then said "another
  program has the card", and so would cardshow(1) and the rest.  With fdm(8)
  on the console, which has the card whenever nobody is logged in, that meant
  a login in text until somebody removed the file.
  
  rc removes the locks where it empties /var/run, before any program can have
  one.
  
  Test fdmreboot leaves an empty lock behind over a reboot and looks for the
  panel after it; without this change the console says "another program has
  the card" and asks for a login in text.  It needs a MAME with the card and
  is not in the gate.

- fdm(8): Console Login, Restart and Shut Down at the panel's foot
  With fdm on the console there was no login in text on that line, and no
  way to restart or stop the machine without logging in first, short of
  its switch.
  
  Three words in gray under a line at the panel's foot.  Console Login is
  getty(8) in fdm's place, so init starts the panel again when that login
  has ended.  Restart and Shut Down are reboot(8) and halt, run in fdm's
  place once its server has ended.  The first click on either writes
  "Click Restart again to restart the machine." where "Login incorrect"
  goes, and a key or a click elsewhere takes that back.  Nobody logs in
  for them: the panel is on the machine's own screen, and whoever sits
  there has the switch too.
  
  The panel is 30 dots taller, and its top is where it was.
  
  Test fdmfoot: Console Login leaves getty on the console and neither
  fdm nor its server, a user typed on the keyboard logs in there, and
  exit brings the panel back; Restart does nothing on one click, nor on
  a click, a key and a click, and restarts the machine on two; Shut
  Down, twice, halts it.

- needconsole(8): a card program started in a window says where to go
  A program that draws on the A2FPGA card by itself, as a game does,
  cannot run in a window of the workspace: the window server has the
  card, and the workspace and its windows have memory that a large game
  wants.  Started in a terminal there it wrote "no A2FPGA card console
  here" and ended; started from Files, its terminal closed with it and
  nothing was seen.  fdm's Console Login is where such a program is
  started, and nothing said so.
  
  needconsole opens a window that does: "name needs a console login",
  and Log Out, then Console Login at the panel where /etc/ttys has fdm
  on the console, or the shell that the workspace was started from
  where it has not.  It shows that only in a window of the workspace,
  and ends with 1 anywhere else.
  
  workspace puts WORKSPACE, its process id, in the environment of what
  it starts; that is how a program knows that it is in a window.  A
  login from another machine is not, and is told in text alone.
  
  card_open() runs needconsole when it finds no card console, or the
  card with another program, and WORKSPACE is set.  It does not wait:
  the program ends as before, with the same line and status, and the
  window stays, also when the program's own terminal has closed.  Every
  program built with the card library has this without a change.
  
  Test needconsole.  Console Login, a card program from that login's
  shell and its status of 0 were run once by hand in MAME, not as a
  test.

- tty: a line that is open keeps its modes when it is opened again
  Every open of /dev/console or /dev/ttyv* set the line's modes to those of
  boot: echo on, a line at a time.  A program that had turned echo off to
  read a password had it turned on by anything that wrote to the console.
  At fdm(8)'s panel, one line written to /dev/console left the name and the
  password that were typed next in clear on the console behind the panel,
  where Console Login then showed them, and the panel showed no key before
  RETURN.
  
  The modes are set when nobody has the line open, as 2.11BSD's cnopen does
  (usr/sys/pdp/cons.c: `if ((tp->t_state&TS_ISOPEN) == 0)').  _Chardev_Open
  hands the driver's open the number of live opens, and _Con_Open and
  _Ttyv_Open read it.
  
  syslogd(8) has the console open for as long as it runs, so a program that
  dies there in raw mode leaves the line raw.  getty(8) and fdm(8) set the
  line up themselves; init(8) now does so for a bare shell.  It also makes
  the line root's again, which stayed with the user that fdm or login(1) had
  given it to.
  
  bootscreen(8) no longer sets its modes again four times a second.
  
  What another program writes to a console whose line is raw, as under the
  window server, has no carriage returns put in.  That is 2.11BSD's raw mode.

- card: a program refused in a window starts needconsole(8) by vfork(2)
  fork(2) copied the program's banks for a child that only calls execl().
  Five starts of cairn that end this way take 1.9 s in place of 3.4, in MAME
  with 8 MB.

- ttysprobe: /etc/ttys has twelve lines
  It has four more pty lines than the probe expected.

- update(8): a busy machine is asked less often whether it is idle
  update woke every second to see whether the machine had been idle, and
  on one that computes the answer is no each time.  The waking is not
  cheap there.  A large program's stack is laid over sleepers' when bank 0
  has no free run for it, and with the daemons of a release image, a
  program of 83 pages lies over update: each second its live stack, 8 KB
  for Tyrian, was copied out and back, 17 to 30 ms on a 9.8 MHz machine, a
  hitch a second in a game.
  
  After a busy look it now waits two seconds, then four, then eight, and an
  idle one sets it back to one.  The full sync keeps its thirty seconds.

- update(8): the page has the longest wait after a busy stretch right
  It is up to 12 seconds, not eight.  A program that ends a little past the
  middle of an eight-second wait leaves less than half of it idle, so that look
  still finds the machine busy, and the next is eight seconds later.

- ufs: an unmounted disk's blocks leave the cache
  ufs_unmount left out Reno's close of the device, and with it the drop of
  the blocks cached for it.  The free list is read through the device and
  each of its links is then handed out as an ordinary block, cached under
  the file's own vnode, so what the device had of it was stale.  fsck(8) of
  the block device straight after an unmount read that: on a new file system
  with sixty directories it said MISSING '.' and '..' for one that was good,
  and fsck -p would have repaired it.  An SD card has only a block device,
  and reimage -b met it there.
  
  The test umountcache fails without this.

- a2fpga/mcu: Xbox controllers and any USB gamepad, by maps; 0.28
  The card's USB port knew the PlayStation 5's controllers and no others.
  It now takes an Xbox 360's, One's and Series's, by the class of their
  interface and whoever made them, and any HID device whose descriptor says
  that it is a joystick or a gamepad.  The events to FGX are as they were,
  with two bits more for whose controller it is.
  
  core/hidpad.c finds buttons, hats and axes in a report descriptor.  It
  believes nothing in one: test_hidpad.c gives it 400,000 that are spoiled or
  random, with reports of any length, under the sanitizers.  An Xbox One's
  controller says nothing before it has been started, and repeats its middle
  button until that is acknowledged; the packets are those of Linux's xpad.c.
  An Elite Series 2 has a second device in it that says all the time who it is,
  as another client of the same interface; it is left alone.
  
  What a button is, a map says: one that was sent (request $BB), or one of
  the 479 in core/padmap.c, which tools/padmap.py makes from
  SDL_GameControllerDB (zlib license), or a guess.  Request $BA gives a
  controller before its map.  Rumble works on the Xbox ones too.
  
  CherryUSB's usbh_core.c believed what a device says of itself: more
  endpoints than announced were written behind a table, fewer interfaces than
  announced were read behind one, interfaces that are not numbered from 0
  stopped the program for ever, and a device with an interface of more than two
  endpoints, as an Xbox 360's controller has, was refused.  The build makes a
  corrected copy (cherryusb_fix.cmake), in which what does not fit is left
  out.  A new device was asked three times within milliseconds who it is and
  then never again, which an Xbox's controller that is there when the program
  begins can miss; it is now asked every two seconds, eight times, and the port
  of one that does not answer is switched off meanwhile.  The SDK is not
  changed.
  
  test/usb_on_elf.py has the new controllers, and three devices that say of
  themselves what is not so.  MAME's card has a gamepad that is known by its
  descriptor.

- joy.map(5): the buttons of a game controller that FGX does not know
  /etc/joy.map has a line for a controller, in the form of SDL's database, so
  that one can be copied from there.  cardusb(1) gives it to the A2FPGA card's
  microcontroller at every start, and with -m at any time.  joytest -m asks for
  each button and stick in turn and writes the line.
  
  joytest names an Xbox's buttons as they are printed on it.  <sys/joystick.h>
  has JP_A and so on as second names, for the buttons are places, and JPF_XBOX
  and JPF_OTHER say whose controller it is.  struct joypad is as it was.
  
  With a program before 0.28 on the microcontroller all is as before.

- kernel: a number that is still a process group's is not given out
  A new process could get the number of a group whose leader had gone while
  other members lived on.  If it then founded its own group on another line,
  as telnetd does, the two were one group: a logout there hung up the other
  line's shell and what it ran.  The console is where it shows, because its
  line keeps its group from one login to the next while a daemon has it open.
  
  2.11BSD passes over such a number (usr/sys/sys/kern_fork.c, newproc):
  
      if (rpp->p_pid == mpid || rpp->p_pgrp == mpid) {
              mpid++;
  
  and Task_Alloc does so now.  A slot that is free but named by a group is
  not used until the group is gone; with no other slot the answer is EAGAIN.
  
  A recycled number's interrupt mask is cleared with its other three.
  
  forkpair group: the leader goes, a member stays, and 66 more processes come
  and go without one of them getting the leader's number.

- joytest -m: a stick question says that it wants a stick
  The four questions about the sticks take only an axis, and said nothing when
  a button or the cross was pressed.  They say "(a stick, not a button)" now,
  and ask for the stick to go all the way.

- joytest -m: a short tap counts
  A button had to be seen down four times, some 70 ms, and a tap shorter than
  that did nothing.  It counts as soon as it is seen now, and is let go when
  nothing has moved for three looks, so that a contact that bounces does not
  answer the next question too.
  
  A controller that is not plugged in was taken for a card whose program is too
  old: the driver answers both with EINVAL, and the message names both.

- joytest: ^C ends a question that waits for a line
  signal(3) has an interrupted read restarted, as in BSD, so at the list of
  joytest -m and at its last question ^C was noted and nothing came of it.  The
  handlers are set by sigaction(2) without SA_RESTART now.

- workspace: a logo drawn for each size, and letters that are whole
  The boot screen, fdm(8)'s panel and the Info window had the dock's icon, 48
  dots square and made of fgxfetch(1)'s blocks, enlarged two and four times.
  FGX's logo is three SVGs now (src/userland/ws/logo), and tools/mkwsart.py
  draws each place's picture from them at its own size: striped with gaps on
  the boot screen, solid in the panel and the window, tall in the dock.  The
  text console keeps the blocks.
  
  The six stripes are the 1977 Apple's, which the console's palette has not.
  It has ten grays twice.  While the window server has the screen the second
  of each is a color of the logo, and a terminal that asks for one by number
  gets the first.  The boot screen, which shows little else, has 96.
  
  The interface's letters were cut off at the edge of their places, so that a
  bold f had no hook, and the bold was the regular smeared sideways.  They are
  Adobe's Helvetica for X11 now, medium and bold at 12 dots, and mkwsart.py
  stops if a dot of a letter is lost.  The notice that goes with them is
  /usr/fgx/lib/ws/license.

- windowserver: whose end is the server's own
  It was the first program that connected.  Another one that asked as the
  server came up, and went again, could be that, and the panel or the
  workspace then lost its server: fdm(8) gave the line to getty(8).  It is the
  first with a menu, or a window that takes the keyboard, now.  Test fdmfoot,
  whose scripted hand asks each second whether the panel is up, met it in one
  run of five and passes in 24 of 24.

- fdm(8): every part of the panel is about its middle
  The logo is larger, with the machine's name and the time under it, and what
  there is to say has the time's place.  The fields have their names over them
  and not beside them, and Log In is under them.  Console Login, Restart and
  Shut Down are buttons of one width.  Each of these is in the middle by
  itself, and the margins over and under it all are the same.  The logo's
  middle is its letters', without the shadow.
  
  The words at the foot and the clock were gray, which said that they could
  not be used.  The system's version is not there any more: the boot screen,
  the Info window and fgxfetch(1) have it.  The pointer starts under the panel.


### Documentation

- The card's guides and cardflash(8) warn that a flash can brick it
  a2fpga/README.md's notice gains a card left unusable ("bricked") among
  the damage nobody is liable for, and a paragraph on how a flash bricks
  a card: the wrong file, another board's file, the cable or the power
  lost during the write.  Flashing again over USB from the backup usually
  brings it back; nothing guarantees it.
  
  a2fpga/mcu/INSTALL.md had the AS IS notice but no liability sentence:
  it has the README's now, and a paragraph on bricking the board through
  the microcontroller, which is also its USB programmer.
  
  cardflash(8) gains a WARNING section: either program it writes can
  brick the card, no warranty, no liability, and where the guides are.

- Screen_ctl(2)'s orders in the table of system calls
  The table is made from include/loader.s, so the text is there.

- The A2FPGA card's features, https, and the way to program 0.27
  The card's README lists what its microcontroller does for FGX, each with
  the program version it needs.
  
  INSTALL.md has a new section, "Newer programs", for a card that has FGX's
  program already.  0.27, which has https, is 361 KB.  Programs before 0.26,
  and cardflash to version 2.5.0, take no file over 256 KB, so the order is:
  FGX, then 0.26, then 0.27.  A table gives the message each missed step
  ends with.  Someone installing over USB for the first time is sent to 0.26.
  
  CONFIGURING.md has a section on https: the clock, the list of roots, the
  speed, and what cannot run beside it.  cardflash(8) states the 256 KB limit
  and explains "the card did not take the order".

- A guide to game controllers on the A2FPGA card

### Tests

- tests: top is read while it runs
  The console brings back the screen from before a full-screen program when it ends,
  so after the q the test typed there was nothing of top left to read.

- tests: wslag measures how long a workspace window takes to answer
  In /testbin. It times a key to the program in a window, a key with its echo,
  opening and closing a window, and starting a program, and tells what share of
  the processor a busy loop got meanwhile.

- tests: execat sleeps until its time
  Two that waited for their time in a loop shared the processor, so which one had
  it when its time came was chance, and execwrite's writer could come before the
  load it was to interrupt.

- tests: ntpplaybg reads what ps prints without options
- tests: fdact sleeps until its time
  It waited for its moment in a loop, so the scheduler had it come after the two
  processes it was to catch at work, and the load was over.

- tests: a sound of 29.9 ticks may be seen as 29
  The five ensoniqplay tests wanted 30 to 39 ticks, or 60 to 69, where the
  sample lasts 29.9 or 59.8, so they failed when the poll fell a little
  early.  screen_contains takes a list now, met by any one of its strings.


## [2.5.0] - 2026-12-22

This release makes the A2FPGA card FGX's display: a 160x45 console in 256 colors over HDMI, its SD slot as a disk to start from, its microcontroller's encryption for ssh and sshd, and a window system, workspace(1). FGX also gets its logo.

### Added

- Uthernet 1 / CS8900A driver

### Changed

- kernel: the register-band copy moves to the far bank
  The three routines that copy the kernel-C register file to and from the
  running task's slot on a context switch (_KcDp_Slot, _KcDp_Save,
  _KcDp_Rest) move from sched.s to far/kcdp.s, behind far slots 88 and 89.
  The core keeps two thunks under the old names, so swtch and the boot
  self-test (_KcProbe) call them as before.
  
  The core bank was full (57,168 of 57,168 bytes) and now has 105 bytes
  free; the far bank goes from 2,435 to 2,333 free.  The far copies read
  the core's statics (_kcDpSaveBase, _kCurPid) by patched LDAL and do not
  depend on the data bank register.
  
  KC_DP_STRIDE moves to include/kernelc.s, since the core allocates the
  save table and the far bank now indexes it.

- spawn: the child is not runnable until it is built
  Task_Alloc hands a new task's slot over READY.  Spawn then loads the
  child's program, which can sleep on a lock (and, with the loader
  yielding between reads, gives up the processor), so the scheduler could
  pick the child while it had no kernel stack and no image.  Two spawns
  in progress at once hung the machine (the execspawn test, under
  kernel.ldyieldall = 1).
  
  Spawn now marks the child TASK_IDL as soon as it has the slot, and the
  READY store at the end of the spawn is what makes it runnable.  This is
  2.11BSD's SIDL, "intermediate state in process creation" (h/proc.h):
  newproc sets `rpp->p_stat = SIDL' and only `SRUN' once the process is
  complete (sys/kern_fork.c).
  
  A signal sent to the child before it is built is posted as pending, as
  for any live task.
  
  ps(1) shows the state as I.

- kernel: exec state is per process
  A spawn or exec keeps its working state in fixed cells, one copy for
  the system: the loader's cells and outputs, the handlers' _ps_*, _ev_*
  and _afa_* cells, the read cursor (_frnDstBank, _frnDstOff) and the
  path (_Sys_PathBuf).  A program load yields between reads and sleeps on
  locks inside them, so another task ran while those cells held a load's
  values, and two loads in progress at once overwrote each other.  With
  the loader yielding, two processes that exec'd different programs three
  ticks apart never finished (the execrace test).
  
  2.11BSD has no such problem because the state is the process's own:
  execve's working data is fields of `u' and locals on the process's
  kernel stack (sys/kern_exec.c), and `u' is one address that the machine
  maps to a different process on each switch (h/user.h).
  
  FGX has no memory management, so far/exarea.s gets the same result by
  copying, and only when it must.  A task entering spawn or exec is given
  a block from the kernel heap and gives it back on the way out.  When the
  switch brings in a task and the cells hold another task's spawn or exec
  state, that state is copied to its block first; when the task it
  belongs to comes back, it is copied in again.  A load that yields and
  is picked again with nobody else having run copies nothing.  Whatever
  another task does to the cells meanwhile -- a load of its own, a path
  system call, fork's use of _ps_savedErr -- the suspended load finds its
  own values when it resumes.
  
  The area is six runs, 763 bytes together.  The cells of each bank
  are gathered between labels (_exFarBeg.._exFarEnd in far/loader.s,
  _exCoreBeg.._exCoreEnd in process.s) so the runs cannot drift from the
  declarations.
  
  The handlers' bodies are called between _Ex_Enter and _Ex_Leave, so
  every return gives the block back; exec's successful hand-off ends its
  own.  A task that begins a spawn or exec while it still holds a block
  halts the kernel ("exarea"): that is a missed release, and the next
  exec is where it shows.  With no heap for the block the call fails with
  ENOMEM.
  
  The console font loader reads through the loader's cells and can sleep
  in a read, so it takes an area for its duration as well.
  
  Two of the cells are taken away as well as saved.  A spawn points
  _fdOwnerPid and _kCttyTarget at its child while it applies the child's
  file actions, and every task's descriptor calls and tty opens read
  them.  An OPEN action can sleep, so when the spawner's state is copied
  out the two are zeroed -- "the current task", which is what they mean
  to everyone else -- and they come back with the rest.  A trace of the
  cells shows them set, zeroed, restored and cleared in that order; no
  test fails with the zeroing removed.
  
  Divergence from BSD: the state is copied on a switch rather than
  mapped, and only for a task inside spawn or exec.  A task outside them
  that leaves a value in one of these cells across a sleep is not
  protected, as before.

- loader: the file is locked from open to close
  The loader held nothing across a load: ld_read took the vnode lock for
  each read alone.  That was safe only while a load ran without a gap.
  With the loader yielding between reads, a second exec of the same file
  found the text-table entry the first had claimed and not yet filled
  (key set, no banks), skipped its code segments and applied its
  relocations to bank 0; and a writer could change the file partway
  through a load, after which the mixed image was cached as shared text.
  Two processes that exec'd the same program three ticks apart killed the
  second (the execsame test), and a write to a file being loaded killed
  the program (execwrite).
  
  Both BSDs keep the file locked for the whole exec.  2.11BSD's execve
  holds the inode from `if ((ip = namei(ndp)) == NULL)' to `iput(ip)'
  (sys/kern_exec.c).  Reno asks for it locked, `ndp->ni_nameiop = LOOKUP
  | FOLLOW | LOCKLEAF', and ends with `vput(vp)' (kern/kern_exec.c:106,
  :424), reading with `vn_rdwr(UIO_READ, vp, ..., (IO_UNIT|IO_NODELOCKED),
  cred, &resid)' (:156).  2.11BSD's text lock is not what covers the
  read: xalloc sets `XLOAD|XLOCK', but xexpand runs XUNLOCK before the
  text is read (sys/vm_text.c).
  
  The loader now locks the vnode right after the open (ld_lock) and
  unlocks it right before the close (_Ld_CloseFd, ld_unlock), and ld_read
  reads with the lock held: vn_rdwr's body with IO_NODELOCKED, calling
  VOP_READ directly because vn_rdwr is linked into vfs.mod.  A second
  exec of the file sleeps in its own open and finds a complete text entry
  when it wakes, so the text table needs no lock of its own.  A writer
  sleeps in write().  The console font loader, which reads through the
  same routine, takes the lock the same way.
  
  A consequence that comes with BSD's shape: lookup takes the child
  before it lets go of the parent (`dp = iget(dp->i_dev, fs,
  ndp->ni_dent.d_ino); IUNLOCK(pdp);', sys/ufs_namei.c), so a lookup of a
  file that is being loaded sleeps holding its directory, and later
  lookups through that directory wait for the load to finish.
  
  A descriptor that is not a vnode's has nothing to lock; such a load
  does not yield.
  
  The far bank goes from 1,649 to 825 bytes free.

- exec: a fork child pins its image group for the exec
  A snapshot fork child that has released its parent can be parked, and
  its parent brought in over it.  Exec binds the new image's bank into
  the task's TCB before the load, and the image group finds its members
  by that field (_Img_Find), so from the bind to the commit the child
  cannot be told from a stranger: parked in that window, it left the
  group with no holder for the member restored over it, and the kernel
  halted ("img: no holder for pid N").  The window was only open while
  the load slept on a lock; with the loader yielding between reads it is
  open at every read, and eight nested shells halted the machine (the
  nesthome test).
  
  A fork child now takes its release back when it enters exec
  (SEF_FORKREL is cleared), so it is pinned resident as it was before its
  first release, and the rest of the group waits for the commit.  If the
  exec fails the child stays pinned until it next sleeps interruptibly or
  exits.  2.11BSD's vfork child has the same hold on its parent: newproc
  waits `while (rpp->p_flag & SVFORK) sleep((caddr_t)rpp,PSWP+1);'
  (sys/kern_fork.c) until the child's exec or exit.
  
  Known limit: while the child is pinned, a member of its group that is
  asleep holding a lock the exec needs cannot be brought in to release
  it.  That needs the parent shell to be blocked inside a file lookup at
  the moment its released child execs from the same directory.

- spawn: the argument frame is staged before the file actions
  Spawn allocated the child's stack, ran the child's file actions, and
  only then wrote the argument frame onto that stack.  An OPEN action can
  sleep -- on a file a program load has locked, or on a directory someone
  is waiting in -- and the child is not runnable yet, so while the
  spawner slept another task's exec could park the child's stack to make
  room for its own.  The frame was then written where the stack had been:
  onto the other task's stack.  A spawn whose action opened a file that
  another process was loading left that process running on a corrupted
  stack, and the machine hung (the execfdact test).
  
  The frame is now staged right after the stack is allocated, with
  nothing that can sleep between the two, and the file actions follow.
  That is exec's order.  A parked stack takes its staged frame with it.
  
  The execfdact test, which comes with the loader's yield, is what shows
  it: a spawn's OPEN action on a file being loaded, proven to have slept.

- loader: yield between reads
  An execve or spawn of a large program read the whole image inside one
  system call, and the kernel is not preempted, so nothing else ran and
  the network was not serviced until it returned: 5.55 s of silence to
  ping during a cold load of a 498 KB shell (flux-gs/fgx#49).
  
  The loader now reads an image at most 8 KB at a time (LD_CHUNK) and
  between reads calls a yield point: deferred terminal and network output
  is drained, as it is at every system call's exit, and the processor is
  given up if the scheduler has asked for it.  The points are in the
  segment copy loop, the FGX1 copy loop and between relocation batches.
  8 KB keeps each read on UFS's direct path (UFS_DIRECTMIN).
  
  Only a load from a vnode yields; a legacy descriptor's load runs to its
  end as before.  The boot's own load of init, made before any task runs,
  does not yield either.
  
  kernel.ldyieldall = 1 makes every yield point yield, for the exec
  tests.  The default is 0.
  
  2.11BSD's exec sleeps in its disk reads (kern_exec.c, getxfile's rdwri)
  and is not interruptible there; this load is not interruptible either.

- man: execve(2)
  2.11BSD's page, vendored from the full distribution with it, with a
  BUGS section for where FGX differs: the program file is locked while it
  is loaded, so a lookup of it waits holding its directory; and [ETXTBSY]
  is never returned, because a running program is a copy made when it was
  loaded -- its file may be open for writing when it is executed and may
  be written while it runs.  2.11BSD refuses both (sys/kern_exec.c,
  getxfile).

- gate: execrace
  The race test joins the gate: two program loads in progress at once,
  with the kernel-stack check.  No other gate test has a load suspended
  while another process runs.  Its 25 s declared timeout was the budget's
  whole headroom (6,105 of 6,105 s), so no test leaves.

- mame_test: every Uthernet II in a manifest is on the network
  MAME connects the first network device to the host and gives every
  other one interface -1, so a second card in a manifest's mame_slots
  would attach, take an address and send into nothing.  run.py now names
  each card's W5100 in the per-run cfg when a manifest has more than one
  card, and all of them are wired.  A manifest with one card gets the
  cfg it always had.

- net: every Uthernet II in the machine is an interface
  The kernel drove the first W5100 its boot scan found and ignored any
  other.  Every card is driven now.  The scan lists each one in a card
  table, in slot order, and a card's place there is its number and its
  interface's unit: the card in the lowest slot is wz0, the next wz1.
  The table holds six, which is every slot the scan tries.
  
  Kernel.  Each chip access is indexed by the card's slot, X = slot<<4
  against the slot-0 addresses, so one body of code serves a card in any
  slot.  The kernel's self-modified U2_* sites and their generated table,
  src/kernel/w5100_patchsites.s, are gone; bpf.mod keeps its own table
  and is bound to the first card.  One interrupt handler serves every
  card.  The bus lock is per card, because the bus is: each chip has its
  own address register, and a locked card's IMR is masked while the
  others' are not, so one lock for all of them would have the handler
  decline an interrupt that another card was still asserting.  A card is
  locked from the scan until its bring-up is done.  reboot(2) resets
  every card.  The core bank is 247 bytes smaller.
  
  The kernel's exports to the network modules change with it: bsdnet
  reads _u2NCards, _u2AllBits and _u2CardX where it read _u2Slot and
  _u2SltBit, _u2Locked and _u2Imr are indexed by card, and _u2RxReady,
  which nothing read, is gone.  bpf.mod's are as they were, element 0 of
  each being the first card's.  No syscall, module format or disk layout
  changes.
  
  Driver.  if_w5.c keeps an arpcom, its broadcast route and its state
  for each card, after if_de.c's one softc per unit, and attaches an
  interface for each card the kernel lists.  w5_lock names the card the
  bus routines mean until w5_unlock.  A line about a card begins with
  its interface's name: `wz0: attached, <address>, rx 8192' and `wz0:
  socket 0 busy', where both said `w5:'.  The capture ring holds wz0's
  frames and no other card's.
  
  IPv4 is forwarded between the cards with nothing more done.
  ipforwarding is 1, as 2.11BSD's netinet/in_proto.c leaves it, and
  ip_forward is upstream's; what it lacked was a second interface.  It
  has no switch: the stack's net sysctl subtree is not wired up.
  
  dhclient(8).  w5ioctl routes 255.255.255.255 to a card through the
  card's own address, and rtrequest puts a new route at the head of its
  chain (net/route.c), so the broadcast address is the card's that was
  given an address last.  A renewal on wz0 after ifconfig had been at
  wz1 left by wz1 and ended `no DHCPOFFER'.  dhclient now gives its
  interface the address it already has before it sends.  One interface
  holds a lease at a time: there is one /etc/dhcp.lease, one
  /etc/resolv.conf and one default route.
  
  /etc/netstart has a commented line for a second card, and
  docs/networking.md a section, More than one card.
  
  Tests.  multinic: three cards in slots 1, 2 and 4 are wz0, wz1 and
  wz2, each with its own address and each answering an echo.
  multinicdhcp and multinicrenew, on a real network: a lease on wz1 and
  an echo to its gateway, and wz0's lease renewed after wz1 was
  addressed, with wz1 unwired.  tools/mame_test/forward.sh boots three
  machines, a router with two cards and a host on each of its networks;
  five echoes cross it and come back with ttl=254.  Measured in MAME.
  Not run on hardware.

- net: an empty slot is not taken for a W5100
  The boot scan asked a slot's mode register two things, that a reset
  read back $00 and that $03 read back $03, and listed a card wherever
  both were so.  An empty slot does not read as nothing.  It reads as
  the floating bus, which on a IIgs is the byte the video scanner is
  fetching, and $00 followed a dozen cycles later by $03 is something a
  screen says now and then.
  
  A slot that passed was listed ahead of the real card in a higher
  slot.  With every card an interface that made the empty slot wz0,
  whose `socket 0 will not open', and the real card wz1, so
  /etc/netstart, which names wz0, configured nothing.  When the kernel
  drove one card it took the first slot that passed, and the machine
  had no network at all.
  
  _W5_IsCard asks four things: the reset clears itself, $01 reads back,
  $03 reads back, and $03 is there at a second look.  The scan and each
  card's bring-up call it, where each had the two readbacks inline, and
  the core bank is one byte smaller for it.
  
  Seen once in MAME, in some two dozen boots of a machine with one card
  in slot 4; MAME's empty slot is the Mega II's memory at the scanner's
  address (apple2gs.cpp, read_floatingbus).  With this, the card was wz0
  in 30 boots of 30, which at that rate is support and not proof.  Cards
  in slots 1, 2 and 4 are found as they were.  Not run on hardware.

- net: the broadcast route is the card's that was given the address
  Two cards with no lease both have 0.0.0.0, and the driver's host route
  for 255.255.255.255 goes through the card's address, so the two asked
  for one route.  rtrequest keeps a single route for a destination and
  gateway -- the second add was refused, `error = EEXIST' -- and it finds
  a route's interface from the gateway, `ifa = ifa_ifwithaddr(&entry->
  rt_gateway)', which is the first interface to have the address
  (vendor/2.11BSD/usr/sys/net/route.c, rtrequest).  So with wz0 at
  0.0.0.0, `dhclient wz1' sent its DISCOVER by wz0, and when wz0 had no
  network to send it to the run ended `dhclient: no DHCPOFFER'.
  
  A card that is given an address now takes the route through that
  address from whichever card had it, so the add is not refused and the
  route is at the head of its chain, and the driver sets the new route's
  interface to the card.  4.3BSD-Reno's rtinit is passed the interface
  address but its rtrequest looks the interface up by address again
  (examples/4.3BSD-Reno/net/route.c, ifa_ifwithroute); NetBSD 0.9's
  rtinit corrects the route after the add, `rt->rt_ifp = ifa->ifa_ifp'
  (examples/netbsd-0-9/sys/net/route.c), and that is what the driver
  does.  2.11BSD's rtinit and rtrequest are unchanged: the divergence is
  in the driver, which writes rt_ifp of a route rtrequest made.
  
  multiniczero is the case: wz0 is given 0.0.0.0 and marked down, which
  stands for a first card with no cable, and `dhclient wz1' has to get a
  lease.  It ended `no DHCPOFFER' before this and `wz1: bound to' with
  it.  MAME's first card could not be left off the network, which is why
  the card is taken down instead.  The take-over of another card's route
  matters with three cards, where a route through a third address could
  be ahead in the chain; no test has three.  multinic, multinicdhcp,
  multinicrenew, ifcroute and routecmd pass with it.  Not run on
  hardware.

- net: the card scan's comments say what it does
  The scan tries every slot from 1 to 7 that does not hold a storage
  controller, slot 3 among them: the ROM classification that a comment
  said kept slot 3 from the probe is for display and gates nothing.
  Measured in MAME, a W5100 in slot 3 was listed, attached as wz0 and
  took a lease.  The card table holds six, and a seventh card is not
  listed.  uthernet.s, its header's account of the detection (four
  readbacks, not two) and docs/networking.md say so.
  
  Comments that told how the single card's cells became per-card arrays
  describe the cells as they are.  No code changes: bin/fgx.bin is the
  same bytes before and after.

- release: the release page's description is written from the changelog
  A release's description was one fixed line: the image's name, "See
  CHANGELOG.md" with no link, and a sentence about GPL programs that named
  frotz.
  
  tools/release_notes.sh vX.Y.Z writes the description from that version's
  CHANGELOG.md section: the image's name, a summary of the release, a link
  to the section in the tagged tree, and links to LICENSE and
  docs/PROVENANCE.md, which list every component's license.  No program is
  named: the main-latest pre-release's notes point at the same two files.
  The workflow's release job checks the tree out and creates the release
  with the script's output.  A release that already exists keeps its
  description when its tag is pushed again.
  
  The summary is a paragraph under the version's heading in CHANGELOG.md.
  release.sh takes it as --summary '...', which a release now requires,
  writes it there after git-cliff has added the section, and stops if
  release_notes.sh does not give it back.  The pull request's description
  carries it too.  The 2.4.1 section is given its summary.

- changelog: the 2.4.0 section is given its summary
  The paragraph under the heading is what tools/release_notes.sh puts on the
  release page: performance, notably program launch and disk I/O.

- changelog: the 2.4.0 summary gives the measured figure
  The summary said the release improves performance without saying by how
  much.  It now gives the benchmark suite's result against 2.3.0: its 46
  launch, console, file, warm-start, hidden-output and RAM disk workloads
  ran in 579.9 s where 2.3.0 took 1066.9 s, 45.6% less, in MAME at 7 MHz
  with the SCSI card.  Launch was 50.8% less and file throughput 52.3%
  less.  The run was of the tree five commits before the release, none of
  which touch those paths.
  
  docs/RELEASING.md says a summary's performance claim carries its figure
  and what it was measured against.

- release: the rolling pre-release's description says what was merged
  The main-latest pre-release's description was one fixed paragraph that
  named the newest commit and said the builds are untested.
  
  `tools/release_notes.sh main [COMMIT]' writes it: the newest image's
  name, the title of each pull request merged since the last version with
  its number, a link to the comparison of that version with the commit,
  the untested notice with a link to the release, and links to LICENSE and
  docs/PROVENANCE.md at the commit.  The titles come from the merge
  commits on main; the merge of a release branch is left out.  When
  nothing has been merged since the version it says so.
  
  The workflow's main-image job checks the tree out with its full history
  and tags, which the list needs, and sets the description from the
  script's output on every push to main.

- vendor: 4.3BSD-Reno and 4.4BSD-Lite2 nfs, RFCs 1813, 1831 and 1832
  The NFS client is ported from these, so they are in the tree.
  
  4.3BSD-Reno/nfs is the client half of Reno's NFS, copied unchanged from the
  full distribution: nfs_vnops.c, nfs_node.c, nfs_bio.c, nfs_vfsops.c,
  nfs_socket.c, nfs_subs.c and their headers.  It is NFS version 2
  (nfsv2.h: NFS_VER2, NFS_FHSIZE 32) and is where the vnode operations'
  names, division and behavior come from.
  
  4.4BSD-Lite2/sys/nfs is the same client seven years on (nfs_vnops.c 8.16,
  5/27/95; nfsproto.h 8.2, 3/30/95), which speaks version 3, from the CSRG
  archive as sergev/4.4BSD-Lite2 on GitHub carries it under usr/src/sys/nfs.
  The server and the lease code are left out.
  
  rfc/ holds RFC 1813 (NFS version 3), 1831 (RPC version 2, with the record
  marking a TCP stream needs) and 1832 (XDR), from rfc-editor.org.  SHA-256,
  first sixteen digits: rfc1813 55118e8a8c2ee603, rfc1831 0a467f19c479ba3e,
  rfc1832 0a9719d8b149a155, nfsproto.h 58cf52e1f579c542, nfs_vnops.c
  08948bc6cb71ddfc.

- tools: an NFS version 3 test server and a read-only probe
  tools/mame_test/nfs3fake.py answers the port mapper's GETPORT, MOUNT3 and
  NFS3 on one unprivileged TCP port, from a tree it generates and holds in
  memory, so a test of the client needs one emulated machine and no second
  server.  It is read-only: a procedure that would change a file is refused,
  printed as WRITE-CLASS, and counted, and the server leaves with status 1
  if there was one.  That count is how a test shows a read-only mount sent
  nothing that writes.
  
  It can be told to give 64-byte handles, file numbers and cookies past 32
  bits, a connection dropped every N replies, a call that is never answered,
  a 6,000-byte record, a stale handle, and a file that changes.  run.py
  starts it as a test's host program; a guest reaches it at its gateway
  address, which a run with an Uthernet II confirmed.  --self-test drives
  every one of those through a client and was seen to fail with the end-of-
  file flag wrong and with the write count not kept.
  
  tools/nfs3probe.py is that client and a tool of its own: it shows what a
  server offers (versions, handle sizes, transfer sizes, whether a small
  read is honored, whether an unreserved port is accepted) with calls that
  change nothing, and prints no file's name.
  
  The plan is amended: the tests use run.py's host program support, and
  there is no wrapper script.

- nfs: a module that loads and registers as filesystem type 2
  mount -t nfs now reaches a filesystem: mount_nfs(8) asks, the kernel
  answers ENODEV, mount_nfs loads nfs.mod, whose nfs_init fills
  vfssw[MOUNT_NFS], and the second try reaches nfs_mount.  That answers
  "Operation not supported": nothing can be mounted yet.
  
  nfs.mod is isofs.mod's shape, an assembly root that stamps the function
  pointer cells, resolves vfs.mod's table and enters the C, with a bank of
  its own.  The bank is ordinal 13; 8 to 12 are the network stack's.
  MOD_BANK_MAX goes from 13 to 15, which also makes room for the writing
  half the design keeps for later, and costs the core bank two bytes: 244
  free.
  
  MOUNT_NFS is 2, Reno's number, which sys/mount.h already named "nfs".
  
  mount_nfs(8) is mount_isofs(8) with a server in place of a device.  It
  differs from BSD's in what it hands the kernel: mount(2)'s data here is a
  string of at most 127 bytes, staged in the core bank, and an NFS version 3
  file handle may be 64 bytes, so the MOUNT call that fetches the handle is
  left to the kernel and the data is `[options ]a.b.c.d:/path', the server's
  name resolved by mount_nfs.  -o port= and mountport= go to the kernel; the
  mount is read-only whatever is asked.
  
  4.3BSD-Reno nfs/nfs_vfsops.c gives nfs_vfsops its six entries' names and
  order (nfs_mount, nfs_unmount, nfs_root, nfs_statfs, nfs_sync, nfs_init).

- nfs: RPC over TCP through the network stack's call block
  nfs.mod makes a remote procedure call: nfs_mount parses its data, opens a
  TCP connection to the server and calls NFS version 3's NULL procedure,
  which a server answers with nothing.  It still mounts nothing and says
  "Operation not supported" once the call has come back.
  
  The connection is the network modules' own socket, reached as net.mod
  reaches it for a process: nfs_so (src/modules/nfs/nfs_sock.s) builds the
  nine-word call block on the kernel stack and enters bsdnet's bn_sysent
  through the cell bsdnetd keeps, with DBR on the kernel bank, which is
  what bn_sysent reads first.  The block's bank is the module's, so the
  sockaddr and the send and receive blocks are the module's statics and the
  buffer they name may be anywhere.  BNOP_SOCKET answers a socket with no
  descriptor.  No kernel code used sockets before this.
  
  nfs_rpc.c is 4.3BSD-Reno nfs/nfs_socket.c's nfs_connect, nfs_send,
  nfs_receive and nfs_request for TCP alone, and nfs_xdr.c is what
  nfsm_subs.h's macros do, on one flat buffer of 1,280 bytes in place of an
  mbuf chain: the stack's mbufs are in a data bank a filesystem module's C
  cannot name.  One call is out at a time.  Root's connection is from a
  reserved port when one is free, as Reno's nfs_connect binds one.
  
  The reply is read as RFC 1831 section 10 frames it: "A record fragment is
  a four-byte header followed by 0 to (2**31) - 1 bytes of fragment data",
  the header's highest bit marking the last fragment.  A reply in more than
  one fragment, a record longer than the buffer, a transaction ID that is
  not the one sent or a refused call closes the connection.  The call
  header is RFC 1831's: "rpcvers must be equal to two", then the program,
  version and procedure, an AUTH_UNIX credential with the caller's
  effective user and group, and a null verifier.
  
  nfsproto.h carries 4.4BSD-Lite2 nfsproto.h's and rpcv2.h's names for the
  numbers, and only the procedures that change nothing.
  
  MEASURED, AND OVER THE LIMIT THE PLAN SET.  With the call made from a path
  lookup (namei to the mount's root routine), the deepest kernel stack was
  818 of 1,024 bytes, 206 spare, where the same boot with no NFS call
  reaches 752.  The stack was 237 bytes deep where nfs_so is entered, so the
  network stack's side of a call is about 580 bytes.  The plan's limit was
  768.  A file read will enter deeper than a lookup does.  Nothing more is
  built on this path until that is settled.
  
  The test server leaves when the program that started it has gone, and its
  idle clock starts at a connection.

- bsdnet: connect and bind take their names in mbufs, as sendit does
  connect(2) and bind(2) built the socket address in a 128-byte mbuf on
  the kernel stack, 2.11BSD's MSIZE buffer, and connect also carried a
  struct socket, `kcopy', that nothing reads (2.11BSD
  usr/sys/sys/uipc_syscalls.c declares it in connect at line 197 and never
  uses it either).  connect's frame was 232 bytes and bind's 140.
  
  Both now get the name from sockargs, which takes an mbuf from the pool,
  as sendit has here since the stack moved into the kernel and as
  4.3BSD-Reno's connect and bind do (kern/uipc_syscalls.c: `if (error =
  sockargs(&nam, uap->name, uap->namelen, MT_SONAME))'), and free it when
  the call is done: bind after sobind, connect after the wait for the
  connection, also when a signal ends it.  connect's frame is 18 bytes and
  bind's 12.  A name longer than MLEN is still EINVAL, which sockargs
  answers.
  
  The reason is depth.  A process's kernel slot is 1,024 bytes, and a
  connect made from inside a filesystem operation -- the NFS client opening
  its connection from a path lookup -- stacks the socket layer under the
  VFS.  The deepest static path of a connect (through TCP, IP, ARP and the
  W5100 driver, by tools/net_stack_depth.py's walk) goes from 663 bytes to
  449.

- nfs: send and receive by read and write's path, in fewer frames
  A call's bytes went out by BNOP_SEND and came back by BNOP_RECV, which
  run send(2) and recv(2)'s bodies: send, sendit, recv and recvit, about a
  hundred bytes of frames before sosend and soreceive.  They now go by
  BNOP_WRITE and BNOP_READ, the ops read(2) and write(2) on a socket reach,
  which call sosend and soreceive directly with a uio.  nfs_so passes the
  uio as the block's `a', in the module's bank; struct nfs_uio is the
  network stack's struct uio (src/kernel/bsdnet/sys/uio.h), whose uiomove
  moves the one iovec's base and count along, so a receive is one uio and
  as many calls as it takes.
  
  The RPC layer keeps the mount the buffer was taken for in nfs_nmp, set
  by nfs_start, and a program, its version and its port are one small
  number: nfs_call(prog, proc, whole) in place of six arguments, and no
  mount passed below it.
  
  WHERE THE STACK GOES, MEASURED.  An NFS NULL call made from a path
  lookup (namei, lookup, VFS_ROOT, nfs_root), its slot painted just before
  and read just after, the stack copied out and its return addresses
  matched against the listings: depth from the slot's top at each frame,
  of 1,024 bytes --
  
    nfs_call 254   nfs_so 314   bn_sys 337   bn_call 393   soreceive 428
    tcp_usrreq 473   tcp_output 539   ip_output 626   w5output 659
    w5start 688   deepest 738
  
  The deepest point is not the receive itself but what soreceive does
  after it: PRU_RCVD, which sends the window update through tcp_output,
  ip_output and the W5100 driver.  Two runs gave 730 and 738; before this
  change the same call reached 818, and the system's own deepest slot in
  the same boot without NFS is 740-752.
  
  nfsnull now also runs the kernel stack check (kstkhwm_check.py: 256
  bytes spare in every slot).

- umount: a filesystem with no device is unmounted by its mount point
  umount(2) here is 2.11BSD's, which names the mounted DEVICE, and
  umount(8) is 2.11BSD's, which turns whatever it is given into the
  mount's f_mntfromname before calling it.  An NFS mount has no device:
  its from-name is `host:/path', so `umount /mnt' on one was EINVAL.
  
  4.3BSD-Reno unmounts by mount point for every filesystem.  Its unmount(2)
  (kern/vfs_syscalls.c) looks the name up and requires "the root of the
  filesystem": `if ((vp->v_flag & VROOT) == 0) ... EINVAL; mp =
  vp->v_mount'.  Its umount(8) (sbin/umount/umount.c) calls
  `unmount(mntpt, fflag)'.
  
  vfs_unmountdev now takes a filesystem's root directory as Reno's
  unmount(2) does, and a device as 2.11BSD's does; anything else is still
  EINVAL.  umount(8) gives an NFS mount's mount point, whichever of its
  two names is a path.  A local filesystem is unmounted by its device, as
  before.
  
  The far bank grows 144 bytes: 638 free.

- nfs: mount and unmount, with the MOUNT call made by the kernel
  An NFS export now mounts, read-only, shows in mount(8) and df(1), and
  unmounts.
  
  nfs_mount asks the server's port mapper where mountd and nfs are
  (PMAPPROC_GETPORT, unless port= and mountport= say), asks mountd for the
  export's root handle (MOUNTPROC3_MNT), and calls FSINFO on it.  RFC 1813
  5.2.1: "the server returns an NFS version 3 protocol file handle and a
  vector of RPC authentication flavors"; a vector that does not include
  AUTH_UNIX, which this client sends, is EACCES.  FSINFO's rtmax bounds a
  READ's count below the buffer cache's 1 KB block.  The mount is
  read-only whatever it asks for, and its from-name is `a.b.c.d:/path'.
  nfs_unmount flushes the mount's vnodes, calls MOUNTPROC3_UMNT and closes
  the connection; nfs_statfs is FSSTAT, in 1 KB blocks.
  
  BSD's mount_nfs(8) makes the MNT call itself and hands mount(2) a struct
  nfs_args with the handle in it.  Here mount(2)'s data is a string of at
  most 127 bytes, staged in the core bank, and a version 3 handle may be
  64 bytes, so the kernel makes the call, as Linux's does.
  
  The root is a vnode, which unmount needs: nfs_node.c is 4.3BSD-Reno
  nfs/nfs_node.c's nfs_nget, hash, lock, inactive and reclaim.  A node
  carries its file handle, up to 64 bytes, which with the rest is more than
  the vnode's 104-byte private area holds, so the nodes are a table of 64
  in the module and the private area holds a pointer to one.  nfs_vnops.c
  is the operations vector, in vnode.h's order; every operation that would
  change a file is EROFS without a call to the server, and the rest wait
  for their tasks.
  
  pmapport= points the port mapper call at another port, so a test server
  on one unprivileged port can answer it.

- fcc: a store through a member of *(struct T **)E follows the pointer once
  `(*(struct node **)p)->n_flag = 7' stored at the wrong address: the
  pointer was loaded, then loaded through again, and the store landed
  n_flag's offset into whatever the node's FIRST member pointed at.  A
  read of the same expression was right.  So was `(*pp)->n_flag = 7' with
  pp declared `struct node **'.
  
  The cast kept its structure only at one pointer level: `if (target ==
  LT_STRUCT_PTR) struct_id = cast_sid'.  `(struct node **)p' had none, so
  `*' of it was a struct node pointer of no known structure, the member
  lookup found no structure to look in, and fell back to the first
  edition's pun, in which `->' follows the operand's value -- which the
  computed base had already done.
  
  K&R A.7.5: a cast "causes conversion of the value of the expression to
  the named type", and the named type is `struct node **'.  A.7.4.3: "If
  the type of the expression is ``pointer to T,'' the type of the result
  is T", so `*(struct node **)p' is a `struct node *'.  A.7.3.3 then looks
  the member up in it: "the identifier must name a member of the structure
  or union", and "E1->MOS is the same as (*E1).MOS".  A cast now records
  the structure at every pointer depth, as a declared `struct node **pp'
  already did.
  
  The pun had the same extra step on its own: `(p + 2)->m = c' and
  `((char *)p)->m = c', p a char *, followed the pointer.  A computed base
  is walked to its value, the pointee's address, before the first step, so
  a pun on that step is an offset from it.
  
  No other fixture's output moves.  The NFS client's
  `(*(struct nfsnode **)vp->v_data)->n_flag = 0' cleared a word of its hash
  table this way, and a lookup then walked that chain forever.
  
  Fixture M37/castderefstore, seven checks; its exit was 12 under the old
  compiler and is 42.

- kernel: a fork child inside execve does not release its parent
  A snapshot fork child lets its parent run at its first interruptible
  sleep (Img_Release).  execve binds the child's TCB to the new image's
  bank before the lookup and load, and the image group finds its members
  by that field, so a child that slept interruptibly inside exec left the
  group with no holder: when the parent was switched back in, Img_Swap
  halted with "img: no holder for pid N".
  
  A disk lookup never sleeps that way, but one on NFS does, on the
  reply.  With the working directory on an NFS mount, sh's PATH search
  tries the current directory first, so the first command after `cd'
  into the mount halted the machine.
  
  execve now marks the task with SEF_EXECWIN from entry to the commit or
  the roll-back, and Img_Release lets no parent go while it is set.
  This is 2.11BSD's rule: a vfork parent is released only by endvfork,
  called from exec's getxfile or from exit (sys/kern_exit.c endvfork,
  sys/kern_exec.c), never by a sleep inside exec.

- nfs: nodes, attributes and lookup
  A name on an NFS mount is looked up and has attributes: stat, ls -l,
  cd into the mount, and a mount in use refuses umount with EBUSY.
  
  LOOKUP and GETATTR are version 3's (RFC 1813 3.3.3, 3.3.1), shaped as
  4.3BSD-Reno's nfs/nfs_vnops.c nfs_lookup and nfs_getattr, with
  nfs/nfs_subs.c nfs_loadattrcache decoding fattr3 into the node.
  Attributes are cached for five seconds, Reno's nfs_getattrcache.
  nfs_access is Reno's mode-bit check on the cached attributes; root
  passes, and any request to write is EROFS.
  
  A 64-bit file id is folded to the 16-bit inode number a stat carries,
  never 0.  A size over 2 GB reads as 0x7FFFFFFF and a uid or gid over
  65535 as 65534.
  
  A lookup takes the handle and attributes out of the reply and lets the
  call buffer go before it waits for a node, so a process holding a node
  and one holding the buffer never wait for each other.  The reply
  offsets stay beside the buffer rather than passing through pointer
  arguments, and the cache test and the GETATTR call are one function:
  both are on the deepest kernel stack path, a call under stat or
  namei with bsdnet's send beneath it, which peaks at 760 of 1024 bytes.

- libc: opendir lists a directory past 2 KB of names
  opendir took one 2,048-byte snapshot of a directory through
  SYS_LISTDIR, and the kernel stops at the first name that does not fit
  without saying so.  A directory with more names than that lost the
  rest: ls of a 300-entry directory showed 291.
  
  The snapshot now starts at 2,048 bytes and doubles, up to 16 KB, while
  a listing ends within one record (an inode, MAXNAMLEN bytes and a NUL)
  of its buffer's end.  When the heap cannot give a bigger buffer, the
  names that fit are what readdir returns, as before.

- nfs: a mount's device number is Reno's makedev(nblkdev, n)
  An NFS mount reported its pool slot ORed into 0x4E460000 as its
  device, and st_dev is 16 bits, so the first mount's files had device
  0 -- the same as the root disk.  getwd(3) tells a mount point from the
  directory it covers by device, so pwd anywhere on the mount answered
  "getwd: read error in ..".
  
  The device is now 4.3BSD-Reno's choice (nfs/nfs_vfsops.c mountnfs):
  makedev(nblkdev, n), a major no block device has, with a minor that is
  never 0.  The slot makes it unique, so Reno's search of
  the mount list is not needed.

- nfs: directories and symbolic links
  A directory on an NFS mount lists, pwd works on it, and a symbolic
  link reads and is followed.
  
  READDIR (RFC 1813 3.3.16) fills 512-byte blocks of 2.11BSD struct
  direct, in isofs iso_readdir's form, which is ufs_readdir's interface:
  offsets are multiples of DIRBLKSIZ and the last entry's d_reclen runs
  to the block's end.  Each block is one call.  An entry that does not
  fit is left for the next call, as 4.3BSD-Reno's nfs/nfs_vnops.c
  nfs_readdirrpc trims the record that overflows.  d_ino is the same fold
  of the server's 64-bit file number that stat gives, which getwd needs.
  
  Version 3 cookies are 64 bits with a verifier, so they are not the
  offset as Reno's version 2 cookies were.  The node keeps the cookie, the
  verifier the server sent with it, and the block offset they continue
  from.  A read at that offset continues; any other starts the directory
  over and passes the blocks before it.  NFS3ERR_BAD_COOKIE starts it
  over once.  A name longer than MAXNAMLEN (63) is left out of the
  listing.
  
  READLINK (RFC 1813 3.3.5) is Reno's nfs_readlinkrpc called directly,
  with no buffer cache under it; a target longer than MAXPATHLEN is
  ENAMETOOLONG.

- nfs: the stat tests assert on what only ls prints
  nfsstat and nfsbusy asserted on file names the typed command line
  contains, so those checks could pass on a run that printed nothing.
  They now assert on the ls -l line: size, date and name together.

- nfs: file data through the buffer cache
  A file on an NFS mount reads: cat, cp, sum and dd work on it, two
  processes can read one file at once, and a file changed on the server
  is read again.
  
  A file is read in 1 KB blocks through the buffer cache, keyed by the
  vnode and the block's number in the file as any vnode's are.  nfs_read
  is 4.3BSD-Reno's nfs/nfs_bio.c nfs_bioread for a regular file: the
  attributes are asked for when they are more than five seconds old, the
  file's blocks are dropped when its modify time has moved since they
  were read, and a read stops at the size and at the end of a block the
  server sent short.  Anything but a regular file is EPERM, as Reno's
  nfs_read answers.
  
  nfs_strategy is Reno's nfs/nfs_vnops.c nfs_strategy, nfs_doio and
  nfs_readrpc as one call, with no biod and no read-ahead: one version 3
  READ (RFC 1813 3.3.6) of the buffer's block, its data received straight
  into the buffer.  "The server may return fewer than count bytes"; the
  rest of the block is zeroed and b_resid says how much.  The reply's
  attributes refresh the node's.  A reply that would leave the stream in
  the middle of a record closes the connection.
  
  The test server logs each READ with its offset.

- nfs: the read module cannot send a writing call
  Nothing writes to an NFS mount: touch, rm, mkdir, mv, ln -s, chmod and a
  redirect into a file there are each refused "Read-only file system",
  and the server sees no call that changes a file.
  
  That is held in three places.  Every vnode operation that would change
  a file is EROFS without a call.  nfs_call, which every call passes,
  refuses with EROFS before sending any NFS procedure but NULL, GETATTR,
  LOOKUP, ACCESS, READLINK, READ, READDIR, READDIRPLUS, FSSTAT, FSINFO and
  PATHCONF.  And tools/check_nfs_readonly.py fails the build of nfs.mod
  when the read module's sources name a writing procedure (RFC 1813's
  SETATTR, WRITE, CREATE, MKDIR, SYMLINK, MKNOD, REMOVE, RMDIR, RENAME,
  LINK and COMMIT) by name or by number: its stamp is an input of the
  module's image.
  
  nfs_call keeps no copies of the mount and transaction id it already
  holds in the call buffer's state, which takes 8 bytes off every call's
  kernel stack.  A create or rename lookup on the mount peaks at 766 of
  1024 bytes.

- libc: ESTALE, "Stale NFS file handle"
  errno 70 is ESTALE with 2.11BSD's message (vendor/2.11BSD/usr/sys/h/errno.h).
  The slot was empty, so the NFS client's stale-handle error printed as
  "Unknown error: 70".

- nfs: reconnection, interruption and stale handles
  What a real server does to a client, handled.
  
  A connection the server has closed -- as a server closes an idle one --
  is made again and the call sent again, once, with the same transaction
  ID, as 4.3BSD-Reno's nfs/nfs_socket.c nfs_reconnect resends what was
  outstanding.  Gone is a send that fails or a first receive that finds
  no reply.  The call as sent is kept for this; the longest the client
  makes fits 512 bytes.
  
  The mount is hard and interruptible: a call the server never answers
  waits until a signal ends it with EINTR, the connection is closed, and
  the next call connects again.
  
  NFS3ERR_STALE is ESTALE, and drops the node's cached attributes, as
  4.4BSD-Lite2's nfs/nfs_socket.c nfs_request purges the name cache for
  a stale handle.  NFS3ERR_JUKEBOX is waited out a second at a time on
  lbolt and the call sent again with a new transaction ID, as nfs_request
  does for NFSERR_TRYLATER; a signal ends the wait.  NFS3ERR_BAD_COOKIE
  already restarts a directory.
  
  nfs_call now receives an NFS reply's status itself, also for the READ
  whose data the caller receives.

- nfs: a mount takes its names before it calls the server
  df and mount(8) could show an NFS mount's source as some other path --
  /dev/console, or nothing at all.  nfs_mount copied the export's name
  and the mount point out of mount(2)'s staging buffers only after the
  port mapper, MOUNT and FSINFO calls, each of which sleeps.  Those
  buffers are shared by every system call, and while the mount slept
  another process's exec restored its own saved path into _Sys_PathBuf
  (far/exarea.s), so the name copied afterwards was that.
  
  The names are now copied straight after the arguments are parsed,
  before the first call, as 4.3BSD-Reno's nfs/nfs_vfsops.c nfs_mount
  copies its strings in before mountnfs.
  
  The test server's --slow S delays each port mapper reply, as a real
  network does, and nfsmname mounts through it while two execs at a time
  run beside the mount.  It failed before this change.

- nfs: a mount is shown by the name it was asked for
  df and mount(8) showed an NFS mount as a.b.c.d:/path even when it was
  mounted as host:/path, because mount_nfs(8) resolves the host and the
  kernel only ever saw the address.  4.3BSD-Reno passes the name as typed
  in nfs_args.hostname and nfs/nfs_vfsops.c mountnfs makes it the mount's
  f_mntfromname.
  
  mount_nfs now appends the host:/path as typed to mount(2)'s data after a
  newline, which no typed argument can hold, and the kernel takes it as
  the mount's name.  When it does not fit the 127-byte data the address is
  shown, as before.

- nfs: a mount record and a node are taken before anything sleeps
  Two mount_nfs at once could share one mount record: a record counted
  as free until the mount had made its port-mapper, MOUNT and FSINFO
  calls, each of which sleeps, so a second mount meanwhile took the same
  one and the two overwrote each other.  The record is now taken when
  it is chosen and given back on every failure.
  
  A node slot was taken only after getnewvnode, which can sleep
  recycling a vnode; it is now taken first, for the same reason.
  
  An unmount now tells the server and closes the connection under the
  call buffer, so a call another process is making on the mount keeps
  its connection.  A signal while it waits fails the unmount with EINTR
  and leaves the mount, where before the connection was closed under
  the other call and the mount record freed.
  
  The test server's MNT now answers with the handle of the path it is
  asked for, and nfsmtwo mounts two exports at once through slow replies.

- net: ifconfig's nat hides the hosts behind an interface
  Forwarding between two cards needs the network on each side to know
  the way back.  One that hands out a single address and takes no
  routes does not, and the hosts behind this machine could not be
  reached from it.  `ifconfig wz0 nat' makes wz0 an outside interface:
  what is forwarded out by it goes as from wz0's own address, and the
  answers are given back.
  
  The translator is netinet/ip_nat.c, written for FGX; 2.11BSD has
  none.  It is reached from ip_input.c:
  
    ip_forward, about to send a datagram by an interface with the flag
    set that it did not come in by, has ip_natout make its source the
    interface's address and its source port one of the translator's,
    49152 and up.  The copy kept for an ICMP error is taken first, so an
    error still reaches the host that sent the datagram.
  
    ipintr, with a datagram for this host that came in by such an
    interface, whole, offers it to ip_natin before the protocol switch.
    One that matches a flow is given the inside host's address and port
    and handed to ip_forward; anything else is this machine's own.
  
    ip_slowtimo runs the table's clock.
  
  A flow is one inside address and port talking to one far address and
  port.  There are 32 entries, and an entry's place is in the low bits
  of its port, so an answer finds its flow without a search.  TCP, UDP
  and ICMP echo are translated, an echo's identifier standing for the
  port.  The transport checksum is adjusted for the words that changed
  (RFC 1624); ip_output makes the header's.  A flow is kept ten seconds
  after its last echo, a minute for UDP, and for TCP a minute until it
  is answered and after a FIN or RST, two hours and four minutes
  between.  A new flow with the table full takes the entry with the
  least time left.
  
  Anything else that would be forwarded out by such an interface is
  dropped and counted in ips_cantforward: another protocol, an ICMP
  message that is not an echo request, a fragment.  It would show an
  inside address nothing could answer.
  
  ipintr now clears a reassembled datagram's ip_tos.  ipf_mff lies over
  it during reassembly, which did not matter while such a datagram only
  went to a protocol here, and it can now be forwarded.
  
  Not done: a connection from outside to a host inside; passing on an
  ICMP error about a translated datagram, so traceroute from inside sees
  nothing past this machine; an address a protocol carries in its data;
  a listing of the flows.  A host beyond the interface that has a route
  to the inside network can no longer use it, its answers being
  translated too.
  
  IFF_NAT, 0x400, is new among the flags SIOCSIFFLAGS takes and
  SIOCGIFFLAGS returns.  ifconfig(8) sets it with `nat', clears it with
  `-nat' and names it in an interface's status.  Nothing else a program
  sees changes, and nothing between the kernel and its modules.
  
  Tests.  tools/mame_test/nat.sh boots three machines: a router with
  nat on its outside card, a host inside, and a host outside that has
  no route but to its own network, so it can answer the router and
  nothing behind it.  Five echoes come back with ttl=254, two HTTP
  fetches complete, one of 24 KB, and an ntpdc query is answered; the
  outside host's httpd log names the router as its client.  With nat
  taken off the router nothing comes back.  The checksum arithmetic
  agrees with a full sum over three million cases on the host.  No test
  has a fragmented answer to translate.
  
  On a real network, a host behind the router's lease had echoes, a DNS
  lookup, an HTTP reply and NTP replies from public servers.  Its first
  NTP query timed out in three runs of five while each machine's own
  ntpd was polling public servers too; not with those quiet, not
  without translation (9 of 9), and not against a server in the rig
  (30 of 30).  The cause was not found.
  
  Under MAME it also translates with an original Uthernet (cs0) as the
  inside card and as the outside one.  That was run by hand; no test in
  the tree has it.
  
  On hardware, an Apple IIgs with a TransWarp GS at 8 MHz, an Uthernet
  II outside and an original Uthernet inside put a laptop on the
  Internet.  Its browser loaded pages; a speed test from it measured
  0.18 Mbit/s down and 0.08 up, and two or three packets in ten were
  lost.  Where the time and the packets went on hardware was not
  measured.  Under MAME, with the machine at 8 MHz, a download through
  it runs at 0.31 Mbit/s with nothing lost, and translation is 3% of the
  time a forwarded frame takes.

- nat tests: the router types its command after its boot, and all three check the kernel stack
  natrouter boots with two cards and reached its shell after the 60 s at
  which MAME types the command, so the command was lost mid-boot and the
  run reached its frame cap with nothing to show.  "boot_s": 90 types it
  once the shell is reading; the router's interfaces come up from the
  staged netstart during the boot either way.
  
  Each of the three now runs kstkhwm_check.py: 624, 636 and 624 of 1024
  bytes, with forwarding and translation on the router.

- busrate: a probe of what each kind of 1 MHz bus access costs
  busrate, installed as /testbin/busrate, times the IIgs's slow side
  against its fast RAM.  `busrate b' is new: a machine's bus profile,
  the nanoseconds beyond a fast access of a card register read and
  write, a read and write of the Mega II's bank $E1, and a write to the
  super-hires buffer that the shadow copies to $E1:
  
      BUS ram=347 io_rd=407 io_wr=416 slow_rd=416 slow_wr=451 shadow_wr=416
  
  One compiled loop runs through a pointer at a static byte of the
  program's own and at each slow address, so the difference in time is
  the bus alone.  Every store puts back the byte that was there.  fcc
  loads a char as a 16-bit read, so a read is counted as two accesses.
  
  The busprobe test holds io_rd to the extra_ns of busrate's
  hand-written LDAL loop, the same cost measured another way: 407 and
  408 ns under MAME at 7 MHz.  At 16 MHz MAME charges about 180 ns for
  every kind; a TransWarp GS measured about 1,500 for a register read.
  
  The design and plan for predicting hardware time from MAME runs with
  these profiles are in docs/history/plans/2026-12-08-bus-model-*.

- mame_test: count each run's 1 MHz bus accesses
  A manifest with "bus_count": true has the fgxdebug plugin tap the
  IIgs's slow side and count, from the paste to the dump, the bytes of
  each kind: card register reads and writes (offsets $C000-$C0FF of
  banks $00, $01, $E0 and $E1), other slow reads and writes (card ROM
  at $C100-$CFFF of banks $00 and $01, the rest of $E0 and $E1), and
  writes to bank $01 $2000-$9FFF, which the super-hires shadow copies
  to $E1.  Read taps include instruction fetches, and a tap fires per
  byte as the bus does.  dump.json carries bus_counts and
  bus_count_from.
  
  buscount runs `busrate b', which makes a known number of each kind,
  and holds each count to at least its probe's: 1,980,731 card register
  bytes read against 1,920,000, 998,787 written against 960,000.

- busmodel: predict a run's time on a real IIgs from its bus accesses
  tools/busmodel.py reads a run's dump.json, made with "bus_count":
  true, and two `busrate b' profiles, the MAME one the run was made
  under and the machine's, and estimates the run's time on the machine:
  the emulated time scaled by the machine's speed against MAME's, plus
  each kind of slow access's count times what it costs the machine
  beyond what it cost MAME.  It prints each kind's share.
  
  tools/busmodel.json holds the profiles, for now MAME's at 7 and
  16 MHz.  Between those two, where the answer is known, it comes within
  7%: the buscount run, 40.4 s at 7 MHz, is predicted at 17.3 s at
  16 MHz and measured at 18.4 s.

- busmodel: charge every write, and count card ROM as I/O
  A TransWarp GS caches reads but puts every write through to the machine's
  own memory, about 210 ns a byte, where MAME charges a write no more than a
  read.  `busrate b' now prints wr, a loop of stack stores timed against the
  same loop of stack reads, and takes the machine's speed (ram) from that read
  loop, which has no store in it, so a write's cost is not also in the speed
  ratio.  The fgxdebug plugin counts every byte written as wr, and busmodel.py
  charges it; a slow write costs wr's extra and its own class's.
  
  Card ROM and the $C800 space are I/O space, in banks $E0 and $E1 as well --
  the Firmware Reference's Figure H-1 marks $C000-$CFFF there "I/O (always
  active)" -- and an accelerator does not cache them, where it may cache the
  Mega II's own memory: a TransWarp GS reads $E12000 at fast-RAM speed.  The
  plugin now counts all of $C000-$CFFF as io_rd/io_wr and only the rest of
  $E0/$E1 as slow_rd/slow_wr.  buscount reads card ROM with `busrate c' and
  needs those reads in io_rd.
  
  The MAME profiles are re-measured; ram is now the store-free loop's ticks.

- busmodel: the TransWarp GS profile and how close it comes
  twgs15 is the median of six `busrate b' runs on a ROM 03 IIgs with a
  TransWarp GS at 15.4 MHz and a CFFA3000.  Against runs at 16 MHz in MAME:
  
      busrate b                          predicted 36.2 s, measured 41.5 s  (-13%)
      head -1100 tcsh.1 >/dev/console    predicted 17.2 s, measured 30.1 s  (-43%)
      cp /bin/tcsh /tmp/x                predicted 19.7 s, measured  9.6 s
      cat /bin/tcsh >/dev/null           predicted  9.6 s, measured  1.3 s
  
  The console's remaining gap is CPU time on code that misses the
  accelerator's cache, which the model scales by a loop that never misses.
  Storage runs cannot be predicted from MAME: its disk card's firmware makes
  3.7 million I/O-space accesses to read the 396 KB file, which on the machine
  would cost 6 s; the CFFA3000 reads it in 1.3 s.  The design document records
  the results.

- busmodel: time the command, not its typing, and match MAME's speed
  A bus count ran from the paste to the dump, so a prediction carried the
  command's typing -- one frame a character under inject, 6.24 under MAME's
  autoboot -- and up to twelve frames of the prompt poll.  The fgxdebug plugin
  now opens the window when the last scripted byte is in and closes it on the
  frame the prompt comes back, polling for it every frame while counting, and
  dump.json gives the window as bus_count_from and bus_count_to.  run.py types
  a counted run's command by inject, which is the only path that knows when
  typing ends, and refuses "autoboot" for one.
  
  A prediction against the wrong MAME profile was silent: a 7 MHz run read
  with the 16 MHz profile put the CPU term out 2.3 times.  run.py passes
  FGX_MAME_A2CFG to the plugin, dump.json carries it as bus_a2cfg, each MAME
  profile in busmodel.json names its a2cfg, and busmodel.py takes the profile
  that matches, refusing a --mame that does not and a dump that lacks the
  window, the speed or a class.

- busmodel: results over the command alone, and card ROM measured
  Against the TransWarp GS, timed by /bin/time there and by the count window
  in MAME at 16 MHz: busrate b predicted 35.5 s, measured 41.5 s (-14%); head
  -1100 to the console predicted 15.1 s, measured 30.1 s (-50%).  Storage runs
  still over-predict, by MAME's disk card's firmware: about nine I/O-space
  accesses a byte.
  
  Card ROM on the TransWarp GS is uncached: `busrate c' over $E0C100-3, slot
  1's firmware, costs 1.6 us a byte beyond bank $02, while $E12000-3 reads as
  fast as bank $02.

- run.py: the slot-7 card starts at its power-on settings
  A test's BRAM is copied from the shared Ample nvram, and that copy
  carried the slot-7 card's own nvram too: whatever Ample last set the
  card to.  For the CFFA3000 that is a drive map naming image files on a
  FAT card, so the raw image run.py hands it is never a drive, and the
  ROM's boot scan parks at $FF/A5F6 with FGX never loaded.
  
  The card's own file (sl7_<card>) is now dropped from the copy, so the
  card starts at MAME's power-on settings.  The Control Panel's BRAM
  stays the user's.  For the CFFA2 the file is its firmware EEPROM, which
  now starts as the ROM image; FGX boots either way.

- run.py: a bus_count run boots the CFFA3000
  A bus_count run predicts time on a IIgs whose disk is a CFFA3000, and
  the disk card's firmware decides how many card accesses a byte of disk
  I/O costs.  Across the cards in MAME that boot FGX it spans 0.5 a byte
  (cffa3000) to 9 (retronet, cffa2), and on the default card a
  storage-heavy prediction came out up to seven times too slow.
  
  Such a run now boots MAME's cffa3000 unless its manifest or
  FGX_MAME_HDSLOT names a card.  The device is in Ample's MAME build, not
  in mainline MAME.

- busrate m: what a write costs when it is not back to back
  `busrate b' times stores back to back, and the bus model charges that
  cost to every byte a run writes.  `busrate m' times one store a pass
  followed by 0, 3 or 7 reads, each against the same pass with the store
  a read, and prints ns a byte beyond a read beside b's back-to-back
  figure.
  
  On a TransWarp GS, three runs: back to back 210-272 ns, one store every
  10 cycles 79-95 ns, and with 3 or 7 reads after each store -31 to
  +39 ns, which is nothing.  MAME is 0 in all four.  The accelerator
  buffers its writes, so a store costs extra only when the one before it
  has not reached memory, about 0.75 us for a 16-bit store, the IIgs's
  2.8 MHz RAM.  The model's write charge is right for stores back to back
  and too high for ordinary code.
  
  `busrate m' printed rd4's and wr4's raw ticks before; `b' prints their
  difference as wr.

- run.py: ADB keys, pokes and text-page assertions
  A manifest can now press keys on the emulated ADB keyboard (adb_keys: a
  chord is pressed one key a frame, the way a person holds the modifiers
  before the last key, and released together), write bytes at a frame and
  put them back later (pokes, by address or kernel symbol), and capture the
  80-column text page at a frame and assert on it (text_snaps, text_page,
  and text_page_formats, whose needle is built from a value the run read).
  A key the keyboard has no field for, or a poke that cannot be made, fails
  the test by name.
  
  With these the ROM's Ctrl-OA-Esc desk accessory menu runs headless: the
  new fgxmon test opens it, reads its entries off the text page, chooses
  Quit, and checks that FGX's console and shell come back.  Esc does not
  leave the menu; Quit does.  FGX's shell does not run while the menu is
  open.

- fgxmon: a desk accessory that opens, checks its kernel and leaves
  fgxmon is a classic desk accessory in /usr/fgx/cda, installed with
  loadcda like DocVue.  Merlin32 links it as one OMF segment (TYP $B9),
  and it is built with its kernel: tools/gen_kernel_exports.py writes its
  kernel addresses and build id, as it does for every module.
  
  On opening it records the state the Desk Manager called it in, samples
  the kernel clock over ten frames when interrupts were open, and checks
  that the anchor at $00:032C and the build id the jump table publishes at
  $00:0330 are the ones it was built for.  When they are not, its title
  says what it found and what it expected, and a panel key answers that it
  needs a matching kernel.  It then masks interrupts, because FGX's
  heartbeat reads the same keyboard latch, and draws into an 80x24 buffer
  it copies to the 80-column text page.  Esc returns to the menu, and
  everything it changed is put back, the interrupt mask included.
  
  Measured under MAME: the menu calls a desk accessory in native mode with
  16-bit registers, interrupts open, D=$0000, DBR=$E0 and S=$01ED, and the
  heartbeat keeps running while the menu is up.
  
  The fgxmon test installs it, opens it from the menu, and makes a second
  visit with the published build id poked to $0000 to see it refuse.  The
  harness now presses a chord's keys three frames apart.

- fgxmon: the memory panel
  `m' shows 21 rows of 16 bytes in hex and ASCII, from $00:0320 on each
  visit.  Up and Down move a row, space a page, and `g' takes up to six
  hex digits for a new address; Esc closes the prompt and a second Esc
  leaves.  It works whether or not the kernel matches, since memory is
  true of the machine rather than of the build.
  
  It never reads the I/O window: a row that touches $C000-$CFFF in banks
  $00, $01, $E0 or $E1 prints `I/O, not read', because reading there has
  side effects (the $C080 switches remap the language card).  When the
  window reaches $D000 in bank $00 or $01, the findings row says whether
  the language card reads RAM or ROM there, from STATEREG bit 3, and that
  the value is the menu's.
  
  The fgxmon test reads the anchor magic $4B at $00:032D, sees $E0:C000
  refused, and cancels a prompt.

- fgxmon: the vectors panel
  `v', the panel fgxmon opens on, shows the state the Desk Manager called
  it in, then the values the menu owns while it is open, labeled `(menu)':
  os_kind and the GS/OS entry, which cda.mod sets from SaveAll to RestAll,
  and STATEREG, SHADOW and NEWVIDEO, which the Desk Manager does.
  
  Then the 27 vectors the user may change, $E1/0000-$E1/0068, named as
  Apple's System 6.0.1 equates name them (GS.OS/Common/hw.equ.src; the
  numbering is Toolbox Reference vol. 1 table 14-9).  Each JML's target is
  named as FGX's handler where FGX installs one -- _KernIrq_Dispatch at
  $E1/0010 (src/kernel/sim.s) and _Trap_CopStub in the far bank at $E1/0014
  (src/kernel/far/far.s) -- and otherwise as firmware (banks $FC-$FF), a
  kernel bank, or unknown.  A vector FGX installs that points elsewhere is
  a finding.
  
  gen_kernel_exports.py gains --far, which resolves a module's far-bank
  symbols from the far bank's listing; they stay out of the build id,
  whose terms all resolve in the core listing.
  
  The fgxmon test checks both handlers and a firmware vector, then pokes
  $E1/0010's target away while fgxmon has interrupts masked, puts it back
  before leaving, and reads the finding a re-sample reports.

- fgxmon: the tasks panel
  `t', the panel fgxmon opens on when the kernel matches, has one row per
  task: pid, parent, process group, state, wait channel, data bank and
  command name, with `*' on the task the menu interrupted.  States are
  ps(1)'s letters with the word -- R runnable, R running, S sleeping,
  Z zombie, T stopped, I creating.  A wait channel prints as its WCHAN_*
  name and what it waits for; a channel inside the TCB array is the TCB of
  a task, named as that task; anything else prints raw, as unknown.
  
  The TCBs are read from the kernel bank, the scheduler entries through
  _schedTblPtr in the kernel's own direct page at $0900, and the names
  through _procNameTblPtr; layouts come from include/kernel.s, PUT as the
  modules do.  A table not allocated prints `not allocated'.  A task asleep
  on the TCB of a task that is gone or a zombie is a finding: nothing will
  wake it.
  
  run.py's pokes take an include EQU as well as a kernel symbol.  The
  fgxmon test checks that a background `sleep' appears asleep on
  WCHAN_TIMER only after it is started, that a zeroed name pointer reads
  `not allocated', and that pid 1, asleep on its own TCB, is reported when
  that TCB is poked to a zombie.

- fgxmon: the wait and deferred-work panel
  `w' shows first the kernel's deferred-work cells -- what an interrupt
  leaves for someone else to do, and the counters that say whether it was
  done: the console key ring, the drains the heartbeat has asked for since
  the last one ran (_kTtyOutAny), the reschedule and once-a-second wake
  requests, the alarm hand-off and its scan lag, the console switch and
  repaint requests, the timed-sleep count and the CPU state the next tick
  is charged to.  Then every channel a task sleeps on, with how many sleep
  there and which pids.
  
  Two cells are checked against the sleepers: _nTimerSleepers, which gates
  the clock's sleep scan, must equal the tasks asleep on WCHAN_TIMER, and
  keys waiting in the console ring while a task sleeps on WCHAN_KBD are
  reported.  _kTtyOutAny grows while the menu itself is open, so its value
  alone is not a finding.
  
  The fgxmon test counts one WCHAN_TIMER sleeper (cron) before a `sleep'
  starts and two after, and reads the finding when _nTimerSleepers is
  poked to 5 while fgxmon has interrupts masked.

- run.py: screenshots at a frame
  `png_snaps' in a manifest names frames at which the screen, as MAME
  draws it, is saved as <scratch>/<name>.png.  The existing png_snapshot
  takes one at the end of the run; a desk accessory's screens are gone by
  then.  The fgxmon test saves one of each panel it visits.

- fgxmon: the log panel
  `l' shows the kernel log ring, oldest to newest, opened at the newest
  line: when the console is dead or the shell is gone, the last thing the
  kernel said, which dmesg(1) cannot then run to show.  It walks the ring
  in _Sys_Dmesg's order (head to the end and then 0 to head once it has
  wrapped), breaks lines at CR, LF and 80 columns, and keeps the newest
  128 rows.  A head past the ring is a finding, and the walk is then the
  whole ring and never more.
  
  The fgxmon test checks that the panel's newest line is the one
  `dmesg | tail -1' printed just before, then pokes the head to $FFFF
  while fgxmon is open, puts it back before leaving, and sees the finding
  and the tasks panel still answering.

- fgxmon: the console panel
  `c' shows which virtual console is on the screen and which has the
  keyboard, the console engine's render state (VT_RENDER_STATE in the far
  bank's CON_VT_STATE), the task holding the screen through SYS_SCREEN_CTL,
  the console's framebuffer bank, and Super Hi-Res's SCB 0 and palette 0.
  
  Those last two are read from bank $01, where FGX draws and the shadowing
  copies to $E1.  Measured under MAME: while the menu is open $E1's SCBs
  and palettes read zero, which is why cda.mod asks for a console repaint
  when the menu closes; bank $01 still holds FGX's 640-mode SCB and its
  palette.  The live NEWVIDEO and SHADOW values are labeled as the menu's.
  
  The fgxmon test reads VC 0 on screen, then injects Option-2 and reads
  VC 1 on screen and holding the keyboard, then Option-1 brings VC 0 back.

- fgxmon: the banks panel
  `b' shows what FGX has put in which bank: the kernel's core, far and tty
  banks from the anchor; each loaded module group's bank from _modBankTab,
  named by the modules placed in it; fgxmon's own bank; and the user pool
  with its free space, from the coremap -- 2.11BSD's resource map
  (usr/sys/h/map.h, struct mapent; src/kernel/bank.s), {size, addr} pieces
  in 256-byte pages ended by a zero size, read for at most NPROC entries.
  The Memory Manager's own free space and other desk accessories' blocks
  are recorded only in the Memory Manager's structures and are not shown.
  
  tools/gen_modplace.py gains --names, which writes the modules of each
  ordinal -- the shared bank, OWN_BANK's chains, and build_bsdnet.py's five
  network banks -- for fgxmon, with MOD_BANK_MAX read from modload.s; and
  --self-test.  fmt.s gains FmtBytes (`931,328 bytes (909.5 KB)').
  
  The fgxmon test checks the kernel row against the bank $00:032C holds and
  the ufs row against _modBankTab[2], both read by the harness itself.
  Measured under MAME: loadcda's block for fgxmon is $02:0000, free since
  the kernel moved out of bank $02.

- fgxmon: manual page, configuration and roadmap
  fgxmon(8) says what the accessory is, that it must be installed before
  it is wanted -- a wedged machine cannot run loadcda -- and what each
  panel and key does.  /etc/rc.local ships a commented loadcda line for it
  after the cda module's, and docs/CONFIGURING.md describes it beside
  DocVue.
  
  loadcda(8) said /etc/rc loads the cda module; its line is in
  /etc/rc.local and ships commented, which the page now says.

- fgxmon: a refused kernel opens on vectors, and r re-reads there
  On a kernel whose build id does not match, fgxmon opened on the wait
  panel rather than the vectors panel: the first panel was picked by a
  fixed offset into the panel table, and inserting the wait panel moved
  the vectors row.  The wait panel then decoded the scheduler tables and
  kernel statics of a build fgxmon had just refused, and could report a
  finding from them.  The vectors row is now found by its label.
  
  `r' was refused on a mismatched kernel even on the memory and vectors
  panels that are offered there; it now re-reads whatever panel is up.
  
  The fgxmon test's refused visit now checks that it opens on vectors and
  not on the wait or tasks panels, and that `r' re-reads it.

- fgxmon: inverse bars, whitespace and a tab bar
  The screen was one block of text.  The title is now an inverse bar
  across the top with a blank row under it; each panel's column headers
  are inverse bars; a finding is an inverse bar above the keys, with a
  blank row between it and the body; and the key row is a tab bar, each
  key letter inverse and the open panel's name inverse with it.  The
  memory panel gains a header naming the byte offsets in a row.
  
  Inverse is bit 7 of a character in fgxmon's own buffers.  The copy to
  the text page turns it into the inverse codes of the alternate character
  set the menu leaves on: $00-$1F for capitals, $20-$3F for digits and
  punctuation, $60-$7F for lower case.  A panel body shows 19 rows.

- fgxmon: list as FGXmon in the desk accessory menu
  The CDA header's name is the string the Ctrl-OA-Esc menu shows, and
  it read in lower case.  The menu snapshot in the fgxmon test checks for
  the new name.

- rc.local: load cda and install fgxmon at boot
  A wedged machine cannot run loadcda, so the monitor is useful only if
  it is already in the menu.  The shipped /etc/rc.local now loads the cda
  module and installs /usr/fgx/cda/fgxmon.cda; commenting both lines out
  gives back the memory they hold.  fgxmon(8), loadcda(8) and
  CONFIGURING.md say so.

- fgxmon: FGXmon on its own screens too
  The title bar, the mismatched-kernel message and the banks panel's row
  for the accessory now spell the name as the menu does.  The title drops
  the "1" after the name: it was a version number nothing maintained, and
  the kernel build id beside it already names the build fgxmon reads.

- fgxmon: one space between the name and the kernel in the title
- modload.conf: cda, now that rc.local loads it at boot
  check_modload_lists holds /etc/rc's modload lines, continued by
  rc.local's uncommented ones, to the same list as modload.conf, and
  rc.local now loads cda.  It goes last, after ufsprobe, in the order the
  machine loads it; /dev/cda's number is fixed (20), so the order does not
  move it.  The rescue floppy, which reads modload.conf itself, loads cda
  too.

- fgxmon: design for the devices panel and D4, the saved report
- fgxmon: the devices panel
  `d' lists the character-device registry, one row per registered
  device: its number and /dev name, the bank and module holding its
  operations, its minor, its live opens, and whether it is a tty or a
  record device.  The registry is read through _cdTablePtr in the
  kernel's direct page.
  
  A device's owner is named from its operations' address: one of the
  kernel's three banks, or the loaded module whose extent holds it.  The
  extents are the module loader's _modExt* table; the module at an
  extent's start comes from a placement table gen_modplace.py --names now
  writes from each module's generated modplace.s.  Operations in a bank
  that holds no module, or at an offset no loaded module covers, are a
  finding.
  
  The key row shows each panel's name with its first letter, the key,
  inverse, which fits all eight panels.
  
  The fgxmon test scrolls the panel to /dev/cda and checks the owners
  against the banks it reads itself; with _modExtCount and then
  _modBankTab[0] poked while the panel is open, it must report each
  finding.

- loadcda: build a segment a window at a time
  loadcda held a load segment's record body and its relocated image
  whole, so a desk accessory took twice its size in loadcda's data bank.
  Anything much over 30 KB failed with `out of memory', though the one
  bank a CDA must fit in is 64 KB.
  
  Each segment is now built in 8 KB windows.  For each one, the segment's
  records are read again: the data that falls in the window is copied
  there, and the relocations that fall in it are applied, before the
  window goes to cda.mod.  A relocation patches at most four bytes, so
  the window carries four bytes of margin on either side, and one that
  straddles an edge is whole in both windows.  A segment of any size up
  to one bank now loads in about 8 KB.

- fgxmon: s saves a report, and fgxmon(8) prints it
  `s' renders every panel into a 24 KB report in FGXmon's own block, as
  the screen shows it: each panel's rows under a `# section' line, its
  finding on a `# finding' line, after a first line giving the schema and
  the kernel, and ending in `# end' (`# truncated' first when it does not
  fit).  A refused kernel saves the vectors and memory panels.  The
  findings row then says how many lines and bytes were saved.  The key
  row gains Save.
  
  A descriptor after the CDA header gives the report's offset, length and
  save count.  cda.mod's registry now keeps each installed CDA's own block
  beside its fork, and CDAIOCSTAT reads it back the way NetBSD 0.9's
  LMSTAT (sys/kern/kern_lkm.c) reads the module table: by slot, or by
  name when the slot is -1, with EINVAL past the table and ENOENT for an
  empty slot or an unknown name.
  
  fgxmon(8), the command (/usr/fgx/bin/fgxmon), asks CDAIOCSTAT for
  FGXmon's block, reads the report through /dev/mem and prints it, or
  says that none has been saved since FGXmon was loaded.
  
  run.py's text_page_rows_on_screen requires a row of a text-page
  capture to be a whole console row.  The fgxmon test saves after the
  devices visit; the command run before any save must say so, and run
  after it must print every section in order, end in `# end', and give
  /dev/cda's row exactly as the devices panel showed it.

- fgxmon: the first round's review findings
  Findings for state that printed raw with nothing said about it:
  
  - a TCB status that is no task state, on the tasks panel;
  - a coremap with no zero-size end in its NMAP slots, on the banks
    panel (the terminator is one of the slots, src/kernel/bank.s);
  - an FGX vector whose first byte is not a JML, on the vectors panel,
    with the same sentence as one that points elsewhere;
  - 40-column text.  The vectors panel shows $C01F as one of the menu's
    values, read once, and reports 40 columns, since the screen is drawn
    for 80.
  
  Return on an empty go-to prompt cancels it, as Esc does, rather than
  going to $00:0000.  Open clears the decimal flag; the PLP on the way
  out gives it back.  The title says the heartbeat is `not measured' when
  the menu called with interrupts already masked.  The generated
  kernel_exports.s headers name the module without a `.mod' suffix,
  which was wrong for FGXmon.
  
  fgxmon -v says on the standard error where cda.mod put FGXmon's block
  and how many saves it has had.
  
  The fgxmon test pokes each of the first three, checks $C01F's row,
  cancels an empty prompt, and pins two things it only exercised by
  hand: the memory panel starting again at $00:0320 in a later visit,
  and the log read in wrapped order (head poked to byte 64 with the wrap
  flag set, so the last page holds the newest line and then the first
  boot line).  Both pins go red when their code is mutated.  The
  report's own-bank row is checked against the bank fgxmon -v reports.

- ROADMAP: fgxmon D1-D4
- cda, fgxmon: a name installed twice, and three smaller review findings
  cda.mod refuses CDAIOCINSTALL with EEXIST when a registered CDA's
  header gives the same name, as NetBSD 0.9's LKM refuses a module loaded
  twice (lkmexists, sys/kern/kern_lkm.c).  /etc/rc.local installs FGXmon
  at boot, so a second `loadcda fgxmon.cda' made two FGXmons, and
  fgxmon(8) could read the copy the menu was not using.  loadcda says
  `already installed'.
  
  CDAIOCSTAT writes back the slot it found, as LMSTAT writes the id, and
  fgxmon -v names it.  The registry lookups read CDA blocks through their
  own long read and scratch, apart from the ones the menu's GS/OS calls
  move: the menu can open in the middle of the ioctl.
  
  On the devices panel, a module in the shared bank that the placement
  table does not place is `unknown', not the shared bank's whole list of
  names, which overran the columns.
  
  The fgxmon test loads fgxmon.cda a second time and requires the
  refusal, requires fgxmon -v to give slot 0, and pokes every extent's
  start to 1 to require `unknown'.

- console: the screen size is a run-time value
  The visible row count, and everything derived from it, is set by one
  routine, _Con_SetVisRows, which also keeps _Con_ScreenBytesM1 (one
  screen's bytes, less one) for the alternate screen's copies.  Its four
  snapshot slots are sized for the largest screen a display can register,
  160 x 45, and the copies move one screen at the run-time size rather
  than a fixed 2,000 bytes.
  
  A console tty is given its window size from _kConRows/_kConCols when it
  opens, rather than the SHR's compile-time 80 x 25; the SHR console sets
  them to that at boot.  Con_HideCursor's off-screen test reads the
  run-time row count, and both region scrolls test for a module's
  renderer before reading the SHR's 25-entry row table.

- console: private modes take effect
  No CSI ? n h or l sequence ever acted.  The '?' arm entered the
  parameter state without counting parameter 0, so _Vt_ReadParam read it
  as missing; digits accumulated in eight bits, so 1049 arrived as 25;
  and both private-mode handlers masked the parameter to eight bits
  before comparing.  Parameter 0 now exists from the '?', parameters
  accumulate in sixteen bits and saturate at $FFFF (ECMA-48 parameters
  are decimal numbers of any length; xterm's ?1049 is past 255), and the
  handlers compare the whole value.  ?7 (DECAWM), ?25 (DECTCEM) and ?1049
  (the alternate screen) now reach their handlers.

- console: a suspended console draws nothing
  A console runs suspended (render state 3) while it is written and not
  on screen, or while a task owns the screen.  Con_Clear and the region
  paths of Con_ScrollRegionUp and Con_ScrollRegionDown drew anyway, so a
  background console entering the alternate screen cleared the one on
  screen, and a scroll inside its region moved that console's pixels.
  They now skip their drawing in state 3, as Con_RenderRow does; the
  cells still move, and the switch or release that shows the console
  again repaints it.
  
  Test conquiet: the console enters and leaves the alternate screen, then
  writes a red background, the alternate screen and a region scroll to
  /dev/ttyv1; the SHR must still show the first console cell for cell,
  with under 10% red.

- console: DECTCEM hides the cursor
  CSI ?25l stored 0 in VT_CURSOR_VISIBLE and nothing read it, so a program
  could not hide the cursor.  Con_ShowCursor now draws nothing while it is
  clear, and ?25l takes down a cursor already drawn.
  
  Test conquiet: after ?25l, no AttrBuf cell on screen carries the inverse
  bit the cursor sets.

- a2fcon: find the A2FPGA card and choose its text mode
  A new module, a2fcon, for the console on an A2FPGA card in slot 3.  It
  reads the card's read-only signature (A2FG at $C0B0-$C0B3, two passes,
  writing nothing), opens the register window with interrupts off, reads
  the identity block and the mode table through the offsets the card
  gives, and takes the 8-pixel-wide mode with the most columns whose field
  fills 1280x720 at a whole-number scale: 80x45 on the card's current
  gateware, not 120x67 or 240x135, which scale unevenly.  It logs
  "a2fcon: 80x45 in slot 3", and says nothing without the card.
  
  Second Sight shares slot 3, and sscon's probe writes to $C0B0, which
  would turn the card's picture off once its window is open; so rc.local
  loads a2fcon after sscon, and a2fcon leaves the slot alone when sscon
  has a console.  The card's registers are in include/a2fpga.s, after the
  card's driver guide (a2fpga-ccc, GS_EXTENSIONS.md).
  
  Test a2fcon (card in slot 3; the ccc-ample MAME, whose a2fpga device has
  the signature): the klog carries the line.

- console: a card can be the primary display
  A module can register as the consoles' PRIMARY display (SYS_KCALL
  service KSVC_CONPRIMARY, far slot 92, Con_SetPrimary): every console
  draws through it in place of the SHR, the one on screen at a time, and
  two more table entries give it the cursor and the font.  It is refused
  while a module already displays a console, and for a size the core
  cannot draw (80 columns, 25 to 45 rows).
  
  On registration the visible row count becomes the display's; each
  console with a bank takes the new size inside a write bracket (far slot
  93, Con_ApplyGeometry: the rows newly on screen cleared, the scroll
  region the whole screen); each console line is given the size as
  TIOCSWINSZ gives it, sending SIGWINCH to its foreground group when it
  changed (vendor/4.3BSD-Reno/kern/tty.c, ttioctl; the compare and store
  are KTTY slot 70, Tty_WinSzChg, and the signal _Tty_SetWinSzSig); and
  the console on screen is drawn.
  
  A console not on screen is suspended on the primary display as on the
  SHR, so only the one shown draws.  The cursor is the display's: shown,
  moved and hidden through its Cursor entry, after a switch too.  A font
  load or revert hands it the glyphs.  The alternate screen restores the
  bytes it saved rather than a screen at the current size, so a display
  that grew in between never copies back bytes that were not saved.
  _kCardC0B0 holds the card's display value for the routines that show the
  IIgs's own video.  The core bank has 28 bytes left.

- a2fcon: draw every console on the card
  After finding the card, a2fcon loads xterm's 256 colors reduced to
  RGB444 (the sixteen system colors, the 6x6x6 cube on xterm's levels,
  the 24 grays), selects the chosen mode, clears its page through the
  streaming port and registers as the primary display, keeping the
  register window open for the uptime.  Its hooks write the card by
  single-cell writes, four bytes a cell with interrupts off for each run:
  the glyph (a control code blank, the line-drawing set at $E0-$FE),
  the foreground (the bright half for bold), the background, and the
  card's flags for bold, underline, inverse and blink.  A full-screen
  scroll moves the card's SCROLL_ORIGIN a row; a scroll region is drawn
  again from the console's ring, as the card's cells cannot be moved.
  
  Test a2fcon: the shell loads the module under a trap for SIGWINCH and
  sees it; stty size prints 45 80; a red clear to a console not on screen
  stays off the card; and the card's picture (-snapview native) shows a
  glyph in the prompt's cell, where passthrough video shows border.

- a2fcon: FGX's console font on the card
  The module hands the card FGX's console font through the card's
  register-file font port (index $1000 + glyph*8 + row, feature bit 11):
  the 95 ASCII glyphs at $20-$7E and the 31 line-drawing glyphs at
  $E0-$FE, where the cell writes put that set, with $7F and $FF blank.
  The port takes a row as the console font keeps it, the leftmost pixel in
  bit 7, so the bytes go across unchanged, one glyph to an interrupt-off
  run.  A font load or revert sends the new one.  The module requires the
  port, which the card's gateware has from a2fpga-ccc 4eb271e.
  
  Test a2fcon: the prompt's four cells on the card match default.fnt's
  glyphs, sampled at each glyph pixel's center; the card's own character
  set fails it.

- console: 256 colors on a display that has them
  While a primary display shows 256 colors (_conColors256), SGR 38;5;n and
  48;5;n keep the index n, and 38;2 and 48;2 take the 6x6x6 cube entry
  nearest r, g, b (16 + 36r + 6g + b, each quantized as r*6/256); the cells
  hold 0-255.  Without one, the fold to sixteen is unchanged.  VT_SGR_FG and
  VT_SGR_BG's $FF stays the default color, and VT_SGR_FLAGS bits 4 and 5
  mark it color 255 instead when a 256-color SGR set it.  Blink on such a
  display is the cell attribute bit 0, not the bright background, and CSI 8 ]
  folds a color past 15 to the sixteen its default pair holds.
  
  The r, g, b of 38;2 and 48;2 are read to eight bits, as they were before
  CSI parameters grew to sixteen.
  
  Test a2fcon: 38;5;196 text and a 48;5;21 background leave pure
  (255,0,0) and (0,0,255) on the card; folded, 21 is (0,0,238).

- console, a2fcon: American spelling in this branch's comments
  color, gray and center in the comments and labels the A2FPGA console work
  added; existing text is left as it was.

- a2fcon: the card's cursor
  The console's cursor is the card's hardware cursor, a steady block: the
  module writes CURSOR_COL, CURSOR_ROW and CURSOR_CTL in one interrupt-off
  run, and the card applies them at its next vertical blank.  The console
  moves it after each write, hides it for DECTCEM, and places it again
  after a switch.
  
  Test a2fcon: the cell after the prompt is lit, as a block cursor on a
  blank cell is.

- console, cda: HDMI shows the IIgs's own video when it is needed
  While a card is the primary display, a task that claims the SHR
  (SYS_SCREEN_CTL 1 or 2) needs the IIgs's own video on HDMI, and so does
  the Desk Manager's menu, which the ROM draws on the text page.  Far slot
  94, Con_CardVideo, switches the card: $48 to $C0B0 for the IIgs's video,
  or the console mode's value (_kCardC0B0) back.  The claim and the arm
  call it; every caller of the console's SCB restore (a released claim, a
  task's exit, the menu closed) is the console taking the screen back, and
  that slot now also puts the card's console back.  cda.mod's SaveAll and
  RestAll patches write the card's register themselves, with one long
  store each, so the menu shows on a wedged machine too.  The core bank
  has 10 bytes left.
  
  Tests a2fconclaim and a2fconcda: while fractal holds the screen, and
  with the menu open, the card's picture is the IIgs's, its left strip
  border.  a2fconhand: after fractal is killed the console is back on the
  card, in the bold font loaded meanwhile.  a2fcon_check.py finds the
  prompt's row rather than assuming the bottom one.

- console: the primary display takes the deferred scroll
  A console write counts its full-screen scrolls and draws them once, a
  few ticks later (Con_WriteArm, _Con_FlushPending).  The primary display
  was left out, so every character a long write printed went to the card
  at once, cell by cell.  Con_WriteArm now arms a console the primary
  display draws, as it does one the SHR draws; a module's console of its
  own (sscon) stays immediate.  _Con_FlushPending moves such a display's
  rows by its ScrollUp, once for each row owed, where it moves the SHR's
  with an MVN, then draws the rows from the cells as before.
  
  Measured in MAME with the A2FPGA card: `cat' of a 21 KB file takes
  4.6 s on the card, from 6.2 s (4.8 s on the SHR console); `ls -lR
  /usr/man' takes 8.1 s (12.0 s on the SHR).
  
  a2fcon_check.py's (g) reads the row above the prompt glyph by glyph: a
  deferred scroll that left the card's origin behind fails it.

- a2fcon(4), console docs: the card as the primary display
  a2fcon(4) describes the module: what it shows on the card, the slot it
  needs, the colors and window size it sets, and its limits in BUGS (slot
  3 and sscon, the font port the card must have, 80 columns, the alternate
  screen across a resize).  modload.conf(5) lists cda and a2fcon among the
  modules /etc/rc.local loads.
  
  docs/drivers/console.md gains the primary display: its table, how a
  console is resized and told, the deferred scroll it shares with the
  SHR, and the IIgs video it hands back for a screen claim and the Desk
  Manager's menu.  docs/modules.md and the roadmap carry a2fcon.

- console: a primary display draws the console on screen from the start
  Con_SetPrimary set _conPrimary but not _conBackendOn, which only
  Con_LoadVCState sets, when a console's state is loaded.  The console on
  screen was already loaded, so its registration repaint and everything
  it printed afterwards went to the SHR until a write to another console
  loaded it again.  Loaded from /etc/rc.local at boot, before any getty
  had written to ttyv1-3, the card showed a blank page; with those lines
  off in /etc/ttys it stayed blank.  Con_SetPrimary now turns the back
  end on for the console loaded at the time.
  
  Test a2fconboot loads a2fcon at boot with ttyv1-3 off and reads the
  console's last lines from the card.

- cda: closing the menu leaves a program that holds the SHR on HDMI
  RestAll's patch put the card back on the console whenever a card is the
  primary display.  While a task holds the SHR (SYS_SCREEN_CTL), the
  kernel drops the console's repaint (_Con_DrainRestore), so after the
  Desk Manager's menu closed, HDMI showed the stale console and the
  program was out of sight until it exited.  The patch now reads
  _screenOwner and leaves the card on the IIgs's video while it is set.
  
  Test a2fconcdaclaim opens and quits the menu (Esc selects Quit, Return
  opens it; Toolbox Reference Vol. 3, p. 189) while fractal holds the
  screen; a2fconvideo_check.py also fails a picture that still shows the
  menu's panel.

- a2fpga.s: name the sequences a2fcon runs, drop the unused aperture constant
- kernel: the far bank links only the fcc helpers it calls
  The far bank PUT the whole of fcc's pure runtime, from _fcc_mul16 on:
  3,531 bytes, of which its C reaches 7 routines -- the floating-point,
  long-division and shift helpers were never called, in a bank with 29
  bytes free.  gen_fcc_rt.py --used-by keeps the routines the named files
  call in code (not comments), then every routine those call, branch to or
  jump into, and nothing else; the far bank's copy, fcc_rt_far.s, is
  generated from every file its link PUTs, so a new call in kernel C brings
  its helper with it on the next build, and a helper reached in a way no
  file names would fail the link as an undefined symbol.  The tty bank and
  bsdnet still PUT the whole region, fcc_rt.s.
  
  The far bank has 3,388 bytes free, from 29.

- vivc: the tilde count follows /etc/passwd
  The check wanted 15 tilde rows below the file vi shows, which assumed a
  9-line /etc/passwd; the fgxz account made it 10, and vivc has failed
  since with vi drawing correctly.  The count is now the text rows less
  the shipped file's lines, read from disk_src/etc/passwd as the needles
  are.

- console: a tab-stop map for 160 columns
  VT_TAB_STOPS held 10 bytes, one bit a column for 80 columns; a stop set
  past column 79 -- which the 160-column display reaches -- would have
  been written into VT_WRITE_PTR, VT_TOP_ROW and on.  The map is 20 bytes
  now.  The console scalars after it move up ten bytes ($54-$63), the
  per-console block a VC switch copies grows to them (VCS_VT_LEN $64, 120
  of the block's 128 bytes), and the four console-wide bytes that sat at
  $5A-$5D move into the free $64-$67, the pad above VT_RENDER_STATE kept.
  Every kernel reference is symbolic.  Con_VtReset sets the default stop
  every eighth column across all 20 bytes (a stop beyond the display's
  last column is never reached) and TBC 3 clears all 20.
  
  Test tabstops checks the default stops, HTS, TBC 0 and TBC 3 at 80
  columns, and that VT_BUF_ROWS is intact after them.  curtrack_check.py
  and sscon_check.py read VT offsets by number and follow the move.

- console: the number of columns is a run-time value
  A primary display may register 160 columns as well as 80.  The cell
  arrays stay 8,000 bytes, so at 160 a console's ring is 50 rows rather
  than 100.  _Con_SetCols sets the stride (_Con_RowBytes and the two
  below it), _Con_Wide and _Con_BufRows; _Con_RingOffset and
  _Con_SetVisRows double their row-times-80 when the rows are wide.
  
  When a registration widens the rows, Con_ApplyGeometry lays each
  console out again (_Con_Restride).  The screen it had becomes rows 0
  to n-1 of the new ring, in columns 0-79, copied through a 3,600-byte
  relay at $F080 of the console bank one array at a time.  Every other
  cell is blank in the current attributes, and the scrollback is dropped.
  
  The alternate screen records the stride its snapshot was taken at, in
  the word that held the unread write pointer.  A program that leaves
  the alternate screen after the rows widened gets a blank screen: the
  saved rows are in the old width and cannot come back.
  
  run.py splits the CharBuf dump by a manifest's console_cols.

- console: a CSI parameter above 255 is the number written
  The parser keeps each parameter in 16 bits, and seven handlers masked
  it to 8, so a number past 255 acted as that number modulo 256: CSI 300 G
  went to column 44, CSI 259 g cleared every tab stop as TBC 3, CSI 300 m
  set a blue background as SGR 44, 38;5;300 chose entry 44, a component of
  300 in 38;2 was 44, and CSI 256 S and CSI 256 T scrolled nothing.
  
  CHA and TBC now read the whole value: CHA's clamp to the last column
  applies, and TBC acts only on 0 and 3 as written.  SU and SD scroll at
  most the screen's rows, which clears any region (_Vt_ClampRows).  An SGR
  number and a 38;2 component past 255 read as 255 (_Vt_ReadParam255): no
  SGR has that number, and 255 is a component's limit.  A 38;5 index past
  255 names no palette entry and is consumed without effect.
  
  Not checked against the ECMA-48 or VT100 text; neither is in the tree.

- a2fcon: 160x45 in 8x16 cells
  a2fcon takes a mode 160 columns wide as well as 80, so on a card with
  the 160x45 mode (8x16 cells at 1x) every console is 160x45, and a card
  without it keeps 80x45.  A mode qualifies with 8x8 cells, or with 8x16
  cells and the 16-row font port (feature bit 12).
  
  A mode numbered 8 or above is extended: its number goes to $010A, then
  $C0B0 takes format 111 ($8F).  The hooks take the ring's stride and rows
  from the mode: 100 rows of 80, or 50 of 160.  The Font hook writes the
  console's 8-row font to the 16-row port at $2000 + glyph*16, each row
  twice.  A run of cells lets interrupts in at every column that is a
  multiple of 16 and sends the index, column and row again, so a 160-cell
  row holds them off for at most 16 cells.  The registration table gains
  the cell height at +23.
  
  The card tests run at 160 columns and save the card's picture at
  1280x720.  a2fconwide checks columns 80-159, and a2fcon80 the fallback
  on a device without the mode.

- fonts: FGXF carries 8x16 fonts; Spleen is the card's
  An FGXF font's glyph block follows its cell height: 95 glyphs of 8 rows,
  as before, or 126 of 16 -- ASCII and then the DEC line-drawing set's 31
  -- for a display with 8x16 cells.  The kernel takes a 16-row font when
  the primary display's cells are 16 rows high (its table's +23) into a
  heap block of its own and hands it to that display alone; the SHR's
  8-row font is unchanged.  Elsewhere the load is refused
  (FGXF_ERR_WRONG_MODE), and font(1) now says the font's cell size does
  not fit the display.
  
  The Font hook learns which font it is given: Y bit 15 marks a 16-row
  block, and Y bit 14 the console's default.  a2fcon shows the default
  in 8x16 cells as its own font, an embedded Spleen, and any other 8-row
  font with each row doubled.
  
  /lib/fonts/spleen.fnt and a2fcon's copy are built by tools/gen_fnt.py
  --from-bdf from Spleen 8x16 2.3.0 (fcambus/spleen 64aa9c9,
  BSD-2-Clause, vendor/spleen) and, for the eleven line-drawing glyphs
  Spleen lacks, Terminus Font 4.49.1 (ter-u16n, SIL OFL 1.1,
  vendor/terminus).  The font is distributed under the OFL with both
  notices, in /lib/fonts/spleen.license.
  
  font(1)'s page no longer says font names are case-insensitive; they are
  used as given.

- a2fconwide: ttyv2 gets its console after the card registers
  The wide test stages a ttys with no getty on ttyv2, so that console has
  no bank when a2fcon registers and is first written after it: its state
  is seeded from the console on screen, and V2END lands at column 149 of
  its 160-column ring.  With a getty there, every console already had a
  bank at registration and the first-use path never ran.

- gen_fcc_rt: a helper that runs into the next one keeps it
  --used-by kept the routines a bank names and those they call, branch to
  or jump into, but not the routine after one that runs off its end into
  it: _fcc_fsub falls into _fcc_fadd and _fcc_utof into _fcc_ultof with
  no reference naming the second.  A bank that kept the first alone would
  have linked, and run into whatever routine came next.  A routine whose
  last instruction is not RTS, RTL, RTI, JMP, JML, BRA or BRL now keeps
  the one after it.  The far bank keeps the same seven helpers, and its
  image is unchanged.

- console: ?1049l outside the alternate screen does nothing
  A console that left an alternate screen it never entered -- `tput
  rmcup' by hand, or a program killed between the two -- restored an
  empty save: the foreground and background both 0, so the text that
  followed was invisible, and, since the save also records the row
  stride, a stride of 0 that matched nothing, so every row of the ring
  and the scrollback was blanked as well.
  
  The save's stride word now marks the alternate screen: set by
  ?1049h, cleared on the way out, and zero for a console that is not in
  it, where ?1049l returns at once.  A console seeded on first use from
  the one on screen starts outside it, whatever that console is in.

- a2fconwide: a console in the alternate screen across the registration
  ttyv1 enters the alternate screen before a2fcon loads and leaves it
  after.  The screen it saved is in rows of 80, so it comes back blank
  rather than laid across rows of 160: no `login' is left in its ring.
  Restoring the save regardless turns the check red.

- a2fcon(4): the scrollback at 160 columns is 5 rows
  The page said 50; that is the ring, and 45 of its rows are the screen.

- console: the alternate screen keeps the rows that were on screen
  The alternate screen saved ring rows 0 to the screen's height less one
  and restored them under the saved VT_TOP_ROW.  Once a console has
  scrolled, its rows on screen sit anywhere in the ring -- at 160 columns,
  45 of a 50-row ring, nearly always across its end -- so they were not
  the rows saved.  A clear in the session (CSI 2 J fills the whole ring)
  or its scrolling then erased them: on the SHR console the screen came
  back blank after the session, on the A2FPGA card with rows missing.
  
  The entry now saves the rows on screen, from VT_TOP_ROW and across the
  ring's end, and the exit blanks the ring, so nothing the session wrote
  is left in it, and copies them back where they were.  The scrollback
  is blank after the alternate screen.  The eight MVNs are one, in
  _Con_AltCopy, and the hand-kept bank-patch table loses seven sites.

- fractal: -t, the explorer in the terminal's cells
  fractal -t runs the explorer on any terminal, at its size: on the
  A2FPGA card 160x44 samples above a status line.  A cell is one sample,
  its background one of xterm's 256 colors: the palette's ramp at eight
  bits a channel mapped to the nearest cube or gray entry (rainbow is a
  hue sweep through the cube's saturated edge), the escape count onto it
  as the graphics mode maps it, the interior black.  The imaginary step
  is twice the real one, a cell being twice as tall as it is wide.
  
  The keys are the graphics explorer's, read from the terminal in CBREAK
  and polled with select(): arrows move the cursor, which is the
  crosshair, HJKL by eight; Enter zooms 2x around it until the real step
  is 1; j, f, p, h and q as before.  The help box is drawn with the
  line-drawing set.  It runs in the alternate screen, restores the
  terminal on quit and on a signal, and prints the view it left.
  fractal -t --once draws the home view and exits.  The graphics
  explorer is unchanged.

- sdiff: ported from SunOS 4.1.3
  sdiff(1), System V's side-by-side listing of two files as SunOS 4.1.3
  ships it (vendor/SunOS-4.1.3/usr.bin/sdiff.c, its AT&T notice kept), with
  -w, -l, -s and the interactive merge -o.  It runs FGX's diff -b and ed.
  
  Verbatim but for two deltas, both for a terminal only: with no -w the
  line is the terminal's width (TIOCGWINSZ, up to 200) rather than 130,
  so on the A2FPGA card each side has 77 columns; and the gutter's mark
  is colored, < red, > green, | yellow.  Output to a file or a pipe is
  upstream's byte for byte: the sdiff test holds each of its outputs
  against the upstream source compiled for the host.

- fgxdash: the system in panels
  fgxdash [refresh-interval] shows the system in panels framed with the
  line-drawing set, in 256 colors, and redraws what has changed every
  interval -- systat(1)'s command line and 5-second default, q, ^L, and
  + and - for the interval.  At 160 columns and 40 rows, two columns:
  SYSTEM, CPU (user, system and idle as bars, and a graph of the time
  busy), MEMORY and FILESYSTEMS, then PROCESSES (systat's pigs display:
  every process, busiest first, its share as a bar) and USERS.  A
  smaller terminal gets one column of the first four.
  
  The numbers are the ones top(1) and fgxfetch(1) read: procs(2), the
  kern, vm and hw sysctls, getmntinfo(3) and /etc/utmp.  The screen is
  a buffer of cells; each refresh draws the panels into it and sends
  only the rows that changed.  It runs in the alternate screen and gives
  the terminal back on q, an interrupt or a hangup.

- fractal -t, fgxdash: an interrupt gives the terminal back
  fractalint and fgxdashint start each program on the terminal, send it
  SIGINT, what ^C sends, and then type a command: its line is echoed and
  the console is out of the alternate screen.  A handler that exits
  without restoring the terminal turns them red.

- wait3ops: the rusage carries the reaped child's times
  Since a reaped child's processor time goes to its parent (a56a21e7),
  wait3(2) fills ru_utime and ru_stime and zeroes the other members, as
  2.11BSD's wait4 copies out p_ru (usr/sys/sys/kern_exit.c).  The fixture
  still required every byte of the rusage to be zero, and loading
  /bin/true is charged as system time, so it exited 32 instead of 42.
  
  It now requires the two times to be well-formed timevals and the rest of
  the struct to be zero.  The $5A poison still tells "left alone" from
  "filled": a wait3 given no rusage leaves it, and exits 32.
  
  sys/resource.h's comments said getrusage and wait3 zero-fill; they say
  what is kept.

- altkeep: the saved rows keep their attributes and colors
  Every fifth L line of the fixture is bold red on blue, and the check
  reads the AttrBuf, FgBuf and BgBuf as well as the CharBuf, so each of
  the four arrays the alternate screen saves is compared.  At 160 columns
  the check requires the saved screen to run past the ring's end, the
  case that copies each array in two pieces.  A check of a nested session
  (A and B lines) is ready for the test that runs one.

- console: ?1049h in the alternate screen keeps the main screen's save
  A second ?1049h before the ?1049l saved the alternate screen over the
  main one, so the exit brought back the session's rows.  A program killed
  without its ?1049l leaves the console in the alternate screen, and the
  next one to enter it lost the main screen that way.
  
  In the alternate screen already, Con_EnterAltScreen now only clears it
  and homes the cursor, as xterm's ?1049h does there, and the save the
  first entry made is kept; one ?1049l returns to the main screen.
  
  altnest80 runs two entries and one exit on the SHR console.

- fractal -t: a key that does nothing leaves the picture alone
  The explorer left its key loop for any key it did not handle there, and
  the loop above recomputed the whole picture: Enter at the finest step,
  an unbound key, j outside the Mandelbrot set, and the wait's own
  100-second timeout, which also closed the help box by itself.  p, h and
  ? pressed during a render stopped it and were then dropped.
  
  A key now acts only if it changes something.  The others are ignored,
  in the render too, which goes on past them.  The wait for a key has no
  timeout.  p and h during a render take effect, and the render starts
  again; with the picture complete they repaint it.
  
  The palette after the rainbow's neighbors is /etc/fractal.pal's only
  when that file loaded (g_haveupal), as in the graphics explorer, and
  the terminal is put back in the ASCII set on the way out.
  
  fractalhelp holds the help box past 100 s; fractaltext checks that
  Return halves the step.

- fractal -t: the status line stops short of the last column
  The key summary went on the status line from 120 columns, where the
  line ran to about 140 characters: on a terminal 120 to 139 columns wide
  it wrapped on the last row and scrolled the picture, again on every
  cursor move.  Below about 56 columns the rest of the line did too.
  
  The summary is now there at any width, and the line is cut one short of
  the terminal's last column.
  
  fractalstat80 checks the status line on the last row of the SHR
  console, inside 80 columns, with nothing scrolled.

- fgxdash: the CPU panel counts from its first interval
  The first sample took the processor's ticks since boot as an interval's
  share, so the first frame showed the whole uptime's percentages, and
  d * 1000 overflowed 32 bits once a state passed 2,147,483 ticks (about
  ten hours at 60 Hz): a garbage column then stayed on the graph for up to
  76 samples.  The first sample is now only the baseline, as top(1)'s is
  (top.c).
  
  A key sampled at once, before a tick had passed, and recorded a column
  of 100% busy; it also restarted the interval.  The sample is now taken
  when the interval is up, against a deadline keys do not move except +
  and -, which move it by the second they change.
  
  A mount's per mille, used * 1000 / blocks, overflowed above 2,147,483
  blocks, 2 GB of 1 KB blocks; above 1000 blocks it is used / (blocks /
  1000), as the memory panel's is.
  
  fgxdash and fgxdash80 run fgxfetch first and require the physical
  memory the panel shows to be the one fgxfetch printed on the screen the
  alternate screen saved.

- sdiff(1): line numbers are 16 bits; the design's deltas are two
  sdiff's line numbers are ints, as in SunOS, and an int is 16 bits under
  FGX, so files of more than 32,767 lines are compared wrongly; the page's
  BUGS says so.  The design listed a third delta, running diff and ed from
  FGX's paths, that the port never needed: upstream runs diff from the
  path and /bin/ed.

- fgxdash: the interval runs from the end of the display
  The deadline for the next sample was taken in whole seconds from the
  sample before the display.  On the card a display takes more than a
  second, so the wait that was left was often nothing, and the dashboard
  sampled and redrew without pause: at a 2-second interval it showed the
  processor 0.0% idle, all of it its own.
  
  4.3BSD-Reno's systat sets alarm(naptime) at the end of display()
  (usr.bin/systat/main.c), so the interval runs from the end of the
  display, and keys do not touch the alarm; a new interval displays at
  once (cmds.c).  fgxdash now does the same, timed with gettimeofday
  rather than in seconds: + and - sample and redraw at once, other keys
  leave the deadline where it was.
  
  A sample with no tick since the last keeps the last ratios and adds no
  column to the graph, as top's does (top.c).
  
  fgxdash_check requires the CPU panel to show some idle time.  At a
  2-second interval the card's dashboard now reads 45.8% idle, the SHR's
  71.8%.

- console: a pending scroll stamped this tick is not yet due
  _Con_StampScroll stores _kSystemTicks with bit 0 set, so that zero can
  mean "not timed".  On an even tick that puts the stamp a tick ahead, and
  a syscall return in the same tick found an age of -1, which as an
  unsigned word passed the CON_SCROLL_TICKS test: the scroll was drawn at
  once instead of 100 ms on.  A program writing a line at a time between
  system calls moved the SHR's pixels for nearly every line.  The age is
  now taken as signed, and a negative one is not due.
  
  ls -l /bin four times on the SHR console, MAME at 7 MHz: 24.8 s to
  16.6 s, the screen moved 56 times instead of 195.

- chardev: the dispatch keeps its arithmetic in registers
  _Chardev_Dispatch stored the record offset, the ops vector's lo16, its
  bank and the minor in four statics and read each back, and changed the
  accumulator's width twice to store one bank byte.  It now keeps the
  record offset on the stack, reads the bank and the minor in one word,
  and stores the bank into both cells under one SEP.  The contract is
  unchanged: Y the minor, X the flag, A the argument byte, the JSL through
  the device's live bank.  It is 39 bytes shorter, and every chardev
  operation runs it.

- console: a console line's run goes to Con_Write without the dispatch
  The tty bank hands a run of t_outq to _FarSh_CdWrite, which sent it a
  byte at a time through _Chardev_Write: the chardev dispatch, then
  _Ttyv_Write, which looks the line up with _Vc_FromCdIdx and does a far
  call to Con_Write.  The indices _Vc_FromCdIdx answers for are the four
  console lines, registered at boot with _ConChardev_Ops and
  _TtyvChardev_Ops, whose d_putc is _Ttyv_Write.  So the question is now
  asked once per run, and a console line's bytes go to Con_Write directly.
  Every other device keeps the dispatch.
  
  cat of a 21 KB file five times, MAME at 7 MHz: 26.2 s to 20.5 s on the
  A2FPGA card, 23.5 s to 18.0 s on the SHR console.

- console: a cleared row's colors are filled once
  _Con_ClearRingRow filled all four arrays of a row with the defaults, and
  every caller then ran _Vt_FillAttrRow_At, which fills ATTRBUF, FGBUF and
  BGBUF again with the current attribute and colors.  It now fills CHARBUF
  alone, so a new line costs four row moves instead of seven.
  
  cat of a 21 KB file five times, MAME at 7 MHz: 20.5 s to 19.0 s on the
  A2FPGA card, 18.0 s to 17.2 s on the SHR console.

- a2fcon: a cell's four bytes come from tables
  _A2_Cells built each cell's bytes with range tests and a chain of BIT and
  TSB for the flags, about forty instructions a cell.  _A2_Tables now
  builds four 256-byte tables at load -- the glyph for a character, the
  same in the line-drawing set, the bright half of a foreground, and the
  card's flags for an attribute -- and the loop reads them with long loads
  whose bank bytes mod_init sets, as sscon reads its line-drawing table.
  A cell is about twenty instructions besides its four stores.  The chunk
  that runs with interrupts off is counted down rather than computed from
  the column each cell.
  
  MAME at 7 MHz on the A2FPGA card: sdiff of a man page against itself
  29.6 s to 23.8 s, fractal -t --once twice 19.5 s to 17.7 s.

- a2fcon: a row's blank end is the card's fill
  Where the card has the cell fill (a2fpga-ccc, feature bit 13), a row is
  written up to the start of its trailing run of identical cells -- the
  blank end of a line, or all of a cleared row but one cell -- and the
  card repeats that cell to the row's end.  _A2_RunLen finds the run,
  comparing two cells at a time.  A page clear is one cell at (0,0) and a
  fill, where it was every cell through the streaming port.  _A2_Wait
  holds a cell write or an origin change until status bit 0 shows the
  fill done, so nothing overtakes it.  A card without the fill keeps
  writing every cell.
  
  MAME at 7 MHz on the A2FPGA card: cat of a 21 KB file five times 18.4 s
  to 17.5 s, ls -l /bin four times 14.8 s to 13.8 s, ten repaints 10.5 s
  to 9.4 s, sdiff of a man page against itself 23.8 s to 21.0 s.

- a2fcon: a scroll region turns the card's row map
  Where the card has the row map (a2fpga-ccc, feature bit 14), a partial
  scroll region no longer draws every row of the region again: _A2_MapRot
  turns the region's map entries one place, the memory row that leaves at
  one end becoming the row revealed at the other, which the console then
  draws.  _a2Map keeps the map as written, identity from load, and the
  card's fill finishes before an entry changes.  A card without the map
  still draws the rows.
  
  a2fconregion prints into a scroll region at 160x45 and reverse-indexes
  at its top, then compares every plain cell of the card's picture with
  the CharBuf; with the entries left unwritten it finds 1,566 cells wrong.
  
  MAME at 7 MHz on the A2FPGA card: cat of a 21 KB file in a scroll
  region of rows 2-44, 55.7 s to 24.5 s.  What is left is the console
  moving the region's cells in its own ring.

- console: a scroll region turns a row map instead of copying its cells
  Each console bank keeps CON_ROWMAP, 100 bytes in the pad after the CharBuf:
  the storage row of each ring row.  Every reader and writer of a ring row's
  cells goes through it (_Con_RingOffset, the SHR renderer's inline row paths,
  a2fcon's _A2_MulCols, sscon's _Ss_RowOffsets), so a region scroll now turns
  the region's entries one place instead of moving four arrays' worth of
  cells per row.  A full fill of the ring (_Con_FillCharBuf) and a restride
  put the map back to identity; the alternate screen saves and restores the
  screen row by row through the map, so a turned screen comes back as shown.
  
  conpaint_check.py and a2fconregion_check.py read ring rows from a memory
  dump, and apply the map when the test dumps it (scrollrgn, a2fconregion).
  
  Measured in MAME at 7 MHz, cat of a file inside a scroll region on the
  A2FPGA card: 24.5 s -> 7.3 s.  cat x5 with no region: card 17.5 -> 18.1 s,
  SHR 17.2 -> 17.8 s, the cost of the lookup.

- a2fpga: the card firmware's source, and how to flash it
  a2fpga/ is the complete source of the A2N20v2 firmware FGX's console needs:
  a snapshot of a2fpga_core (base 5a35b0e) with Siris's GS extensions to
  its a2n20v2-GS board and FGX's extensions on top (160x45 text in 8x16 cells, the font port, the cell
  fill, the row map).  Built from this tree with the build time pinned to
  datetime.svh's, it reproduces the firmware's configuration bits exactly.
  
  a2fpga/README.md says how to flash it with openFPGALoader: find the card,
  back up its whole 8 MiB flash first, check the download's SHA-256, flash,
  power-cycle; and how to restore the backup.  It carries the disclaimer: the
  firmware comes without warranty, is not an A2FPGA release, and is flashed at
  the user's own risk.
  
  a2fpga/CREDITS.md says which files are a2fpga_core's (Ed Anuff and the
  A2FPGA contributors, who created the a2n20v2-GS board), Siris's (the GS
  graphics and audio extensions) and FGX's.  The files keep their own
  licenses (MIT, with GPL parts); docs/PROVENANCE.md records the snapshot.  The firmware file itself is a release asset, added
  by hand since CI cannot run the Gowin toolchain (docs/RELEASING.md).  The
  top-level README points at the directory.

- console: insert and delete lines (VT102 IL and DL)
  The console handles CSI n L and CSI n M: n blank lines inserted at the
  cursor's row, or n lines deleted from it, the rows from the cursor to the
  scroll region's bottom moving down or up, the cursor left in column 0; with
  the cursor outside the region they do nothing.  Each is the region from the
  cursor's row to its bottom scrolled n times, so on the A2FPGA card the rows
  move with the card's row map rather than being drawn again.
  
  The baked termcap gains al (ESC [1L) and dl (ESC [1M), the strings of the
  vt102 entry in 2.11BSD's share/termcap/termcap.src.  elvis opens a line
  with al when it has one; without it, redraw.c redraws every line below the
  cursor on each Return.  Measured in MAME on the card at 160x45, a Return in
  vi's insert mode took about 11,000 writes to the card's data port and now
  takes about 160.  The capability list in libtermlib_helpers.s, which had
  fallen behind the tables, now points at them.
  
  conildl prints ten numbered lines, inserts two at row 3 and deletes one at
  row 8, and checks the rows and the pixels.

- fgxdash: send only the cells that changed
  Each refresh now compares the panels with a copy of the cells last sent
  and sends, of each changed row, the span from its first changed cell to its
  last, moving the cursor over any run of four or more unchanged cells and
  erasing a blank end of the row.  It used to send every changed row whole,
  each color change with a sprintf per number.  The first paint starts from a
  screen erased to the dashboard's background, so it sends no blank cell.  The
  bars' colors are worked out in 16-bit arithmetic, and the buffers are cleared
  with memset.
  
  On the A2FPGA card at 160x45, `fgxdash 2' under MAME: the first paint took
  about 190 frames and 45,000 writes to the card's data port, and takes 110
  frames and 17,500; a refresh took about 100 frames and 20,000 writes, and
  now sends 100 to 600.

- reboot: HDMI goes back to the IIgs's own video
  PWRUP does not reset the slots, so an A2FPGA card that was the console kept
  its mode and held the last picture on HDMI through the next boot, until
  a2fcon loaded again. _Dev_Reset returns the card to the IIgs's video, as
  2.11BSD's _doboot resets every device (usr/sys/conf/boot/rlboot.s).

- reboot: the A2FPGA card is the console again on the next boot
  _Dev_Reset put the card back on the IIgs's own video but left its register
  window open. The card answers its signature only while the window is locked,
  so a2fcon loaded in the next boot and found no card. Lock it as well.

- fgxdash: the copy of the screen is as big as the screen
  The copy of the cells last sent was static and sized for 160x50, which left
  the program 7,574 bytes of heap, under the 8 KB every program is to have.
  It is allocated for the terminal's own size: at 160x45 about 9,900 bytes are
  left, at 80x25 about 25,000.

- a2fpga: increment 1 of the graphics firmware
  The card reads SDRAM 8 words at a time, for the console and for the HDMI
  mirror, which no longer drops pixels while the power-on console scrolls.  The
  progressive SHR modes and the attribute plane are gone, to make room for
  graphics.  The tree builds the firmware a2n20v2-fgx-20261211 bit for bit.
  
  The flashing guide names the slot and DIP switch settings a IIgs needs, how
  to see that the card answers, and the known problems.

- fgxmon: 80 columns on a IIgs set to 40
  FGXmon draws 80 columns, the even ones in aux memory.  With the IIgs's display
  set to 40 columns the Desk Manager's menu is in 40-column text, which shows
  main memory alone, so FGXmon showed every other letter at double width.  It
  now turns 80-column text on while it is open and puts back what it found.
  The vectors panel still shows $C01F as the menu had it.

- console: DL leaves the saved cursor where it was
  Con_ScrollRegionUp moves the DECSC row with the lines, for sh's completion
  menu, and delete line scrolls a region: ESC 7, CSI M above it, ESC 8 came back
  a row too high. A VT102's saved position does not move.

- a2fpga: unplug the cable before the power cycle
  The Tang Nano can stay powered from USB, and the card loads new firmware from
  flash only when it powers on.

- a2fpga: the card firmware with faster line fetch timing
  A write to the reserved progressive-mode registers no longer takes the
  IIgs's picture off HDMI, and leaving SHR no longer shows one wrong frame.
  The renderer registers its scan line, which raises the logic clock's limit
  from 58.9 to 68.2 MHz (it runs at 54), the memory clock's from 115.2 to 124.0
  (108) and the pixel clock's from 79.9 to 86.8 (74.25).  Checked on a real
  IIgs; the tree builds the same configuration bits as a2n20v2-fgx-20261211e.
  
  The building notes say how to compare a rebuild with the release file.

- a2fpga: card memory reads captured at the pins
  The delay from the memory's data pins to the first register is now the same
  in every build of the card firmware, instead of 0.5 to 3.8 ns by bit and by
  build.  Reads take no longer.  Checked on a real IIgs; the tree builds the
  same configuration bits as a2n20v2-fgx-20261211f.
  
  The flashing guide reloads the card over USB, so the cable can stay in.

- rc: the A2FPGA card's console comes up before the disk check
  /etc/rc loads a2fcon right after the shared libraries, so the rest of the
  boot is on the card at 160x45.  sscon, which now loads second, leaves slot 3
  alone when the card there is the console: its probe writes the slot, which
  would turn that card's picture off.

- a2fpga: the IIgs's own screen on HDMI, in its own shape
  The card draws the IIgs's text and Super Hi-Res from its own copy of their
  memory: text at 840x576 or 800x576 with every upright the same weight, SHR at
  800x600, or sharper and narrower with DIP switch 1 on.  Lo-res and hi-res
  show the border color.  The other text modes, the text overlay and their
  upload paths are gone: 12,703 logic to 9,381.  The tree builds the same
  configuration bits as a2n20v2-fgx-20261212b, checked on a real IIgs.
  
  The flashing guide shows what DIP switch 4 off looks like.

- cardtiles, cardshow, cardcrypt: the A2FPGA card's new hardware
  cardtiles(1) runs a bitmap, two scrolling tile layers and up to 256 sprites
  at 640x360.  cardshow(1) lays the console's text and a pointer over a
  640x360 picture and over a 1280x720 desktop whose windows the card's blitter
  draws and moves.  cardcrypt(1) hashes and encrypts through the card's
  mailbox to its microcontroller, runs the published vectors, and sets the
  card beside the same SHA-256 in C.
  
  They share src/userland/card/card.c: the register sequences, and the screen
  taken from the console with SYS_SCREEN_CTL.  The console's palette, page 0
  and $010A are left as it needs them, so a program that is killed gives the
  console back whole (cardkill).

- fgxdash, fgxfetch: in /usr/fgx/bin, with FGX's other own tools
- cardcrypt, cardshow, cardtiles: one at a time, and nothing half done left behind
  The far end keeps the AES key between requests, so a second cardcrypt in the
  middle of an encryption replaced it, and the file could not be decrypted
  though its HMAC was good.  A run now has the far end alone, by a lock file
  in uucp's manner, and the programs that take the picture another.
  
  An input that comes in pieces, a terminal's or a pipe's, is gathered into
  whole requests: AES-CTR passes over the rest of a block that is cut short.
  
  An encrypted or decrypted file that was not finished is removed.  The
  passphrase is asked for with getpass(3), so ^C cannot leave the terminal
  silent.  Output can go to a file or a pipe.

- cardshow: pictures in colors of their own, and two more desktops
  Seven scenes, all 1280x720.  Four are pictures of up to 240 colors each, chosen
  from the card's 4096, with as many as 144 on one line: a sunset, the Carina
  Nebula, Grand Prismatic Spring, and wzo.  Two are desktops as a window system
  might draw them, one with fgxdash in a terminal and one with a paint program,
  with a window the blitter carries about.  The desktop drawn by the blitter stays.
  
  The pictures are files in /usr/fgx/lib/cardshow, 1.1 MB together, made by
  tools/mkcardpics.py and copied by the build.  They are in 4x4 blocks of one or
  two colors, as Microsoft's Video 1 has them, which is a fifth of the dots or
  less to read and little work to unpack.  While one picture is shown the next is
  drawn on the page that is not, and the rest are read into memory.  In MAME at
  7 MHz a picture takes 6 to 9 seconds from the disk and 5 from memory, where
  plain dots took 16.
  
  card_palette() loads a palette, and card_close() puts the console's back.

- cardshow: a smooth pointer, and windows that keep moving
  The pointer moves by the clock, at most 14 dots a tick, and several times in
  each piece of a picture that is read or drawn: in MAME at 7 MHz 98% of its moves
  are within 3 ticks of the last while pictures load.  An arrow key sends it 24
  dots on and has it for five seconds, where one press kept the desktops' windows
  still for the rest of the run.

- /dev/mouse: the ADB mouse, as 4.4BSD's events
  A new module, mouse.mod, which /etc/rc loads.  A read of /dev/mouse
  returns Firm_events, <machine/vuid_event.h>: movement in each direction,
  and each button as it goes down and comes up, with the time.  select(2),
  FIONBIO, VUIDGFORMAT and VUIDSFORMAT work; one program has it at a time.
  mouse(4) describes it.
  
  It is a port of 4.4BSD-Lite2's sys/sparc/dev/ms.c and event.c: ms_rint's
  delivery, "We add, rather than replace, deltas, so that if the event queue
  fills, we accumulate data for when it opens up again", ev_read and
  ev_select.  Three things differ.  The input half reads the ADB registers,
  $C027 and $C024, once a tick from a firmware heartbeat task of its own, in
  the order the Firmware Reference gives.  The queue is 64 events and not
  256.  And a read returns whole events only, where ev_read's howmany()
  rounds up and loses the rest of the last one.
  
  An interrupt may not wake a process here, so the wakeup is done at the
  deferred-work drain, where netintr runs: the hook there now has two seats.
  The kernel's own bank grows by nothing.
  
  An event names a button by number and movement by axis, so a mouse with
  three buttons can use the same device.
  
  mame_test's adb_keys can move the mouse and hold its button; mouseprobe is
  the test.

- cardshow: the mouse has the pointer
  The pointer follows the mouse, /dev/mouse, and with the button down on its
  title bar the window that moves goes with it.  As with the arrow keys the
  pointer is the mouse's for five seconds, and then goes about by itself
  again.

- kernel: a trap report that tells one cause from another
  A BRK or COP in the kernel said where it was and stopped.  On a machine
  with no debugger on it that is all there is, and one address does not say
  whether the memory there had gone bad, the processor was in the wrong
  mode, or a return went astray.  The report now has the registers with P
  and the data bank, the clock and the video beam's line, the 24 bytes of
  memory about the instruction, 72 bytes of stack and the module banks.
  
  2.11BSD's trap() prints ka6, aps, pc and ps, "used to find the hardware
  PS/PC" (usr/sys/pdp/trap.c), and the rest is read from the crash dump.
  FGX has no dump, so the stack is in the report.
  
  trapreport puts two zeros over a system call and reads the report.

- modimage: module files of several images, and banks past the sixth
  /lib/modules/bsdnet and /lib/modules/prodos are several images end to end, and
  the checker read the first of each: bsdnet was reported as listed in
  modload.conf and not loaded.  It reads them all now, under the file's name, and
  takes a bank patched to another image of the same file as relocation.  The test
  dumps the module banks from $07 to $0D as well, where the network's images are.

- /dev/random and /dev/urandom: random.mod
  NetBSD 4's kernel generator, sys/lib/libkern/arc4random.c, in 65816 assembly:
  arc4_init, arc4_randrekey with the first 1,024 bytes thrown away, arc4_randbyte,
  and upstream's limits on a key's life, 64K bytes or five minutes.  Upstream
  keys it from rnd(4).  Here the key is stirred with readings of the Ensoniq's
  analog input, which nothing is connected to, with the video counter and the
  clock.  A IIgs gives about 2.6 bits a reading; an emulator's input never
  changes, and there the video counter and the clock are all there is.
  
  Both names are the one device, and neither blocks: a read is always whole.  A
  write is stirred into the key.  random(4) says what this is and is not good for.
  
  A read of 4,096 bytes takes 71 ticks.

- fcc: a pointer stored in a member array's element keeps its bank
  `s.v[i].p = x;' and `sp->v[i].p = x;', v an array of structures that is itself a
  member and p a char, int or void pointer, stored the pointer's offset and not its
  bank.  What was read back named that offset in whatever bank was there before,
  bank 0 in a static.  `w[i].p = x' with w an array of its own was right, and so was
  reading any of them.
  
  K&R A.7.17: "In the simple assignment with =, the value of the expression replaces
  that of the object referred to by the lvalue", and the object here is a pointer,
  all of it.
  
  The two statement arms for these shapes build a node that stores one word or one
  byte, and they let the three pointer types in.  Those go to the expression layer
  now, as a long, a structure or any other pointer already did.  Their own tests for
  a pointer's `++' and `op=' have nothing left to do and are gone.
  
  No other fixture's output moves.  Of the programs in the tree it changes one, ksh,
  whose `set -o' fills its table of names this way.
  
  Fixture M46/ptr_member_elem; its exit was 0 under the old compiler and is 42.

- ioctl: a device's errno over 25 is an error
  _Io_CdThenTty compares what a device answers with ENOTTY, 25, to see whether the
  terminal code should have the command instead.  The compare sets the carry for any
  number from 25 up, and the carry is how the caller tells success from failure, so
  such an errno came back from ioctl(2) as 0.  No device gave one until now.

- modload: room for 40 loaded images
  The kernel keeps the range of each image in memory, to refuse one that would land
  on another, and had room for 24.  A module of several images takes several, and
  with serial, bpf, sscon and cda all loaded one more was refused: "cannot place".
  
  Every image starts at a page, so a range is kept as its first and last page, a
  byte each, where it was two addresses: 40 entries take the 120 bytes that 24 did.
  fgxmon's device page reads the table and follows it.  The core bank has 14 bytes
  more.

- /dev/crypto: encryption, hashes and keys by the A2FPGA card
  cardmcu.mod puts programs' requests to the card's microcontroller, as many
  programs as there are, taking turns by the request: AES-CTR and Kerberos's AES-CTS
  with an HMAC or without, ssh's ChaCha20-Poly1305, SHA-1, SHA-256 and SHA-512, X25519,
  Ed25519 and PBKDF2.  crypto(4).
  
  The interface is that of NetBSD 4's sys/opencrypto/cryptodev.c and cryptodev.h
  (cryptof_ioctl, cryptodev_op, cryptodev_key), without its sessions: each call
  brings its keys, so there is nothing to clean up after a program, and a request
  whose answer is lost or damaged is sent again as it was.  A message is cut into
  pieces of 1,664 bytes.  Until the first has been written back an error leaves the
  caller's memory alone, and after it everything is cleared.
  
  cardmcu.c is compiled on a Mac or PC too, and tested there against the
  microcontroller's own code with answers lost, cut, changed and late:
  src/modules/cardmcu/test.  cardmcu.s has the registers, and the check over each
  byte, in loops of 36 and 45 cycles.
  
  While an answer is out the driver lets others run, through SYS_LDYIELD: slot 8 of
  the jump table, which had no service, is now the program loader's yield point.  The
  driver's calls go no deeper into a kernel stack than execve(2) does.
  
  In MAME: a 64-byte packet in 5 ms and one of 1 KB in 30; 35,000 bytes encrypted and
  decrypted in 3.4 seconds.

- /dev/crypto: an answer of the wrong length is no answer
  The driver copied as much as the card's microcontroller sent: a hash, a MAC or a
  key longer than asked for would have run past the program's buffer, or past the
  kernel's own in PBKDF2.  No firmware does that.  Now the length has to be the one
  that the request calls for, or the call fails with ENXIO and nothing is written.
  An AES key of more than 32 bytes is refused before it is sent.
  
  crypto(4) says that iv is of no use after EIO.

- libc: access(2) and setlogin(2) find a name in any bank
  Both passed the kernel the offset of the name and not its bank, and the kernel
  looked for it in the bank that happened to be current.  A name on the stack, or in
  another bank than the caller's data, was not found, or another one was.  They go
  through __syscall_db now, as open(2) and the rest do, and so does the access(2)
  that elvis has of its own.
  
  tcsh asks access(2) before it completes a command: Tab after `/bin/unam' did
  nothing, most of the time, where `ls /bin/unam' was completed.
  
  Fixture M46/access_anybank; its exit was 22 with the old library and is 42.

- fcc: an indented #, null pointers in a T*[] initializer, and two assignments
  - A directive may have blanks before its #.  K&R A.12: "Lines beginning with #,
    perhaps preceded by white space, communicate with this preprocessor."  Such a
    line was passed on to the parser.
  - A null pointer among the items of a T *tab[] initializer, cast or not, is two
    zero words.  K&R A.7.17: "a constant expression with value 0" compares and
    converts to the null pointer.  The rest of a table with fewer items than its
    size is filled four bytes to an item; it was two, and whatever followed was
    read as pointers.
  - `s.p[i].m = x' with p a pointer member, and `(s.a[i]) = x', are assignments.
    They were refused, or the next statement was misread.
  - A macro takes 31 parameters and a body of 4096 bytes: K&R says nothing of a
    limit, and ANSI C's minimum is 31.
  
  Fixtures M46/dbshapes and M46/fnptrwiden, both run on the machine.

- libc: strtoul(3), <stdint.h>, and constants programs expect
  strtoul converts an unsigned long, with ERANGE and ULONG_MAX for one too big.
  <stdint.h> names the types of 8 to 64 bits.  EXIT_SUCCESS and EXIT_FAILURE,
  SIG_ERR and BADSIG, AF_MAX, PF_UNSPEC, IPPORT_RESERVED and IPPORT_USERRESERVED
  are defined where 2.11BSD and ANSI C have them.

- crypt(3): a stored hash is a salt
  crypt(password, pw->pw_passwd) is how every program checks a password, and 2.11BSD's
  su.c:96 among them.  FGX's hash has a tag before its salt, and crypt took the tag
  for the salt, so no password was right.  crypt finds the salt itself now, and
  su(1) has upstream's line again; login(1) and passwd(1) lose their own decoders.

- kernel: non-blocking pipes, and fcntl(2) on a pipe or a socket
  fcntl(fd, F_GETFL) on a pipe or a socket answered -1, the answer of a failure, as
  nothing had set the file's flags.  A socket has FREAD|FWRITE from the start, as in
  2.11BSD's uipc_syscalls.c:63; so has each end of a pipe, where sys_pipe.c:80 gives
  each end its one.
  
  - A pipe takes FIONBIO and O_NONBLOCK (ino_ioctl, sys_inode.c), and a read of
    an empty one or a write to a full one is then EWOULDBLOCK (readp and writep,
    sys_pipe.c).
  - A regular file takes the flag too and ignores it, as Reno's vn_ioctl does.  Any
    other ioctl on one is ENOTTY.
  - /dev/null answers ENODEV to an ioctl: its d_ioctl is nodev in 2.11BSD's conf.c.
  - lseek, ftruncate, fsync and fchdir look for a file's operations and not for its
    provisional type.  fsync(2) on a pipe that nothing had been done to followed a
    pointer that was not a vnode's.
  
  pipegrow covers all but the last.

- /usr/bin is a directory of programs
  init, login, su, cron and the shells have it in their paths.  The files staged
  there are executable, and stale ones are removed, as in /bin.

- ssh(1), sshd(8) and ssh-keygen(1)
  Dropbear 2026.95, with its crypto done by the A2FPGA card through crypto(4).
  OpenSSH 10.3 logs in to FGX and FGX logs in to it: by key or password, with a
  terminal or a command, its exit status and its standard error; 60,000 bytes went
  each way unharmed.  In MAME a login by key that runs one command takes 2.9
  seconds.
  
  - inetd(8) starts sshd for each connection, as it does telnetd, and the first one
    makes the host's key.  It is on as shipped.  A login shell has to be in
    /etc/shells, which is new.
  - One method of each kind: curve25519-sha256, ssh-ed25519 and
    chacha20-poly1305@openssh.com.  The card is required: the three curve
    operations of a login would take this processor minutes, and OpenSSH waits two.
  - src/userland/fcrypt is crypto(4)'s requests as functions.
  - Not here: scp, X11 and agent forwarding, compression.
  
  The port is in docs/PROVENANCE.md.  The test is sshloop, ssh from FGX to itself.

- fcc: p[i] = s copies the structure
  An assignment of a whole structure to a subscripted pointer, `p[i] = s', stored two
  bytes of the address of s, at i times two bytes from p, and said nothing.  It
  copies now, whatever s is.  K&R A.7.17: "both operands are structures or unions
  of the same type", and "the value of the expression replaces that of the object".
  `tab[i] = s', tab an array, was right; its s may be any structure now, where p[n]
  and a call were refused.
  
  zsh alone had one such line: changing HISTSIZE wrote over memory.
  
  Also `&tab[i]->m', tab an array of pointers, is accepted: K&R A.7.3, postfix
  expressions group left to right.
  
  Fixtures M46/struct_copy_effects and M46/addr_ptrarr_member.

- ssh, sshd: limits of a 16-bit int and of eight pipes
  - No more than 32767 bytes go to one writev(2).  Several busy forwarded
    connections could pass that, and the session ended with "Invalid argument".
  - A command that cannot have all its pipes, or its process, gives back those it
    had.
  - A buffer is 32767 bytes at most, so that a position and a length add up in an
    unsigned int.  A window of -W is 20000 at most.
  - fcrypt refuses to sign or check a message longer than crypto(4) takes.

- workspace(1): a window system on the A2FPGA card
  `workspace' at the console turns the card's 1280x720 screen into windows: a menu at
  the top left, a dock down the right, and terminals.  Windows overlap, move with
  what is in them, and come forward; each program has its own menu.  Log Out gives
  the console back.
  
  A server has the card, the mouse and the keyboard.  Programs reach it through a
  socket, /tmp/.ws, and src/userland/ws/wslib.c is their side of it.  Letters are
  kept on the card and copied by its blitter.  400 lines of 50 letters go through a
  terminal window in 4.5 seconds on MAME's 7 MHz IIgs, where telnet's pty takes 3.9.
  
  The test is `workspace'.

- workspace(1): a file viewer, and windows put away as tiles
  `viewer', the dock's files, lists a directory in columns, four at a time: a click on
  a directory lists it in the next one.  Two clicks run a program, or open any
  other file in vi.
  
  The button at the left of a title makes the window a tile at the foot of the
  screen.  A click on the tile brings it back.

- workspace(1): windows change size, and text goes from one to another
  A bar at the foot of a terminal or of the file viewer pulls it larger or smaller, by
  its outline.  A terminal takes any size to 150 columns by 43 lines, and tells
  its shell (SIGWINCH).
  
  Text chosen with the mouse in a terminal, by dragging or with two clicks for a word
  and three for a line, is pasted by Edit, Paste in that window or another.

- bsdnet: a panic prints the top of its stack
  Six lines of words, with the return addresses of the callers in them, go before the
  message.  "mfree" alone did not say who had freed a buffer twice.

- term(1): the last 100 lines gone off the top, with a scroller
  The scroller is at the left, as NeXT's is: a knob as long as the part that is seen,
  and two arrows below it.  What the shell writes brings the last line back.
  
  Paste is asked for at once; it waited for the next thing to be drawn.

- kernel: write(2) describes itself in the writer's own u-area
  read(2) loads _u, the pointer to the caller's u-area, as it begins.  write(2) and
  writev(2) did not, and used what had been left there.  Two things leave another
  process's:
  
  - Waiting for a child leaves the child's u-area, just freed.  The shell that says
    "Terminated" next wrote the address and length of its buffer into memory that could
    be somebody else's by then.  Seen as a descriptor table with two bad entries,
    "HEAP: free of a non-heap pointer", after a process was killed.
  - Listing the processes, as ps(1) and top(1) do, leaves that of the last one listed.
    The next write changed where that process's unfinished read would put its data.
  
  _Sys_UioOne and _Sys_UioVec, which every read and write goes through, load _u
  themselves.  2.11BSD has no such pointer to go stale: its u is the process's own,
  mapped at one address.
  
  pipegrow's fifth part is the second case.  It failed, every time.

- windowserver: a window opens in a third of the time, and drags at the screen's rate
  In ticks, 60 to the second, on MAME's 7 MHz IIgs:
  
  - A window opens, and is asked to draw itself, in 5; it was 18.  The menu is not
    made again when it would be the same one, and a new menu is drawn once.
  - With a terminal behind it, 32; it was 40.  A terminal's blanks are one fill.
  - Twenty steps of a drag and a window opened, 21; it was 31.
  
  wsfake has `time', which measures this.

- wsfake: each hand waits until it has been heard
  The server could take the next wsfake's requests first, and the workspace test then
  typed to the wrong window, about one time in five.

- reimage(8): put a new image on the disk the system runs from
  The card no longer has to come out of the machine.  tools/reimage.py serves a
  root image, less the free blocks that hold nothing (17.6 MB of a 32 MB one),
  and `reimage host port' on FGX checks it, restarts, and has /etc/rc write it.
  
  The writing is done from /etc/rc because the mounted root's raw device may be
  written only while the security level is 0 (2.11BSD usr/sys/sys/sys_inode.c
  openi(), Reno spec_open()), the network is up by then, and no daemon is.  From
  the first block on the program opens no file and the file system is not synced;
  it ends in reboot(2) with RB_NOSYNC.  A lost connection is made again and the
  writing goes on from where it was.
  
  The free list is chained through some of the free blocks, so a block is left
  out only when it is both free and zero.

- reimage -u: bring the disk up to a newer image file by file
  A new version of the system is usually a few files: 19 KB between the last two
  images, where 7.8 MB of blocks differ because a file that grows moves every
  file after it.  `reimage -u host port' sends /etc/manifest, the names and
  checksums the image was made with, and tools/reimage.py answers with the files
  that are not the same in its own.  They arrive beside the old ones and are
  renamed when the last is there, so a transfer that stops has changed nothing.
  
  A file under /etc, /root, /home, /var or /usr/adm that was edited on the
  machine is kept and the new one left as name.new.  The machine restarts when
  the kernel, a module or a library changed.  A changed boot program or a new
  device node still needs the whole image, and -u says so.
  
  make_ufsboot.sh writes the manifest last.  5 files and a removal take 9 seconds
  in MAME at 7 MHz, against about a quarter of an hour for the whole disk.

- fcc: a struct assignment inside an expression copies from *p
  `(s = *p, n)', and any other use of a structure assignment as an expression,
  read the first word of *p and copied from the address it made.  As a statement
  it was right, and so were p[i] or a variable on the right.  A structure value is
  carried as its address, so `*p' is p: K&R A.7.4.3, "If the type of the expression
  is ``pointer to T,'' the type of the result is T", and A.7.17, the operands may
  be structures of the same type.  Function arguments did so already; assignments
  and returns share their helper now.  `*p++' of a structure is right in both.
  
  Fixture M46/struct_assign_expr.

- kernel: eight ptys, and getpriority(2) and setpriority(2)
  PTY_NPAIR is 8 and NTTY 13; the character device table is 40 and the new pairs
  are devices 32 to 39.  A pair costs 39 bytes of the core bank, which come from
  the reader of /etc/hwaddr.conf: it runs at boot alone, and shares readlink's
  buffer.
  
  setpriority did nothing.  The scheduler always had eight levels and every process
  was at the first.  init puts itself at the middle one, a new process starts at its
  maker's (2.11BSD usr/sys/sys/kern_fork.c), and the calls are 2.11BSD's
  (usr/sys/sys/kern_resource.c) over the sysctl name kern.nice, so they cost the
  core bank nothing.  Five nice values are one level; a user may name only the
  calling process.  top shows the value.

- workspace: windows move at the mouse's rate however many are open
  With seven windows, two of them top, a drag makes 33 steps a second; it made 8.
  With four, the longest wait between two steps is 6 ticks of 60; it was 117.
  
  - A window dragged across the menu or the dock is copied in pieces; it was drawn
    again at every step.
  - So is one that reaches the last 96 rows, where the page behind has the letters:
    what it uncovers is drawn by lists that no step changes.
  - The programs are heard when the mouse rests, or once a second.
  - The server runs at nice -10.

- kernel: a stack's hold is 3 ticks, and /dev/null selects as readable
  Programs whose stacks overlap in bank 0 wait for each other's bytes, and one that
  was ready kept its own for 12 ticks.  ssh, the terminal's window and the window
  server paid that at each piece of a listing.  It is now under the quantum.
  
  select(2) said /dev/null was writable only; a read gives end of file at once.
  2.11BSD's is seltrue (usr/sys/pdp/conf.c).

- ssh: the client ends when its last output is written
  Dropbear ends in its loop handler, which runs before the channels do their
  output.  When the server had closed and a slow terminal took the last of the
  output after that, ssh went back to its select and waited for a server with
  nothing more to say: `ssh host ls' to a terminal hung.

- term(1): UTF-8, true colors, an editor's own screen, and three times the speed
  It calls itself xterm-256color and does what that entry says: repeat, back tab,
  no-wrap, underline (a color here), 24-bit colors to the nearest of 256, bracketed
  paste, the arrows' application mode, and the shell's screen back after an
  editor.  vim's questions about the terminal are swallowed.  The font has 32 more
  characters, accented letters mostly; line drawing in UTF-8 is drawn, and others
  show as the nearest.  Colored letters were black: the mask's ink was not the key
  the server gives the card.
  
  A listing is taken a line at a time, by block moves, and the server sends a line
  of letters to the card from one loop.  28 KB on a 14 MHz IIgs: the terminal's part
  282 ticks to 29, the window server's 431 to 153.

- mame-hd.sh: -a2fpga puts the A2FPGA card in slot 3
  The card gets a MAME window of its own, as -secondsight does, and FGX's
  console moves to it.  It needs a MAME with the current model of the card,
  named by $MAME; the model in a release has the slot device but not the
  firmware FGX looks for, and mirrors the IIgs screen instead.
  
  Checked by running the launcher's own arguments without a window: the
  console comes up on the card at 160x45 with the current model.

- ssh, sshd: fewer system calls for each packet
  On an accelerated IIgs the cost of a system call is mostly the code it
  runs through for the first time since the last one: the accelerator's
  cache is 32 KB of one-byte lines, a round trip of one keystroke touches
  98 KB, and what is not in the cache comes in at about 1 MHz.  So the
  calls that bring nothing are taken out:
  
  - The session loop reads the clock once a turn.  Dropbear read it six
    times for each keystroke.
  - What the socket has is taken in one read(2) of up to 2 KB, and every
    whole packet in it is handled in the same turn.  It was a read for a
    packet's length and one for its body, and a select(2) for each packet.
    Until the login is done it is still one packet a turn, because the
    client's loop handler has to see each state.
  - When more packets are in already, a channel's data waits for them and
    goes out in one write.
  - Padding comes from a pool of 240 random bytes, not from a read of
    /dev/random for each packet.
  
  On the IIgs with a TransWarp GS, over a terminal window: a 60-line ls -l
  on a remote machine goes from 4 to 7 in 12 seconds (3.0 to 1.7 s each),
  two runs of each by turns; a keystroke's round trip from 50 to 51.5 in
  12 seconds.  60,000 bytes compare equal three times in each direction.

- ssh: one packet a turn during a key exchange
  The client's loop handler goes by the last packet having been KEXINIT, and
  by a flag that NEWKEYS clears.  With several packets handled in one turn it
  saw neither, and a client hung when the server changed keys.
  
  60,000 bytes with keys changed every 20 KB compare equal, four times to FGX's
  client, twice into its server and once out of it, and an interactive session
  goes on across the change.

- crypto(4), ssh: all the packets that have come, opened in one request
  CIOCCRYPT has CRYPTO_CHACHA20_PACKETS: what a connection had to give goes to
  the card, and every whole packet it begins with comes back open, with the
  size of the next one.  ssh and sshd read 1,920 bytes at a time and take
  their packets out of that.  Each took two requests, one for its length and
  one for the rest; a request is some 8 ms of an accelerated IIgs's time
  however little is in it.
  
  The card's microcontroller needs version 0.3 of its program.  With an older
  one the first such request is refused, and ssh goes on with two a packet.
  
  The driver looks out for a small request's answer for a moment before it
  gives up the processor: the answer is there in under a millisecond, and a
  switch costs more.
  
  In MAME at 7 MHz, 60 lines of ls -l from a remote machine in a terminal
  window: 1.31 s before, 1.20 after (1.54 without the change before this one);
  5 requests where there were 32.  A keystroke's round trip 122 ms, then 118.
  On the IIgs with its card as it was: 3.6 s, then 2.1 for both changes.

- a2fpga: the card's layers, pointer and mailbox, its microcontroller and its MAME model
  The firmware source here was from before the graphics layers.  It is now what
  the console, the window system and crypto(4) run on: two tile layers, 256
  sprites, a text layer and a pointer over the picture; a 1280x720 indexed mode;
  a blitter for both picture sizes; and the mailbox to the card's
  microcontroller.
  
  mcu/ is the program for that microcontroller, the Tang Nano 20K's BL616, with
  its protocol, its tests, and the same code as a program for a Mac or a PC.
  Monocypher 4.0.3 is in it unchanged.
  
  emulation/mame/ is the card for MAME 0.288 and 0.289, with the scripts that put
  it into a MAME source tree and build that.  mame-hd.sh -a2fpga wants it.
  
  The firmware's benches, the microcontroller's 2.7 million checks and the
  driver's test against it pass from here.

- workspace: Log Out ends when the server has been reaped already
  The main loop reaps every child with waitpid(-1, WNOHANG), the window server
  among them.  When the server had exited before the loop came by there once
  more, the last waitpid(server) failed with ECHILD and was repeated for ever:
  the console came back, the shell did not.  It is repeated after EINTR only.

- The screen goes black when nobody is there: screenblank(1)
  After 600 seconds without a key or the mouse the console's screen goes black,
  and comes back with either.  The key that brings it back does nothing else.
  screenblank -d seconds changes the time and -d 0 turns it off; the number is
  sysctl(3)'s KERN_BLANKTIME.  The name, -d and the ten minutes are SunOS's
  screenblank(1) (usr.bin/screenblank.c of 4.1.3), a process that looks at the
  times of /dev/kbd, /dev/mouse and /dev/console; none of its source is used.
  There output to the console counts as activity; here only a key and the mouse
  do.  2.11BSD and 4.3BSD-Reno have nothing of the kind.
  
  src/kernel/tty/scrblank.s counts the seconds in the tty bank's drain.  The
  console's input interrupt, the mouse driver and the end of a desk accessory's
  menu set them back, through slot 71 of the bank.  The state is made visible by
  the routines that repaint the console after such a menu: black palettes and
  border for the IIgs's own screen, and the A2FPGA card's text layer off.  What
  is written meanwhile goes into the console's text and is drawn when it comes
  back.  The serial line's keys count for nothing, and a program that has
  claimed the screen is left alone.
  
  windowserver blanks the desktop by the same time, with the card's palette, so
  the programs draw on.  It now gives the colors back on SIGTERM and SIGHUP too.
  A program that starts while the screen is black finds the card.

- a2fpga: the microcontroller can put new programs into the card
  The protocol and the order of things, in portable C with its tests; the BL616's
  own part comes next.
  
  A file comes over the mailbox into the BL616's own flash and is checked there.
  UPGO then has it written into the FPGA's flash over JTAG, or over the BL616's own
  program.  What the FPGA had before is read and kept, and goes back if the new
  program does not load, if no request comes in five minutes, or when asked for.
  How far it has got is in a record, so that a power cut is made good at the next
  start.
  
  The JTAG and the flash commands are a2fpga_core's fpga_jtag.c and fpgaupdate.c
  (MIT).  The FPGA is given 8 seconds to load: at the 2.5 MHz that Gowin's tools set
  it takes 2.9.
  
  test_cuts cuts the power at each write and erase, in the middle of it, and again
  while that is made good: 2,717 times, and the FPGA's flash always ends as the old
  program or the new one, whole.
  
  tools/fs2bin.py makes the bytes that go into the flash from Gowin's .fs.

- a2fpga: the BL616's program 0.4 writes the card's programs itself
  update_io.c gives core/update.c the BL616's flash, the FPGA's four JTAG pins and the
  way into its own place: a routine in RAM copies the new program over the old until
  a whole pass finds no difference, and jumps to it.  The pins, the jump and the rule
  that nothing may come out of the flash meanwhile are a2fpga_core's (fpga_jtag.c,
  fwupdate.c; MIT).
  
  make firmware refuses a program in which anything but update_io.c calls the SDK's
  erase and write or sets up a pin, or in which that routine calls anything that is
  in the flash.  It follows every call in the disassembly, and spoils the listing three
  ways first to see that it would notice.
  
  It has not run on a chip.

- a2fpga: the self-update after a review, and the card in MAME does it
  At power-up an FPGA that runs is left alone: its program has a checksum, so it is
  whole, and it may have been written by other means meanwhile.  An update that the
  next start has finished is not on the clock, because the machine has started without
  the card and cannot speak for it.  The record's entry WRITING is read back before
  the FPGA's flash is touched, and an entry that is missing does not hide the ones
  behind it.  A trial ends with UPGOOD, which has bytes of an earlier answer in it, so
  both ways through the FPGA work.  A rehearsal leaves alone what is kept.
  
  On the BL616 the JTAG pins stay driven and idle once they have been used, and the
  sector with the header by which its own program is found is erased first and written
  last.
  
  The model of the FPGA has a checksum over the whole program now, as the real one
  does, and flash calls that fail.
  
  MAME's card has the same code, two arrays for the flash chips, and 30 seconds of
  noise where the registers are while its FPGA would be down.

- cardflash(8): new programs for the A2FPGA card, with the card in the machine
  cardflash file sends a program for the card's FPGA or for its microcontroller,
  compares its SHA-256 with that of what has arrived, and has it installed.  For the
  FPGA's it stops everything first, as reboot(8) does, keeps the console off the card,
  waits until the card is back, says that the new program works, and restarts.
  -t is a rehearsal, -b puts the former program back, and with no argument it says what
  the card runs and how the last update went.
  
  /dev/crypto passes the requests, with CIOCCARD, for the super-user: the test is
  suser()'s (2.11BSD usr/sys/sys/ufs_fio.c).  The order goes out once and is not
  repeated, for the card may be at work on it.  When cardmcu.mod loads it asks whether
  the card is on trial with a new program, and speaks for it.
  
  Needs version 0.4 of the BL616's program.  It runs in MAME and has not been tried
  on the card itself.

- a2fcon: the boot message names the card's address, not a slot
  The A2FPGA card decodes the address lines itself and answers at
  $C0B0-$C0BF whichever slot it is in, so "a2fcon: 160x45 in slot 3" was
  wrong for a card in slot 5.  Nothing the card offers tells software its
  slot.  The messages, a2fcon(4) and the documentation give the address:
  
      a2fcon: 160x45 at $C0B0
      sscon: the A2FPGA card is at $C0B0
  
  Slot 3 must hold no other card that uses those addresses, and a2fcon(4)
  says so in BUGS.

- a2fpga: the SD card slot, as a disk for the IIgs
  The Tang Nano 20K has an SD card slot that only the FPGA reaches.  The
  register file gets nine registers at $0500-$0508 for it, and $C0B2/$C0B3
  carry a sector's 512 bytes, either of them, so that a 16-bit access takes
  two in two bus cycles in a row.
  
  hdl/sd/sd_card.sv does what takes time: a read opens a stream (CMD18)
  that goes on into four buffers, a write goes into a queue of two and out
  in one stream (CMD25), and every sector and command has its checksum both
  ways.  hdl/sd/sd_spi.sv is the wire, at 422 kHz, 13.5 or 27 MHz.  Starting
  the SD card is the program's work, with raw bytes.  Bit 6 of the second
  feature byte says the slot is there.  GS_EXTENSIONS.md has the registers.
  
  The bench has a model of an SD card and runs sequences, random mixes and
  every error: 846 checks.  The build meets timing with the logic at 72 MHz
  of the 54 it needs; 60% of the logic, 24 of 46 block RAMs.
  
  The card model in MAME has the same slot; the environment variable
  A2FPGA_SD names the file that is the SD card.
  
  On an IIgs with a 15.4 MHz TransWarp GS and a 32 GB SDHC card, a 16-bit
  read of the port and the store after it take 4.07 us, unrolled or not,
  which makes 1.04 ms a sector; the CFFA3000's firmware takes 5.25 ms for
  a read(2) of one.

- bake_stage2: the file's blocks, not the inode's
  fgxfs's blocks_of() lists what an inode owns, the indirect block among
  the data, so a /boot of more than four file system blocks was baked with
  its fifth block in the wrong place.  bmap() maps it block by block, and
  gives a hole as 0, which stage 1 fills with zeros.  The self-test's UFS
  case has a five-block file and reads it back; it failed before, since it
  asked for scattered blocks and mkfs lays files out one after the other.

- reimage -d disk: write an image on a disk that is not in use
  The same transfer, block for block and read back, onto another disk than
  the one the system runs from, at once and without a restart:
  
      reimage -d /dev/mmc0a host port

- mmc(4): the SD card in an A2FPGA card, and starting from it
  /dev/mmc0 is the SD card, block major 3: minor 0 all of it, 1 to 4 the
  entries of its PC partition table, /dev/mmc0a to mmc0d.  The driver is in
  the tty bank (src/kernel/tty/mmc.c starts the card, mmc_io.s moves the
  blocks), and bio_strategy hands it a whole 1 KB block, past the SmartPort
  rows and the legacy block cache.  It looks for the card at the first use.
  On an IIgs with a 15.4 MHz TransWarp GS a 16-bit access and its store or
  load take 4.07 us, in a plain loop as in an unrolled one, so a block is
  2.1 ms on the bus; the CFFA3000 takes 10.5.
  
  Stage 2 loads /fgxunix from the card's active partition when there is one
  with that file, and from the SmartPort disk otherwise, or while C is held
  down.  It leaves the choice in _BootUnit, and the root is on the same
  disk: "root on mmc0a".  If the kernel cannot mount that, the root is sd0.
  Stage 2 is now longer than 4 KB, so its staging buffer starts at $3800.
  
  There is no raw device.  fsck(8) checks the mounted root through the
  block one, which the kernel allows until the system is multi-user:
  2.11BSD's rule, usr/sys/sys/sys_inode.c, "if (securelevel > 0 && (error =
  ufs_mountedon(dev)))"; the SmartPort disks keep their raw devices and
  4.3BSD-Reno's refusal.  fsck and mount -u take the root's device from the
  kernel instead of fstab(5), mount as 4.4BSD-Lite2's does.
  
  The commands and their order are the SD specification's as I know them,
  not checked against its text; they start a 32 GB SDHC card.
  
  kern_time.c's two log lines lose a newline that kc_log already adds.

- grep: read a line as a block, and find the first character with strchr
  grep(1) read each line with getchar() and a store per character, and
  re_exec() looked for the pattern's first character one byte at a time
  in C.  execute() now searches what stdin has buffered for the newline
  (and the CR that FGX's grep also ends a line at) with memchr and copies
  the line with bcopy, the shape 4.4BSD's fgets.c has; getchar() still
  makes every refill and reports the end, so an unbuffered stdin reads as
  before.  The line that is longer than LBSIZE-1 is split where it was,
  a last line without a newline is still not searched, and a NUL still
  ends the text that is matched and printed.
  
  re_exec() (vendor/2.11BSD/usr/lib/libc/gen/regex.c) calls advance() at
  each place strchr finds the first character, which are the places
  upstream's loop calls it.  Its loop that zeroes braslist and braelist
  runs only when advance() has stored into them since the last match:
  they are all zero otherwise.  expr(1) shares the engine.
  
  Source read: execute() in vendor/2.11BSD/usr/bin/grep.c, re_exec() in
  vendor/2.11BSD/usr/lib/libc/gen/regex.c.
  
  Measured in MAME at 7 MHz on /usr/man/cat1/tcsh.1 (93,361 bytes, 2,601
  lines), time in grep and libc from PC samples, and frames from the
  command to the prompt:
  
    grep xyzzy     4.47 s -> 1.78 s  (340 -> 137 cycles a byte), 388 -> 220 frames
    grep -c the    4.53 s -> 2.08 s, 399 -> 243 frames
    grep -n e      462 -> 318 frames
    grep -i xyzzy  877 -> 745 frames
  
  Old and new grep give the same output for -n -c -v -vn -i -x -l -w -h
  -s over an empty file, a last line without a newline, NULs, lines of
  1021 to 5000 bytes, CR and CRLF endings and all 256 byte values, for
  ten patterns over the manual page, from a pipe, and for several files.

- wc: count from the stream's buffer a block at a time
  wc(1) called fgetc() for every character, a function call each, and
  added one to a long for every character, word and line.  It now takes
  what the stream has buffered as a block, as the getc() macro of
  vendor/2.11BSD/usr/ucb/wc.c would a byte at a time: getc() makes every
  refill and reports the end, the characters of a block are added to the
  count at once, and its words and lines are counted in ints.  What is
  counted as a word and a line is unchanged.
  
  Measured in MAME at 7 MHz on /usr/man/cat1/tcsh.1 (93,361 bytes): time
  in wc and libc from PC samples 4.54 s -> 1.54 s (348 -> 118 cycles a
  byte), and 396 -> 204 frames from the command to the prompt.
  
  Old and new wc print the same for -lwc, -l, -w, -c and -cl, from a file,
  a pipe and a redirection, over an empty file, a last line without a
  newline, NULs, long lines, CR endings, all 256 byte values, the manual
  page, /bin/tcsh and /etc/passwd.

- sum: sum from the stream's buffer a block at a time
  sum(1) is vendor/2.11BSD/usr/usr.bin/sum.c, whose loop calls the getc()
  macro and adds one to a long for every byte.  The loop now takes what
  the stream has buffered as a block, with getc() at each refill and at
  the end, adds the block's length to the byte count at once, and writes
  `sum >>= 1' as `sum = sum>>1', which fcc shifts in line.  The checksum
  and the block count are computed as before.
  
  Measured in MAME at 7 MHz on /usr/man/cat1/tcsh.1 (93,361 bytes): time
  in sum from PC samples 3.59 s -> 1.42 s (275 -> 109 cycles a byte), and
  335 -> 191 frames from the command to the prompt.
  
  Old and new sum print the same from a file and from a pipe over an
  empty file, a last line without a newline, NULs, long lines, all 256
  byte values, the manual page and /bin/tcsh, and for several files with
  one that does not exist.

- uniq: read with the getc macro through register pointers
  uniq(1) read each character with a call of fgetc() and stored it
  through an index into a pointer argument.  gline() now uses the getc()
  macro, as vendor/2.11BSD/usr/usr.bin/uniq.c does, with the stream and
  the store pointer in registers, and the newline goes out through putc().
  A line is still cut at 511 bytes and ended at a newline or a CR.
  
  Measured in MAME at 7 MHz on /usr/man/cat1/tcsh.1 (93,361 bytes): time
  in uniq and libc from PC samples 7.06 s -> 3.69 s (541 -> 283 cycles a
  byte), and 551 -> 335 frames from the command to the prompt.
  
  Old and new uniq write the same from a file and from a pipe over an
  empty file, a last line without a newline, NULs, long lines, CR
  endings, all 256 byte values, the manual page and /etc/passwd.

- stage2: the SD card cannot hang the start
  Every wait for the card ends after 1.5 seconds at most, a sector that
  cannot be read is tried once more, and when /fgxunix cannot be read
  after all the screen says so and how to start from the other disk.
  
  _BootUnit carries a mark ($A0), because a boot program that does not know
  of it leaves whatever was in memory there, and 1 to 4 would have been
  taken for a partition of the SD card.
  
  BootFail writes its message into the text page.  COUT did not go to the
  next line here, so every message showed its last line over the others.

- mmc, ufs: a large read goes straight to the caller, a run at a time
  ufs_read already sent a whole block of a large request past the buffer
  cache when memory was short.  From the SD card it now does so for every
  request of 4 KB or more, and for as many blocks at once as follow one
  another on the disk: ufs_bmapx says how many (*freshp, unused on a read
  until now), b_bcount carries it, and the driver moves them in one call.
  Blocks that are in the cache still come from there (bufout).
  
  On an IIgs with a 15.4 MHz TransWarp GS, SD card against CFFA3000:
  dd of the 378 KB /bin/tcsh 1.3 s against 4.4, cat of a 286 KB file 1.2 s
  against 3.4, or 1.0 from the cache, cp of 226 KB 3.6 s against 5.8.  The
  driver's first version, a block at a time through the cache, read 1 MB in
  6.8 s.
  
  mmc_io.s, where an error is concerned: after one the card is told to
  finish, since it keeps $C0B2/$C0B3 for the sector until then and would
  take a program's picture for it; the first read after a write waits for
  the writes, so that a write's error is reported as one and a read's is
  tried again; and an error that stays is logged, "mmc0: write error 6".
  
  4.3BSD-Reno's ufs_read always goes through the cache.

- vfs: a vnode with cached blocks is not the first to go
  getnewvnode reclaims the oldest free vnode, and with it every block of
  its file in the buffer cache, one buffer at a time.  A find or a long
  ls -l, whose own vnodes have no blocks, so emptied the cache of the
  programs and files that were in use.  Vnodes with blocks now wait on a
  list of their own, up to 60 of them, and the pool is 200 instead of 160,
  which still fits its bank.  4.3BSD-Reno has one list.
  
  In MAME at 7 MHz: cat of vi and tcsh, find /usr, and the cat again takes
  1202 frames instead of 1574; ls -l /bin three times 408 instead of 444;
  find /usr alone 624 instead of 648.
  
  vfslayout's ceiling took the vnodes for tables in a module's bank; they
  are a heap block of their own.

- libc: fputs reaches its variables directly
  The buffer that an unbuffered stream borrows made the frame larger than
  255 bytes, and fcc computes the address of every variable in such a
  function.  It is in a function of its own now.  od -c, which calls fputs
  for each byte, takes 381 frames instead of 393.

- ufs, cp, mv: a large write goes straight to the SD card
  ufs_write copied each block into the buffer cache and wrote it from
  there before write(2) returned.  For the SD card, whole blocks of a
  request of 4 KB or more now go from the caller's buffer, as many in one
  call as ufs_bmapx allocates one after the other.  A block that the cache
  holds still takes the ordinary path.  If the transfer fails, the block
  that ended the run, which is allocated and not yet filled, is cleared, so
  that the file does not show what its last owner had in it.
  
  The transfer itself is ufs_direct, for both directions, and ufs_whole
  says how far a run may go before the end of a bank.
  
  cp and mv read and wrote 1 KB at a time, upstream's MAXBSIZE, and now
  16 KB.
  
  On an IIgs with a 15.4 MHz TransWarp GS, cp of the 378 KB /bin/tcsh from
  the buffer cache to the SD card 3.1 s instead of 6.1, of a 907 KB file
  from the CFFA3000 to the SD card 14.4 s instead of 21.7, from the SD card
  to itself 7.6 s instead of 18.4, and of tcsh on the CFFA3000 8.7 s
  instead of 10.3.
  
  4.3BSD-Reno's ufs_write (ufs/ufs_vnops.c) always goes through the cache.

- mmc: a sync waits for the SD card and logs its error
  The card takes two sectors before it has written them and tells of an
  error when it is asked the next thing.  After the last write nobody
  asked, so an error in the last blocks of a file was lost.  vflushbuf now
  calls the strategy with no blocks, which the driver takes as the
  question, so a sync, an fsync and the close of the device have the answer
  in the log.
  
  A read that finds an earlier write's error logs that and goes on with the
  read, instead of failing for it.
  
  stage2 gives a card that does not answer two seconds.

- fdisk(8): the partitions of an SD card
  It prints the PC partition table, writes a new one with partitions of the
  sizes given, after asking, and makes a partition the one to start from.
  With it and dd or reimage -d, an SD card to start from is made on FGX
  alone.  mmc(4) says how.
  
  The type of an FGX partition is 9F, which is BSD/OS's.

- libc: a vfork child leaves its parent's callee-saved locals alone
  fcc keeps the loop-hot locals of a function that calls others in
  $78-$97, and whoever uses a word of that band puts it back on return.
  A vfork child runs on its parent's direct page, and the functions it
  goes through to its exec never return once the exec succeeds, so the
  parent came back with whatever they had left there.
  
  xargs kept its buffer pointers in the band: it ran one batch and ended
  with "insufficient space for argument".  popen(3), syslog(3), find -exec,
  cron and sshd call vfork the same way.
  
  vfork() now saves the 32 bytes before the trap and puts them back on the
  way out, with the frame base and the signal table, as setjmp does.
  2.11BSD's vfork.s (lib/libc/pdp/sys) saves __ovno for the parent by the
  same argument; its registers are per process.
  
  texttools2 runs xargs over three batches.

- xargs: a batch is no longer than exec takes
  exec(2) passes 16 arguments, the program's name included, and xargs
  filled a batch by bytes alone: with more than 15 short names on its input
  it ended with "Argument list too long" and ran nothing.  The default and
  the -n count are now held to what fits beside the utility's own
  arguments; with -x a count that cannot fit is an error, as it is for the
  bytes.
  
  The man page gives the defaults FGX has, 15 arguments and 384 bytes.

- reimage: a whole-disk write is refused from another root
  Without -u or -d reimage(8) writes /dev/rsd0, whatever the system runs
  from.  One that had started from the SD card would have replaced the
  other disk, its way back, and restarted unchanged.  It now looks at what
  is mounted on / and refuses, naming -u and -d.
  
  mmcroot asks for one.

- a2fpga: the README quotes the boot message as it is
- cardmcu: the boot log says when the microcontroller is silent
  The module logged "/dev/crypto ready" for any card whose FPGA program has
  the link.  With the program the board's microcontroller comes with nothing
  answers there, and every request fails with ENXIO.  It now looks whether
  the far end is there and says "the microcontroller does not answer" when
  it is not.  The device is made either way: one that comes later is used.

- mousespeed(1): how fast the pointer goes
  workspace and cardshow each moved the pointer two dots for a count of the
  mouse, and four when it was quick, which takes many strokes to cross 1280
  dots with an ADB mouse.  There is now one speed for every program, 1 to 9,
  set with mousespeed(1) and held by the kernel as sysctl(3)'s
  KERN_MOUSESPEED.  mouse.mod applies it to each sample, sixty a second, from
  a table of up to four ceilings and factors for each speed.  1 gives the
  mouse's own counts and 3 is the old rule; the start is 5.
  
  A sample of 20 counts moves the pointer 80 dots at 3, 240 at 5 and 640 at 9;
  one of a single count 2, 2 and 4.
  
  The ceilings and factors are the idea of SunOS 4.1.3's window system
  (sys/sunwindowdev/ws_interrupt.c, ws_scale_event); none of its source is
  used.  4.4BSD's ms.c, which the driver is a port of, passes the mouse's
  counts on as they are.
  
  mouseprobe runs at speed 1 and then at 2.

- mousespeed: faster steps, and what was 9 is the start
  With an ADB mouse on an IIgs the fastest of the nine speeds was the one
  that felt right.  It is 5 now, which the machine starts with, and 6 to 9
  go further: a sample of 20 counts moves the pointer 640 dots at 5 and 1600
  at 9.  3 and 4 are the former 5 and 7; 1 and 2 are as they were.
  
  The driver multiplies by shifts, so that a factor of 80 takes no longer
  than one of 32 took.  windowserver and cardshow add up what has come in a
  long: a dozen quick samples that waited for them passed an int, which would
  have sent the pointer back.

- a2fpga: the microcontroller's program knows where it was started from
  Its new version was written over 0x40000 and nowhere else, which is where
  it is in a BL616 that is fused to Sipeed's firmware.  An unfused one starts
  nothing there, so that the program has to be at 0, and refused to replace
  itself.  It now asks the chip where the flash is mapped from, takes that if
  it is one of the two, and writes there; the sum that cardflash(8) asks for
  comes from the same place.  update_may() still lets nothing else touch
  either.  Version 0.5.
  
  test_update runs through at both addresses.  In an unfused chip it has not
  been tried.

- kernel: a panic takes the screen back
  A panic while the idle screen was blank, or while a program had the screen
  (SYS_SCREEN_CTL), logged its message into the console's text and stopped,
  and nothing was left running that would draw it.  On the A2FPGA card what
  remained was a black picture, with an orange border if the panic was a trap.
  
  _Halt, where every panic ends, now ends the blanking or the claim and has
  the console repaint.  The repaint is what _Exit_Core did for a process that
  died with the screen, and both call it as _Scr_Release.  The message is
  logged first, so that it is there whatever becomes of the drawing.
  
  NetBSD 0.9's hp300 console does the like in itecnputc()
  (sys/arch/hp300/dev/ite.c): once panicstr is set, the first character takes
  the display from graphics mode.
  
  trapreport now traps with the screen blank, and its check looks at the
  picture as well as the text: 0 of 160000 pixels were drawn before, 17362
  are now.  Run once each in MAME on the card, blanked and with fractal
  holding the screen, the whole report is in the card's picture.

- fgxfetch: draw a slanted rainbow logo with solid terminal cells
- fgxfetch, rc.local: the boot ends with the logo
  fgxfetch -l prints the logo alone, without the summary: its letter
  rows and the two lines under it, at the left margin and in solid
  cells (reverse-video spaces), so a terminal without color
  still shows the letters whole.  -c and -n choose color as before.
  
  The shipped /etc/rc.local draws it at its end, the last thing /etc/rc
  runs, so that the module and daemon messages do not scroll it away.  It
  asks stty -f /dev/console for the console's size: 45 rows is the A2FPGA
  card's console (a2fcon(4)), which gets color; the SHR's console, 25
  rows, gets the letters in its own color.  stty is given -f because, as
  in 2.11BSD, it otherwise asks its standard output, here the backquote's
  pipe.  The rows are read with `set x ...', 2.11BSD sh's set taking
  `--' as an unknown option (args.c, options()) and ending the script.
  Test boots stage their own rc.local, so they boot without it: the
  cursor test's pixel arm counts every solid cell on the SHR screen.
  
  Seen in MAME: on the SHR, and in color on the card (the ccc-ample
  MAME's A2FPGA model).

- workspace(1): the FGX tile is fgxfetch's logo
  The dock's first tile and the info panel drew rainbow stripes with
  "fgx" over them.  They now draw fgxfetch(1)'s logo: its seven rows of
  letters, a cell 6 by 12 at mkwsart.py's four-times size, each row in
  the Apple rainbow, on a black rounded tile so the yellow row reads on
  the dock's gray.  The other icons and the letters in src/userland/ws/art
  are unchanged: mkwsart.py, run on the old source, reproduces the old
  file byte for byte (Pillow 13.0.0).

- README: the logo at the top
  .github/fgx-logo.svg is fgxfetch(1)'s logo as GitHub shows it: the
  seven rows of letters in the Apple rainbow on a black rounded tile,
  the same drawing as the workspace's FGX tile, 396 by 216.

- release.sh: the summary check reads the notes to the end
  The check that --summary reached the new CHANGELOG.md section piped
  tools/release_notes.sh into `grep -qF'.  grep -q exits at the first
  match, release_notes.sh then dies of SIGPIPE writing the rest, and
  under `set -euo pipefail' the pipeline's status is 141: the release
  stopped with "the summary did not reach CHANGELOG.md's [2.5.0]
  section" although the summary was there.  grep now reads everything
  and discards it.


### Documentation

- Design and plan for the exec yield (flux-gs/fgx#49)
  The design, with an "As built" section for where the code differs from
  it, what the tests do not cover, and the before/after measurements; and
  the implementation plan.

- Design and plan for an NFS version 3 client
  The design records what was measured before it was drawn: what a current
  Linux server offers (versions 3 and 4 on TCP and no version 2, small read
  sizes honored, an export that is writable with root not squashed), and what
  the kernel has and lacks for a network filesystem (a call block into the
  stack that takes far pointers, a vnode-keyed buffer cache, no free module
  bank, no timed sleep, a 104-byte vnode private area, a string-only mount
  argument).
  
  The client is its own module after isofs, with 4.3BSD-Reno's vnode
  operations over RFC 1813's wire format in a flat buffer.  The plan covers
  the read-only mount; the read module contains no call that changes a file.

- The NFS client
  mount_nfs(8): the synopsis, the port options, that the mount is
  read-only and sends no writing call, how it behaves when a server
  closes a connection, never answers or forgets a handle, and BUGS: no
  timeout, one call at a time, folded inode numbers and what they can
  confuse, names over 63 bytes not listed, no locking, files to 2 GB,
  and a reconnection by a user other than root coming from an ordinary
  port.
  
  The module's row and loading in modules.md, the NFS type and the
  mount types in filesystem.md (umount(2) takes a mount point for a
  mount with no device), the client and its source in networking.md,
  the read-only check and the test server in testing.md, and the
  campaign with its open phases in the ROADMAP.

- Predicting hardware time from a MAME run
  testing.md says what MAME charges the IIgs's 1 MHz side against a real
  machine, the three pieces that estimate a run's time on a machine --
  busrate's profile, the plugin's counts, busmodel.py -- how to make the
  run, and what the estimate leaves out: an accelerator's cache and write
  costs, a device's latency, and a card MAME does not have.

- Storage predictions as a range over three disk cards
  The disk card's firmware sets what a run's disk I/O costs, from 0.5
  I/O-space accesses a byte read (MAME's cffa3000) to 9 (retronet).  Of
  the fourteen storage cards in Ample's MAME 0.289, six boot FGX from a
  raw image; all six ran `cat' and `cp' of a 396 KB file, against the
  same commands on a TransWarp GS with a CFFA3000.
  
  A bus_count run now boots the cffa3000, and the results are re-run on
  it: busrate b -15%, console output -54%, cp -47%, cat +80% (it was
  +600% on retronet).  MAME's cffa3000 runs the real card's firmware, but
  FGX takes standard single-block SmartPort there and the extended
  multi-block path on the real card, so a storage prediction is given as
  the range over cffa3000, microdrive and scsi: cp's 9.6 s falls inside
  5.1-26 s, cat's 1.3 s below 2.3-4.5 s.

- Fgxmon D1-D3 design
  The first round of the monitor desk accessory: memory, vectors, tasks,
  wait and deferred work, log, console and banks panels, with no kernel,
  cda.mod or loadcda change.  Merlin32 links it as one OMF segment, the
  kernel symbol map is generated into it at build time and checked against
  the running kernel's build id, and it draws into its own screen buffer.

- Fgxmon D1-D3 implementation plan
  Ten tasks: the harness learns to press ADB keys, poke memory and read
  the text page; then the accessory and one panel per task, each checked
  by one MAME manifest with a case that must fail.

- The console at 160 columns on the A2FPGA card
- docs, tests: the card shows the IIgs's screen in its own shape
- What happens when the mbuf pool is used up
- The SD card as a disk and as the root
- The first program for the card's microcontroller
  a2fpga/mcu/INSTALL.md takes a card from Sipeed's firmware to FGX's, and
  back, with a2fpga_core's a2n20-mcu-program, which asks the chip whether it
  is fused and puts the program where that kind starts it.  Every command in
  it was run against a simulated boot ROM with a chip of each kind behind it.
  
  The card's README has the microcontroller and the SD card, and RELEASING.md
  the file that goes with a release.

- The A2FPGA card's guides are named where they are
  a2fcon(4), the console guide and the card's register file refer to the
  card's driver guide and firmware in a2fpga/.  docs/ holds the documentation
  of the system as it is: docs/history/ is ignored, so plans and notes written
  there stay local.


### Tests

- tests: self-checking programs and exec race tests
  Programs for testing two program loads in progress at once
  (flux-gs/fgx#49), staged in /testbin:
  
    ldbig, ldsmall  check their own image: functions spread over three
                    code segments and called through relocated pointers,
                    an initialized data array, and the BSS.  121 KB and
                    25 KB.
    execat          execs (or, with -s, spawns) a program at an agreed
                    clock time, and with -t says whether it got to make
                    the call on time.
    ldrace          starts two execat processes three ticks apart and
                    reports their exit statuses.
    ldpoke          overwrites 64 bytes inside a file.
  
  Tests execrace (different files), execsame (the same file twice) and
  execwrite (a writer arrives mid-load).  execrace fails on this kernel
  with "RACE LATE 87": the second process cannot make its exec call until
  the first program's load, 87 ticks, is done.  It passes once exec
  yields during the load.  The other two pass today, because the loads
  they race cannot overlap yet.

- tests: exec under kill, font load, pipe, lookup, task name, file actions
  Six more tests of a program load with other work going on
  (flux-gs/fgx#49), each started by ldrace three ticks into the exec of
  ldbig:
  
    execkill   the loading process is sent SIGKILL; it dies when the exec
               is over (status 137) and the same file execs again at once
    execfont   a console font is loaded, through the loader's own cells
    execpipe   a shell pipeline starts: fork children that exec, with a
               pipe as the second one's standard input
    execdir    ls -l of the file being loaded, which waits on its lock
               holding the directory, then an exec from that directory
    execname   path system calls run during the load, and ps then shows
               the task under its own name
  
  execfdact, with fdact(1), is a spawn whose OPEN file action sleeps on
  the file being loaded -- the test proves that it slept -- while a third
  process closes and reopens its own descriptor 0: the spawn's child must
  still find the terminal on its descriptor 0, and the program being
  loaded, whose stack a misplaced argument frame would land on, must run.
  
  execrace also runs the kernel-stack check (kstkhwm_check.py: 256 bytes
  of every task's kernel stack must be untouched).
  
  execpipe is what found that the loader classified descriptor 0 in place
  of its own: every other test runs with a terminal there.

- tests: the card shows the IIgs's screen, pixel for pixel
  The card draws the IIgs's text and SHR screens at whole-number scales over
  the whole picture, so a2fconvideo_check compares the SHR with its memory
  instead of looking for side borders.

- tests: a blank card fails the Desk Manager's menu check
- tests: what cardkill and cardcrypt look for is not in what they type
- tests: the Desk Manager over a program that has the card

## [2.4.1] - 2026-12-07

This release adds additional software, notably the ksh and zsh shells,
less, ncal, wget, fgxfetch, a web server (httpd) and an NFS version 3
server (nfsd).

### Changed

- release: a changelog section too long for a pull request is given by its subjects
  GitHub refuses a pull request description over 65536 characters.  The
  v2.4.0 section is 108085, so release.sh pushed release/v2.4.0 and then
  failed to open its pull request, which was opened by hand.
  
  When the section is over 50000 characters the description carries each
  entry's subject line and the group headings, and says that the full text
  is CHANGELOG.md on the release branch.  A shorter section is quoted whole,
  as before.

- ci: the merge of a release pull request is not built
  A release ran the 15-minute build three times on one tree: for the merge
  of the branch it released, for the merge of the release pull request,
  which changes CHANGELOG.md and README.md only, and for the tag.
  
  The build job is skipped for a push to main whose head is the merge
  commit of a release/vX.Y.Z branch.  The tag pushed afterwards builds that
  tree and publishes it as the release image; the rolling main-latest
  pre-release gets no image for the merge commit.  A tag, any other push
  to main and a run started by hand build as before.
  
  docs/RELEASING.md names `release.sh --merge feat/x vX.Y.Z` for a release
  that is one unmerged branch: the branch and the release commit land in
  one pull request, and the tag's build is the only one.

- fcc: a long literal after *, / or % makes the operation long
  `year * 365L', with `year' an int, was a 16-bit multiply whose result
  was then widened: 2026 * 365L came out as 19284.  `year * 100000L' and
  `year * 40000' went the same way, as did `/' and `%', which divided by
  the literal's low word.  A long operand fared no better against a long
  literal: `l * 65538L' was a shift by one and `l * 65537L' was `l'.
  
  When the token after the operator is an integer literal,
  build_mul_expr builds the constant form from the literal's low word
  without building the operand.  That arm is now taken only for a
  literal that is an int.
  
  K&R A.2.5.1: "It may also be suffixed by the letter l or L to specify
  that it is long", and an unsuffixed decimal constant "has the first of
  these types in which its value can be represented: int, long int,
  unsigned long int".  A.6.5: "if one operand is long int, the other is
  converted to long int".  A long literal now goes to the general path,
  which builds it whole and types the product from both operands, as it
  already did for `365L * year'.
  
  Two files in the tree compile differently, both in elvis.  unix.c's
  `t.tv_usec = (time % 10) * 100000L' is the timeout of a key read in
  tenths of a second: half a second had been 41,248 microseconds.
  tmp.c's `MAXBLKS * BLKSIZE / 1024L' is the limit printed by "File too
  big".
  
  Fixture M37/mulconstl: an int against a suffixed literal, against an
  unsuffixed one past 65535 and one past 32767, under each of the three
  operators, and a long against a literal whose low word is a power of
  two.

- libc: setlocale(3), for the C locale
  setlocale and <locale.h> are NetBSD 0.9's, Berkeley's 5.2 of 1991:
  the six LC_ categories, and a setlocale that accepts the C locale and
  no other.  2.11BSD has neither.  A program written for a later BSD
  opens with setlocale(LC_ALL, "") or one of its categories, and had
  nothing to link against.
  
  One difference from 5.2: "" names the C locale.  ANSI makes "" the
  implementation's native environment, and FreeBSD 2.2.8's setlocale
  resolves it to "C" when no LC_ or LANG variable is set.  5.2 refuses
  it, and such a program would report the failure on every run.
  
  <locale.h> has no struct lconv and declares no localeconv: libc has
  none.

- libc: strftime is declared with a prototype
  <time.h> declared `size_t strftime();', so a caller's arguments went
  unconverted.  maxsize is a size_t, 32 bits, and a call that passed an
  int for it, as `strftime(buf, 4, "%a", &tm)' does, pushed two bytes
  where strftime reads four and took its format and its struct tm from
  the wrong place.
  
  It is now `size_t strftime(char *, size_t, char *, struct tm *)', and
  an int maxsize is widened at the call.  Nothing in the tree declares
  strftime for itself.

- cal, ncal: FreeBSD's ncal(1) in place of 2.11BSD's cal
  cal(1) and ncal(1) are FreeBSD 2.2.8's ncal, one binary under both
  names, built with the two files of its calendar library.  It replaces
  2.11BSD's usr.bin/cal.c, which printed a usage line when run with no
  argument.
  
  cal with no argument prints the current month, -y the current year
  and -j days of the year.  ncal prints a weekday to a line, so a year
  fits a 25-line screen, and adds -w for week numbers, -e and -o for
  the date of Easter, -J for the Julian calendar, and -s and -p for the
  country whose change to the Gregorian calendar is followed.
  
  A day number is a long here.  It counts days from March 1st of year
  zero, about 740,000 by 2026, which FreeBSD holds in a 32-bit int.
  The functions that take, return or hold one are changed to match:
  calendar.h's six, calendar.c's and easter.c's static ones, and in
  ncal.c nswitch, nswitchb, firstday, sndays, sndaysb, sdate, sdateb
  and the day-number locals of mkmonth and mkmonthb.
  
  One addition: today is shown in standout when a single month is
  printed on a terminal, and -h turns that off.  FreeBSD 9.0's ncal has
  the same option and takes standout from termcap's so and se, as this
  does; its code is written for wide characters and is not used.  A
  whole year is printed without it, as is -J.
  
  The locale is always C, so the country assumed is the United States
  and month and weekday names are English.
  
  The manual page is FreeBSD's, under both names, with -h and those two
  limits added.  The calprobe test checks a month from each layout,
  ISO week numbers and Easter, each of which depends on a day number
  past 700,000.

- libc: re_comp(3) and re_exec(3)
  2.11BSD's lib/libc/gen/regex.c, verbatim: re_comp compiles a regular
  expression and returns 0 or the reason it did not compile, and
  re_exec matches a string against the last one compiled.  <unistd.h>
  declares them, where 2.11BSD declares re_comp.

- man: the pager is $PAGER
  man(1) ran more(1) whatever the environment said.  It now runs
  $PAGER when that is set, as 2.11BSD's man.c takes it (`pager =
  getenv("PAGER")'), and more otherwise.  A value too long for the
  command line it builds, with the page's path after it, is not used.
  
  Upstream adds "-s" when the pager named is more; this does not.

- less(1), version 61 from 2.11BSD's /usr/local
  less pages a file or a pipe forward and backward: f and b by screens,
  j and k by lines, d and u by half screens, g and G to a line or the
  end, p to a percentage, m and ' for marks, /, ? and n to search by
  regular expression, E, N and P across files, v for the editor, ! for
  a shell command and h for help.
  
  It is built from vendor/2.11BSD/usr/local/less with its makefile's
  BSD settings.  The help file is /usr/share/misc/less.help.  Three
  files are FGX copies with one change each:
  
  screen.c takes the screen's size from the terminal line (TIOCGWINSZ)
  and uses termcap's li and co where the line gives none, as 2.11BSD's
  more(1) does.  The console has 25 rows and its vt100 entry says 24,
  which left the prompt a row above the bottom and a stale line under
  it.
  
  command.c takes the cursor keys and Page Up, Page Down, Home and End
  as k, j, b, f, g and G, reading the escape sequence each one sends.
  Version 61 has no command that begins with ESC.  A lone ESC waits
  for the next key and takes it with it.
  
  line.c passes a color or attribute sequence, ESC [ parameters m, to
  the terminal and counts it as no columns, where version 61 shows the
  ESC as ^[.  The staged manual pages carry such sequences for bold
  and underline, so `PAGER=less man ls' reads as it does under more.
  Later versions of less do this under -R; here it is always done.
  
  The manual page is 2.11BSD's, with those three noted under BUGS.
  The lessprobe test pages a listing, searches it by regular
  expression, sends a cursor key and quits.

- sysctltest: vm.loadavg is served
  The probe still expected ENOTSUP from vm.loadavg, which the kernel has
  answered since getloadavg(3) was added, so the securelevel test, which
  runs it, failed.  It now reads the struct loadavg and checks its size
  and that fscale is set.

- sysctl: the hw node
  sysctl(2) answers CTL_HW, as 2.11BSD's hw_sysctl does:
  
      hw.machine    "apple2gs", the machine class
      hw.model      the model, which names the ROM: "Apple IIgs ROM 03"
      hw.ncpu       1
      hw.byteorder  1234
      hw.physmem    a long: the bytes of memory installed
      hw.usermem    a long: the bytes a process could still be given
      hw.pagesize   256, the click of the coremap and of vm.meter
      hw.cpuspeed   the measured speed, in tenths of a megahertz
  
  hw.cpuspeed is FGX's own, numbered after 2.11BSD's nine: an
  accelerated IIgs is the same model at another speed.  hw.disknames
  and hw.diskstats answer ENOTSUP.
  
  Each leaf goes through the helper upstream sends it through,
  sysctl_rdint, sysctl_rdlong or sysctl_rdstring, with upstream's
  tests in upstream's order: ENOMEM for a buffer too short, then EPERM
  for a write, then the size, then the value.  A name of three
  components is ENOTDIR.  hw.usermem is free memory and not installed
  memory less the kernel, as upstream's `ctob((long)freemem)' is: what
  the Memory Manager has free and the free pages of the coremap.
  
  It is in the far bank, in root_sysctl.c, where a name the core does
  not answer itself already arrives; the core bank is unchanged.  Four
  routines in kc_sys.s read the ROM version, the speed and the memory
  size the core measured at boot, and ask the Memory Manager and the
  coremap what is free.  A string is the first value the far bank
  writes to the caller's oldp itself, being longer than the eight bytes
  the argument block carries.
  
  sysctl(3) lists the node, and with it vm.loadavg, which it still
  described as unserved.  sysctltest reads a string, both longs and
  each refusal.

- fgxfetch(1): a system summary, from Dave Plummer's pdpfetch
  fgxfetch prints a logo beside what the machine is: the user and host,
  the FGX release and kernel build, the CPU and its measured speed, the
  model, the time since boot, memory in use, the load averages, the
  login shell, the terminal type, the root disk and the number of
  mounted filesystems.  -p gives the rows alone, -n the logo without
  color, -c forces color.
  
  It is pdpfetch 1.0 from davepl/pdpsrc, written for 2.11BSD on the
  PDP-11, with its layout, options, color rules and bounded copying
  kept.  What it describes is changed:
  
  The logo is FGX's, a color to each row.  The host name is
  gethostname(3)'s and the release and kernel lines are /etc/version
  and /etc/build, which uname(1) prints: the kernel serves no
  kern.hostname, kern.osrelease or kern.version.  CPU is the 65C816
  at hw.cpuspeed, and the row upstream calls Arch is Machine,
  hw.model.  Upstream's second disk row, /usr, is gone, /usr being on
  the root.  Color is automatic for the vt100 and fgxpty terminal
  types as well, the names FGX gives its console and its ptys.
  
  Uptime, memory, load, the login shell, the terminal, the root disk
  and the mounts are upstream's code over kern.boottime, hw.physmem,
  hw.usermem, vm.loadavg, the passwd file, statfs and getfsstat.
  
  The fetchprobe test runs the plain form and fails on a row the
  kernel did not answer.

- fcc: a type qualifier may follow the * of a declarator
  `int *const cpi = &i;', `void f(char ** volatile *);' and every other
  declarator with `const' or `volatile' after a `*' was a parse error.
  A qualifier before the type was already passed over.
  
  K&R A.8.6.1: "In a declaration T D where D has the form
  * type-qualifier-list(opt) D1 ... Qualifiers following * apply to
  pointer itself, rather than to the object to which the pointer
  points."  fcc keeps no qualifier on any type, so one in this position
  is taken out of the token stream before parsing, which covers each
  place a declarator is read: an object, a member, a parameter, an
  abstract declarator, a typedef, a cast and sizeof.  `const' and
  `volatile' are keywords and cannot begin an operand, so after a `*'
  they can be nothing else.
  
  Fixture M37/ptrqual: the section's own example and one of each of
  those forms, with a product by a dereference to show `* *' still
  multiplies.

- fcc: a function-pointer typedef parameter needs no name in a prototype
  `int setsig(Trap *, handler_t, int);', with handler_t a typedef for a
  pointer to function, was refused: "expected parameter name".  A
  parameter of any other type could already go unnamed.
  
  K&R A.8.6.3: "parameter-declaration: declaration-specifiers declarator
  / declaration-specifiers abstract-declarator(opt)".  The abstract
  declarator is optional, so the typedef name alone declares the
  parameter.
  
  Fixture M37/protofnptr: the typedef unnamed in the first, middle and
  last position of a prototype, each then defined and called.

- fcc: a second pair of parentheses directly inside a first is dropped
  `(((ap)) += n)' stopped at the `+=', and `((a)) = 2' and `((a))++'
  were refused in the same way: one pair of parentheses was read
  wherever an operand is, and a second directly inside it was not
  where the operand is assigned to.  <stdarg.h>'s va_arg parenthesizes
  its argument, so `va_arg((ap), int)' could not be compiled.
  
  K&R A.7.2: "A parenthesized expression is a primary expression whose
  type and value are identical to those of the unadorned expression.
  The precedence of parentheses does not affect whether the expression
  is an lvalue."  The inner pair is taken out of the token stream.  A
  pair that holds a comma of its own is kept: `f((a, b))' passes one
  argument.
  
  Fixture M37/parenpair: assignment, compound assignment and increment
  through two pairs, va_arg of a parenthesized list for an int and a
  long, and a comma expression as one argument.

- fcc: a qualified cast of 0 is a null pointer in an initializer
  `static const char *const args[] = { "unalias", "-ta", (const char *)
  0 };' was refused: an item of a pointer array had to be a string, a
  global's address or a null pointer, and `(const char *) 0' was not
  taken for one.  `(char *) 0' was.
  
  K&R A.6.6: "An integral constant expression with value 0, or such an
  expression cast to type void *, may be converted, by a cast, by
  assignment, or by comparison, to a pointer of any type."  The cast's
  type may now carry `const', `volatile', `unsigned' and the other
  specifiers a type name can.
  
  Fixture M37/nullcastq: such an item in a pointer array and in a
  structure, at file scope and in a static local.

- libc: <sys/times.h>, and bool_t in <sys/types.h>
  <sys/times.h> is 2.11BSD's struct tms, the four longs times(3) has
  always filled here, with its declaration.  A program that includes
  the header to call times had nothing to include.
  
  <sys/types.h> gains `typedef char bool_t', which 2.11BSD's has and
  programs written for it use without declaring.

- fcc: a store through a pointer member two steps deep, then subscripted
  `ap->val.s[n] = c;', with s a pointer that is a member of a member,
  was refused as a statement: "expected '='".  The same lvalue compiled
  as a value, as `(ap->val.s)[n] = c', and with one step, `p->s[n] = c'.
  The statement forms `+=' and `++' failed the same way, and so did
  `v.in.q[n] = c' through two dots.
  
  K&R A.7.3.1: "The expression E1[E2] is identical (by definition) to
  *((E1)+(E2))", and nothing there depends on how E1 is spelled.  A
  statement that begins with such a chain is now built by the lvalue
  walker, as the one-step forms are.  A chain that ends on an array
  member is not taken: that store has its own code.
  
  Fixture M37/chainptridx: plain, compound and incrementing stores
  through `->' then `.' and through `.' twice, with the bytes on either
  side and the structure's other members checked.

- fcc: a function name's value can be called through
  `(c ? f : g)(x)' and `(f)(x)', with f and g functions, were refused:
  the value of a function name carried no signature, so the call after
  the parentheses could not be built.  A conditional between two
  function pointer variables was callable, and one whose last operand
  was a function name was not.
  
  K&R A.7.3.2: "A function call is a postfix expression, called the
  function designator, followed by parentheses containing a possibly
  empty, comma-separated list of assignment expressions", and A.7.1 has
  made a function name a pointer to the function by then.  The name's
  value now carries the function's own signature, as a function
  pointer's value carries its symbol's.
  
  Fixture M37/calldesig: a conditional between two names called with an
  int and with a long argument, a parenthesized name, the conditional
  dereferenced, and conditionals mixing a name with a pointer variable.

- fcc: a pointer to an array, `T (*p)[N]'
  `static Findex (*x_tab)[X_TABSZ];' was refused: "pointer to
  array/function declared as `(*name)[...]' is not supported here".  So
  was the cast `(Findex (*)[X_TABSZ])'.
  
  K&R A.8.6: the parentheses of a declarator "do not alter the type,
  but may change the binding of complex declarators", so A.8.6.1's
  pointer is to A.8.6.2's array.  `p + 1' is then N elements on,
  `sizeof *p' is N elements, and `p[i]' is the i-th array, which A.7.1
  makes a pointer to its first element for the second subscript of
  `p[i][j]'.
  
  fcc's type word has no pointer to an array.  The declarator is given
  the type of a pointer to a structure whose one member is the array:
  that has the size and the stride wanted, and everything a pointer to
  a structure can do is already built.  A first subscript of such a
  pointer is read as selecting that member, so `p[i][j]' is the element
  and `p[i]' alone is the row, as a pointer.  One structure serves every
  declarator of the same row, so a cast to `T (*)[N]' has the type of
  the object it is assigned to.
  
  It can be an object at file scope or in a function, static or not, and
  a cast.  As a structure member or a function's return type it is
  refused, and so is a row of an odd number of bytes, a structure's size
  being rounded to an even one.  Where such a name is in scope, a new
  declaration of the same name as an array of pointers, `T *name[N]',
  is not told from a use of the pointer and is refused; one whose name
  follows its type directly, and a structure member of that name, are
  taken as what they are.
  
  Fixture M37/ptrtoarr: rows of unsigned char, of pointers and of int,
  at file scope and local, set through the pointer and read back from
  the array underneath, with sizeof, the cast, a row used as a pointer,
  and the pointer stepped.

- libc: nice(3)
  2.11BSD's lib/libc/compat-4.1/nice.c, verbatim: the priority read with
  getpriority(2) and set again, higher by the increment, with
  setpriority(2).  FGX keeps no priority, so it succeeds and changes
  nothing, as those two calls do.

- fcc tests: what is still refused of a pointer to an array
  The reject suite expected `int (*p)[4];' to be refused, which it no
  longer is.  That case is now `int (**p)[4];', a pointer to a pointer to
  an array, which keeps the diagnostic, and two cases are added for the
  forms of a pointer to an array that are refused by name: one as a
  structure member, and one whose row is an odd number of bytes.

- fork: a parent waiting for its child releases its own parent
  A process that forked, whose child forked, whose child forked again,
  never finished: the third level exited and was not collected, and the
  second sat runnable and never ran.  A shell does this for three
  command substitutions nested, `$(a $(b $(c)))'.
  
  A snapshot fork child holds its group's addresses, and cannot be
  parked, until it releases its parent, which it does at its first
  interruptible sleep.  The parent side of fork waits for its child in
  an uninterruptible sleep that released nothing, so a fork child that
  had itself forked slept there still holding the addresses.  When the
  process two levels below it exited, the wakeup brought it back onto
  them; it found its own child alive and slept again, and that child
  could never have them back.  With two levels the one that goes back
  to sleep is the top process, which is no fork child and holds
  nothing.
  
  The wait is now _sleepUnRel, the uninterruptible sleep that releases
  first, which sched.s provides for "a wait for a resource that only
  another process can free".  2.11BSD's newproc waits only for a vfork
  child (sys/kern_fork.c, `while (rpp->p_flag & SVFORK)'); a fork there
  returns to both at once.
  
  /testbin/forkdeep is the reduction: N levels of fork, pipe and wait
  with no exec, collected by wait(2) or, with -s, by a SIGCHLD handler
  and sigpause(2).  The forkdeep test runs six levels each way.

- exec: a home that is the new stack range's is kept
  A fork child that exec'd could halt the machine at its first run:
  "uimg: no home for pid N".  It happened when the stack range exec
  carved for the new program began at the address its parent's range
  begins at, which a carve that lands on the group the child is leaving
  does; ksh, with 84 of the arena's 165 pages, did it whenever it ran
  `ksh -c' under nested command substitutions.
  
  When the new range's addresses cannot be had yet, the carve stages the
  new image in the task's home.  The home fork gave the child for its
  parent's range was kept as the new range's, the two having one base,
  and the exec commit then freed it as "the home fork gave it for its
  parent's range", by the same comparison of bases.  The scheduler had
  nothing to restore the task from.
  
  The commit now frees that home only when it is not the new range's.
  Uimg_HomeAlloc, which keeps a home the task already holds for the
  range asked for, compares its length as well as its base: a range
  that begins where the old one did need not end where it did, and a
  longer one would have been staged into a home too short for it.

- fcc, libc: _setjmp and _longjmp
  The pair that leaves the signal mask alone.  2.11BSD's setjmp.3:
  "Setjmp and longjmp save and restore the signal mask sigmask(2), while
  _setjmp and _longjmp manipulate only the C stack and registers."  Its
  lib/libc/pdp/gen/_setjmp.s is that pair for the PDP-11; both files are
  vendored here.
  
  The two names are builtins as setjmp and longjmp are, parsed at the
  same two places and held to the same rule that the jmp_buf has static
  storage.  K&R's library has only setjmp and longjmp (B.8); the names
  are the implementation's to give, by Appendix B: "External identifiers
  that begin with an underscore are reserved for use by the library".
  
  In libc _setjmp is setjmp's entry: the mask it stores costs two loads
  and no system call, and _longjmp does not read it.  _longjmp is
  longjmp without the sigsetmask, joining it where the stack is rewound.
  The jmp_buf is the same 48 bytes for both pairs.
  
  pdksh's 2.11BSD configuration uses this pair for every function call
  and command substitution, where longjmp would make a system call each
  time.
  
  The usetjmp fixture blocks a signal between the save and the jump,
  once with each pair: after _longjmp it is still blocked and after
  longjmp it is not.

- libc: memccpy(3) and <memory.h>
  2.11BSD's <memory.h> declares the five System V memory routines, and
  libc had four of them.  memccpy is its lib/libc/compat-sys5/memccpy.c,
  verbatim: the bytes are copied through the first one equal to c, and
  the address after that copy is returned, or 0 when n bytes hold none.
  
  <memory.h> includes <string.h>, where FGX declares the five with their
  parameters.  2.11BSD's header declares them itself, as `char *f()',
  which would contradict those declarations in a file that includes both,
  as ksh(1) does.

- ksh(1), the public domain Korn shell
  pdksh 5.2.14, from NetBSD 5.0.2 as it was ported to 2.11BSD
  (jdbruner/ksh a7a376b), taken from davepl/pdpsrc bsd/ksh at e77a0bd and
  vendored at vendor/pdpsrc/bsd/ksh.  It is /bin/ksh.
  
  It has what sh and tcsh here do not have together: Bourne syntax with
  functions, local variables, arrays, $(( )) arithmetic, $( ), [[ ]],
  ${var#pattern} and its kin, aliases, getopts, select, coprocesses and
  job control, and a command line edited in emacs or vi mode with
  history and file name completion.
  
  The sources are built from vendor/ unchanged, all 29 files.  Two files
  are FGX's:
  
  config.h is the port's config.2bsd.h but for one setting.  rlim_t is
  left undefined, <sys/resource.h> having the type.
  
  mkheaders.sh makes the two files the port's makefile generates.
  emacs.gen.out is the vendored emacs-gen.sh's output.  siglist.out, the
  signal table, is made with siglist.sh's sed expression and row rules
  over FGX's <signal.h>, where siglist.sh preprocesses all of sh.h and
  sorts with `sort +4n', which a current sort(1) does not take.
  
  The binary is 396,701 bytes and its stack is 83 pages, the most a
  process is given.
  
  `time' reports a real time of 0.00s.  The shell takes it as the
  difference of two returns of times(3), which returns 0 here as it does
  in 2.11BSD's lib/libc/compat-4.1/times.c.  The user and system times
  are right.
  
  The manual page is the ksh variant of the port's ksh.Man, selected by
  its mkman.sh as its makefile does, with those two notes and the
  configuration under BUGS.
  
  The kshsuite test runs the regression script that came with the port:
  67 checks of functions, recursion, arrays, arithmetic, substitutions,
  patterns, redirection, traps, background jobs, autoload, getopts,
  aliases, a coprocess and 200 pipelines.  It takes some four minutes of
  the machine's time and is not one of the gate's.

- fcc: a union's function pointer members are at offset 0
  K&R A.8.3: "A union may be thought of as a structure all of whose
  members begin at offset 0 and whose size is sufficient to contain any
  of its members."
  
  The two member arms that take a function pointer, the declarator
  `T (*name)(params)' and a typedef name for one, placed the member
  after the one before it and did not count it in the union's size, as
  if the union were a structure.  A union of two function pointers had
  size 0 and its second member at offset 4, so the member lay in the
  storage of whatever followed the union.
  
  Both arms now ask whether the aggregate is a union, as the ordinary
  member arm does.  No golden changes.

- fcc: seven constructs zsh 2.5.03 is written with
  Each was refused, or in the first case read wrongly, and each has a
  fixture named for it.
  
  A macro name longer than 31 characters (longmacro).  The name after
  #define, #ifdef, #ifndef and #undef, and a macro parameter's, was read
  into 31 characters and the rest left as the macro's body, so
  `#define z_historyincrementalsearchforward 42' defined a shorter name
  as `rd 42'.  K&R A.2.1: "the next token is the longest string of
  characters that could constitute a token"; A.2.3: "Identifiers may
  have any length".  The whole name is taken, as the lexer takes an
  identifier.
  
  A comma expression statement led by a parenthesis (parencomma):
  `(*argv)--, argv--, ready = 1;'.  A.7.18: "A pair of expressions
  separated by a comma is evaluated left-to-right, and the value of the
  left expression is discarded."
  
  A store through `pp[i]->m' where pp is a pointer to struct pointers
  (pptrarrow).  An array of struct pointers was taken; A.7.3.1: "The
  expression E1[E2] is identical (by definition) to *((E1)+(E2))".
  
  A function pointer member's initializer that is a function name cast
  and grouped to any depth, `((int (*)())(f))' and that again as the
  same cast's operand, and a null pointer whose cast has a parameter
  list (fnptrinitcast).  A.7.19: "More latitude is permitted for the
  constant expressions of initializers", and "The unary & operator can
  also be applied implicitly by appearance of unsubscripted arrays and
  functions."
  
  A call through a function pointer member reached by two `->' and a
  `.', `v->pm->gets.afn(v->pm)' (arrowruncall).  A.7.3.2: "The postfix
  expression ... must be of type ``pointer to function returning T,''
  for some type T".
  
  A typedef name for a function type, used through a pointer
  (functypedef): `typedef void bindfunc(void); typedef bindfunc *F;'.
  A.8.9: "A typedef declaration attributes a type to each name among its
  declarators in the usual way (see Par.A.8.6). Thereafter, each such
  typedef name is syntactically equivalent to a type specifier keyword
  for the associated type."  The name is taken only as `name *'; a
  function declared with it, or a member of that type, is refused.  A
  typedef of a function pointer typedef now keeps its signature.
  
  A static local array of function pointers (slfnptrarr).  A.4.1:
  "Static objects may be local to a block or external to all blocks".
  It is the file-scope array under the static local's alias.
  
  No golden changes.

- fcc: sibling blocks share frame storage, main's envp, and two shapes
  The large objects of blocks that do not enclose one another share the
  frame (blkoverlay).  K&R A.4.1: "Automatic objects are local to a
  block (Par.9.3), and are discarded on exit from the block."  Every
  object had its own storage for the whole function, so zsh's putprompt,
  with a `char tbuf[2048]' in each of six cases, wanted a 12 KB frame
  and was refused.  An inner block's objects of more than four slots are
  now laid out after everything else, each block's run starting where
  its enclosing block's ends, and the frame is as long as the deepest
  chain.  The function's own block and every small object are laid out
  as before.  One golden changes, ptr_stride_struct, whose frame is 16
  bytes shorter.
  
  main's third parameter is the environment vector (mainenvp).  2.11BSD's
  crt0 (lib/libc/pdp/csu/crt0.s) puts the addresses of argv[0] and
  envv[0] under argc "to set the stack up as main expects to see it" and
  keeps the second in environ; the parameter is given environ's value.
  It was left unset.
  
  A call through `*fp++', fp a pointer to function pointers (fnptrwalk):
  `(*fptr++)(&buf, *lptr++)'.  A.7.3.2: "The postfix expression ... must
  be of type ``pointer to function returning T,'' for some type T".
  
  A pointer member initialized with a null pointer cast to a pointer to
  a tagged type, `(struct process *) NULL' (nullstructcast).  A.6.6: "An
  integral constant expression with value 0, or such an expression cast
  to type void *, may be converted, by a cast, by assignment, or by
  comparison, to a pointer of any type."

- libc: sys_errlist, sys_nerr and <sys/errno.h>
  The table of error messages behind syserrlst(3) and its count have
  the names 2.11BSD's liberrlst gives them (usr.lib/liberrlst/errlst.c),
  sys_errlist and sys_nerr, and libc exports both.  A program that
  indexes the messages itself, as zsh does, finds them there; in
  4.3BSD they are libc's own.  A number FGX does not define has a null
  entry.
  
  <sys/errno.h> forwards to <errno.h>.  In 2.11BSD /usr/include/sys is
  the kernel's h directory and the two spellings name the same content.

- libc: malloc continues past the break in up to two more banks
  When the break cannot grow, malloc takes a dedicated block of one bank
  from the kernel, puts it on the free list whole, and cuts small
  requests from it as it does from the break.  A process takes at most
  two such arenas, so a program that allocates until it is refused
  still stops.
  
  2.11BSD's malloc returns NULL at that point (usr/lib/libc/gen/malloc.c,
  `if ((INT)q == -1) return(NULL);'): its data space is all the memory a
  process has.  Here the break is what a program's own static data
  leaves of one 64 KB bank, 23 KB for a program with 34 KB of data, and
  the machine has banks beyond it.
  
  The free list is ordered by bank and offset where it was ordered by
  offset alone.  Blocks join only where one ends at the next one's
  start, which blocks in different banks never do.
  
  An arena is a big block to the kernel, as malloc(80000L)'s is: fork
  copies each one with the image, one bank more per arena, and exit
  frees them.  An arena is not given back before exit.
  
  heapcap, which allocates 256-byte blocks until refused, now gets
  183,552 bytes: the break and two arenas.  The marena test fills
  the heap past the data bank, frees it and takes 40000 bytes in one
  block, grows a block inside an arena, and checks that a fork child's
  writes to a data-bank block and an arena block do not reach the
  parent.

- linker: a source file too big for a bank is packed function by function
  A pack tool's manifest entry may name tu.list files in `split_tus'.
  Each is compiled with --sections and handed to fgx_dyn as
  --pack-split; fgx_pack's split_code cuts it at its section boundaries
  into one pack unit per function, as it does for the single-file tools
  that set `split', and the packer places the pieces with every other
  file's.
  
  zsh's builtin.c, 3,142 lines, compiles to more than one bank of code.

- zsh(1), the Z shell, version 2.3.1
  zsh 2.3.1 of 1992, from www.zsh.org/pub/old, vendored at
  vendor/zsh-2.3.1.  It is /bin/zsh.
  
  It is a Bourne-family shell with arrays, [[ ]], functions, $[ ]
  arithmetic, extended globbing, command and filename completion, a
  programmable completion table (compctl), spelling correction, job
  control, and a line editor with emacs and vi key maps and history.
  This version writes arithmetic as $[ ] and (( )), not $(( )), and
  compares in [[ ]] with `=', not `=='.
  
  2.5.03 was tried first and links to ten segments; a process has eight.
  
  The sources are built from vendor/ but for one file.  FGX's are:
  
  config.h, the file buildzsh writes, with FGX's answers: sgtty, the BSD
  process group calls, no NIS, no FIFOs, the host type and wtmp's path.
  
  mkheaders.sh, which makes what buildzsh and the makefile generate:
  each file's prototypes, by the makefile's two sed commands, and
  signals.h, with buildzsh's messages and the signal names read from
  <signal.h> where buildzsh runs `csh -fc "kill -l"'.
  
  table.c, whose hasher folds the top four bits of a 16-bit unsigned.
  The vendored one folds those of a 32-bit unsigned, and with a 16-bit
  int returned negative table indexes.
  
  It is compiled with prototypes on (-D__STDC__=1, the switch its own
  headers test), with its tentative definitions coalesced, and with
  builtin.c packed function by function.
  
  The binary is 498 KB in eight segments.  Its static data is 34 KB of
  the data bank, and its heap continues from there into malloc's arenas.
  
  With no FIFOs, <(list) and >(list) are refused; =(list) works.  An
  interrupt typed at the prompt takes effect at the next key: a read
  from the terminal is resumed after a signal, and the line editor
  learns of the interrupt when the read returns.  Both are in the manual
  page's BUGS.
  
  The zshprobe test runs fourteen one-line scripts, each its own shell.

- fork: a child's fork copies the blocks it was forked with
  A fork child that has not exec'd runs on its parent's big blocks, the
  dedicated banks malloc takes for a request of 61440 bytes or more and
  for a heap that has outgrown the data bank.  Their rows stay stamped
  with the parent's pid, and _Fork_Snapshot made a copy pair only for
  the blocks the forking process owns.  So when such a child forked in
  turn, its home had pairs for its data and soft-stack banks and none
  for those blocks; once it slept in wait and released its parent, the
  parent's bytes were swapped into them and the child's never came back.
  
  The walk now goes up from the forking process through every parent
  whose image it is still running on, and pairs their blocks too.
  
  zsh showed it: its heap is in an arena from startup, and a pipeline
  inside a command substitution is a fork child forking.  The marena
  test's fifth case is the reduction: a child writes an arena block,
  forks, and must find its own byte there after its child has written
  the block and exited.

- signals: a handler may interrupt a system call instead of restarting it
  A handler installed by sigvec(2) with SV_INTERRUPT, or by sigaction(2)
  without SA_RESTART, now interrupts a blocked system call, which fails
  with EINTR.  One installed by signal(3), by sigvec without the flag or
  by sigaction with SA_RESTART has the call restarted, as every handler
  did before.
  
  It is 2.11BSD's u_sigintr.  setsigvec (sys/kern_sig2.c): `if
  ((sa->sa_flags & SA_RESTART) == 0) u.u_sigintr |= bit; else
  u.u_sigintr &= ~bit;'.  tsleep (sys/kern_synch.c): `if (u.u_sigintr &
  sigmask(sig)) return(EINTR); return(ERESTART);'.
  
  The kernel keeps the bit in a fourth per-task table beside the mask,
  ignore and catch tables; fork inherits it with them.  The choice
  reaches the kernel as bit 15 of signal's first argument and is written
  at every install.  Where the system call exit would restart a call
  for a signal it is delivering to a handler, it first looks at that
  signal's bit.  A restart with no handler to deliver to, the stopped
  and continued read, is unchanged.
  
  The three per-signal bit writes in the signal system call are one
  routine now, which is where the room in the core bank came from.
  
  sigaction reports sa_flags as given; it reported SA_RESTART always.
  
  <signal.h> brings in <sys/signal.h>, as struct sigvec and the SV_ flags
  are <signal.h>'s in 2.11BSD and a program tests `#ifdef SV_INTERRUPT'
  after including that alone.  SV_BSDSIG and SV_RESETHAND are gone from
  it: 2.11BSD has SV_ONSTACK and SV_INTERRUPT, and SV_BSDSIG is HP-UX's,
  which zsh took as meaning its interrupt flag was that one.
  
  A line editor that reads a key at a time and catches SIGINT to abandon
  the line needs this: restarted, the read went on waiting and the
  interrupt took effect at the next key.
  
  The sigintr test arms an alarm under a terminal read each way, and
  then types the interrupt character under one.

- zsh: an interrupt at the prompt abandons the line at once
  With SV_INTERRUPT honored and <signal.h> defining it, zsh installs its
  SIGINT handler to interrupt the line editor's read, as it does on BSD.
  The manual page's BUGS no longer lists the delay.
  
  zshprobe gains two lines: pipelines inside command substitutions, and
  one substitution inside another.

- etc: the fgxz account, fgx with zsh as its shell
  fgxz is uid 101, group staff, a member of wheel, home /home/fgxz, and
  has the password fgx has.  Its shell is /bin/zsh where fgx's is
  /bin/tcsh.
  
  The fgxzuser test logs it in on a virtual console and checks who it
  is, that it owns the file it writes, that login gave it SHELL and
  USER, and that it can su to root.

- swtch: fcc's stack floor is the switch stack's while swtch stands on it
  A machine with a task asleep in a socket call and terminal output
  pending at an idle tick stopped at _fcc_stkoflow, yellow border, with a
  healthy stack.  The trap cells read D $BF00, S $DFD6 and floor $E880:
  S on the scheduler's own stack, the floor a kernel slot's.
  
  bn_sysent puts the caller's slot floor in _fcc_stkfloor on the shared
  kernel-C page for the length of a socket call.  When the task sleeps
  there swtch saves the page for it and moves to FGX_STK_SWITCH, and the
  live page kept that floor until _KcDp_Rest restored a picked task's.
  With nothing ready the idle arm runs kernel C (_Tty_DrainOutPend) on
  the switch stack, all of which lies below any slot's floor, so the
  first guarded prologue trapped.
  
  @sw_pick now sets the floor to the switch stack's, FGX_STK_SWITCH plus
  FCC_STK_FLOOR_MARGIN, as it takes that stack.  The idle arm's C is
  then guarded against the stack it runs on.  The stack's high-water
  mark over three runs of an NFS protocol test was 113 of its 512 bytes;
  the floor leaves it 384.
  
  Found with nfsd(8) answering a host client while the console echoed a
  command: seed 1 of its protocol test stopped the machine on every run
  and passes now, with seeds 2 and 3.
  
  The core bank is full: 57,168 of 57,168 bytes.

- include: <netinet/tcp.h>, and the socket buffer options
  <netinet/tcp.h> is 2.11BSD's usr/sys/netinet/tcp.h, the header a
  program includes for TCP_NODELAY and TCP_MAXSEG.  One line differs:
  BYTE_ORDER takes the VAX arm under __FGX__, as <netinet/ip.h> does.
  
  <sys/socket.h> gains SO_ACCEPTCONN and the options 2.11BSD's
  usr/sys/h/socket.h lists as "not kept in so_options": SO_SNDBUF,
  SO_RCVBUF, SO_SNDLOWAT, SO_RCVLOWAT, SO_SNDTIMEO, SO_RCVTIMEO,
  SO_ERROR and SO_TYPE.  The kernel's sosetopt and sogetopt already take
  them (bsdnet/sys/uipc_socket.c); a program had no names for them.

- <sys/dir.h>: struct direct is the entry on the disk, and DIRBLKSIZ
  struct direct gains d_reclen between d_ino and d_namlen, which makes
  it 2.11BSD's (usr/sys/h/dir.h): inode, record length, name length,
  name.  d_namlen is unsigned as it is there.  DIRBLKSIZ is 512.
  
  A directory opened for reading reads as its blocks, each claimed whole
  by its entries, and a program that walks them with d_reclen now
  compiles against the structure the bytes have.
  
  readdir(3) fills d_reclen with the length the entry has on the disk,
  upstream's DIRSIZ of it.

- libc: setgroups(2), for a list of one
  The super-user's, and a list longer than NGROUPS is EINVAL, as in
  2.11BSD's setgroups (usr/sys/sys/kern_prot.c).  NGROUPS is 1 here: a
  process's group set is its effective gid.  A list of one installs it
  as the effective gid and an empty list changes nothing.

- nfsd(8), an NFS version 3 server
  davepl/pdpsrc bsd/nfsd at e77a0bd, vendored at vendor/pdpsrc/bsd/nfsd
  and built from there unchanged, all five files.  It is /sbin/nfsd.
  
  One process serves NFS version 3 over TCP, the MOUNT protocol over TCP
  and UDP, and its own portmapper, so the directories listed in
  /etc/exports can be mounted from another machine.  It needs nothing
  from the kernel that was not there.
  
  It is compiled with PDP11 defined, which selects the 2.11BSD
  interfaces in the source: a directory read as its blocks of struct
  direct, statfs(2), and 1 KB socket buffers by default.  The header
  block that symbol guards upstream is left to its other arm, FGX having
  <unistd.h>, <fcntl.h> and <errno.h>.
  
  The page, cat8/nfsd.0, is FGX's: upstream's page and README rewritten,
  with the path, the exports file and the limits.  One limit is FGX's
  own.  A process has one group, so of the groups a client sends only
  the first counts; the source already clamps to NGROUPS.
  
  /etc/rc.local has the line that starts it, off as shipped, and
  docs/CONFIGURING.md says how to export a directory and mount it.
  
  Measured in MAME with an Uthernet II, the machine at its 7 MHz
  setting: the port's protocol test, tests/nfstest.py, run from the
  host passes its 95 checks as root and as uid 100; macOS mounts an
  export with vers=3,tcp,nolocks, and a 94 KB file copied to it reads
  back identical after a remount; tests/nfsbench.py writes 1 MB at 19
  KB/s and reads it at 21 KB/s.  Not run on hardware.
  
  The binary is 93,868 bytes.

- etc: /etc/exports, with its examples commented out
  The file nfsd(8) reads now ships, as a description of a line and its
  options and two examples behind a `#': /usr/man read-only to anyone,
  and /home/fgx writable from one network with every client acting as
  fgx.
  
  With nothing turned on nfsd says "nothing usable in /etc/exports" and
  exits 1, so the line in /etc/rc.local does nothing until an export is
  on.  docs/CONFIGURING.md says so.

- libc: strcspn(3), and <string.h> includes <strings.h>
  strcspn is 2.11BSD's lib/libc/string/strcspn.c, vendored with this
  commit, a member of its own in the pile.  One line differs: it returns
  int, as 2.11BSD's <string.h> declares it and as strspn does here,
  size_t being 32 bits on FGX.
  
  <string.h> now includes <strings.h>, as 2.11BSD's does, so a program
  that includes only the first has index and rindex declared.  A caller
  without the declaration took rindex's result for an int and lost the
  pointer's bank.
  
  Fixture strcspnops.

- httpd(8), a web server run by inetd
  Aaron Jackson's 2.11BSDhttpd (MIT, as its header says) as
  davepl/pdpsrc carries it in bsd/httpd at e77a0bd, vendored at
  vendor/pdpsrc/bsd/httpd and built from there unchanged.  It is
  /sbin/httpd, 8,182 bytes.
  
  inetd starts it for each connection.  It reads one request, sends the
  file the path names under /var/www, index.html for a directory, with a
  Content-Type from the name's ending and a Content-Length, and logs the
  request in /usr/adm/httpd.log.  A path with /cgi-bin/ in it runs that
  program with the connection as its output.
  
  /var/www ships with an index.html.  The line for it in /etc/inetd.conf
  is commented out, and docs/CONFIGURING.md says how to turn it on.
  
  The page, cat8/httpd.0, is FGX's, upstream having none.  One of its
  BUGS is FGX's own: inetd here starts a server as root only, so a
  cgi-bin program runs as root.
  
  Measured in MAME with an Uthernet II, fetched from the host: the index
  page by its name and by /, 251 bytes in 0.3 s; a text file as
  text/plain; 404 for a missing name; 403 for a path with /.. in it; a
  program under cgi-bin run and its output returned; curl reads the page
  with status 200.  Not run on hardware.

- wget(1), an HTTP fetch to standard output
  davepl/pdpsrc bsd/wget at e77a0bd, vendored at vendor/pdpsrc/bsd/wget
  and built from there unchanged.  It is /bin/wget, 5,240 bytes.
  
  `wget host port /path' sends an HTTP/1.0 GET and writes the whole
  response, status line and headers included, to standard output.  The
  host is a name or a dotted address.  It does not parse a URL, save to
  a file, follow a redirect or speak HTTPS.
  
  The page, cat1/wget.0, is upstream's, formatted.
  
  Test httpwget: httpd under inetd over loopback, wget fetching the
  index page with its 200 and headers and a 404 for a missing name.


## [2.4.0] - 2026-12-06

This release improves performance: a suite of 46 everyday workloads runs in
46% less time than on 2.3.0 (1.8 times as fast), with program launch and
file I/O each taking about half as long, measured in MAME at 7 MHz.  It
brings a buffer cache that grows into free memory, delayed writes, faster
directory lookups, and commonly used programs loaded into memory at boot.

### Changed

- fgxfs: lay files out on consecutive blocks
  mkfs built the free list with an interleave step of 2, so a file's
  blocks alternated with free ones and no two were adjacent.  The SmartPort
  driver reads adjacent blocks in one multi-block call, which an
  interleaved file never offers it.  The step is now 1.
  
  Measured at 7 MHz on the Apple II SCSI card with slot I/O at its real
  cost: reading a 396 KB file 13.0 s -> 8.4 s, three tcsh launches
  20.9 s -> 14.9 s, boot to the first prompt 105 s -> 89 s.

- text: 48 shared-text entries instead of 16
  A text whose last process has exited stays loaded until the bank pool
  runs dry, but the table that names them had 16 rows, and the programs
  the boot runs once fill most of those.  A cached program was therefore
  evicted by count long before memory asked for it: after twelve programs
  had run, tcsh loaded cold again in 11.3 s where a cached start takes
  3.6 s.  With 48 rows all twelve stay cached.  The rows cost 1,152 bytes
  of the tty bank.

- console: draw a pending scroll every 250 ms, not every 100 ms
  A full-screen scroll left pending by a write is drawn once it is
  CON_SCROLL_TICKS old, and each draw moves the whole screen.  At 6 ticks
  a program writing a line at a time paid for ten screen moves a second;
  at 15 it pays for four.  head -1100 of a 93 KB file to the console at
  7 MHz: 41.5 s -> 29.1 s.  The screen can trail the output by a quarter
  of a second.

- vfs: 44 buffers instead of 16
  The buffer cache held 16 KB, which a shell start and the directories on
  its path overran, so every launch read the same blocks again.  It now
  holds 44 KB.  Measured at 48 buffers, 7 MHz, Apple II SCSI card: five
  sh -c true take 4.5 s where they took 7.7 s, and three short pipelines
  5.4 s where they took 8.0 s.  Large sequential reads and a walk of /usr
  do not change.
  
  44 and not 48 because the specops and vreclaim fixtures keep the arena
  in a 64 KB data segment beside the vnode pool, and stop linking at 47.

- ufs: delay the write of an indirect block a data block is threaded into
  Past its direct blocks, every block a plain file gained cost two
  synchronous writes: the data, and the indirect block naming it.
  2.11BSD's bmap() (usr/sys/sys/ufs_bmap.c) ends that arm with
  bdwrite(bp), and ufs_bmapx now does the same when the child is a plain
  file's data block.  An indirect or directory child is still zeroed and
  its parent still written synchronously after it.
  
  The delayed blocks hang off the mounted device's vnode, and they are
  pushed ahead of the inode wherever an inode is put on the disk for a
  written file: ufs_inactive at the last close, ufs_fsync, ufs_write
  under IO_SYNC, and ufs_sync, which makes Reno's vflushbuf(um_devvp)
  call (ufs/ufs_vfsops.c ufs_sync) before its inode pass rather than
  after it.  An inode on the disk therefore never names an indirect block
  that is only in core.  A crash while a file is still being written
  loses its new blocks as before, since its inode is not written until
  the last close.
  
  ufs.mod imports bdwrite and vflushbuf from vfs.mod.
  
  Copying a 396 KB file at 7 MHz on the Apple II SCSI card: 53.7 s ->
  36.3 s; 93 KB: 15.1 s -> 11.1 s; sort of a 93 KB file to a file:
  53.0 s -> 46.0 s.

- exec: a cached text's data and relocations are read from core
  A text in the table has its code in core, but every exec of it still
  read the data segment and the whole relocation table from the file:
  58 KB for tcsh, which is 1.3 s of a 3.5 s start at 7 MHz on the Apple
  II SCSI card.
  
  The load that brings a text in now copies those bytes -- each segment a
  later load will not skip, then the relocation table, in the order a
  load asks for them -- into pages of the pool's map.  The table records
  the pages in the data segment's slot, which no text segment uses, so
  they are counted, and freed when the text is reclaimed, as its code is.
  A load that finds the text reads from that image and does not read or
  seek the file past its header and segment table.
  
  A file with no text segment, one whose image would pass 255 pages, and
  a load the pool has no pages for keep no image and load as before.
  
  Started from the cache at 7 MHz: tcsh -c 3.5 s -> 1.0 s, sed 1.5 s ->
  0.4 s.

- console: draw a pending scroll every 100 ms again
  At 250 ms scrolling output arrives in four visible jumps a second, which
  reads as slower than the ten smaller ones even though the total time for
  a long listing is shorter.

- vfs: bzero and bcopy as block moves on the path lookup and stat paths
  ndslot cleared a nameidata, vn_stat cleared the stat buffer and lookup
  copied each component a byte at a time in C, about 25 cycles a byte.
  They now call bzero and bcopy, which are MVN.  4.3BSD-Reno's ndinit
  (kern/vfs_subr.c) clears the nameidata with bzero the same way, and
  defines bzero and bcopy per machine.
  
  bzero is new, in src/modules/common/kc_bzero.s, assembled into vfs.mod
  and the far bank.  bcopy is the upstream name for vfs.mod's uio_copy.
  
  lookup's component hash forms each byte-times-index product in 16 bits
  and keeps only the sum long.  The hash is unchanged for every name
  lookup accepts.
  
  At 7 MHz an lstat of a cached name goes from 11.5 ms to 8.7 ms, and of
  a directory from 8.8 ms to 6.2 ms.

- libc: localtime tries the last year and the last transition first
  timesub walked from 1970 to the timestamp's year on every call, testing
  each year with isleap's three divisions, and localsub scanned the zone's
  transition table from its start.  Both now try what the previous call
  found: the year and its first day, and the transition index.  tzset and
  tzsetwall clear the index when they replace the table.  A program that
  converts a run of nearby timestamps, as ls -l and syslogd do, pays for
  the search once.
  
  isleap tests the low two bits before dividing, so three years in four
  cost no division.  A multiple of 400 is a multiple of 4, so the value
  is that of the 4.3BSD-Reno macro (lib/libc/gen/ctime.c, tzfile.h).
  
  tztest gains G1 and G2: gmtime across 1969, 1999, 2000, 2026 and 2027
  and localtime across EST and EDT, out of order.
  
  At 7 MHz ls -l /bin >/dev/null goes from 8.3 s to 6.9 s.

- kernel: SYS_KCALL dispatches through a table
  _Sys_KCallImpl found a service's arm by comparing X against each of 62
  selectors in turn, so a tty write, the 45th, paid 44 failed compares
  on every call.  It now indexes a table of arm addresses by the service
  number and reaches the arm with A, X and Y as the caller passed them.
  A number with no arm, or past KSVC_COUNT, answers ENOSYS as before.
  
  dp_sleep_ranges.py reads the arms from the table.  The sleep-safety
  check reports 28 sleep sites where it reported 35: the seven it no
  longer counts were the compare lines that named a sleeping selector.

- stat: fields stored a word at a time, and libc copies the result with bcopy
  vn_stat filled each stat field through sb_put16 or sb_put32, a call
  that stored one byte at a time; the image is in the machine's own byte
  order, so a field is now one 16-bit store or two.  libc's stat, fstat
  and lstat copied the 52-byte result out of the syscall buffer with a
  byte loop and now use bcopy.
  
  At 7 MHz an lstat of a cached name goes from 8.7 ms to 7.0 ms.

- ufs: a lookup starts where the last one in the directory was found
  4.3BSD-Reno's ufs_lookup (ufs/ufs_lookup.c, numdirpasses) starts a
  LOOKUP at i_diroff, the directory block where the previous final
  component was found, and searches from the top up to that block only
  if the first pass misses.  The inode carried i_diroff but the scan
  always began at offset 0.  ufs_dirscan now takes the starting offset
  and makes the second pass, and ufs_lookup sets i_diroff on a hit as
  Reno does.
  
  At 7 MHz ls -l /bin >/dev/null goes from 6.7 s to 6.1 s.

- ufs: disk fields read as words, and a directory entry is checked before the call
  A 32-bit field on disk is two words in this machine's own byte order,
  high word first, so reading one is two word moves; sb_u32 assembled it
  from four bytes with shifts, and ufs_dget32 and ufs_dget16 each called
  a second function to do the work.  Decoding an inode's 21 fields made
  42 calls and now makes 21 shorter ones.
  
  ufs_dirscan compares an entry's length and first character before it
  calls ufs_dirmatch, which most entries no longer reach.
  
  At 7 MHz find /usr goes from 21.1 s to 19.3 s.

- libc: the binder reads a table word and tests a block bit in line
  ld_rd16 and wanted were functions called about fifty times each while a
  dynamic program starts.  Both are macros now; a 16-bit table field is
  in this machine's byte order, so reading one is a word load.
  
  At 7 MHz a hundred launches of true from sh go from 18.4 s to 17.9 s.

- ufs: an inode whose access time alone changed is a delayed write
  Reading or executing a file marks its inode accessed, and the last
  close wrote the inode's block to disk at once, so every launch of a
  program waited on a disk write.  4.3BSD-Reno's iupdat delays every
  update its caller does not wait for (ufs/ufs_inode.c: bdwrite unless
  waitfor).  iupdat now does so when the access time is the only change;
  a size, a block pointer or a link count is still written at once.
  
  ufs_sync flushes the device's delayed blocks after it has walked the
  inodes, where Reno's ufs_sync does, so a sync writes them.
  
  A crash before the next sync loses when a file was last read.
  
  At 7 MHz a hundred launches of true from sh go from 17.9 s to 13.4 s,
  and fifty of ls /bin from 53.6 s to 49.3 s.

- stat: st_blksize is filled in, and files and character devices answer 4 KB
  vn_stat never stored st_blksize, so cat(1) and stdio, which size their
  buffers from it as they do on BSD, fell back to BUFSIZ and moved a
  file 1 KB a system call.  It is stored now, as 4.3BSD-Reno's vn_stat
  does (kern/vfs_vnops.c:296).
  
  Reno gives a character device MAXBSIZE and a regular file its
  filesystem's block size (ufs/ufs_vnops.c:390-394).  The block is 1 KB
  here, and a read costs more than the kilobyte it moves, so ufs_getattr
  answers four blocks for both and one for anything else.
  
  At 7 MHz cat of a 396 KB file to /dev/null goes from 7.0 s to 6.3 s,
  cat of a 93 KB file to a file from 7.7 s to 6.9 s, and sort of it from
  39.1 s to 35.5 s.

- rawdisk: a read of 8 KB or more fetches a run of blocks a call
  A raw read went to the device one 512-byte block at a time.  On an
  extended SmartPort bus the block pool can fetch an aligned run of 16
  in one firmware call, which the filesystem's own device was barred
  from because the filesystem writes it without telling the pool.
  
  A raw read of a whole run or more now goes through the pool for that
  one transfer: the pool is emptied first, nothing else runs during the
  transfer, and a shorter read stays a block a call, since a run fetched
  for one block of it would be wasted.
  
  A 384 KB read is 48 firmware calls where it was 768.  On the SCSI card
  at 7 MHz the time is unchanged, 5.4 s against 5.5 s: that card's cost
  is in the bytes, not the calls.

- fcc: a long or pointer comparison in a condition branches on the flags
  `if (a < b)' on two longs or two pointers pushed one operand, staged the
  other, called a runtime routine for a 0 or 1 and tested that.  It now
  subtracts both words in line and branches on the carry, or on N and V
  for a signed long, as a 16-bit comparison already did.  Equality tests
  the two words and branches without building a value.
  
  A pointer is compared whole, bank and offset.  K&R A.7.9: "Pointers to
  objects of the same type (ignoring any qualifiers) may be compared; the
  result depends on the relative locations in the address space of the
  pointed-to objects", and one object may span banks here.
  
  A store to a scalar static in a --libso member took no signedness, so
  `(gsize = maxsize) < 1' in strftime compared signed where the same line
  outside the library compared unsigned.  K&R A.7.17: "The type of an
  assignment expression is that of its left operand".  It carries the
  static's now.  A store through a structure member or an array element
  still yields a signed value whatever the member is.
  
  M46/long_cmp_branch is new.  M38/tcops handed tgetstr a null area and
  read its answer through it; it passes a buffer.  226 goldens are
  regenerated.
  
  At 7 MHz sed s/the/THE/g on a 93 KB file goes from 25.1 s to 20.1 s,
  grep -c from 8.8 s to 7.7 s; tcsh is 383,174 bytes where it was
  396,128.

- fcc: an assignment's value and an unsigned long element keep their signedness
  K&R A.7.17: "The type of an assignment expression is that of its left
  operand, and the value is the value stored in the left operand after
  the assignment has taken place."  Three places lost the unsigned half
  of that type, so `if ((p->len = m) < 1)' and `if (a[i] < 1)' compared
  signed on an unsigned long:
  
  A store through a member, an element or a pointer was built with its
  object's type and no signedness.  build_assign gives each one its
  object's as it is built.
  
  A chain of subscripts on a named or computed base began as signed and
  only a member step corrected it.  build_lvalue_suffixes seeds it from
  the base.
  
  set_arr_read_type set the signedness of a char or int element and not
  of a long one, for an array or a pointer, local or global.
  
  The --libso case the last change handled by itself is now the general
  rule's.  M46/assign_value_type is new: fifteen stores and reads, each
  unsigned one beside a signed twin.
  
  A plain `u = i' still takes its descriptor from its right-hand side.

- libc: malloc grows the break a kilobyte at a time
  A request the free list cannot meet grew the break by exactly its own
  size, so a program building many small objects made one sbrk(2) call per
  allocation.  The break now grows to the next 1024-byte boundary past the
  request and the new span is freed, where it joins a free block ending at
  the old break; the search then takes the request out of it.  This is
  upstream's growth step, 2.11BSD usr/lib/libc/gen/malloc.c:136, "Line up
  on page boundry so we can get the last drip at the end", and that file
  is vendored here beside the line the wrap check already cited.  Where
  the bank ends before the boundary the grow is for the request alone.
  
  tcsh reading a 50-line history file, three starts: 14.18 to 13.58 s in
  MAME at 7 MHz.

- time: a clock read divides only when a slew has taken it out of range
  tod_read normalized the microseconds with a 32-bit divide and a 32-bit
  remainder on every gettimeofday(2).  The fraction converts to less than
  a second, so the sum is out of range only while adjtime(2)'s slew is
  being applied, and the divide is now under that test.  4.3BSD-Reno
  normalizes a timeval the same way, by comparison: kern/kern_time.c:352,
  timevalfix.
  
  tcsh stamps every history entry with time(3); reading a 50-line history
  file, three starts: 13.58 to 13.38 s in MAME at 7 MHz.

- mount: noaccesstime is honored, and the root is mounted with it
  mount(8) accepted noaccesstime and statfs reported it, but nothing in
  the kernel read the flag.  mount(2) now stores MNT_NOATIME with the
  other option flags, which is the list 2.11BSD keeps (sys/ufs_mount.c:99,
  `_MF'), and a read of a file or of a device node leaves the access time
  alone on such a mount, as upstream's rwip does (sys/sys_inode.c:130 and
  :175, `if (!(ip->i_fs->fs_flags & MNT_NOATIME)) ip->i_flag |= IACC;').
  utimes(2) still stores an access time it is given, where upstream drops
  it on such a mount (sys/ufs_fio.c:175).
  
  /etc/rc remounts the root `rw,noaccesstime' and /etc/fstab says the
  same.  Reading or running a file then no longer dirties its inode, so
  update(8)'s sync has an inode block to read and write only for files
  that were changed.  Access times on the root stop advancing; mount -u -o
  accesstime / turns them back on.
  
  Boot to the prompt: 82.0 to 77.4 s in MAME at 7 MHz.  A sync after
  reading six files: 0.42 s less.

- ufs: a whole block of a large read goes straight to the caller's buffer
  A read of 8 KB or more took every block through a cache buffer and then
  copied it out.  ufs_read now maps such a request's whole blocks itself
  and aims the device transfer at the caller's buffer, through a buf
  header of its own, when the cache does not already hold the block; a
  resident block, a hole and a partial block take the path they always
  did.  incore() is exported from vfs.mod for the test.  Requests under
  8 KB are unchanged, so the files stdio and cat read at st_blksize stay
  in the cache, while the loader, dd(1) and tar(1) no longer push 44
  buffers of other files out to read one large one.
  
  This is not upstream's shape: 4.3BSD-Reno's ufs_read has the cache on
  every path.
  
  In MAME at 7 MHz: dd of 383 KB in 16 KB records 6.23 to 5.43 s; boot to
  the prompt 77.8 to 75.2 s; three starts of tcsh 9.18 to 8.58 s.

- fcc: a pointer comparison reads a register-held local and a global in place
  `p < end' with p in an img pair and end a global copied each pointer
  into a far-pointer register and compared the registers: eighteen
  instructions and four width switches for a test that is seven and two.
  The comparison now notes that both registers are free once it has read
  them, and the peephole takes that as the liveness answer it otherwise
  has to find by walking every path, which a loop's back edge defeated.
  The img alias pattern then lets the comparison read the pair, and a new
  pattern does the same for a global's copy: its readers take the
  global's own words and the copy goes, as long as nothing between could
  have stored to the global.  A reader that goes through the register
  keeps its copy.
  
  The comparison is unchanged: the whole address, bank byte and offset,
  as K&R 2nd ed. A.7.9 has it -- "Pointers to objects of the same type
  (ignoring any qualifiers) may be compared; the result depends on the
  relative locations in the address space of the pointed-to objects."
  Equality comparisons still go through the registers.
  
  Fixture M46/ptr_cmp_inplace; 32 goldens regenerated.  sed over a 93 KB
  file 20.08 to 18.08 s, od 9.65 to 9.25 s, grep 7.48 to 7.28 s in MAME
  at 7 MHz.

- fcc: an equality comparison of pointers reads in place, and one with 0 is the truth test
  A condition `p == q' or `p != q' on two pointers reads a register-held
  local and a global where they live, as the relational forms do.  The
  emitter brackets the comparison with two notes, `;__FPRCMP' before its
  first read and `;__FPRDEAD' after its last, and the peephole's alias
  patterns follow a branch that lies between them.
  
  A comparison with a constant 0 is emitted as the pointer's truth test,
  three instructions on the pointer where it lives, with no second
  register built for the constant.  K&R A.7.10: "a pointer may be compared
  to a constant integral expression with value 0, or to a pointer to
  void."  A.6.6: "An integral constant expression with value 0, or such an
  expression cast to type void *, may be converted, by a cast, by
  assignment, or by comparison, to a pointer of any type.  This produces a
  null pointer that is equal to another null pointer of the same type, but
  unequal to any pointer to a function or object."  The truth test counts
  the bank byte, so bank:0000 stays unequal to the null pointer.
  
  The truth test writes the `;__FPRDEAD' note too, so `if (gp)' on a
  global reads the global.
  
  A note no longer names a register that lowering still records as
  holding a local.  `vp = g; if (vp < e) ...; vp->f' loads g into a
  register, stores the local from it, and reuses the register for the
  later `vp->f'; the note called it free after the comparison, the alias
  pattern removed the load, and the use read a register nothing had set.
  The relational form had this since it gained the note.  ir.c now drops
  such a register from the note while lowering, and a comparison whose
  closing note is gone is left alone.
  
  Fixture M46/ptr_eq_inplace covers pointers that differ only in the bank,
  a zero offset in a nonzero bank, each spelling of the null comparison,
  and a frame local used after an equality and a relational comparison.

- update: what is dirty is written a block at a time while the machine is idle
  A disk transfer is synchronous and nothing else runs during one, so
  update(8)'s sync of everything changed in the last thirty seconds stopped
  every process for as long as the writes took.  After a login that was
  0.7 s: a telnet keystroke typed a second after the shell prompt took
  615 ms to echo against a 45 ms median.
  
  update now wakes once a second.  When the machine has been idle for most
  of that second (vm.cp_time) it calls syncstep(2) until nothing is dirty,
  sleeping a clock tick between calls; every thirtieth second it calls
  sync(2) as before, busy or not.
  
  syncstep(2), SYS_SYNCSTEP 134, is FGX's own.  It writes one block of what
  sync(2) would on the mounted UFS filesystems and returns 1, or 0 when
  they are clean: ufs_sync under the new MNT_STEPSYNC control bit writes
  the next delayed block (vflushbuf with B_STEP), else one dirty inode
  (ufs_iflush1), else the superblock, in the order the full walk keeps.
  Device nodes are passed over: every read and write of a terminal stamps
  its node, and a step would rewrite that inode block each second.  They,
  other filesystems, unmounted spindles and the descriptors are left to
  the full sync.

- libc: setpassent rewinds an open password file instead of reopening it
  setpassent() and setpwent() closed and reopened /etc/passwd on every
  call, and getpwnam() and getpwuid() closed it after every search whatever
  setpassent(1) had asked for.  ls -l calls setpassent(1) once for each
  file before it consults its own name cache, so a long listing opened
  /etc/passwd once per file: a path lookup, a stdio buffer and a close each
  time.
  
  They now follow start_pw() in 2.11BSD's lib/libc/gen/getpwent.c, less its
  ndbm half: an open file is rewound, a closed one is opened, setpassent()
  records `stayopen', setpwent() is setpassent(0), and getpwnam() and
  getpwuid() close the file only when stayopen is clear.  As the 2.11BSD
  man page warns, a program that asks for stayopen keeps reading the file
  it opened if the password file is replaced under it.
  
  ls -l /bin >/dev/null at 7 MHz: 5.27 s -> 4.67 s.

- ufs: the directory scan steps over an entry in half the instructions
  ufs_dirscan, the search loop of 4.3BSD-Reno's ufs/ufs_lookup.c, kept its
  position in a block as a signed int and recomputed the end of the
  enclosing 512-byte directory block for every entry with a signed divide
  and multiply by DIRBLKSIZ, which compile to eighteen shifts.  It also
  formed two 32-bit sums an entry, for the previous entry's offset and for
  the end of the last entry in use, and reloaded the buffer's address from
  the buf each time round.
  
  The position, the block end and the record lengths are unsigned now, so
  each bound is one unsigned compare.  The block end is worked out once on
  entering a directory block, by masking.  The previous-entry and
  end-of-use offsets are kept as offsets in the filesystem block and widened
  only where they are stored, and the buffer's address is read once a
  block.  Every check made on an entry is still made, in the same order,
  and the slot search for a create is unchanged.
  
  A lookup in ls's stat pass walks about 21 entries of /bin; it took 5,325
  instructions and takes 2,646.  At 7 MHz: find /usr 14.67 s -> 13.87 s,
  five `ls -s /bin' 13.2 s -> 12.4 s, ls -lR /usr 36.45 s -> 35.65 s.

- ufs: a lookup starts at the entry after the last one found
  A LOOKUP began its scan at the top of the 512-byte directory block that
  held the last name found there, as 4.3BSD-Reno's ufs_lookup does
  (ufs/ufs_lookup.c, `i_diroff = ni_offset &~ (DIRBLKSIZ - 1)').  2.11BSD's
  nc_prevoffset and the i_diroff of 4.4BSD-Lite2, FreeBSD, NetBSD and
  OpenBSD are rounded the same way.  A program that stats a directory's
  names in the order it read them therefore walked half a block of entries
  for each one: about 21 in /bin.
  
  i_diroff now holds the offset of the entry that follows the one found,
  and the scan starts there.  That is the offset FreeBSD's and NetBSD's
  ufs_dirhash.c keep as dh_seqoff, "the offset of the directory entry
  immediately following the last entry that was looked up"; the hash
  itself is not taken.  The offset has to be the start of an entry, and
  two routines move entry boundaries inside a block: ufs_direnter, which
  compacts a block to make room, and ufs_dirremove, which gives a removed
  entry's space to the one before it.  Both round i_diroff down to its
  block first, and a block always starts with an entry.  The second pass
  over the part of the directory before the starting point is unchanged.
  
  This is a departure from Reno that no program can observe: the same
  names are found, and only the order in which entries are examined
  differs.
  
  In ls's stat pass over /bin a lookup examines one entry and the scan
  takes 524 instructions, down from 2,646.  At 7 MHz: find /usr 13.87 s ->
  13.07 s, five `ls -s /bin' 12.4 s -> 11.6 s, ls -lR /usr 35.65 s ->
  34.65 s.

- kernel: an alarm that expires while every task sleeps is delivered
  The clock interrupt only records that a task's alarm has expired; the
  signal is posted, and a blocked task made runnable, by _Sig_AlarmDeliver
  in scheduler context.  swtch called it on the way in.  With every task
  blocked nothing enters swtch: the idle loop woke timer, keyboard, lbolt
  and klog sleepers on each tick but never looked at the alarm flag, so a
  task waiting in sigsuspend for its own alarm slept until some other
  task happened to run.
  
  The idle loop now makes the same check.  2.11BSD's schedcpu calls
  psignal(p, SIGALRM) from the clock (sys/kern_synch.c), which makes the
  sleeper runnable whatever else the machine is doing.

- libc: pause waits for a signal
  pause() was a one-second nanosleep, from before sigpause could block: a
  caller that armed a one-second alarm and paused was racing its own
  alarm, and which finished first depended on where in a tick the two
  calls landed.  A caller with no alarm pending returned after a second
  instead of waiting.
  
  It is now 2.11BSD's lib/libc/compat-4.1/pause.c: sigsuspend with nothing
  blocked.  It returns -1 with errno EINTR once a signal has been
  delivered, and not before.

- libc: qsort moves an element as a block and computes its offsets once
  qsort is a Shellsort, FGX's own, so that sorting needs no recursion.  It
  exchanged two elements a byte at a time in C, multiplied twice to find
  each pair it compared, and halved the gap each pass.
  
  An element out of place is now lifted out with bcopy, the larger ones
  before it each move up one place, and it is set down in the hole: one
  block copy a place where an exchange was three passes over the bytes.
  Elements over 64 bytes, too large to lift out, are exchanged in 64-byte
  pieces.  Offsets are stepped by the element size and the gap's width in
  bytes is multiplied out once a pass.  The gaps are Ciura's (1, 4, 10,
  23, 57, 132, 301, 701), carried on by 2.25 a step.  An array that
  arrives sorted is compared and never written.
  
  The second argument of the comparison may now point at a copy of an
  element rather than into the array, as qsort(3) allows.  2.11BSD's
  lib/libc/gen/qsort.c is a recursive quicksort that also exchanges by
  bytes; it is not taken, the stack being what it is here.
  
  The qsortops fixture gains 200 scrambled ints, 30 records of 70 bytes
  checked to arrive intact, and arrays that start sorted, reversed and all
  equal.
  
  At 7 MHz: five `ls /bin' 5.05 s -> 3.85 s, ls -l /bin >/dev/null 4.47 s
  -> 4.07 s.

- ls: -r reverses the order
  ls -r and ls -rt listed in the same order as ls and ls -t.  2.11BSD's
  ls.c keeps rflg with its char flags, sets it to -1 for -r and multiplies
  the comparison by it.  fcc's plain char is unsigned, which K&R A.4.2
  allows: "Other quantities may be stored into char variables, but the
  available range of values, and especially whether the value is signed,
  is implementation-dependent."  So the flag read back as 255 and the
  sign of the comparison never changed.
  
  rflg is an int, as it is in the Berkeley ls that SunOS 4.1.3 ships
  (usr.bin/ls.c), which declares all these flags int; 2.11BSD packed them
  into chars.  The rest of the file is 2.11BSD's unchanged.

- libc: limits.h gives plain char its real range
  CHAR_MIN and CHAR_MAX were -128 and 127, with a comment saying fcc
  sign-extends a char.  It zero-extends one: plain char is unsigned, so
  the range is 0 to 255.  Nothing in the tree uses either name.

- ufs: an on-disk inode is decoded with one copy and eleven half-swaps
  ufs_idecode read each of a dinode's 21 fields through ufs_dget16 or
  ufs_dget32, a function call for each, to turn the PDP-11 form of the 64
  bytes into this machine's.  The in-core struct dinode has the on-disk
  one's fields at the same offsets, and a 16-bit field needs no
  conversion, so the decode is the copy of the structure followed by the
  exchange of the two halves of each 32-bit field where it lies: di_size
  and the seven block addresses, then the three times.
  
  2.11BSD and Reno read a dinode with a structure assignment (iget:
  `ip->i_ic1 = dp->di_ic1' in sys/ufs_inode.c, `ip->i_din = *dp' in
  ufs/ufs_inode.c), which is right there because a PDP-11 long is laid
  out the way its disk is.  ufs_iencode, the write side, is unchanged.
  
  Decoding was 9.1% of a first lstat of a file and is 3.9%.  fsck, which
  compiles the same file, reads a volume as before.

- vfs: a component's hash is two running sums, with no multiply
  lookup() weighted each byte of a path component by its index, as Reno
  does (`ndp->ni_hash += (unsigned char)*cp * i;', kern/vfs_lookup.c),
  which is a call to the 16-bit multiply routine for every character of
  every path.  The hash now adds each byte into one sum and that sum into
  a second, which weights a byte by the number of bytes from it to the end
  of the name: anagrams still hash apart, which is what the weight is for.
  
  ni_hash is read only to choose the name cache's bucket, so nothing
  outside the cache sees the change.
  
  With the inode decode, at 7 MHz: find /usr 13.07 s -> 12.27 s, 1000
  lstat calls on one path 6.87 s -> 6.47 s.

- libc: printf divides once for each decimal digit
  _doprnt took each decimal digit as `value % 10' and then divided the
  value by 10, two calls to the division routine a digit, 32-bit ones for
  a long that does not fit 16 bits.  The digit is now the value less ten
  times the quotient, formed with two shifts and an add, so each digit
  costs one division.

- libc: fputs copies the string into the buffer in blocks
  fputs called putc for each character, as 2.11BSD's does.  It now copies
  as much of the string as the stream's buffer has room for with bcopy.
  On a line-buffered stream a block ends before the next newline and
  before the byte that would fill the buffer, and putc takes those, so
  the stream is flushed exactly where it was: at each newline and when
  full.  An unbuffered stream is written through the same temporary
  buffer as before.  4.4BSD's fputs is a block write for the same reason
  (lib/libc/stdio/fputs.c, through __sfvwrite).
  
  With the printf change, at 7 MHz: ls -l /bin >/dev/null 4.07 s ->
  3.87 s, ls -l /bin to the console 7.45 s -> 6.85 s, sort of a 93 KB
  file 25.5 s -> 23.3 s.

- libc: fgets takes a line out of the buffer as a block
  fgets called getc for each character, as 2.11BSD's does.  It now does
  what 4.4BSD's lib/libc/stdio/fgets.c does: searches what the buffer
  holds for the newline with memchr and copies up to it in one piece.
  getc is still what refills the buffer, so a stream with nothing
  buffered, an unbuffered one included, is read a character at a time as
  before.  What is returned for a line, a long line, the end of the file
  and a last line with no newline is unchanged.

- kernel: the clock scans the alarm counters only when one is running
  The heartbeat called _Sys_AlarmTickAll on every tick, and it read every
  task's 32-bit alarm counter whether or not any task had asked for an
  alarm: about 1% of the processor at all times.  A word, _kAlarmArmed,
  now says whether a counter may be running.  alarm(2) and setitimer(2)
  raise it when they store one, the heartbeat skips the scan while it is
  zero, and each scan recounts it from the counters it finds running, so
  it falls to zero one tick after the last of them stops or expires
  without a reload.
  
  2.11BSD decrements p_realtimer for every process in schedcpu, once a
  second (sys/kern_synch.c); here the counters are in ticks and the scan
  is sixty times as frequent, which is why skipping it is worth a word.

- kernel: the scheduler picks the next task in one pass
  pick_next went over the task table twice: once to find the best
  priority among the READY tasks, and again from the slot after the last
  one scheduled to find the first task at that priority.  It now makes
  the second walk only, in the same round-robin order, and replaces its
  choice only for a strictly better priority, so among equals the first
  one met still wins and the order tasks take turns in is unchanged.
  Whether a parked user stack can come back is asked only of a task that
  would otherwise replace the choice.
  
  2.11BSD's swtch makes one pass over its run queue (sys/kern_synch.c:
  "search for highest-priority runnable process", `p->p_pri < n').

- kernel: the timer walk waits for the earliest deadline
  With a task asleep in nanosleep or a timed select, every context switch
  and every idle tick walked the whole task table comparing deadlines to
  the clock.  The walk now records the earliest deadline it left pending
  in _kTimerNext, and until the clock reaches it the call is one 32-bit
  compare.  A task that arms a deadline clears _kTimerNext, so the walk
  at the switch its own sleep makes counts it.  A sleeper woken early
  leaves its deadline behind, which costs one walk at that time.
  
  2.11BSD's softclock looks only at the head of its sorted callout list
  (sys/kern_clock.c: `(p1 = calltodo.c_next) == 0 || p1->c_time > 0').

- kernel: wakeup scans a table of sleep channels
  wakeup read the status and the scheduler entry of every task to find
  the ones asleep on a channel.  _Slp_Block, the only place a task
  blocks, now also writes the channel to _slpChanOf, one word a task,
  and wakeup compares the channel against that packed table.  A match is
  confirmed against the task's status and its scheduler entry before
  anything changes, so a word left behind by a task woken some other way
  (its deadline, a signal, select's wake) is discarded and nothing more.
  
  2.11BSD's wakeup walks the one hash chain the channel names and not
  the process table (sys/kern_synch.c, `slpque[HASH(chan)]'); for a
  table of 32 tasks a compare against a packed array costs less than a
  hash.

- kernel: select passes over descriptors no set names
  The scan in select(2) built the wanted bits for every descriptor below
  nfds, from each of the three sets in turn, before finding that most
  were in none of them.  It now forms the union of the requested sets
  once and tests each descriptor against that first.  The result for any
  call is unchanged.
  
  2.11BSD's selscan visits only the set bits (sys/sys_generic.c,
  `while ((j = ffs(bits)) && i + --j < nfd)').

- kernel: the alarm scan runs when the earliest alarm is due
  While any task had an alarm running the heartbeat decremented every
  task's counter on every tick, and update(8) keeps one running at all
  times, so on a booted system the scan never stopped.  The heartbeat
  now counts ticks in _kAlarmLag and scans when the count reaches
  _kAlarmDue, the smallest running counter the last scan saw; the scan
  takes the whole count off each counter.  Between scans a counter reads
  high by the lag, so alarm(2) and setitimer(2) add the lag to what they
  store, setitimer takes it off the remainder it returns, and both clear
  _kAlarmDue so the next tick scans and counts the new timer.  When an
  alarm expires, and what alarm(2) and setitimer(2) return, are
  unchanged.
  
  2.11BSD pays for its timers the same way: softclock looks only at the
  head of a callout list sorted by time (sys/kern_clock.c), and schedcpu
  visits every process's p_realtimer once a second, not once a tick
  (sys/kern_synch.c).

- kernel: nanosleep sleeps on after a signal that takes no action
  A signal posted to a sleeping task makes it runnable whether or not the
  signal will do anything, and nanosleep answered EINTR for any wake that
  came before its deadline.  A signal the task ignores or blocks, or one
  whose default is to do nothing (SIGCHLD, SIGCONT, SIGWINCH, SIGURG),
  therefore ended the sleep: `sleep 4 & kill -CONT $!' returned within a
  second.  nanosleep now takes the sleep's own answer.  If a signal is
  going to act on the task it returns EINTR as before; if none is and the
  deadline has not come, it goes back to sleep for the rest of it.
  
  2.11BSD absorbs such a wake in the kernel the same way: select1
  (sys/sys_generic.c) sleeps with `error = tsleep(&selwait, PSOCK |
  PCATCH, timo);' and follows it with `if (error == 0) goto retry;',
  which tests the deadline and sleeps again.

- libc: sleep is one wait for the whole interval
  sleep(3) called nanosleep once for each second, so a process asleep in
  it ran once a second for as long as it slept.  cron sleeps to the next
  minute this way, and each of its wakes brought its stack and its kernel
  image back into bank 0 over those of whatever shared their addresses:
  with a tcsh logged in over telnet, about 3 KB copied out and back every
  second.
  
  sleep now makes one nanosleep call for the interval, in pieces of 500
  seconds because the call takes 16-bit ticks, and if a signal ends it
  returns the seconds left unslept.  That is 2.11BSD's sleep
  (lib/libc/gen/sleep.c, vendored here), which sleeps in one select and
  "returns the amount of time left unslept if an interrupt occurs".  It
  returned 0 before, having slept on through the signal; a caller that
  wants the whole interval loops on the result, as cron does.
  
  One echo command at a tcsh prompt over telnet, emulator at 7 MHz: 246
  to 241 ms, with the image copying in it down from 6.9 to 4.3 ms.

- vfs: the vnode pool holds a directory listing, and the buffer pool a bank
  A free vnode keeps its inode and its name cache entry until it is
  reused, and `ls -l' takes one for every name it stats.  With 64 vnodes
  a listing of /bin, about 105 names, came round and reclaimed its own
  first entries, so the next listing of the same directory found nothing
  cached: 3.6 s the first time and 3.2 s every time after.  The pool is
  now 160 and repeats take 2.6 s; a first listing is unchanged.
  
  The name cache grows with the pool, as it did, and its hash table goes
  from 16 buckets to 64, Reno's proportion of a bucket for two vnodes
  (nchinit, kern/vfs_cache.c: `(desiredvnodes + 1) * sizeof *nchp / 2').
  The inode hash goes from 16 to 64 with it.  Without the larger tables
  the larger pool made find(1) and `ls -lR' 2 to 3% slower.
  
  The buffer pool goes from 44 blocks to 60, the most one heap block
  holds inside a bank: cp of a 93 KB file and tar of /etc are 5 to 6%
  faster.
  
  The unit fixtures that link both arenas as static arrays in one data
  segment (biocache, specops, vreclaim) define the pool sizes they were
  written for; fsparam.h takes a size that is already defined.

- vfs: a read or write of a character device takes no vnode lock
  vn_read and vn_write locked the vnode for every transfer, and for a
  character device spec_read and spec_write unlocked it again around the
  driver and relocked it after: four lock operations to hold the inode
  across one flag store.  That is 4.3BSD-Reno's shape
  (kern/vfs_vnops.c:204, kern/spec_vnops.c:177-180).  2.11BSD, with no
  vnode layer, does not lock a character device at all:
  
      if ((ip->i_mode&IFMT) != IFCHR)
              ILOCK(ip);
                      -- ino_rw, usr/sys/sys/sys_inode.c:46
  
  vn_read and vn_write now do the same and pass IO_UNLOCKED down, which
  tells spec_read and spec_write there is no lock to give up.  A caller
  that does lock, vn_rdwr, gets the unlock and relock as before.  What a
  read or write of a terminal returns is unchanged.
  
  8000 one-byte writes to a device: 10.2 to 8.0 s in the emulator at
  7 MHz.  200 lines to the console: 5.1 to 4.9 s.

- ufs: the last reference to an untouched inode returns at once
  ufs_inactive locked the inode, called iupdat to find that none of the
  dirty flags was set, and unlocked it, for every vnode whose last
  reference went: once for each name a stat or a listing visits.  A live
  inode with no flag set is not locked and has nothing to write, and it
  now returns before the lock.
  
  4.3BSD-Reno reaches the same end through ILOCK, IUPDAT and IUNLOCK
  (ufs/ufs_inode.c:262-276), where IUPDAT tests the flags inline; here
  each of the three is a call.
  
  1000 lstat calls on a cached name: 6.1 to 5.5 s in the emulator at
  7 MHz.  `ls -lR /usr': 28.9 to 27.7 s.

- libc: setpassent notes the rewind and the next read makes it
  setpassent on a database that is already open rewound it there and
  then, which is a seek.  ls(1) calls setpassent before it looks in its
  own name cache, once for every file in a long listing, so `ls -l' made
  a system call per file to rewind a file it was not going to read.  The
  rewind is now made by getpwent when it next reads an entry.
  
  2.11BSD's start_pw defers it the same way on its ndbm arm
  (`_pw_rewind = 1;', lib/libc/gen/getpwent.c).

- ufsdir: the patch-site table follows the code above it
  src/modules/ufsdir/fnptr_patchsites.s is generated from the module's
  listing and lists where each function-pointer load sits.  The two
  changes before this one moved code in the module, and the sites with
  it; this is the table the build writes for them.

- libc: memchr scans in place
  memchr's loop is a byte scan through [dp],Y, as strlen's is: at most n
  bytes, counted as an unsigned 16-bit number, with the index of the match
  left in Y.  The compiled loop of 4.3BSD-Reno's lib/libc/string/memchr.c
  (`if (*p++ == c) return (p - 1); while (--n != 0)') ran about five times
  as long per byte.  _doprnt calls it for every %.Ns, which ls -l uses for
  the owner, the group and the date of each entry.
  
  Measured in MAME at 7 MHz, ls -l /bin over telnet, eight runs: memchr
  1.6% of the run before and 0.7% after.

- libc: printf copies a run of text, and writes padding, at once
  _doprnt (ported from 4.3BSD-Reno lib/libc/stdio/doprnt.c) put ordinary
  format characters into the buffer one at a time and wrote each pad
  character through putc.  It now takes the shape of 4.4BSD's vfprintf
  (vendor/netbsd-0-9/lib/libc/stdio/vfprintf.c): the format is scanned to
  the next `%' and the run is copied in one bcopy, and padding is one
  memset, when the buffer has the room and the stream is not line buffered.
  A line-buffered or full stream goes through putc as before.  A width or
  precision is read with 4.4BSD's is_digit, `((unsigned)to_digit(c) <= 9)',
  in place of isascii and isdigit.
  
  The cases a format uses most (s, d, a width, -, a precision, l, u, c)
  stand first in the conversion switch.  fcc tests a switch's cases in the
  order they are written, and the walk to `s' passed some thirty others.
  
  Measured in MAME at 7 MHz, ls -l /bin over telnet, median of eight runs,
  with the memchr change before this one: 4.12 s to 3.99 s.
  
  Fixture M37/pfpad pins runs, padding on either side, zero padding,
  precision on strings and numbers, and memchr (oracle 42, cross-checked
  with the host compiler).

- libc: printf's block copy serves a line-buffered stream
  _doprnt's run copy and pad fill stood aside for a line-buffered stream,
  and every character of one went through putc.  A terminal's stdout is
  line buffered, so that was the path of every printf to a console or a
  telnet session.
  
  The copy now serves it too.  A line-buffered stream counts _cnt down from
  zero and holds a character while `-_cnt < _bufsiz' -- putc's own test in
  <stdio.h>, from 2.11BSD -- so a run or a pad that leaves the count inside
  that bound goes in one move, with _cnt and _ptr stepped by its length.  A
  run with a newline in it goes through putc as before, because the newline
  is what writes the line out.
  
  Measured in MAME at 7 MHz, five ps -ax to the console: _doprnt takes a
  quarter fewer samples than the engine before the run copy (141 against
  189).

- ufs: a partly filled block and an unwaited inode are delayed writes
  The write path put every block and every changed inode on the disk at
  once.  It now delays what both upstreams delay.
  
  ufs_write makes 4.3BSD-Reno's three-way choice (ufs/ufs_vnops.c:729-735),
  which is 2.11BSD's in rwip (sys/sys_inode.c:286-299): bwrite under
  IO_SYNC; a block the write filled to its end is written now and marked
  B_AGE; a block it only partly filled is bdwrite.  A program that writes
  a line at a time put the same block on the disk once per line; it now
  goes once.  Directory and symlink writes pass IO_SYNC and are unchanged.
  
  iupdat delays every update its caller does not wait for, Reno's
  `if (waitfor) return (bwrite(bp)); else { bdwrite(bp); return (0); }'
  (ufs/ufs_inode.c:361-366).  It had delayed only an access time.  The
  callers that create, link, rename and truncate pass 1 and still write at
  once.
  
  ufs_inactive no longer forces the device's delayed blocks out at a last
  close; Reno's is `IUPDAT(ip, &time, &time, 0)' and no more
  (ufs/ufs_inode.c:275).
  
  The flush paths follow the data.  ufs_fsync flushes the file's own vnode
  first, Reno's line.  ufs_iflushall does for each in-core inode what
  Reno's ufs_sync does for each vnode of the mount -- vflushbuf if it has
  delayed blocks, then iupdat (ufs/ufs_vfsops.c:570-574).  The stepped sync
  that update(8) makes while the machine is idle writes a file's delayed
  blocks one at a time, before that file's inode.
  
  What a crash loses.  update(8) writes dirty blocks during each second
  the machine is mostly idle and makes a full sync every thirtieth second,
  so the window is a second or two on an idle machine and thirty seconds
  on a busy one, and it holds at most the buffer pool.  Inside it: the
  last partial block of a file being written, and sizes, block pointers,
  link counts and times not yet synced.  A file can come back at its new
  length with old bytes in its last block, as it can on either upstream.
  The volume is left marked not clean and fsck -p repairs the free list at
  the next boot; a machine killed with unsynced writes showed leaked blocks
  and a free count off by one, and no block claimed twice.
  
  Measured in MAME at 7 MHz with update(8) off: 1,100 lines written to a
  file one write each, 15.17 s to 5.37 s.  Whole-block copies are
  unchanged (cp of 93 KB 2.92 s both ways).  The first sync after boot
  takes 0.35 s against 0.12 s for a later one, which is the boot's own
  deferred writes.

- libc: printf's common conversions are an assembly loop
  _doprnt opens each pass of its format loop with an assembly loop that
  writes straight into the stream's buffer.  It takes ordinary characters
  and %s, %c, %d, %i, %u, %ld, %lu and %%, with the - and 0 flags, a
  width, a precision on a string, and a precision on a number, for as long
  as the buffer has room for each whole field.  It stops at the first
  thing it does not take -- any other flag or conversion, a precision of
  zero on a number, a null string, a field that does not fit -- and the C
  engine (4.3BSD-Reno lib/libc/stdio/doprnt.c) does that one, as it does
  every one on a line-buffered or unbuffered stream.  The output is the C
  engine's, byte for byte, including its count of a precision's zeroes
  against the sign.
  
  2.11BSD's own _doprnt is assembly with the same shape
  (usr/lib/libc/pdp/stdio/doprnt.s): copy to the `%', read the
  specification, convert, pad.
  
  A decimal number is written from its first digit by taking each power
  of ten off it, so no conversion divides; the C engine made one 32-bit
  division a digit for a value above 65535.  A string is measured and then
  copied two bytes at a time.
  
  Measured in MAME at 7 MHz, ls -l /bin over telnet, median of eight runs:
  3.99 s to 3.38 s.  _doprnt and the copy and string routines under it
  were 19% of that run and are 10%.  ls formats each line with six
  sprintf calls and thirteen conversions.
  
  Fixture M37/pffast prints some 4,000 combinations of format, value and
  room twice -- through snprintf, which the loop serves, and through a
  line-buffered string, which only the C engine serves -- and requires the
  same bytes and the same count (oracle 42).

- libc: a precision on an integer counts digits
  printf("%.3d", -5) printed -05, and printf("%#.4x", 255) printed 0xff:
  _doprnt took the sign and the 0x prefix off the precision before adding
  its zeroes.  They are -005 and 0x00ff now, which is K&R B1.2: the
  precision is "the number of digits to be printed for an integer (leading
  0s will be added to make up the necessary width)", and section 7.2 calls
  it "the minimum number of digits for an integer".  A sign is not a
  digit.
  
  This departs from the source.  4.3BSD-Reno's doprnt.c computes
  `realsz = dprec > fieldsz ? dprec : fieldsz' with the sign and prefix
  already in fieldsz, and 4.4BSD's vfprintf.c
  (vendor/netbsd-0-9/lib/libc/stdio/vfprintf.c) keeps the line.  The
  2.11BSD patches leave it alone: of the 480, two touch the engine (#69,
  %c of a NUL; #228, the "(null)" string), and #70 works around a
  precision fault in telnet instead of in _doprnt.
  
  Both the C engine and the assembly loop change, so the fixture that
  compares them (M37/pffast) cannot see it; M37/pfpad pins the strings,
  cross-checked with the host compiler.  The callers in src/ and
  toolchain/lib that put a precision on a number -- asctime's %02.2d and
  the curses debug traces' %0.2o -- print no sign or prefix and are
  unchanged.

- tty: the clist copy and scanc are assembly loops
  Two byte loops in the terminal bank were compiled C and ran once for
  every character written to a terminal.
  
  clist_copy, which b_to_q and q_to_b call where upstream calls bcopy,
  moves two bytes at a time through long-indirect pointers.  bcopy is
  assembly on every BSD machine.
  
  scanc, which ttwrite uses to find the next character that needs
  ttyoutput, is 2.11BSD's own loop (usr/sys/pdp/mch_xxx.s:565: fetch the
  byte, index the table, test the mask, count down).  The C here was
  4.3BSD-Reno's version for machines without one (ufs/ufs_subr.c:160).
  
  Both stay C functions with an __asm body.  Their arguments go through
  fcc's staging cells, which lie in the static block the bank already
  saves around the receive interrupt's C, so the interrupt's own b_to_q
  cannot disturb a copy a system call has staged.
  
  Measured in MAME at 7 MHz, ls -l /bin over telnet, median of eight runs:
  3.38 s to 3.20 s.  The terminal bank's share of that run went from
  11.9% to 8.1%; clist_copy from 3.2% to 0.4% and scanc from 2.2% to
  0.9%.

- tty: a clist block is 64 bytes
  CBLOCK is 4.3BSD's 64 (4.3BSD-Reno sys/param.h:107) in place of
  2.11BSD's 32, and NCLIST goes from 64 to 32, so the pool is the same
  2,048 bytes.  A block holds 60 characters where it held 28.
  
  Every block is a turn of b_to_q's loop on the way into a queue and a
  ndqb, a uiomove across two banks and a ndflush on the way out, so a
  stream of output paid for those twice as often as it does now.  The
  PDP-11 kept 32 for its 8 KB clist segment.
  
  The pool holds 1,920 characters where it held 1,792: both ptys at their
  9600-baud high watermark take 22 of the 32 blocks.  A queue that holds
  anything holds a whole block, so a nearly empty queue now pins 64 bytes
  of the pool, not 32.
  
  Measured in MAME at 7 MHz, ls -l /bin over telnet, median of eight runs:
  3.20 s to 3.12 s.

- libc: timesub works in words past one long division
  timesub (toolchain/lib/libc_c/ctime.c; 4.3BSD-Reno lib/libc/gen/ctime.c)
  split a time_t with seven long divisions and found the month by
  subtracting month lengths in a loop of long compares.  Two of the
  divisions were by SECSPERDAY, 86,400, which does not fit a word and so
  took the thirty-two step loop over four memory words.
  
  A time_t lies within 24,855 days of the epoch, so the day count is an
  int, and so are the year walk, the day of the week and the day of the
  year.  SECSPERDAY is 128 * 675: the day count is one long division by
  675 after a shift of 7, and its remainder comes back by a word
  multiply.  The time of day is under 86,400 seconds, so a sixteenth of
  it fits a word and an hour is 16 * 225 seconds; hours, minutes and
  seconds are word divisions.  No month is longer than 31 days, so the
  day of the year shifted right by 5 is the month or the one before it,
  and one compare against a table of month starts (mon_starts) settles
  which.
  
  detzcode stores the four bytes of a zone file's long in place, a long
  in memory being least significant byte first, where it shifted and
  or'ed a long four times.
  
  The results are unchanged: a 16-bit model of the new arithmetic agrees
  with the host calendar over 400,000 random time_t values, the extremes
  and four zone offsets, and tztest A-G and the ctimeops fixture pass.
  
  ls -l /bin over telnet, MAME at 7 MHz, median of 8: 3124.5 -> 2982.7 ms.
  _fcc_long_udiv 2.8% -> 0.4% of the run, timesub 2.2% -> 0.8%.

- telnetd: pty output crosses to the network buffer a run at a time
  telnet()'s loop over the bytes read from the pty (2.11BSD
  libexec/telnetd/telnetd.c, `while (pcc > 0)') moves one byte an
  iteration and tests each for IAC and for a carriage return, through
  pointers held in memory: about 210 cycles a byte, 5.0% of an
  `ls -l /bin' run over telnet.
  
  The loop now finds the next carriage return with memchr, and the next
  IAC before it, and moves what lies ahead of them with bcopy, limited
  to the room left in netobuf.  The byte that stopped a run goes through
  upstream's statements, which double an IAC and follow a bare carriage
  return with a NUL as before.
  
  The stream is unchanged: 11 KB of a binary written to a litout
  terminal, with 99 IACs and 33 bare carriage returns in it, arrives
  byte for byte as it did.
  
  ls -l /bin over telnet, MAME at 7 MHz, median of 8: 2982.7 -> 2851.2 ms.
  telnet() 5.0% -> 0.8% of the run; memchr and bcopy together 1.7% -> 2.9%.

- fcc: constant shifts are inline; long shift routines step by word
  THE RUNTIME.  _fcc_long_shl, _fcc_long_shr and _fcc_long_shru
  (toolchain/lib/fcc_runtime.s) moved one bit a pass over two memory
  words, about 19 cycles a bit.  A count of 16 or more now moves one word
  into the other and shifts only that word, in A; a count of 8 to 15
  first moves three bytes one place; and what is left goes a bit at a
  time with the low word in A.  _fcc_long_shr shifts a negative value as
  its complement, through _fcc_long_shru, and complements the result, so
  the sign-preserving shift has the same steps.  Results are unchanged
  for counts of 0 to 31.
  
  THE COMPILER.  A signed int shifted right by a constant called
  _fcc_shrs16, which loops once a bit, with the count staged through
  _fcc_tmp_b; of 61 such calls in the kernel and libc 55 passed a
  constant.  It is now inline, as a left shift and an unsigned right
  shift already were.  K&R 2nd ed A.7.8 (p.167): "The right shift is
  equivalent to division by 2^E2 if E1 is unsigned or it has a
  nonnegative value; otherwise the result is implementation-defined."
  FGX's choice is _fcc_shrs16's, which keeps the sign, and the inline
  code is that routine's step, CMP #$8000 and ROR, written out; eight
  places at once are XBA and a sign extension of the byte.
  
  A shift count is also recognized as constant when it stands behind
  parentheses, a cast or a macro's arithmetic, where only a bare literal
  was before.  A.7.8 (p.166): "The type of the result is that of the
  promoted left operand", so the count's own type does not enter.  Calls
  to the 16-bit shift routines in the kernel and libc: 88 -> 25.
  
  M37/shiftops folds every long shift count from 0 to 31 over eight
  values into checksums computed on the host, and compares each inline
  signed shift from 1 to 15 with the same shift by a variable.
  
  compress of the bench file, MAME at 7 MHz: 39.15 -> 36.15 s.  The other
  eighteen workloads measured are unchanged within the 0.2 s step.

- fcc: a long operation by a constant is written on the two words
  A long `&', `|', `^', `+' or `-' whose right operand is a constant
  staged the constant in the second-operand cells and called the runtime
  routine: four instructions and a JSR for what is often one.  The
  operation is now written on the two words where they sit
  (emit_long_const_inline): the low word is in A and takes an immediate,
  and the high word is fetched only if the constant changes it.
  `& 0x20L' is an AND and a STZ, `| 0x20L' one ORA, `+ 1L' an ADC and a
  carry into the high word.
  
  The constant is at its own width and sign before it is split, as
  ast_const_int leaves it.  K&R 2nd ed A.7.11 (p.167): "The usual
  arithmetic conversions are performed; the result is the bitwise AND
  function of the operands", so 0xFFFFu clears the high word and -2
  keeps it.
  
  Calls in the kernel and libc: _fcc_long_and 623 -> 67, _fcc_long_or
  385 -> 128, _fcc_long_add 317 -> 135, _fcc_long_sub 109 -> 50.  Those
  left have a variable operand or are compound assignments, which take
  another path.
  
  M37/longopk puts sixteen constants against ten values under the five
  operators, compares each result with the same operation on a variable
  and folds them into a checksum computed on the host.
  
  MAME at 7 MHz: _fcc_long_and 0.8% -> 0.1% of a pipeline's busy time;
  linewrite 5.37 -> 5.17 s, find 9.67 -> 9.47 s, one 0.2 s step each.
  ls -l /bin over telnet, with the shift changes before this one,
  median of 8: 2851.2 -> 2818.9 ms.

- fcc: a product or quotient of two constants is folded
  `BLKSIZE / sizeof (unsigned short)' and the array-count idiom
  `sizeof a / sizeof a[0]' were divided at run time, by _fcc_divs16, on
  every evaluation: build_mul_expr folded a literal against a literal
  and nothing else, and a sizeof is not a literal token.  As a loop
  bound that is a sixteen-step division on every pass; 187 such calls
  stood in the tree, 98 of them one table's count.
  
  An int `*', `/' or `%' whose operands ast_const_int can both evaluate
  is now the constant (ast_fold_mul).  K&R 2nd ed A.7.19 (p.170):
  "Constant expressions may not contain assignments, increment or
  decrement operators, function calls, or comma operators; except in an
  operand of sizeof."  Only nonnegative operands are folded, for which
  the signed and unsigned results agree, so the usual arithmetic
  conversions cannot change the value; a negative operand keeps the
  run-time routine.
  
  M37/sizeofdiv pins the counts, a remainder, a product and the
  negative case.
  
  vi over telnet, MAME at 7 MHz, medians: deleting a line 464 -> 298 ms,
  opening a line 579 -> 449 ms, opening a 24 KB file 6.90 -> 6.63 s.
  elvis's garbage() runs two 512-pass loops bounded by such a
  quotient each time a change is made.

- vi: three loops over a block's characters use memchr and bcopy
  Opening a 24 KB file over telnet took 6.6 s, a fifth of it in
  tmpstart(), and a typed character 115 ms, nearly half of it in
  elvis's own buffer code.  Three routines of elvis 1.7
  (vendor/netbsd-0-9/usr.bin/elvis) walked a block a character at a
  time:
  
  tmpstart() (tmp.c), copying the file into the temp file, examined each
  character three times.  A block that holds no NUL is now taken as read
  instead of being copied onto itself, and its lines are counted by
  memchr from newline to newline.
  
  blkdirty() (blk.c) counts the lines of the changed block on every
  change to the text, so once a keystroke in input mode; it counts them
  the same way.
  
  fetchline() (misc.c) steps over the lines before the one wanted with
  memchr and copies that line out with bcopy.
  
  misc.c and tmp.c become FGX copies, named in tu.list and
  docs/PROVENANCE.md; each is verbatim outside the routine named.
  
  vi over telnet, MAME at 7 MHz, medians: opening the file 6.63 ->
  5.33 s, a typed character 115 -> 100 ms.  Each action sends the same
  number of bytes as before; a file written back unchanged compares
  equal to the original, and one with a line deleted and a line added
  compares equal to sed's and echo's.

- run.py: the MAME machine is selectable, for the ROM 01 IIgs
  FGX_MAME_MACHINE names the machine, apple2gs (ROM 03) unless set;
  apple2gsr1 is the ROM 01 IIgs.  The name is also the directory MAME
  keeps the machine's nvram, saved state and input configuration under,
  so those follow it, and it joins FGX_MAME_RAM in the key a cached
  verdict is filed under.  smoke passes on both machines.
  
  The elastic-memory design records its stage 0 measurements on both
  ROMs at 8 MB and 4 MB, and that the out-of-memory queue is in ROM 03's
  Memory Manager and not in ROM 01's.

- vfs: the buffer cache grows into free memory and gives it back
  The buffer cache was 60 one-kilobyte buffers on any machine, and an
  8 MB machine left 2.8 to 3.9 MB with the Memory Manager unused.  The
  pool bufinit builds is now the cache's floor: past it the cache takes
  a bank at a time from the Memory Manager and gives one back when
  something else wants the memory
  (docs/history/plans/2026-11-30-elastic-memory-design.md, stage 1).
  
  4.3BSD-Reno sizes its pool once, at boot (vax/machdep.c startup():
  "Use 10% of memory for the first 2 Meg, 5% of the remaining memory");
  this follows the later practice of treating free memory as cache.
  
  A cache bank holds 61 buffers and their headers and fills its bank
  exactly.  getnewbuf takes a bank before it gives up a block that may
  be read again (bufgrow).  KSVC_CACHEGRANT (64) answers a bank only
  while the Memory Manager keeps two free beyond it and the block table
  a quarter of its rows, and runs no reclaim.  The hash chains' heads
  become Reno's struct bufhd (sys/buf.h), three members, so there can be
  256 of them.
  
  A bank goes back three ways (bufshrink, the one used longest ago
  first; a bank with a buffer in use stays):
  - Bank_Alloc and _Kmalloc_Big, refused a bank, ask through far slot 85
    (bufreclaim) and claim again until the cache has none to give.  No
    write is made on this path: a bank holding a delayed write waits.
  - vfs_syncstep, which update(8) calls each idle second, passes the
    cache whether the Memory Manager is under two free banks (buftick);
    if so a bank goes back, its delayed writes written first.  ROM 01
    has no out-of-memory queue, so this is the mechanism on both ROMs.
  - buftick also lets a refused grant be asked for again.
  
  ufs_read sent a whole block of a large request straight to its caller,
  which kept file data out of the cache altogether.  It does so now only
  when the cache has no room (bufroomy): at its floor and refused a bank.
  
  M37/biocache grows and shrinks two four-buffer banks: a miss with the
  pool full takes a bank, a refusal is remembered until the tick, the
  bank used longest ago goes back with its delayed write written, a bank
  in use stays, the reclaim path writes nothing, and nothing of a bank
  that went back is left on a list.
  
  MAME at 7 MHz.  ROM 03, 8 MB: 23 cache banks at an idle prompt, 38
  after reading 1.8 MB.  ROM 01, 4 MB: none, and the direct read as
  before.  With 159 KB free, allocations of 128 KB and 256 KB succeed on
  ROM 01 at 6 MB and ROM 03 at 8 MB, and 22 background processes start
  on both.  cat of 585 KB to /dev/null over telnet, repeated: 6.91 s
  each time -> 1.95 s once read.  ls -l /bin over telnet is unchanged.

- vfs: every close of a character device reaches the open count
  spec_open (src/kernel/vfs/spec_vnops.c) reports every open(2) of a
  character device to the device registry, which counts it and runs the
  driver's close when the count returns to zero.  spec_close reported a
  close only when vcount(vp) was 1 -- 4.3BSD-Reno's test in
  kern/spec_vnops.c, "otherwise we only close on last reference", which
  is how Reno finds the last close with no count beside it.  A close that
  found a second reference on the vnode returned early and its count was
  never given back.
  
  telnetd opens its pty slave twice, so after the first telnet session a
  slave was never closed again: ptsclose's work -- ttylclose and ttyclose,
  which flush both queues and clear t_pgrp and t_state -- did not run, and
  the next login found TS_ISOPEN set and the last session's process group
  on the line.
  
  spec_close now reports every close.  The registry's count is 2.11BSD's
  rule (sys/sys_inode.c, closei: "Check that another inode for the same
  device isn't active"), kept across every vnode and descriptor that names
  the device.  A forced close of a vnode still in use (VXLOCK) is counted
  like any other where Reno closes the driver at once; nothing reaches
  that case today.
  
  The specops fixture opens and closes one device vnode twice and counts
  the calls.  Measured in MAME after one telnet session: the pair record's
  slave-open flag and the line's t_state and t_pgrp are zero, where they
  read PTYF_SOPEN, TS_ISOPEN and the dead shell's pid.

- telnetd: the echo option is taken up before login is started
  A telnet login could show the banner and no "login: ".  login was
  running and reading; a name typed blind was echoed and answered with
  "Password:".
  
  telnet() (src/userland/telnetd/telnetd.c; 2.11BSD libexec/telnetd)
  calls dooption(TELOPT_ECHO) after the fork, and dooption sets
  ECHO|CRMOD with TIOCSETP on the master.  A stty by the controller
  discards the slave's output queue -- 2.11BSD sys/tty_pty.c, ptyioctl:
  "IF CONTROLLER STTY THEN MUST FLUSH TO PREVENT A HANG.  ttywflush(tp)
  will hang if there are characters in the outq." -- and kc_ttioctl
  carries that rule.  Upstream the parent reaches the call long before
  login can print.  Here the child of a fork runs first, and a login whose
  text and files come from cache has written its prompt by the time the
  parent runs, so the prompt was in the queue that was thrown away.  It
  showed when a login followed another closely and grew more frequent as
  program starts got faster.
  
  doit() now takes the option up before the fork, so the mode is set
  while the queue is empty; telnet() finds it taken and skips its own
  call.
  4.3BSD-Reno's telnetd keeps upstream's order (telnet(),
  send_will(TELOPT_ECHO, 1), after startslave), so this is FGX's own.
  
  MAME at 7 MHz, twenty pairs of logins, the second of each started as
  the first logs out: no prompt lost, where every earlier run of the
  test lost one within its first six pairs.

- telnetd: output in full flow is gathered before it is fetched
  telnet()'s loop (src/userland/telnetd/telnetd.c; 2.11BSD
  libexec/telnetd) reads the pty whenever select reports it.  Against a
  program that writes a line at a time, that is a turn of the loop every
  scheduling quantum for a line or two: `ls -l /bin' came across in about
  55 reads of 100 bytes, each turn cost the machine some 40 ms, and the
  listing took 5.3 s.  In other sessions the same listing came in 17
  reads of 660 bytes and took 3.8 s, because there telnetd got its turn
  only when the pty's output queue filled.  Which of the two a session
  got was settled when it started, and a login that followed another
  closely got the first about half the time.
  
  Once six reads in a row have each brought 48 bytes or more with nothing
  from the network between, telnetd waits a tenth of a second, or until
  something arrives from the network, before it looks at the pty again
  (PTYRUN, PTYBULK, PTYHOLD).  A screen update is shorter than the run
  and is not held; a wait after every such read made a scripted vi
  session 9% slower, and this one leaves it within 2%.  Upstream has no
  such wait.
  
  Real IIgs, a login started as another logs out, `ls -l /bin', sixteen
  runs: 3.6 to 4.2 s, where eight of sixteen took 5.2 to 5.5 s.  MAME at
  7 MHz: the same test 2.91 to 3.02 s in ten sessions of ten (3.4 s in
  the slow ones before); an ordinary session's `ls -l /bin' 2833 ->
  2793 ms; the echo of a command 203 -> 201 ms.

- vfs: the buffer cache stays at its floor until a crash is understood
  With the cache growing (bufgrow, src/kernel/vfs/vfs_bio.c), one boot
  sequence breaks a later session: after /etc/rc.local runs
  `(tcsh -c true; ls -l /bin; cat /bin/vi) &', a telnet login's
  `tcsh -c true' never returns -- the child is a zombie and the login
  shell does not wake -- and the machine then crashes (flux-gs/fgx#55).
  MAME, ROM 03, 8 MB: 7 of 8 runs with growth on, none of 3 with bufgrow
  answering 0, none of 3 with the cache change taken out.  The reclaim
  hooks and the depth the bank is asked for at were each ruled out by a
  build without them.
  
  BUFGROW is 0: bufgrow answers that no bank is to be had, as it does on
  a machine with no memory to spare, and the cache is bufinit's 61
  buffers.  The growth, shrink and reclaim code stays, and the biocache
  fixture builds it with BUFGROW 1.
  
  What this gives back: a repeated read of a 477 KB file on a IIgs with
  a CFFA3000 is 6.5 s again, where the grown cache answered in 3.0 s.

- kernel: an exec'd vfork child's direct page goes where its range is
  Uimg_DPPtr says where a task's direct page lives: bank 0 while its stack
  range is resident, its home in a swap bank while the range is parked.
  The carve's zero of the page, and exec's stack floor and soft-frame
  seed after it, are written through that answer.  It asked _Uimg_Held,
  which says "bank 0" for every vfork child, because such a child runs on
  its parent's bytes.  That is true of the range it borrows and not of
  the one its exec carves.  When the arena has no free run and the new
  range has to be laid over a task that cannot be parked, Task_AllocStack
  defers it: the image is built in the home and the range is marked
  parked.  For a vfork child all three writes still went to bank 0, at
  the new range's first page, onto whoever was resident there.
  
  A shell run from a shell of the same size cannot be placed clear of its
  parent: tcsh's range is 85 pages of an arena of 165.  When the new range
  started on the parent's own first page, the parent's direct page was
  zeroed under it.  libc's signal trampoline takes the data bank from
  that page, so the parent's SIGCHLD handler then ran against bank 0.
  Either the child was never reaped and the shell slept in sigpause for
  good, or the shell ran into bank 0 and took the machine down, at once
  or when the stuck shell was next woken.
  
  Uimg_DPPtr now goes by the range's own mark, _uiResident, which the
  carve has just set either way; its three callers all ask right after a
  carve.  2.11BSD has no counterpart: the homes are FGX's bank-0 stack
  overlay.
  
  The stray write happened on every such exec.  With the cache at its
  floor the login shell's range began at $3600 and the child's at $6A00,
  so the zero fell on stack the parent was not using.  With the buffer
  cache growing (flux-gs/fgx#55) program loads take the cached read
  path, the ranges fall differently, and both began at $6A00: after a
  boot that runs tcsh, ls and cat in the background, `tcsh -c true' from
  a telnet login shell hung on 7 runs of 8.  With growth off and every
  large read forced through the cache it hung on 11 of 11, and a write
  tap showed bank 0 $6AB8, the parent's data bank cell, stored 00 by the
  carve's zero loop in the child's exec.  With the change the tap shows
  the zero in the child's home, and the same runs pass: 3 of 3 forced,
  and with the cache growing 3 of 3 on ROM 03 and 2 of 2 on ROM 01, in
  the emulator at 7 MHz.

- vfs: the buffer cache grows again
  The cache was held at its 61-buffer floor (4dd3ff7) because a boot that
  ran tcsh, ls and cat in the background left a later login shell unable
  to reap a child shell, and the machine then crashed.  The cache was not
  at fault: an exec'd vfork child's direct page was zeroed in bank 0 and
  not in its home, and the parent's own page was under it when the two
  stack ranges began at the same address, which the change before this
  one corrects.  Growth moves program loads onto the cached read path,
  and that changed where the ranges fell.
  
  vfs_bio.c, its fixture and the design note return to their state before
  the hold.  With both changes that boot passes 3 of 3 on ROM 03 and 2 of
  2 on ROM 01, in the emulator at 7 MHz.

- rc: the login shell, ls and vi are read in at boot
  Stage 2 of the elastic-memory design.  The first use of a program after
  boot paid for reading it from disk while somebody waited.  /etc/rc.local
  now runs, in the background,
  
      (tcsh -c true; ls -l /bin; cat /bin/vi) >/dev/null 2>&1 &
  
  which leaves tcsh's text in the shared-text table, and ls, what
  `ls -l /bin' reads and vi's blocks in the buffer cache.  It is one line
  a site can comment out or add to.  The design's preload call and list
  file are not built: the line gets the same reads done with what the
  system already has.
  
  In the emulator at 7 MHz with 8 MB, by telnet, without and with it:
  
                          ROM 03          ROM 01
      first login         5.5 -> 1.7 s    5.5 -> 1.8 s
      first ls -l /bin    3.7 -> 3.0 s    3.6 -> 2.8 s
      first vi open       5.2 -> 3.4 s
  
  A later login takes 1.1 to 1.3 s and a later vi open 2.5 s either way.
  The telnet port answered five to six seconds later after boot with the
  line, by a probe every five seconds.  On a 4 MB ROM 01 machine, where
  the cache cannot grow, the machine boots and runs with the line and the
  first login is no faster (5.6 s).

- kernel: a refused exec keeps the swap home of its image
  An exec that has to place its stack over other tasks asks for the new
  range's swap home first.  The process already holds one, for the range
  it is standing on, and Uimg_HomeAlloc gave that up before it looked for
  the new one.  When the new one was refused -- no run of free units, no
  bank for another swap bank -- the exec returned ENOMEM to an image with
  no home, and the kernel halted the next time the scheduler had to park
  it:
  
      stk ENOMEM 84p
      uimg: no home for pid 8
      [ system halted ]
  
  Uimg_HomeAlloc now leaves the range it dropped in _ui_obase and
  _ui_opages, and both failure exits of _Uimg_Overlap take a home for it
  again; the units it gave up are still free.
  
  The halt is 2.11BSD's answer to a process that cannot be swapped out:
  swapout() (usr/sys/sys/vm_swap.c) ends in panic("out of swap space")
  when malloc3(swapmap, ...) fails.  The defect has no counterpart there:
  a process in core holds no swap space, swapin() having returned it with
  mfree(swapmap, ...).
  
  Seen on ROM 01 with 4 MB at a second telnet login, and on ROM 03 with
  8 MB at a login made after five nested tcsh had used up the home pool's
  runs of eleven units.  With the change login reports that the shell is
  out of memory and falls back to /bin/sh, and the machine keeps running;
  write taps on _uiHomeBank and _uiHomeBase show the home dropped and
  taken back in the same call.

- telnetd: SIGCHLD is caught before the fork
  doit() sets cleanup as the SIGCHLD handler before it forks.  Upstream's
  telnet() sets it in the parent afterwards (2.11BSD
  usr/libexec/telnetd/telnetd.c, signal(SIGCHLD, cleanup) in telnet()).
  
  The child of a fork runs first here.  One that could not exec login for
  lack of memory wrote "/bin/login: Cannot allocate memory" and exited
  before the parent was back from fork; the signal met its default
  disposition and was dropped, and the parent, which holds the pty's slave
  open and so sees no end of file either, went on serving a session with
  nobody behind it.
  
  Seen on ROM 01 with 4 MB at a second telnet login.  With the change the
  connection is closed.

- kernel: a BRK is its process's signal; no interrupt ends in the Monitor
  A process that ran into a BRK stopped the whole machine with nothing on
  the screen, and so did one interrupt that no handler claimed.  The
  kernel hooks the ROM's interrupt cell at $E10010 and left the rest of
  the ROM's chain as it was.  A BRK comes through the same cell and was
  handled as an interrupt; whatever no source claims leaves the ROM
  through the vector at $03FE, which held the ROM's own value, the
  Monitor.  The Monitor draws on the text page, which is not on the
  screen, uses a zero page that is not its own and waits for a key.
  
  The three cases are 2.11BSD's trap() (usr/sys/pdp/trap.c):
  
      case T_BPTTRAP + USER:
              i = SIGTRAP;
  
      default:
              ...
              printf("trap type %o\n", dev);
              ...
              panic("trap");
  
      case T_RANDOMTRAP:              /* generated by autoconfig */
      case T_RANDOMTRAP + USER:
              printf("Random intr ignored\n");
  
  _KernIrq_Dispatch tells a BRK from an interrupt by V, which the ROM's
  entry stubs set: `SEP #$40' at $C071 for the native BRK vector, `CLV'
  at $C074 for the interrupt vector, in ROM 01 and ROM 03 alike.  In
  emulation mode the B bit of the stacked P decides, as before.  A BRK
  goes to the far bank's _Trap_Brk.  For a process it turns the trap's
  frame to a gate that runs in the process's own context and does
  kill(getpid(), SIGTRAP), as the missing floating point simulator's
  entry does with SIGILL.  For the kernel it records the bank, the
  address and S in the trap cells at $0310, turns the border orange,
  prints `panic: trap at bb/pppp' and halts.  The ROM's break exit is no
  longer taken, and its cell and setup are gone from the core bank.
  
  A COP reaches the ROM's cell at $E10014, which now points at a stub
  that sets V and enters the interrupt's cell, so it takes the same arm.
  
  The vector at $03FE points at four bytes in bank 0 that count the
  interrupt and return, which is what the ROM asks of that routine
  ("return to the built-in interrupt handler by executing an RTI
  instruction", Firmware Reference ch. 8).  vfs_syncstep, which update
  calls each idle second, prints trap()'s line when the count has moved.
  
  Bank 0's own vectors at $FFE4 to $FFFF are set to two entries that do
  what the ROM's stubs do.  The processor reads the ROM's table while I/O
  shadowing is on, which is always; MAME reads a BRK's vector from bank
  0's RAM, where it found zero.
  
  Not as trap(): a handler for SIGTRAP that returns ends the process,
  where trap() resumes it after the instruction; a COP raises SIGTRAP,
  where an EMT is SIGEMT; a BRK in emulation mode is taken as the
  kernel's, whatever was running; and a trap is counted with the
  interrupts in vmstat.  A source that stays asserted with no handler
  still holds the machine, now without the Monitor.
  
  Measured in MAME, ROM 03 with 8 MB, a telnet session:
  
    /testbin/trapme, before: the line is not echoed, no ping, no new
        login; PC $00/0502, bank 0 filled with trap frames
    after: `Trace/BPT trap', status 133, the shell, ping and a new login
        answer; the same for `trapme cop'
    a BRK written over _Sys_GetPid: `panic: trap at 7C/72C3'
    the VGC's one-second interrupt enabled for 100 frames, before: PC
        $FF/CF3B in the ROM, no new login
    after: `Random intr ignored' on the console and in the log, the
        machine answers
  
  The hardware path, through the ROM's vectors, has not been run.
  
  trapquiet runs trapme both ways and expects 133 twice with the trap
  cells still zero.

- kernel: reboot resets the W5100 before the ROM's cold start
  reboot with the interface up printed `[ rebooting ]' and stayed there.
  _Kern_Doboot enters the ROM at PWRUP, which does not pull the slots'
  reset line, so the W5100 kept socket 0 open with its interrupt armed.
  The next frame raised an interrupt the ROM has no handler for, and it
  never got as far as the startup device.
  
  2.11BSD's _doboot (usr/sys/conf/boot/rlboot.s and its siblings)
  executes RESET on its way to the boot block.  That the instruction
  initializes every device on the bus is the PDP-11's definition of it
  and was not read from a source in this tree.
  
  _Dev_Reset in the far bank writes the reset bit of the chip's mode
  register, which closes every socket and clears the interrupt mask.
  _Kern_Doboot calls it after the shutdown sync, with interrupts masked.
  
  Measured in MAME, ROM 03 with 8 MB and other traffic on the guest's
  bridge: `echo /sbin/inetd >>/etc/rc.local; reboot' at the console.
  Before, the CPU is in the ROM at $FF/9B09 five minutes later with the
  interrupt line asserted and no second boot.  After, the second boot
  comes up and a telnet session on it runs clean.  Not run on hardware.

- rc: inetd is started at boot
  /etc/rc.local shipped with inetd's line commented out, so a telnet
  login needed someone at the console after every boot.  The line is on
  now, under the test it already had: only when the network came up.
  
  2.11BSD's rc (usr/etc/rc) starts it with the network and asks nothing:
  
      /usr/sbin/inetd;		echo -n ' inetd'>/dev/console 2>&1
  
  A telnet login is a password sent in the clear, and the image's
  accounts ship with known passwords.  docs/CONFIGURING.md says so, and
  how to turn the daemon off.  ntpd and the hardware modules stay
  commented out.
  
  Measured in MAME with the image's own rc.local and nothing typed at the
  console, one telnet session each: ROM 03 with 8 MB, the port answers
  and the first login takes 2.2 s; ROM 01 with 4 MB, 2.1 s.

- sort: the text space starts after a table of pointers
  sort of a file that began with several hundred empty lines lost most of
  them: /usr/man/cat1/tcsh.1 sorted to 2601 lines, and sorting that output
  gave 1718.
  
  main() divides its space into a table of nlines line pointers followed
  by the text, and placed the text at `(char *)(lspace + nlines)' with
  lspace an `int *'.  That is nlines pointers on the PDP-11, where an int
  and a pointer are the same width, and half of the table here, where a
  pointer is four bytes.  A run of more lines than fit in the half grew
  the table over the text it pointed at.  Empty lines reach that count in
  the least text, two bytes each, which is why a run of them at the start
  of the input showed it and the same lines scattered through a file did
  not.
  
  The text now starts at `(char **)lspace + nlines'.  The sizes computed
  just above already count a pointer per line (`5*(sizeof(char *)/
  sizeof(char))'), so nothing else changes.  This is the one line that
  differs from vendor/2.11BSD/usr/usr.bin/sort.c.
  
  Checked in MAME with the two sorts above: cmp reports no difference and
  the second output has 2601 lines.

- fcc: sizeof takes an operand that begins with a parenthesis
  `sizeof ((a)[0])', which a macro that parenthesizes its argument always
  writes, was refused: "sizeof(expr): only a (struct TAG *) member cast is
  supported".  Inside sizeof's parentheses a second `(' was taken to open
  the member-cast form `((struct TAG *) 0)->field' and nothing else.
  
  K&R A.7.4.8: "The operand is either an expression, which is not
  evaluated, or a parenthesized type name."  A.7.2: "A parenthesized
  expression is a primary expression whose type and value are identical to
  those of the unadorned expression."  So the operand is built as an
  expression and sized from its type, as an operand with an operator in it
  already was, unless the first thing inside the parentheses is `struct'
  or `union'.
  
  A bare name that is the whole operand, `sizeof ((tab))', has its
  parentheses taken off and is sized as the name: an expression node for
  an array carries the pointer it becomes, and A.7.4.8 has "when applied
  to an array, the result is the total number of bytes in the array".
  
  Fixture M37/sizeofparen: element sizes through a parenthesizing macro
  for int, pointer and struct arrays, a parenthesized array and long, a
  member through a parenthesized pointer, and the member-cast form.

- kernel: a device table record is 16 bytes, as its lookups assume
  A block device registered on row 30 or 31 of the device table stopped
  the machine at its first transfer.  With the RAM disk moved to row 31
  the boot ended at the ProDOS mount with "panic: trap at 0A/0000".
  
  The record in include/fs.s added up to 15 bytes under a comment that
  said 16, and the check after it passed anything up to 16.  The table is
  allocated as 32 records, so it was 480 bytes, while every lookup shifts
  the row four times.  Rows 30 and 31 were therefore past the end of the
  allocation: neither zeroed nor owned, and by the time of the mount they
  held another allocation's bytes (process names, in the dump).  The block
  layer read a class there that was neither empty nor RAM and made a
  SmartPort call through whatever the state pointer was.
  
  The pad is now two bytes, the check requires exactly 16, and the table
  is the 512 bytes its 32 rows need.  The RAM disk stays on row 8; the
  notes that kept every driver's rows low are gone.
  
  Checked in MAME, ROM 03, 8 MB, with the RAM disk on row 31 and again on
  row 29: /ram5 mounts, df lists it, and a file written there reads back.

- kernel: the ROM's RAM disk is /dev/ram0 and nothing else
  After a soft reboot the ROM RAM disk had two names.  The ROM keeps the
  disk across a reset, so the SmartPort scan found it on port 5 and gave
  it an sd row ("sd4 at sp2 unit 1: <RAMCARD> RAM disk, 2048 blocks"), and
  ramdisk.mod then adopted the same memory as /dev/ram0.  After power-on
  there was only /dev/ram0: on an 8 MB ROM 03 the ROM does not make the
  disk until the module asks it to, which is after the scan.  Two names
  for one set of blocks are two caches over them.
  
  The scan now leaves a unit alone when its DIB type is $00 and its port
  is slot 5 (Firmware Reference ch. 7: type $00 is the "Apple IIGS Memory
  Expansion Card configured as a RAM disk"), and says where it went:
  
      sp2 unit 1: <RAMCARD> RAM disk, see /dev/ram0
  
  A type $00 unit in any other slot is attached as before.  A memory card
  of that type in slot 5 itself is not reachable as an sd unit.
  
  Checked in MAME, ROM 03, 8 MB: after `reboot' the line above appears,
  ramdisk.mod reports the disk adopted, and /ram5 is mounted from
  /dev/ram0.

- tcsh: the time and nice builtins are linked again
  `time command' in tcsh ran the command and printed nothing, and `time'
  alone and `nice' answered "not available in this build".  sh.time.c was
  one of six translation units left out for code size, with empty
  functions standing in for it; the image has had room for it since the
  segment limit rose to nine code banks.
  
  vendor/2.11BSD/usr/bin/tcsh/sh.time.c is linked unchanged (5,886 bytes
  of tcsh.bin) and its stand-ins are gone from tcsh_trim.c.  It calls
  getrusage(2), which libc declared and did not have; libc now has it,
  filling the structure with zeros as wait3 does, because the kernel does
  not yet hand a child's processor time back to its parent.  2.11BSD's
  getrusage (usr/sys/sys/kern_resource.c) copies out u.u_ru or u.u_cru.
  
  So the elapsed time is measured and the user and system times read 0.0:
  
      # time sleep 2
      0.0u 0.0s 0:01.98 0.0% 0+0io 0ov 0sw
  
  Checked in MAME: the line above, `time ls -l /bin > /dev/null' at
  0:02.53, and `time' alone reporting the shell's own elapsed time.

- kernel: a reaped child's processor time goes to its parent
  wait3(2) zero-filled its rusage, getrusage(2) answered zeros and
  times(3) four zeros, so nothing could say how much processor time a
  command had used.  The heartbeat has charged every tick to the running
  process's TCB all along; the counts stopped there.
  
  2.11BSD (usr/sys/sys/kern_exit.c) sums a process's own time and its
  reaped children's into p_ru at exit, and wait4 copies p_ru out and adds
  it to the parent's u.u_cru; getrusage (kern_resource.c) copies out
  u.u_ru or u.u_cru.  The same is kept in a table in the tty bank
  (src/kernel/tty/kern_ru.s), one row per process: the user and system
  ticks of the children reaped so far, and of the child reaped last.  The
  sum is made when the zombie is reaped, from its TCB and its own row,
  which it keeps until then.
  
  rutime(sel), system call 135, returns one count of the caller's: its
  own, its reaped children's, or the last reaped child's.  libc's
  getrusage, wait3 and times are built on it.  Of a struct rusage only
  ru_utime and ru_stime are kept; the other members stay zero.  A tick is
  taken as 1/60 s.
  
  FGX_TASK_TBL_OFF moves from task.s to include/kernel.s so the tty bank
  can turn a TCB offset into a row.

- time: user and system time are reported
  tcsh's `time' and time(1) print what the kernel now keeps:
  
      # time ls -lR /usr > /dev/null
      8.3u 13.7s 0:21.81 101.2% 0+0io 0ov 0sw
  
      $ /bin/time ls -lR /usr > /dev/null
             22.1 real         8.3 user        13.6 sys
  
  time(1) is vendor/2.11BSD/usr/bin/time.c verbatim again: fork, execvp,
  wait3's rusage and gettimeofday are all there, so the spawn, the tick
  counter and the missing two columns of the earlier port are gone.
  
  tcsh's sh.time.c becomes an FGX copy for one format.  pdeltat() printed
  a timeval's two longs with `%d.%01d'; an int is 16 bits, so the tenths
  were always 0 (the high word of the seconds) and the seconds wrapped at
  65,536.  It is `%ld.%01ld'.
  
  The percentage can pass 100: the shell notes the start time when vfork
  returns, which is after the child's exec, and the child's time includes
  that exec.
  
  Checked in MAME, ROM 03: the two lines above, `time sleep 2' at 0.0u
  0.0s 0:02.00, a command with children of its own (`sh -c "ls; ls"',
  2.2u 2.0s), `time' alone, and sh's `times'.

- kernel: a parked stack's home comes from the kernel heap
  A task whose bank-0 stack range another task is placed over is copied
  out to a home image.  Homes came from a pool of their own: up to four
  banks taken from Bank_Alloc, cut into 2 KB units, first fit.  A tcsh
  range needs eleven units, so five nested tcsh left no run of eleven in
  any of the four banks and the sixth was refused with ENOMEM while the
  machine had megabytes free; and a unit that was free was of use to
  nothing but another home.
  
  Uimg_HomeAlloc now asks Kmalloc for the range's length in bytes and
  Uimg_HomeFree gives it back with Kfree.  The heap takes another bank
  when the ones it holds are full, so the limit is memory, and what a
  home frees is there for any kernel allocation.  The pool's bank table,
  its unit map and the scan are gone; a home's page count is kept where
  its unit count was, for the exec that has to take a dropped home back.
  Both routines keep the heap's direct-page scratch (_libcTmp0 through
  _kmallocResult) across the call, because callers of Task_AllocStack
  and Task_FreeStack hold pointers there.
  
  2.11BSD takes swap space the same way, from one map shared by every
  kind of image: malloc(swapmap, ...) in sys/vm_swap.c, sys/vm_text.c
  and sys/kern_exec.c, first fit in sys/subr_rmap.c.
  
  With fourteen tcsh nested in one telnet session (ROM 03, 8 MB) every
  one starts, a further login gets its shell, and the heap stands at ten
  banks.

- kernel: the heap gives back a bank it has emptied
  The kernel heap takes another bank when the ones it holds are full, and
  kept every one of them for good.  After a burst -- ten nested shells
  whose stack homes fill three more banks -- that memory stayed with the
  heap, out of reach of a process's code and data banks and the program
  cache.
  
  When a Kfree leaves an arena with nothing allocated in it, the arena's
  bank is returned and the table closes over its record
  (_Kmem_DropArena).  A bank the heap claimed from the Memory Manager
  itself is disposed by its block-table row; any other goes to Bank_Free,
  which knows a pool bank from a grant.  The two arenas made at boot are
  kept.  So is an empty arena while interrupts are masked, because the
  Memory Manager is not reentrant; it goes at a later free.  The cells
  the release uses (_shTmp0/1, _kCopyPtr, _kHeapCur) are kept across it,
  so Kfree clobbers what it did before.
  
  An arena's cumulative allocation and free counts go with it, so the
  totals in `vmstat -m' count the arenas that are there.
  
  2.11BSD returns space to the map it came from as soon as it is free:
  mfree() in sys/subr_rmap.c, whose header says "Returning of resources
  may also cause the map to collapse by coalescing two existing segments
  and the returned space into a single segment."
  
  Ten tcsh nested and left, twice over (ROM 03, 8 MB): the heap goes from
  five arenas to eight and back to five each time, and the Memory
  Manager's free space reads 927K, 542K, 926K, 542K, 926K.

- gate: nesthome takes dbgbank's place
  nesthome runs eight tcsh, each waiting on the next, from the console
  shell.  That is more stack than bank 0 holds, so seven of them are
  parked in home images from the kernel heap, about 150 KB, and the heap
  has to take banks for them and return them when the shells exit.  The
  script counts the arena rows of `vmstat -m' before, at the deepest
  shell and after, and the test wants the eighth shell to have run, the
  count to have risen, and the count to be back: 4, 7 and 4 here.  With
  _Kmem_DropArena made a bare return the counts are 4, 7 and 7 and the
  test fails.
  
  dbgbank leaves the gate and stays in the corpus.  It checks that the
  harness's frame-sampled memory regions resolve the bank they name,
  which is a property of the debug plugin and not of the system.  Both
  declare 120 seconds, so the budget stands at 6080 of 6105.

- rc: the warm-up says what it is doing and for how long
  /etc/rc.local reads tcsh, ls and vi into memory at boot.  The job is
  started in the background, but the machine does nothing else while tcsh
  loads, so the console prompt comes later by that long, and the last
  thing on the screen through the pause was `starting system logger'.
  
  A line on the console now names the pause:
  
      reading tcsh, ls and vi into memory (6 seconds on a fast IIgs, 15 or more on a stock one)
  
  The 6 is hardware: on a ROM 03 with a 15.4 MHz TransWarp GS and a
  CFFA3000 the console login comes 6 s after cron's pid file, inetd's
  start included.  The 15 is MAME at 2.8 MHz (ROM 03, 8 MB, SCSI card),
  where rc.local takes 15 s, against 7 s at 7 MHz and 5 s at 7.9 MHz and
  about 1 s at each without the warm-up.  The emulator at 7.9 MHz is
  faster than the hardware at 15.4, so its 2.8 MHz figure is a floor for
  a stock machine, not a measurement of one.
  
  docs/CONFIGURING.md says the same, and that both lines go together.

- kernel: an exec can stop once the image is loaded
  execload() (SYS_EXECLOAD, 136) marks the calling process, and the next
  exec that process makes goes through the whole of the ordinary path --
  the load, the text table, the shared libraries, the stack -- and at the
  commit resumes at _Exec_LoadDone in place of _Task_FirstRun, which
  exits with status 0.  Not one instruction of the image runs.  Its text
  stays in the table with a count of zero, which is where the text of any
  program that has exited stays, so the program's next start finds it
  loaded.
  
  The mark is SEF_EXECLOAD in the task's flags.  A fork child starts
  without it, the commit clears it, and an exec that fails leaves it set
  for the caller to try again or exit.
  
  2.11BSD's exec has one per-process flag that changes what happens to
  the new image: sys/kern_exec.c ends getxfile() with
  `if ((u.u_procp->p_flag & P_TRACED)==0) { ... } else
  psignal(u.u_procp, SIGTRAP);', stopping a traced image before its
  first instruction.  This is that shape with an exit where the stop is.
  
  libc has execload(), declared in <unistd.h>.

- preload: programs are loaded into memory by name
  /sbin/preload [-v] file ... loads each file as exec would and stops
  before it runs: a vfork child calls execload() and execs the file.
  With -v it prints a line for each file when it is done, with the
  file's size and the time the load took:
  
      /bin/tcsh: 378085 bytes, loaded in 4.84 seconds
      /bin/ls: 25376 bytes, loaded in 0.40 seconds
      /bin/vi: 226224 bytes, loaded in 2.94 seconds
  
  Those are MAME at 7 MHz, at boot.  A second preload of vi takes 0.26 s
  and `tcsh -c true' afterwards 0.9 s.  A file exec refuses is reported
  with exec's reason (No such file or directory, Permission denied, Exec
  format error), the rest are still loaded, and the exit status is 1.
  
  /etc/rc.local runs `preload -v /bin/tcsh /bin/ls /bin/vi' on the
  console in place of the line that ran tcsh and ls and read vi through
  cat, and of the message that guessed how long that would take: the
  lines preload prints are the progress report, timed on the machine
  they appear on.  vi's code is now loaded as well as read, which cat
  could not do.  The directory blocks `ls -l /bin' used to leave in the
  buffer cache are no longer read at boot.
  
  Nothing is pinned: preloaded code is given up, least recently used
  first, when processes need the memory.  preload(8) says so.

- rc: each step of the boot is named as it starts
  After `starting system logger' the console said nothing until the
  first program had been preloaded: update, cron and the whole of the
  first load went by behind that one line.
  
  /etc/rc names the standard daemons, and each name goes up before its
  daemon is started:
  
      standard daemons: update cron.
  
  2.11BSD's rc prints that line too, each name after its daemon
  (`update; echo -n ' update'', usr/etc/rc:126-130); 4.3BSD-Reno turned
  the pairs round (`echo -n ' update'; update', etc/rc:121-124), which is
  the order that tells a waiting user what the wait is for.  It is two
  echo commands and not four, an echo here being a program to load.
  
  preload -v prints a file's name when its load starts and finishes the
  line when it is done, where it printed the whole line afterwards; a
  file that is not loaded gets `not loaded' there, and exec's reason on
  the standard error as before.
  
  /etc/rc.local announces inetd as both BSDs' rc.local announce theirs:
  
      starting local daemons: inetd.
  
  The console now reads, from the logger on (MAME, 7 MHz, with a network
  card):
  
      starting system logger
      standard daemons: update cron.
      /bin/tcsh: 378085 bytes, loaded in 4.20 seconds
      /bin/ls: 25376 bytes, loaded in 0.39 seconds
      /bin/vi: 226224 bytes, loaded in 2.48 seconds
      starting local daemons: inetd.

- rc: the preload is announced, and the daemons line is BSD's
  /etc/rc.local prints "preloading programs:" before it runs preload(8), so
  the wait that follows has a heading as well as the name of the program
  being loaded.
  
  The "standard daemons:" line is written as 4.3BSD-Reno's /etc/rc writes
  it: the heading, then each name before its daemon is started, then the
  full stop once the last one is up.

- rc: syslogd is the first of the standard daemons
  The console names syslogd on the "standard daemons:" line with update and
  cron, and the separate "starting system logger" line is gone.  2.11BSD's
  and 4.3BSD-Reno's /etc/rc give the logger a line of its own; here the one
  line names every daemon rc starts, each as it starts.

- modules: a module is one file and one load
  The network stack is loaded as `modload bsdnet' and the ProDOS file system
  as `modload prodos'.  Each was several files in /lib/modules (bsdnetd and
  bsdnet0-3; prodos and prodosw) that had to be loaded together and in order,
  and each printed a `loaded' line of its own.  The console now shows one
  line for each module:
  
      module: bsdnet loaded
      module: prodos loaded
  
  A module too big for one bank is still built as several images.  They are
  build intermediates under build/modparts, and tools/modcat.py writes them
  end to end, in load order, as the module's one file.  modload(8) loads
  every image in a file; an image is its header and the text bytes the
  header counts, so the next header follows the last text byte.  Every image
  but the last carries FGXM_OFF_PART (header byte 36), which the kernel
  loads without a line, and the last carries the module's name.
  
  mount_prodos(8) loads prodos once, so the write half is in memory for a
  read-only mount as well: one more bank than before.  A mount without
  `-o write' is read-only as it was.
  
  /etc/rc and /etc/modload.conf name bsdnet.  The netpartial test is
  removed: a partial set of network images can no longer be asked for.

- kernel: pipes are the kernel's own
  pipe(2) works with no module loaded.  The rings were part of net.mod, so a
  machine that did not load it had no shell pipelines; they are now in the
  kernel image, in the tty bank (src/kernel/tty/pipe.s), entered from the
  core's four stubs through one slot, KTTY_PIPE, with the operation in Y.
  The scratch statics and _AllocPipeTable stay in the core bank as before.
  
  2.11BSD's pipe is part of the kernel and owes nothing to the network code:
  usr/sys/sys/sys_pipe.c, where pipe() allocates an inode and two file
  structures and readp() and writep() move the data.  The rings here are
  FGX's own and are unchanged; what follows 2.11BSD is where they live.
  
  net.mod is now only the socket system calls' entry, 819 bytes of text.
  Its four pipe ops answer EINVAL like the other retired slots.
  
  Booted with neither net nor bsdnet loaded: `echo abc | tr a-c A-C',
  `ls /bin | wc -l' and a three-stage pipeline run; syslogd reports that
  socket(2) is not implemented and the boot goes on to the prompt.
  
  tools/check_far_rtl_calls.py no longer takes an `RTL ; PILECALL' for a
  routine's return: it is a far call through a pushed address, which
  _Net_Uio1 uses to reach uiomove.  The tty bank has 9,618 bytes free.

- modules: the network is the one module bsdnet
  net.mod, the socket system calls' entry, is the first image of the bsdnet
  module file, ahead of the stack's five.  `modload bsdnet' loads the
  network whole and the boot shows one line for it:
  
      module: bsdnet loaded
  
  /etc/rc and /etc/modload.conf no longer name net.  Nothing but sockets
  depends on the module: a machine with no network card can take bsdnet off
  the modload line in /etc/rc.

- tty: a line on any device in the registry is bound
  tty_devbind asks the registry, device by device, which line each
  one is, and binds the line: its device, its output routine, its
  carrier and its default modes.  The loop ran to the tty bank's own
  copy of CHARDEV_MAX, which was 16; the registry holds 32
  (include/chardev.s).  A terminal registered at device 16 or above
  was never asked about, so its line stayed unbound: no device, no
  output routine, and tty_byidx answering NULL for it.
  
  The serial line is such a terminal.  /dev/tty01 registers at
  device 18, and with serial.mod loaded tty_bound[5] read 0; it reads
  19 now.  No session was run over a serial cable.
  
  The copy is 32, vhangup's scan of the registry uses it in place of
  a literal, and check_ntty holds it against include/chardev.s as it
  holds NTTY against include/kernel.s.

- pty: four pairs
  There are four pseudo terminals, /dev/ptyp0 to ptyp3 with their
  slaves /dev/ttyp0 to ttyp3, where there were two.  A telnet session
  holds one, so a third connection was answered "All network ports in
  use", and so was one that arrived while a session that had just
  logged out was still closing its pair.  2.11BSD is configured with
  sixteen (usr/sys/sys/tty_pty.c: `#define NPTY 16', `struct tty
  pt_tty[NPTY]', and `if (minor(dev) >= NPTY) return (ENXIO)' in
  ptsopen and ptcopen); four is what the core bank's remaining room
  pays for, at 39 bytes of its data a pair.
  
  Pairs 0 and 1 are registered by the kernel at boot, as before.
  Pairs 2 and 3 are registered by pty.mod when it loads, at device
  numbers 25 to 28, and their slaves are tty[7] and tty[8]: the module
  registers each device, says which line the slave is, and links the
  pair record, the way serial.mod does for tty01.
  
  - NTTY is 9.  The controlling terminal in a task's flags is four
    bits where it was three, which is fifteen lines; P_SELECT moves to
    $2000 to make room.
  - A pair record holds its master's device index.  A master's ioctl
    reaches its slave's line (ptyioctl, tty_pty.c) by finding its
    record, and ptcwakeup finds a line's record the same way; both
    compared against pairs 0 and 1 by name.
  - KSVC_CDSETTTYIDX records the line's device, which is what /dev/tty
    resolves a session on that line to.  The lines the kernel
    registers had it; a line a module registers did not, the serial
    line among them (#60).  Not run on a serial line.
  - /etc/ttys lists ttyp2 and ttyp3.
  - ptyshell takes the pair to drive, and the test ptypairs runs a
    shell over pairs 2, 3 and 1.
  
  In MAME four telnet sessions were open at once, each on its own
  line, with /dev/tty and a keyboard interrupt working in each, and a
  fifth connection was refused.  Not run on hardware.  The core bank
  has 99 bytes free, from 189.


### Documentation

- A design for caches that use the memory that is free
  The loader claims a fixed 66 banks and the file cache is 60 buffers on
  any machine.  This proposes leaving RAM with the Memory Manager and
  letting the file cache and the program cache grow into what is free and
  give it back first, with the boot-time program preload on top.  It is a
  proposal; nothing in it is built.

- The elastic-memory stages, in the order stage 0 supports
  The 4 MB machine with a RAM disk cannot fork because an idle system's
  process images fill its 34-bank pool, not because of how the boot
  claim is shared, so the smaller claim returns to third place and the
  file cache, which an 8 MB machine has 2.8 to 3.9 MB free for, is
  first.

- Elastic memory stage 3 was measured and not built
  The design note records why: the pool's banks are not idle but hold the
  programs that have exited, a 4 MB machine is short of memory for
  processes and not of a way to share it, and asking the Memory Manager
  before freeing unused programs made no measurable difference with the
  binaries in the file cache.

- The roadmap's performance section, after the launch and I/O work
  The two findings of the 2026-10-23 profile have landed, and the
  section says so.  What is next is listed: tcsh's redraw for every
  character of typeahead, the length of a one-byte terminal read or
  write, and the two open issues.


## [2.3.0] - 2026-11-17

### Changed

- fcc: `inline' is a name unless a declaration follows it
  K&R A.2.4 lists the keywords and `inline' is not among them; its only
  allowance is that "Some implementations also reserve the words fortran
  and asm."  fcc took `inline' as C99's function specifier everywhere, so
  2.11BSD cat.c, which declares `int ... inline;' and assigns `inline = 0;'
  at the start of a statement, was refused with "expected declarator name".
  
  `inline' is now a specifier only when the next token can carry a
  declaration on: an identifier, a type keyword, static, struct, union,
  enum or typedef.  Everywhere else it is an ordinary identifier.
  `static inline int f' and `inline int f' compile as before.
  
  Fixture M40/inline_ident declares, assigns and compares a variable named
  `inline' and returns 42; the previous compiler refuses it.  All 719 fcc
  fixtures pass.

- kernel: fstat on a pipe answers instead of jumping through its FCB
  root_fstat chose vn_stat on `f_type == DTYPE_VNODE' alone.  A descriptor
  the core makes (kdesc_alloc: a pipe end, among others) is DTYPE_VNODE
  provisionally, with an FCB in f_data rather than a vnode, so fstat on
  an unused pipe called vn_stat on that pointer and the machine took a wild
  jump.  `echo hi | cat' with 2.11BSD's cat, which fstats its stdin and
  stdout before reading, brought it down every time.
  
  The vnode test is now `f_ops == &vnops', the one vector vfs_openat
  installs, as _Sys_VnodeFp and ld_fd_is_vnode already decide it; fp_isvn
  is that test, shared by ld_fd_is_vnode and root_fstat.  A descriptor
  that is not a vnode's answers as 4.3BSD-Reno's fstat
  (kern/kern_descrip.c) answers a socket: soo_stat's zeroed buffer.

- head(1), cat(1): the 2.11BSD sources, verbatim
  Both were rewrites that wrote one byte per write(2).  head now is
  vendor/2.11BSD/usr/ucb/head.c, which reads with fgets and writes a line
  per printf/fflush; cat is vendor/2.11BSD/usr/bin/cat.c, with its
  fastcat block copy, stdio for the flag paths, and the fstat
  input-is-output guard the rewrite had dropped.
  
  `head -200' of a man page to the console takes 589 frames, down from
  2,137, at 7 MHz.  The POSIX `-n N' the rewrite accepted is gone, as it
  is upstream; `head -N' is the form.

- ufs: a file's new data block is not zeroed on the disk first
  ufs_bmapx sent every block a file grew by through bmapnew, which
  cleared a buffer and wrote it synchronously before handing back the
  number; ufs_write then wrote the real bytes over it.  Every appended
  block cost two synchronous writes.
  
  2.11BSD's bmap (usr/sys/sys/ufs_bmap.c) allocates a data block with
  `balloc(ip, flags)', cleared only when the caller asks, and writes it
  synchronously only under B_SYNC, which only directories pass, "so they
  never appear with garbage in them on the disk".  Indirect blocks are
  cleared and written synchronously "so that indirect blocks never point
  at garbage".  bmapnew now takes that distinction: indirect blocks and a
  directory's data blocks are zeroed on the platter as before, and a plain
  file's data block comes back as a bare number.  ufs_write and ufs_itrunc
  already clear a fresh partial block in memory, keyed by *freshp, and
  write it themselves.
  
  Copying a 93 KB file takes 313 frames, down from 385; a 93 KB cat to a
  file 325, down from 385.  fsck -n is clean after a 90-file directory and
  the copy.

- fcc: a signed % by a power of two is inlined
  K&R 2nd ed A.7.6 (p.166): "it is always true that (a/b)*b + a%b is
  equal to a."  fcc's signed `/' truncates toward zero, inline and in
  _fcc_divs16 alike, so the remainder takes the dividend's sign, which is
  what _fcc_mods16 returns.  fcc inlined `% 2^k' only for an unsigned
  dividend and sent a signed one to _fcc_mods16, a sixteen-step division
  loop.  2.11BSD libc's isleap, `y % 4' on a signed year inside timesub's
  walk over every year since 1970, made that helper 10.9% of `ls -l /bin'.
  
  The sequence takes |a| & (k-1) and negates it back for a negative
  dividend; -32768 negates to itself and masks to 0, its remainder.  It is
  the same size for every k.  A signed `%' by any other constant now takes
  the constant-libcall node, which picks _fcc_mods16 by signedness: two
  instructions fewer than the general path it used before, and the four
  goldens that moved (M19/uchar_compound, M21/modop, M37/namecache,
  M37/rnd) show exactly that.
  
  Fixture M37/mods_pow2 compares `x % 4' and `x % 512' against the helper
  for every x from -1100 to 1100, checks the A.7.6 identity, and pins
  -32768, 32767 and k = 1; on the machine it returns 42, and an emitter
  that skips the negative arm returns 116.  `ls -l /bin' takes 565 frames,
  down from 613.

- fcc runtime: one division core per width, and short paths for small numbers
  The four 16-bit helpers each carried their own sixteen-step restoring
  loop that shifted the dividend, the remainder and the quotient through
  memory.  They now share _fcc_udiv16, which keeps the remainder in A and
  builds the quotient in the shifted dividend's own cell: about half the
  cycles a step.  A dividend under 256 has eight leading zero bits that
  only shift zeros, so XBA moves the low byte up and the loop runs eight
  steps; printf's digit loop and the date arithmetic divide small numbers
  far more often than large ones.
  
  The 32-bit pair shares _fcc_long_udiv the same way.  A divisor that fits
  a word divides in two word passes, the high word and then the low word
  with the first pass's remainder carried in, which is long division by a
  one-digit divisor in base 65536; a zero high word skips the first pass.
  A wider divisor keeps the 32-step loop.
  
  Both cores were checked against a model of the loop on 3.5 million
  operand pairs before assembly.  Fixtures M37/div16_sweep and
  M37/ldiv_sweep check every path against repeated subtraction, K&R 2nd
  ed A.7.6's "(a/b)*b + a%b is equal to a" and known quotients, signed and
  unsigned, at the ends of each range.  The runtime oracle passes 684/684
  of the fixtures it scored.
  
  `od -c /bin/cat' takes 733 frames, down from 901; `ls -l /bin' 529,
  down from 541.  The shared cores are smaller, too: the far kernel bank
  has 183 bytes free, up from 22.

- fcc peephole: the CLC;ADC -> INC fold checks that V is dead too
  INC does not set the overflow flag, so the fold is sound only where no
  BVC or BVS reads the V an ADC #1 or SBC #1 left.  The comment over
  carry_dead_after said fcc never observes V; fcc's signed compares now
  end SEC ; SBC ; BVC, so that stopped being true.  v_dead_after is the
  second gate.  It is block-local because every BVC/BVS fcc emits, 4,238
  in 424 files, takes V from an ADC, SBC or BIT earlier in its own block.
  
  No fixture's output changes; the case it guards has not been emitted
  yet.  test_peephole covers it.

- fcc peephole: a constant operand is used directly, not through _fcc_tmp_b
  fcc puts the second operand of a 16-bit operation in _fcc_tmp_b even
  when it is a literal, so `c == 10' compiled to
      LDA #10 ; STA _fcc_tmp_b ; TXA ; CMP _fcc_tmp_b
  and a negative literal was negated at run time: `c != -1' loaded 1, then
  EOR #$FFFF and INC, behind a PHA/PLA to keep the left operand.
  
  Three rules take that out.  pat_neg_const loads `-k' directly.
  pat_tmpb_const hands the literal to whatever reads it back -- CMP, SBC,
  ADC, AND, ORA, EOR and the loads -- and drops the store; the load goes
  too when A is overwritten unread, and a PHA/PLA pair left with nothing
  between them goes with it.  pat_tmpb_dead_store drops any other store to
  _fcc_tmp_b that nothing reads.  An immediate operand gives the reader
  the same value and the same flags.  No width change, label, branch or
  other store may sit between the store and the reader.
  
  All three rest on _fcc_tmp_b never being live across a basic block.
  That holds over every fcc-compiled file in the tree -- 23,776 reads in
  381 tool and library files and 3,448 in 45 kernel files, each preceded
  by a store in its own block -- and tmpb_block_local checks it again for
  each unit, which gets none of the rules if any read lacks one.
  
  The tree's fcc output falls from 1,227,029 instructions to 1,197,843,
  and _fcc_tmp_b references from 45,574 to 20,571.  The far and tty
  kernel banks gain 1,322 and 1,805 bytes of room.  Measured at 7 MHz:
  cmp 289 -> 265 frames, sed 2,449 -> 2,353, grep 1,801 -> 1,753,
  od 733 -> 709, ls -l 529 -> 517.  462 goldens moved, each only by these
  rewrites; the runtime oracle passes all 692 fixtures it scores, and
  test_peephole covers each rule and its refusals.

- fcc runtime: the division cores' retired cells go, and the libso self-test counts them
  _fcc_div_rem and _fcc_div_quo held the 16-bit loop's remainder and
  quotient; _fcc_udiv16 keeps the remainder in A and builds the quotient
  in _fcc_div_dvd, so nothing references them and check_libc_data refuses
  them.  fgx_libso's self-test pins the runtime's unit count, now 69 with
  _fcc_udiv16 and _fcc_long_udiv, and _fcc_long_mods reaches
  _fcc_long_udiv through _fcc_long_divs.

- fcc: `*(q)->p = c' stores through (q)->p, not into it
  K&R 2nd ed A.7.2: "A parenthesized expression is a primary expression
  whose type and value are identical to those of the unadorned
  expression."  A.7.3 makes `(q)->p' a postfix expression, A.7.4 makes a
  unary expression `unary-operator cast-expression', and A.7.4.3: "The
  unary * operator denotes indirection, and returns the object or function
  to which its operand points."  So `*(q)->p = c' is `*q->p = c'.
  
  fcc parsed the operand of the `*' as the whole assignment `(q)->p = c':
  a computed base's member chain absorbs a following `=' as a store, and
  nothing told it that it was inside a unary operand.  The `*' then read
  the result and dropped it, and c went into the POINTER.  2.11BSD putc's
  line-buffered arm is `(*(p)->_ptr = (x)) != '\n'', so a terminal's
  stdout overwrote its own buffer pointer with each character.
  
  g_unop_operand is set while a `*''s operand is parsed and turns the
  chain's store absorption off; build_assign clears it for every full
  expression nested inside the operand, so `*(q->p = b) = c' still
  assigns inside its parentheses.  No other fixture's output changes.
  Fixture M37/derefparen covers the statement form, putc's value form, an
  assignment in the operand's parentheses and `*(q)->p++ = c'; the
  previous compiler stores 'x' into q->p.

- libc: stdio is 2.11BSD's -- struct _iobuf, _iob, and getc/putc as macros
  FGX's stdio was its own: an opaque FILE that was a slot in a four-byte
  table, and getc and putc as chains of four or five calls through slot,
  buffer-index and pointer lookups.  The 2026-10-23 profile put that chain
  at 56% of grep, 70% of wc and 76% of tr.
  
  <stdio.h> is now 2.11BSD's (5.3, 3/15/86): struct _iobuf with its
  count, pointer, base and size, the _iob table, and getc, putc, getchar,
  putchar, feof, ferror, fileno and clearerr as macros, so a buffered
  character is a decrement and a load in the caller.  Each stdio routine is
  the upstream file it names in vendor/2.11BSD/usr/lib/libc/stdio/ --
  findiop, filbuf, flsbuf, fopen, fdopen, freopen, fread, fwrite, fgets,
  fputs, gets, puts, getw, putw, ungetc, fseek, ftell, rewind, clearerr,
  setvbuf, setbuf, setbuffer, the printf family -- most of them verbatim in
  the body, and perror is gen/perror.c.  stdout is line-buffered on a
  terminal and fully buffered otherwise, stderr is unbuffered, and a read
  stream is buffered whatever it reads, as upstream's are; getpass
  unbuffers its own stream.  sscanf builds upstream's _IOSTRG FILE, so
  doscan.c reads through getc and ungetc again.
  
  FGX deltas, each forced:
  - _doprnt is the existing formatter, a transcription of 2.11BSD's
    pdp/stdio/doprnt.s; it stages 64 bytes and hands them to the FILE with
    fwrite.  printf returns the count, as 2.11BSD's vfprintf does.
  - An unbuffered stream borrows a 128-byte local buffer in fprintf,
    vfprintf and fputs, not BUFSIZ: the bank-0 stack every process shares.
  - exit still flushes through _lc_flush_hook, which _flsbuf names
    _cleanup, so a program that only calls exit links no stdio.
  - _iob is a C global in libc's per-process core and is libc.so's data
    export in place of stdin, stdout and stderr; findiop's sbuf is pinned
    in the core because _smallbuf's initialiser takes its address.
  - NULL stays ((char *)0) and the functions keep their prototypes.
  - popen is still a stub.
  
  Measured at 7 MHz on a 93 KB file: tr 3,229 -> 925 frames, wc 1,849
  -> 601, grep 1,753 -> 817, sed 2,353 -> 1,453, compress 4,465 -> 3,253.
  od (709 -> 769) and ls -l (517 -> 529) are slightly slower: they print
  through fputs and fputc, which are putc per character on a far FILE
  pointer that fcc rebuilds for every field.  The runtime oracle passes all
  693 fixtures it scores and the MAME suite passes.

- libc: exit, sprintf, vsprintf and popen are 2.11BSD's; stdio borrows BUFSIZ
  exit is vendor/2.11BSD/usr/lib/libc/stdio/exit.c, `_cleanup(); _exit(code);`,
  and crt0 calls exit with main's value, as 2.11BSD's crt0 does.  The flush hook
  that _flsbuf armed and crt0 called is gone, and _exit has its own member, the
  counterpart of pdp/sys/_exit.s.  With per-function linking, a static binary
  that prints shrinks 70 to 154 bytes, one that never prints grows 145, and sh
  grows 1,929.
  
  sprintf and vsprintf are stdio/sprintf.c and vsprintf.c: an _IOSTRG FILE with
  a count of 32767.  sprintf takes its arguments through <stdarg.h>, as printf.c
  does, because <stdio.h> declares it variadic.  snprintf and vsnprintf keep the
  engine's buffer mode.
  
  popen and pclose are vendor/2.11BSD/usr/lib/libc/gen/popen.c, verbatim in the
  body: a pipe, vfork, and /bin/sh -c, with pclose returning the wait status.
  M22/popen reads from a command, writes to one, and checks an exit status.
  
  fprintf, vfprintf and fputs borrow upstream's BUFSIZ buffer for an unbuffered
  stream, where they borrowed 128 bytes.

- fcc: a member of a global at a constant offset is read and written in place
  K&R A.7.3.3: "Thus the expression E1->MOS is the same as (*E1).MOS."
  K&R A.7.3.1: "The expression E1[E2] is identical (by definition) to
  *((E1)+(E2))."  So (&_iob[1])->_cnt is the object at _iob+16, an address
  the assembler knows.  It was built at run time instead: the data bank
  through PHB, the offset through LDA #_iob and an index shifted four times,
  then a copy into _fcc_ptr for each member touched.  <stdio.h>'s getc and
  putc are exactly this shape, on stdin and stdout.
  
  The address of a global now goes into an FPR symbolically, as the global
  and an offset.  A constant index or member offset moves the offset; a
  member load, store or ++/-- through it is LDA/STA _iob+16.  Every other
  use of the register builds it first, keeping A, and a label or branch
  builds it keeping the flags as well, so each path into a join agrees on
  what the register holds.  The ternary builds each arm's register before
  it drops it, since the join reads what the arm left there.  Naming a
  register still symbolic is a compile-time error.
  
  getchar() falls from about 70 instructions to 15 on its fast path; putchar
  from 380 lines of assembly to 172.  Measured in MAME on a 93 KB file:
  tr 925 -> 637 frames, grep 817 -> 697, od 781 -> 697, sed 1453 -> 1333,
  compress 3253 -> 3073.
  
  A dynamically bound program's data sites may now name a member of an
  imported table (_iob+16); ld_bind and fgx_bind move the word a site
  carries by the table's displacement, so test_dyn checks the sites lie
  inside _iob rather than at its first byte.  M37/symfold covers the
  folded forms, a branch inside the index, and a pointer compared as
  unsigned long after one side was passed as a constant address.

- fcc: a big frame's parameters are copied near S; ++/-- through a pointer stays in its register
  A parameter sits above the whole frame, at 6 + FRAMESIZE + its offset from
  S, so one BUFSIZ buffer (fputs, fprintf, vfprintf, and many tools) put every
  parameter beyond n,S's 8-bit reach, on the _fcc_fp path: six instructions an
  access.  K&R A.10.1: "the parameters are understood to be declared just
  after the beginning of the compound statement constituting the function's
  body", and "the arguments are converted as necessary and assigned to the
  parameters".  In such a function each int, char, long or pointer parameter
  gets a frame slot among the scalars, assigned once at entry from where the
  caller pushed it, and is read and written there.
  
  A function whose body takes the address of any parameter keeps them all in
  place, since `&last' is how stdarg and varargs reach the arguments after it;
  the walker dies on a homed parameter's address, so a form the scan misses is
  a compile error.  main keeps its parameters: argc and argv are bound into
  their pushed slots before the entry point.  fputs compiles to 423 lines,
  from about 800.
  
  `p->f++' and `--p->f' read and write the member through the register
  holding p (`LDA [_fcc_fprK]'), instead of first copying it into _fcc_ptr
  through an 8-bit width switch.
  
  The peephole turns a signed comparison with a literal 0 into `CMP #0': the
  subtraction cannot overflow, so `SEC; SBC #0; BVC; EOR #$8000' gave the
  same N and Z.  getc's `--cnt >= 0' is that shape.
  
  New fixture M37/parmhome: each parameter kind read and written across calls
  in a 300-byte frame, a struct-pointer getc loop, and a variadic function
  whose va_start still reaches the argument after its parameter.
  
  Measured in MAME, frames over a 93 KB input: od -c 697 -> 649, wc 601 -> 565,
  grep 697 -> 685, tr 637 -> 625, ls -l 553 -> 541, compress 3,073 -> 3,061.

- fcc: a pointer already in its register is not loaded again; a comparison with 0 is CMP #0
  A walker loads a pointer local into an fpr for each member it reaches, so
  2.11BSD's putc, `--(p)->_cnt >= 0 ? (*(p)->_ptr++ = (x))', loaded p from
  the frame twice, four instructions each time.  While lowering, fcc now
  records which local each fpr was loaded from or stored to, and a second load
  of the same local into the same register is `LDA _fcc_fprK', which leaves A
  holding the offset word as the full load does.  The record is cleared by
  what the lowered text does: a label, call, jump or unknown instruction
  clears it all; a store to _fcc_fprK clears K; a store to a frame slot clears
  that local, or all when no local is named; a `*+N' branch clears it after
  the next op too.  A local whose address is taken or that raw code touches
  is never recorded.  K&R A.7.3.3: "E1->MOS is the same as (*E1).MOS"; the
  member's value is still read through the register every time.
  
  A signed `<' or `>=', or any `==' or `!=', against a literal 0 is now
  `CMP #0' and the branch, without pushing the left side and subtracting:
  A - 0 cannot overflow, so N is the sign.  This replaces the peephole that
  rewrote the subtraction afterwards, whose label stood between the two loads
  above.
  
  The peephole's _fcc_tmp_b rules ran on no unit containing an __asm block,
  libc among them.  An __asm line carries a sentinel label, so a read of
  _fcc_tmp_b inside one already fails the unit's check; the extra refusal
  is gone.
  
  New fixture M37/fprhold: the pointer changed between two member reads by
  assignment, ++, a store through a pointer to it, a call, a joining branch,
  and another pointer loaded into the same register.
  
  Measured in MAME, frames over a 93 KB input: od -c 649 -> 625, wc 565 ->
  541, tr 625 -> 613, ls -l 541 -> 529, sed 1,333 -> 1,321, compress 3,061 ->
  3,049, cmp 277 -> 265.

- fcc: type specifiers in any order; an index that calls keeps its base's bank
  K&R A.8.2: "At most one of the words long or short may be specified
  together with int; the meaning is the same if int is not mentioned ... At
  most one of signed or unsigned may be specified together with int or any of
  its short or long varieties, or with char", and A.8's declaration
  specifiers are a sequence in no order.  `int long v' was refused,
  `(long unsigned *)p' did not parse, and `(long unsigned)x' compiled as a
  SIGNED long: the cast's abstract declarator took `unsigned' as its name.
  4.3BSD-Reno's doprnt.c casts through both.  The specifiers after an int,
  char or long base are now one routine, consume_trailing_specifiers, for a
  declaration and a cast alike.
  
  K&R A.7.3.1: "E1[E2] is identical (by definition) to *((E1)+(E2))".  A
  pointer base's bank waited in _fcc_ptr+2 while the index was evaluated,
  and a function called in the index that reached memory through _fcc_ptr
  left its own bank there: Reno's `digs[__lc_pf_qdiv(_quad, base)]' read
  its digit from bank 0 and %lld printed a NUL.  A read through a local
  pointer and a store through a local or global one now stage the bank
  again from the pointer when the index made a call other than a runtime
  helper (ir_call_since).  A global pointer's read already loads its base
  after the index.
  
  New fixtures: M40/specorder; M37/idxcall, whose callee clobbers _fcc_ptr+2
  through `*q++' and which fails without the fix, read and store alike.

- libc: _doprnt is 4.3BSD-Reno's doprnt.c; snprintf writes through an _IOSTRG FILE
  vendor/4.3BSD-Reno/lib/libc/stdio/doprnt.c (5.39, 6/28/90) replaces the
  transcription of 2.11BSD's doprnt.s.  It writes literal text straight into
  the FILE's buffer and a converted field with one bcopy, where the old
  engine staged its output and handed it over 64 bytes at a time with
  fwrite.  It adds what the transcription lacked: precision on integers,
  the `#', ` ' and `+' flags, `h', `%i', `%n', `%p', width on `%c' and
  "(null)" for a null `%s'.
  
  FGX deltas, each in the file's header:
  - ARG casts a plain int to its basetype.  Upstream's int is 32 bits; here
    `va_arg(argp, int)' into a u_long sign-extended %x of 0xffff to ffffffff.
  - %qd and %lld stay 64-bit (QUADINT, after netbsd-0-9's vfprintf.c),
    divided as four words in place because the pile cannot reach the long
    long runtime.
  - %e, %f and %g call __lc_pf_float with cvt's interface: fltpr.c's ecvt
    and fcvt layout, or ffltpr's `?' in a static program that prints no
    float, as 2.11BSD splits pdp/stdio/fltpr.s from doprnt.s.  cvt is double
    arithmetic, which every printf user would otherwise load.
  - %s uses <string.h>'s memchr: upstream's block-scope `char *memchr()'
    hid the prototype.  memchr is 4.3BSD-Reno's string/memchr.c, its own
    member, with an int count as <string.h>'s other mem functions take.
  
  snprintf and vsnprintf build an _IOSTRG FILE over the caller's buffer as
  2.11BSD's sprintf.c does, its count the room; _flsbuf drops the character
  of a string that has run out (flsbuf.c's one delta), and _doprnt counts
  it, so the answer is the length the whole output would have had.
  
  The engine's statics leave libc's per-process core (200 bytes).  libc.so
  grows 4,940 bytes, to 223,922, most of it fourteen expansions of the
  putc macro; the libcso probe's bank cap rises from 8 KB to 12 KB because
  _doprnt is 10,974 bytes and the cap exists only to spread libc over
  banks.
  
  Measured in MAME: ls -l /bin 529 -> 505 frames.

- fcc: a far branch whose target is in reach is a short one
  fcc emits every conditional jump as `B!cc *+5 ; BRL L' and every
  unconditional one as `BRL L', five and three bytes, and Merlin32 does not
  relax them.  A peephole pass now rewrites the pair as `Bcc L' and the lone
  BRL as `BRA L' when L lies within -128..+127.
  
  The distance is summed from an upper bound on each line's size: a
  DO/ELSE/FIN block counts as its larger arm, a direct-page operand is two
  bytes only for the runtime's own cells, any other symbol is the long form.
  A line the pass cannot size refuses every branch across it, and a branch
  inside the reach of a `*+N' skip keeps its bytes.  Shortening one branch
  only shrinks the distances the others measured, so each pass is sound and
  a second finds what the first enabled.
  
  stack_check.py carried a depth to a label only from a conditional branch.
  After `BRA L' its walk went dead, L restarted at depth 0, and the next PLA
  read as a pull below the frame (ntpd's ntp_proto.c).  An unconditional
  branch now carries its depth too.
  
  36,000 far pairs in the built system: the staged files shrink by 144 KB,
  libc.so by 8,755 bytes, tcsh by 19.7 KB.  One putc expansion is 15 bytes
  smaller.  M37/putcsize is that expansion on both of its store paths.

- fcc: TAX;TXA keeps the TAX; CMP #0 after an op that set N and Z from A goes
  The register allocator homes a push in X, and a push popped at once
  becomes `TAX ; TXA' (13,000 sites).  TXA puts back what A holds and sets N
  and Z as TAX did; fcc never narrows X outside __asm text, so it goes.
  
  A truth test is `CMP #0'.  After an instruction that set N and Z from the
  value it left in A -- a load, a pull, a transfer, logic or arithmetic, with
  only stores and pushes between -- the compare sets the same N and Z, and
  is needed only for the carry.  It goes when the carry is dead on every
  path: written or returned past before anything reads it, following a
  branch that does not read the carry to its label as well as through, BRA
  and BRL to theirs, and both arms of a DO block.  A call, a jump, __asm
  text or a line the walk does not know counts as a read.
  
  Branch relaxation runs before and after, so the walk follows `Bcc L' rather
  than stopping at `*+5'.  The staged files shrink by a further 44.6 KB,
  libc.so by 2,727 bytes; one putc expansion by 8 more.

- fcc: the value of an assignment to a char is the byte stored
  K&R A.7.17: "The type of an assignment expression is that of its left
  operand, and the value is the value stored in the left operand after the
  assignment has taken place."  A char store writes A's low byte and left
  the whole word in A, so `(c = 0x1C1) == 0xC1' was false, and stdio's putc
  -- `(int)(*(unsigned char *)(p)->_ptr++ = (x))' -- returned x rather than
  the byte it wrote.  Every kind of store did it.
  
  walk_expr now masks A after a char store whose value is used.  A
  statement's root and the left operand of a comma (A.7.18: "the value of
  the left expression is discarded") are not, so they cost nothing; an
  expression statement walks through walk_expr_stmt, which also drops a
  pointer result instead of loading its offset.  N_STORE_VAR carries its
  right operand's descriptor, which chained pointer stores read, so the
  type stored comes from its symbol.  fcc's char is unsigned, so the mask
  is the conversion.
  
  M37/charasgval stores 0x1C1 through each kind of store and reads 0xC1.

- fcc: && and || in a condition are branches
  K&R A.7.14: "the first operand is evaluated, including all side effects;
  if it is equal to 0, the value of the expression is 0.  Otherwise, the
  right operand is evaluated" -- and A.7.15 the same for || with "unequal".
  walk_cond_branch fused only comparisons, so `if (a && b)', a loop's
  `a && b' and a ternary's condition built the 0/1 the operator returns as a
  value and then tested it: LDA #1 / BRA / LDA #0 / CMP #0 / B!cc *+5 / BRL.
  Now each operand branches: when either operand decides alone (&& for
  false, || for true) both branch to the target; otherwise the first
  branches past the second.  `!' inverts the sense of its operand's branch.
  
  The staged files shrink by 110.6 KB, libc.so by 6,512 bytes.

- fcc: a pointer register keeps its pointer across a label every path agrees on
  The hold record -- which local pointer each fpr holds while lowering --
  was cleared at every label, so a pointer used on both arms of a ternary or
  an if was loaded from the frame again on each.  A label reached only by
  forward branches that have all been lowered now holds what every one of
  them and the code falling into it agree on.  A label a later branch
  reaches, or that text names (a jump table, a hand-built branch), holds
  nothing, and neither does one an earlier `*+N' skip may land on past its
  fall-through.
  
  The signed compare's overflow fix-up, `BVC L / EOR #$8000 / L', is now a
  branch and a label op instead of text, so the record crosses it too; the
  branch skips only the EOR and is near.

- fcc: ++/-- of a pointer through an fpr yields into that fpr
  `p->q++' read the old pointer's offset into _fcc_tmp_b and its bank into
  _fcc_ptr+2, then bridged both into a fresh fpr with a width change -- the
  same register the address had been in, since the address dies when the
  word is written back.  The result's offset and bank now go straight into
  that register: the bank word is one 16-bit store, the pad byte being
  don't-care.  Ten bytes and a SEP/REP pair less at each, and putc's
  `*(p)->_ptr++' is one.  The staged files shrink by 4.4 KB, libc.so by
  359 bytes.

- fcc: the carry walk follows a far branch pair
  A `B!cc *+5 ; BRL L' pair that relaxation cannot shorten is a branch to L
  and a fall-through past the BRL; the walk that proves a `CMP #0' carry
  dead stopped at the `*+5'.  It now follows both.
  
  The staged files shrink by 6.0 KB, libc.so by 270 bytes.

- fcc: a TAX whose X no path reads goes
  The register allocator homes a pushed value in X with TAX and pops it
  with TXA.  When the pop folds away -- pat_tmpb_const turns
  `TAX; LDA #k; STA _fcc_tmp_b; TXA; AND _fcc_tmp_b` into
  `TAX; AND #k` -- the TAX is left holding a copy nothing reads.  putc's
  `(p)->_flag & _IOLBF` and its `!= '\n'` test each kept one.
  
  pat_dead_tax drops a TAX when N and Z are dead after it and X is dead
  on every path: written (LDX, TAX, TSX, TYX, PLX) before anything reads
  it.  The path walk is the carry's, now dead_on_paths with the effect
  as a parameter (carry_effect, x_effect): it follows conditional
  branches to their labels as well as through, BRA/BRL to theirs, both
  arms of a DO, four branches deep.  A read is TXA, TXY, TXS, STX, PHX,
  CPX, INX, DEX, MVN, MVP, any `,X' operand, a call -- setjmp and
  longjmp take the jmp_buf in X, and FGX2_FARCALL counts as a call -- or
  a return, since a caller may read X after one.  A jump, `__asm' text
  or a line the walk does not know also counts as a read.
  
  Unit tests dead_tax, tax_read_at_label, tax_before_jsr,
  tax_before_setjmp, tax_at_return, tax_indexed and tax_nz_live.  An fcc
  that let FGX2_FARCALL write X fails p33_setjmp_local, jmpbuf_width,
  sigjmpmask and libso_calls under MAME, and the shell hangs at boot.
  
  985 TAX lines leave the goldens.  The staged system is 8,027 bytes
  smaller, libc.so 415, and no file grew.

- fcc: ++/-- of a pointer member reaches the member through Y
  K&R A.7.3.4: "The value of the expression is the value of the operand.
  After the value is noted, the operand is incremented ++ or decremented
  -- by 1."
  
  `p->_ptr++' -- the heart of getc and putc -- walked the lvalue to its
  address by adding the member offset into p's own register
  (LDA fpr; INC; INC; STA fpr) and then read, wrote and reloaded the
  member at offset 0.  emit_lvalue_addr_off is the lvalue walker with
  the final offset left to the caller; emit_lvalue_addr flushes it as
  before.  N_LV_INCDEC_E on a pointer leaf passes it to
  emit_ptr_incdec_into_fpr, which reads the member with LDY #off, writes
  it back with Y unchanged, and reads the bank at off+2.  A sym register
  or a non-pointer leaf flushes the offset as before.
  
  One putc or getc expansion is 3 bytes and about 9 cycles shorter on
  the path that does not flush.  An fcc that stored the new pointer at
  offset 0 instead of through Y fails putcsize and stdioops under MAME.
  
  The staged system is 684 bytes smaller, libc.so 68, and no file grew.

- fcc: a long operation's constant right operand goes straight to the second operand
  K&R A.6.5: "Otherwise, if one operand is long int and the other is
  unsigned int, the effect depends on whether a long int can represent
  all values of an unsigned int; if so, the unsigned int operand is
  converted to long int ... Otherwise, if one operand is long int, the
  other is converted to long int."
  
  `l & 15', `l >>= 4', `l % 10': the left operand was pushed, the
  constant loaded into A and widened by a call to _fcc_long_from_int,
  stashed in the second-operand cells, and the left operand popped back
  -- 20-odd instructions and a call to place a number the compiler
  already knew.  When the right operand of a long binary operator or of
  a long `op=' is an integer constant (ast_const_int, which also folds
  constant expressions such as `1L << (2-1)'), emit_stage_long_b writes
  it to _fcc_long_b_lo/_hi through X, widened at its own type: an
  unsigned int zero-extends, an int sign-extends, a long is taken whole.
  The left operand stays in A:_fcc_long_hi throughout.
  
  Fixture M37/longconst exercises a zero-extended mask (0xFFFF), a
  sign-extended one (-1), `l + -2', a shift, division and remainder by
  a constant, and the compound `-=', `|=', `<<=' and `^='.  An fcc that
  kept only the low byte of the high word returns 16 instead of 42.
  
  The staged system is 57,236 bytes smaller, libc.so 2,127, and no file
  grew.

- libc: printf's digits are 4.4BSD's, and a decimal that fits a word divides as one
  Reno's _doprnt took every digit with `_ulong % base' and `_ulong /=
  base': two 32-bit runtime divisions per digit, whatever the base and
  whatever the size of the value.  Profiled under MAME, a printf loop
  spent 23% of its time in _fcc_long_udiv and its callers.
  
  The digits are now 4.4BSD's, from netbsd-0-9's
  lib/libc/stdio/vfprintf.c (5.50 12/16/92), vendored from examples/ as
  doprnt's %q already drew on it: "unsigned mod by a constant is easier
  than that by a variable; hence this switch" -- octal by `& 7' and
  `>>= 3', hex by `& 15' and `>>= 4', and decimal by a loop that leaves
  the last digit undivided ("many numbers are 1 digit").  FGX's delta:
  a decimal value divides as a long only while it is wider than 16 bits,
  and the rest of its digits come from u_int division, the machine's
  word.
  
  Fixture M37/pfdigits checks %d, %u, %ld, %lu, %o, %#o, %lo, %x, %X,
  %#lx, widths, precision and %.0d of 0, either side of 65536.  A libc
  whose word path started at 0x1ffff instead of 0xffff returns 30
  instead of 42.

- libc: bcopy moves a word at a time, in the direction an overlap needs
  bcopy was a C byte loop -- about thirty instructions a byte once
  compiled, behind a 32-bit compare of the two pointers -- and stdio
  calls it for every buffered run: _doprnt's digits and strings, fread
  and fwrite.  It was 8% of a printf loop under MAME.
  
  It is now inline asm through [dp],Y, as memcpy beside it is, with the
  shape of 4.3BSD-Reno's lib/libc/string/bcopy.c: going forward, whole
  words and then the trailing byte; going backward, the end byte first
  and then the words; nothing when the length is 0 or the two are the
  same.  Forward is taken when dst is below src or the two are in
  different banks.  Every word is read before the store that could
  overwrite it.  memcpy's own loop runs backward but takes its odd byte
  last, which a copy one byte up would read after overwriting it, so
  bcopy keeps its own.  A negative length copies nothing, as before.
  
  Fixture M37/bcopyovl copies one byte up and one byte down at odd and
  even lengths, apart, in place, a single byte, and lengths 0 and -1,
  each against a byte loop through a temporary.  A bcopy that took the
  odd byte last going backward returns 36 instead of 42.
  
  With the two changes before it (the long constant operand in fcc and
  the digits), a printf loop is 21% faster, 505 to 397 frames.  These
  two libc changes make libc.so 310 bytes larger and the 19 statically
  linked programs about 300 bytes each.

- fcc: a function that calls others keeps its loop-hot locals in a callee-saved direct-page band
  fcc promotes hot locals to direct-page slots, $C0-$DF, where a pointer
  is dereferenced in place (`LDA [_fcc_img3]') instead of being copied
  out of its stack slot on every use.  Any C function may reuse those
  slots, so only a function that calls none could hold a value there:
  the promotion was whole-function and stopped at the first call, and
  every loop with a putc, a strcmp or a callback in it kept its locals on
  the stack.
  
  $78-$97, _fcc_img16.._fcc_img31, is now callee-saved.  A function that
  calls another C function promotes its loop-hot locals there -- pointers
  first, as they gain the most, then longs, then int and char locals
  weighted as two loop accesses -- and keeps the leaf promotion of its
  call-free loops in $C0-$DF.  Its prologue pushes the caller's words
  after _fcc_fb (`PEI _fcc_img16'...), FRAMESIZE counts the pushes so a
  parameter's `n+FRAMESIZE,S' still reaches it, and the SBC and ADC that
  allocate and free the locals leave them out.  The epilogue pulls them
  back once the locals are freed; with more than one return, each frees
  its locals and branches to one shared tail, <fn>_bandx, so the pulls
  are not copied per return.  The prologue, epilogue and FRAMESIZE lines
  are tagged when recorded and rewritten by ir_band_frame once the
  promotion knows how many words it used, so a function that uses none
  emits exactly what it did.
  
  A longjmp skips the epilogues between it and its setjmp.  2.11BSD's
  pdp/gen/setjmp.s restores r2-r4 by rolling those frames back, which
  needs frames that record what they saved; 4.3BSD-Reno's
  i386/gen/setjmp.s saves ebx, esi, edi and ebp in the jmp_buf instead,
  and that is what this does: setjmp copies the band to jmp_buf
  +16..+47 and longjmp copies it back, so jmp_buf is 48 bytes.  K&R B.8:
  "Accessible objects have the values they had at the time longjmp was
  called, except that non-volatile automatic variables in the function
  calling setjmp become undefined if they were changed after the setjmp
  call."
  
  Kernel and module C run on another direct page and do not use the
  band.  Nor does a recursive function -- a soft-frame cycle member or a
  self-recursive one: its saves would repeat at every level, on the
  hardware stack a soft frame exists to spare.  A first cut that let
  them in cut bsh's sourced-script depth from 218 commands to 43.  gen_fcc_dp.py keeps its names in fcc_dp.s for the fpsim module,
  whose softdouble runs on the calling task's page, and leaves them out
  of the context switch's save range.  stack_check.py reads the
  `#<fn>_FRAMESIZE-<n>' teardown and the shared tail, with a self-test
  case.  docs/userland-abi.md records the convention.
  
  Fixture M37/dpband nests band users through calls and recursion and
  reads a function's band locals after a longjmp has skipped a deeper
  function's epilogue.  An fcc that pulled the words back in the wrong
  order fails it under MAME, and so does a libc whose longjmp leaves the
  band alone (30 instead of 42).
  
  MAME frames: grep 649 -> 553, sed 1285 -> 1165, cmp 253 -> 229, ls
  457 -> 445, od 553 -> 541, compress 2797 -> 2749; tr, wc and a printf
  loop unchanged, their hot pointers being struct pointers, which the
  promotion does not take.  The staged system is 10.3 KB smaller and
  libc.so 911 bytes; 85 files grew.

- fcc: a fn-ptr struct field takes any null pointer constant
  A function-pointer field in a struct initializer accepted only a bare 0.
  FGX's NULL, ((char *)0), and (void *)0 stopped the compile with "fn-ptr
  field init: need function name or 0". FreeBSD ee's menu tables fill their
  unused handlers with NULL.
  
  K&R A.6.6: "An integral constant expression with value 0, or such an
  expression cast to type void *, may be converted, by a cast, by
  assignment, or by comparison, to a pointer of any type."
  
  The field now uses the same null test as the neighboring data-pointer
  arm (field_init_is_null), so (void *)0, ((char *)0) and (MARK (*)())0
  all initialize the field to null. ((char *)0) is accepted as the data
  pointer arm already accepts it; strictly it is not a null pointer
  constant, and FGX's NULL has that form so that an argument passed to an
  unprototyped function is a full 4-byte pointer.
  
  M22/fnptr_null covers NULL and (void *)0 beside a named function.

- curses: keypad mode, after NetBSD 1.5
  keypad(win, TRUE) makes wgetch return a KEY_ value for a key whose
  termcap sequence arrives whole: ku kd kl kr kh and k0-k9, which 4.3BSD
  curses already reads into KU..K9 at setterm. The values and the KEY_
  names are NetBSD 1.5's (lib/libcurses/curses.h); keypad() is its
  keypad.c, with 4.3BSD names (the _KEYPAD flag in _flags, KS, _putchar).
  
  wgetch follows NetBSD 1.5's inkey() in getch.c: bytes that begin a
  sequence but stop matching, or do not finish before the inter-key delay,
  come back one at a time, matched again from the start, so a lone ESC is
  ESC. Two departures: the sequences are matched against the table
  directly rather than built into keymaps (at most fifteen, three bytes
  each on the console), and the delay is a 0.2 s select(2) on the
  terminal, 2.11BSD's tty having no termios VMIN/VTIME. wgetch now returns
  an int.
  
  Two System V names ee calls, which 4.3BSD curses lacks:
  - fixterm(): FreeBSD 2.2.8 ncurses defines it as reset_prog_mode().
    4.3BSD curses saves no program mode, so it re-applies the modes _tty
    holds, and the caller sets the rest with raw(), noecho() and nonl().
  - wnoutrefresh(win): NetBSD 1.5 copies the window to a virtual screen
    for a later doupdate(). 4.3BSD curses has no virtual screen, so the
    window is refreshed at once.
  
  The NetBSD 1.5 sources are vendored under vendor/netbsd-1-5.

- ld: a program file too big for a bank is packed function by function
  A program built from one .c whose code exceeds 64 KB could not link:
  fgx_pack places translation units, and a single one larger than a bank
  has nowhere to go. FreeBSD ee is 118 KB of C in one file.
  
  fcc --sections already marks each function as its own unit, and every
  call between functions is an FGX2_FARCALL the linker resolves across
  segments, so a function in another bank is reached the way a function
  in another file is. fgx_pack.split_code writes the file's main section
  for segment 0 and every other section as its own pack unit, each with
  the file's header and an FGX2_RELOC_COUNT of its own rows, which fgx_ld
  checks per file. fgx_dyn takes it as --split; the manifest key "split"
  compiles the entry file with --sections and links with --split.
  fgx_pack's self-test covers the split and each piece's row count.

- ee: the easy editor, from FreeBSD 2.2.8
  ee(1) by Hugh Mahon, FreeBSD 2.2.8 usr.bin/ee: a modeless screen editor
  with its key help on screen and an ESC menu for saving, searching and
  leaving, for someone who does not want vi. It builds from the vendored
  ee.c unchanged, against the 2.11BSD curses with keypad mode, with
  FreeBSD's Makefile defines less HAS_NCURSES and SLCT_HDR and with
  NO_CATGETS, FGX having no message catalogs. Its 118 KB of C links as
  one file split across two code banks.
  
  /bin/ree is a hard link to it, as upstream's Makefile installs it
  (LINKS=${BINDIR}/ee ${BINDIR}/ree), ee.c giving argv[0] "ree" its
  restricted mode. The man page is formatted from ee.1 with mandoc, with
  a BUGS section for what FGX does not have: message catalogs, lp, spell
  and ispell, and keys beyond what termcap lists.
  
  ee.c is distributed under the Artistic license, vendored beside it as
  doc/Artistic.

- fcc: signedness, pointer width and branch fixes from the SOMI port
  Fixes found porting Secret of Monkey Island, mostly unsigned and signed
  char handling against fcc's AND #$00FF zero-extension.
  
  - A pointer's is_unsigned marks its POINTEE, in every way of reading
    through it: p[i], *(p+i), an array's decayed name, a pointer element.
    The index's signedness was used, or none, so an unsigned short read
    through a pointer and widened to long sign-extended $F248 to
    $FFFFF248. K&R A.7.3.1: "The expression E1[E2] is identical (by
    definition) to *((E1)+(E2))." Pointer minus pointer is a signed int.
  - An assignment's value carries its target's signedness. K&R A.7.17:
    "The type of an assignment expression is that of its left operand."
  - A relational comparison of two pointers compares bank:offset as an
    unsigned long. K&R A.7.9: the result "depends on the relative
    locations in the address space of the pointed-to objects"; one object
    may span banks, and the offset words alone put $09:0003 below
    $08:FF00.
  - A pointer converted to long, or passed where a long is read, masks the
    pad byte: a pointer store writes offset and bank only, so the fourth
    byte holds whatever the slot held ($55E1191C for a Memory Manager
    handle at $E1:191C).
  - An int stored into a pointer element writes all four bytes. A word
    store left the bank of a "null" entry as stale memory had it.
  - An unsigned int constant in a constant expression zero-extends. K&R
    A.2.5.1: "An integer constant may be suffixed by the letter u or U, to
    specify that it is unsigned."
  - A typedef takes one pointer derivation per '*' and a long base:
    `typedef void **Handle'. K&R A.8.9: "A typedef declaration attributes
    a type to each name among its declarators in the usual way."
  - --signed-char: a char not declared unsigned holds -128..127, folded by
    (v ^ $80) - $80. K&R A.4.2: "whether the value is signed, is
    implementation-dependent." Off by default.
  - The peephole that deletes a BRL to the next label also deletes a
    far conditional `B?? *+5' skipping it: with the BRL gone, the skip
    landed three bytes past the label, mid-instruction.
  - _fcc_long_from_int sets N from A before its BPL, as callers may load
    X between.

- fcc: the SOMI fixes on the current pointer registers and char stores
  Two places where those fixes meet code they were not written against.
  
  A relational pointer comparison reads each operand's bank word directly,
  and a symbolic register (`&_iob[NSTATIC]', from the stdio port) has no
  bank word until it is built: compiling libc's findiop.c stopped with
  "fcc-fpr: a symbolic register named before it was built". Both operands
  are built first, as the pointer-to-long cast already does.
  
  --signed-char folded a char value only when the expression type was
  char. A store to a plain variable (N_STORE_VAR) carries its right-hand
  side's type, so `(d = 0xFF) == -1' compared 255. The fold now takes a
  store's object type and signedness from store_object_type, as the
  A.7.17 truncation beside it does, and skips a store whose value is
  discarded. K&R A.7.17: "the value is the value stored in the left
  operand after the assignment has taken place."

- fcc: regression fixtures for the SOMI fixes
  One fixture per behavior, each returning 42. Built with the compiler
  before these fixes, seven of the eight fail in MAME and the eighth does
  not compile: asg_unsigned returns 0, bra_next 255, ptee_unsigned 32,
  ptr_elem0 22, ptr_relbank 0, uconst_long 0, and typedef_pp is refused
  ("bad typedef pointer base"). M43 compiles with --signed-char, an option
  the earlier compiler does not have.
  
  bra_next is the shape tcsh's ed.refresh.c already hit: `if (a < b) { }'
  left `BPL *+5' with its BRL deleted, jumping three bytes past the label
  in the shipped tcsh.
  
  The pad-byte masking has no fixture: whether a stale pad reaches a long
  depends on what the pointer register held before, which a fixture
  cannot set.

- fcc: goldens and fn-ptr patch sites for the SOMI fixes
  Fifteen goldens move, each with the change that moves it: the bank
  byte masked to its low half where a pointer becomes a long (longptr,
  longptr_impl, ptrlong_cast, sigsptrlong, stdcells, sysc, wait3ops,
  ptrinit_const, symfold) and relational pointer comparisons made on the
  whole address (ptr_cmp, gptr_heap, tar_ctor, biocache, specops,
  vreclaim). The kernel and module fn-ptr patch-site tables are
  regenerated for the code addresses that moved with them.

- fcc: five statement and initializer forms K&R allows
  return takes the comma level.  A.9.6 gives "return expression(opt);",
  and an expression is A.7.18's "expression , assignment-expression", so
  `return (*s)++, 40;' parses; it stopped at the comma before.
  
  A parenthesized expression statement may end in a void comma operand.
  A.7.18: "The type and value of the result are the type and value of
  the right operand", so `(x), set(42);' is a void expression used as a
  statement, where its value is discarded.  It now goes through the same
  statement builder as an unparenthesized comma statement.
  
  A statement may begin with a constant or a unary operator.  A.9.2:
  "expression-statement: expression(opt);".  A debug macro that expands
  to a constant leaves `0;', which was "expected statement".
  
  A pointer field initializer takes constant subscripts.  A.7.19: "the
  unary & operator may be applied to external or static objects, and to
  external and static arrays subscripted with a constant expression".
  `&g.s[2]' and `&g.c[2].v' in a struct initializer become g+offset; a
  member path alone was accepted before.
  
  A function-pointer member reached by `.' and then `->' is callable.
  A.7.3.2: the postfix expression "must be of type ``pointer to function
  returning T,'' for some type T, and the value of the function call has
  type T."  `pack.who->func(30, 10)' and `(pack.who->func)(1, 1)' carry
  the member's signature through the chain to the call.
  
  Fixtures (M44): return_comma, paren_comma_void, const_stmt,
  sfld_subscript, fnptr_chain_call.  Each is refused by the previous fcc
  and returns 42 in MAME.

- fcc: a diagnostic on a macro-expanded token names the macro's use
  A macro body is tokenized from its #define text on its own, so every
  body token carried a line and column in that text, and an error found
  at one was reported as file.c:1:1, wherever the macro was used.  An
  expansion frame now records the location of the name that invoked it
  and gives it to each token it hands out, as cpp reports expansions.
  The invoking name has already been stamped when it came from an outer
  body, so a nested expansion reports the outermost use.  Argument spans
  keep their tokens' own locations.
  
  K&R Appendix A says nothing about diagnostic locations; this follows
  cpp.  Only token locations change: all 749 fixture goldens are the
  same.
  
  reject/macro_diag_loc pins the location two expansions deep.

- fcc: struct initializers take nested braces at every level
  K&R A.8.7: "If an aggregate contains members of aggregate type, the
  initialization rules apply recursively.  Braces may be elided in the
  initialization as follows: if the initializer for an aggregate's member
  that itself is an aggregate begins with a left brace, then the
  succeeding comma-separated list of initializers initializes the members
  of the subaggregate".  A static struct initializer took braces one
  level deep, around a top-level member, and refused a second '{' inside
  it, so a member that is an array of structs or a rank-2 array could
  only be initialized flat.  An automatic struct refused any aggregate
  member at all.
  
  struct_init_leaves now records, for each leaf, the aggregate it belongs
  to at every brace level: the member, then each struct member, array row
  and array element inside it.  The parser keeps a stack of open groups.
  A '{' opens the aggregate one level inside the innermost open group,
  or deeper when the levels between were elided and the leaf is in the
  middle of them, as `{ 1, 2, 3, { 4, 5 } }' gives c[1] its braces.  A
  short group zero-fills only its own aggregate.  A string literal fills
  the char array whose first element it meets, so each row of a
  char[2][4] takes its own string.
  
  The automatic struct initializer uses the same leaves and rules, and
  stores zero into every leaf its list does not reach.  It used to skip
  the aggregate members when zero-filling, so `struct rec r = { 9 };'
  left r.name and r.t holding whatever was on the stack.  A.8.7: "If
  there are fewer initializers in the list than members of the
  structure, the trailing members are initialized with 0."
  
  All 749 existing goldens are unchanged.  Fixtures (M44): init_nested
  (static: fully braced, elided outer level, short groups, rank-2 rows,
  char rows, an array of structs), init_nested_local (automatic, on a
  dirtied stack), and reject/init_too_many_braces.

- fcc: & of an array member's element, for any element type and rank
  K&R A.7.3.1: "One of the two expressions must have type ``pointer to
  T'', where T is some type, and the other must have integral type; the
  type of the subscript expression is T."  A.7.4.2: "If the type of the
  operand is T, the type of the result is ``pointer to T.''"
  
  The address-of arm for `&s.f[i]' listed the element types it took --
  char, int, long, float and struct -- so an array of pointers or of
  doubles fell past it with the '[' unread: `&c.a[1]' with `char *a[2]'
  was "expected ';'".  It now takes any rank-1 array member.  The `->'
  arm's member-array test had the same list; pointer and double arrays
  reached its generic chain loop instead, and now take the scaled arm
  like the rest.
  
  A rank-2 member takes two subscripts, and neither arm read the second:
  `&c.m[1][2]' and `&p->m[1][2]' stopped at it.  Both now hand the run
  to the uniform lvalue walker, which scales by row and element.
  
  All 751 existing goldens are unchanged.  M44/addr_member_elem stores
  through each address -- pointer, long, double and struct elements, a
  rank-2 element, from a static, a local and a pointer base, and under
  a cast -- and reads the member back, so a wrong stride lands in the
  wrong element.

- fcc: pointers to function pointers
  K&R A.8.6.1: "In a declaration T D where D has the form
  * type-qualifier-list(opt) D1 and the type of the identifier in the
  declaration T D1 is ``type-modifier T,'' the type of the identifier of
  D is ``type-modifier type-qualifier-list pointer to T.''"  Applied
  twice, `int (**pp)()' is a pointer to a pointer to a function
  returning int.  fcc refused it in
  every position: "pointer to array/function ... is not supported here"
  for a variable or member, "expected parameter name" for a parameter,
  and the cast and sizeof type names stopped at the second `*'.
  
  The type is the function pointer's tword under one more pointer group,
  and the symbol carries the call signature the way a function pointer's
  does.  fnptr_based() names the types that carry one -- a function
  pointer under any pointer or array layers -- and the nodes that load,
  dereference, subscript, offset or cast such a value hand it on, so
  `(*pp)(x)', `pp[i](x)', `(**pp)(x)', `(*(pp + 1))(x)', `(*o.vec)(x)'
  and `p->vec[i](x)' all reach the call arm with it.
  
  - Variables and members: parse_declarator takes `(**name)(params)',
    named or abstract, so a global or local also takes an ordinary
    pointer initializer (`= &t[1]', `= t').
  - Parameters: parse_fn_ptr_declarator reports the extra `*'s to the
    K&R and prototype parameter paths.  An array of function pointers as
    a parameter is now that type too -- A.8.6.3: "The types of
    parameters that are arrays or functions are altered to pointers" --
    where it used to be refused.
  - Typedefs: `typedef int (**PP)();' carries its signature to every
    use, as a function-pointer typedef does.
  - Casts: `(int (**)())x' is an ordinary pointer cast.  A function-
    pointer cast `(int (*)())x' now interns its own parameter list
    instead of skipping it and keeping the operand's signature, so a
    call through the cast of a non-function pointer has one (A.7.5: a
    cast "causes conversion of the value of the expression to the named
    type").
  - sizeof takes an abstract declarator group, `sizeof(int (*)())' and
    `sizeof(int (**)())'; it took neither.
  
  All 752 existing goldens are unchanged.  M44/fnptr_ptr calls through
  every spelling above -- local, global (initialized too), member by `.'
  and `->', K&R, prototype and array parameters, typedef, cast, pointer
  arithmetic, a store through the pointer, sizeof -- and checks each
  result.

- fcc: pointers held in direct page, read in place
  A pointer parameter or local used several times is now kept in an img
  pair whatever it points to, and the far-pointer register a load copies
  it into is read from the pair directly.  The copy was eight bytes per
  use -- `LDA n,S / STA fpr+2 / LDA n,S / STA fpr' -- and joe 2.8 had
  7,803 of them, mostly struct pointer parameters reached with `p->'.
  
  Promotion (ir.c).  ir_promote_ptrs took only pointers to int, char
  and void, and a parameter only when a loop used it.  A pointer to
  anything else now qualifies when every access to it is a whole-value
  move (ir_ptr_value_only) and no IR text addresses its stack slot --
  ir_text_touches_slot reads the `; fccstk b=' annotations, so a raw
  access raw_accessed does not flag still disqualifies it.  Such a
  pointer is promoted for size: a parameter with three loads, a local
  with two, which is what an 8-byte entry seed and a band pair's save
  and restore cost.
  
  The read in place (peephole.c, pat_img_fpr_alias).  After the copy
  `LDA img{s+1} / STA fpr{k}+2 / LDA img{s} / STA fpr{k}', readers of
  fpr{k} up to its next write read `[_fcc_img{s}]' instead, and the copy
  goes but for the `LDA img{s}' that leaves the offset in A.  It stops
  at a write to the pair, and keeps the copy unless the register is
  dead on every path from where it stopped.  A C call clobbers the far-
  pointer registers without reading them; an _fcc_ runtime helper
  touches only $E8 and up; a return reads _fcc_fpr0, the pointer return
  register.
  
  The lvalue walker (parse_stmt.c).  `(p)[i] = v', `(p)->m' and `(*p)'
  took p's address and read the pointer back through it, which marked p
  address-taken.  K&R A.7.3.1: "The expression E1[E2] is identical (by
  definition) to *((E1)+(E2))", and A.7.3.3: "the expression E1->MOS is
  the same as (*E1).MOS" -- the step's object is at the pointer's value,
  so the walker loads that.  joe's vs.h writes every store as
  `(v)[p]=(el)'.
  
  reads_loc (peephole.c) did not know that `[_fcc_img{n}]' reads the
  bank byte in _fcc_img{n+1}: the cells are named, not `_fcc_img{n}+2'.
  pat_dead_store dropped a pointer's bank store when the pointer was
  assigned twice in straight-line code.  It applied to the int, char
  and void pointers promoted before this too.

- fgx_dyn: a refused over-cap link no longer blocks the rerun
  A link that packs more segments than fgx_ld accepts writes seg9 and
  up before fgx_ld refuses it.  The next run's clear_outputs then found
  files outside fgx_dyn's output pattern, which allowed seg0..seg8 only,
  and stopped with "holds seg9 ... which fgx_libso does not write"
  instead of reporting the real refusal again.  The pattern takes any
  segment number; the self-test checks seg9 and seg10_rt.

- fcc: a pointer read from memory takes its bank as a word
  emit_fpr_deref_field read a stored pointer's bank byte in 8-bit mode:
  
      LDA [r] / PHA / SEP #$20 / LDY #2 / LDA [r],Y / STA r+2 / REP #$20
      / PLA / STA r
  
  The byte above the bank is the pointer's pad, and the PAD DISCIPLINE
  already rules it don't-care: whole-register moves copy bank and pad as
  a word, and every consumer -- the null test, ==, the relational
  compare, the cast to long -- masks it with AND #$00FF.  So the bank is
  read as a word with the pad, without the mode switch:
  
      LDA [r] / PHA / LDY #2 / LDA [r],Y / STA r+2 / PLA / STA r
  
  (`INY / INY' after the offset when the member is not at 0.)  Both
  halves are read before the register is written, and A is the offset
  at the end as before.  The same holds for a member of an object at a
  fixed address.  The PB fallback for a pointer without a stored bank
  went with it: every pointer type stores its bank.

- fcc: a call's arguments come off the stack with PLY
  After a call whose arguments were not all words, fcc dropped them with
  stack-pointer arithmetic, keeping the return value in Y around it:
  
      TAY / TSC / CLC / ADC #n / TCS / TYA          (8 bytes; 6 discarded)
  
  and an all-word call with `TAY / PLA x n / TYA'.  Y is dead at every
  call site -- expression evaluation uses A, and the callee did not keep
  Y -- so the words can be pulled into Y directly, leaving A alone:
  
      PLY x n/2                                      (n/2 bytes)
  
  emit_drop_arg_bytes does that for up to four words and keeps the
  arithmetic beyond, where it is the shorter and quicker of the two.
  Every call path goes through it; emit_drop_args is gone.  A PLY sets
  the flags from Y, not A, so the peephole keeps a following `CMP #0'
  that it would have folded after TYA.

- kernel: getfsstat(2) reads its buffer size, not the buffer's address
  _Sys_GetfsStat pushed bufsize, then parked the buffer offset on the
  stack while it built the far pointer, then pushed the pointer.  The
  parked word sat between sbp and bufsize -- where vfs_getfsstat reads
  its second argument -- so bufsize arrived as the buffer's address,
  maxcount came out as that over sizeof (struct statfs), and every mount
  was copied whatever room the caller gave.  2.11BSD ufs_syscalls2.c:98
  (getfsstat) bounds the copy by the caller's size:
  
      maxcount = uap->bufsize / sizeof (struct statfs);
  
  and vfs_getfsstat does the same; the glue fed it the wrong word.
  
  df(1) passes a malloc'd buffer sized for every mount, so it never
  noticed.  A 128-byte stack buffer took the second entry over its own
  frame: M37/miscops crashed the machine, which the fixture oracle
  reported as a chunk that never finished.
  
  The offset now waits in X (bufsize has already been pushed from it),
  and the cleanup drops the six argument bytes.
  
  M45/getfsstat_room gives getfsstat room for one entry and checks the
  bytes after it untouched.

- vendor: novi from davepl/pdpsrc
  Dave Plummer's novi(1), bsd/novi at commit 381ac12 of
  https://github.com/davepl/pdpsrc -- the sources, Makefile, README,
  deploy script and the two test programs; the prebuilt test binary is
  left out.  Unmodified.  The repository carries no LICENSE file; its
  author has stated the terms as BSD-2-Clause.

- novi(1): Dave Plummer's disk-backed editor, under BSD-2-Clause
  novi is a nano-like full-screen editor written for split-I/D 2.11BSD on
  the PDP-11.  The document never sits in memory: two scratch files form
  a gap at the cursor, so editing costs bounded memory whatever the file
  size, which suits a task whose data lives in one 64 KB bank.  It was
  ported in August and held out of the tree because its upstream states
  no license; asked, its author answered "you can assume NOVI is under
  the 2_BSD license".  The sources carry BSD-2-Clause with his copyright
  beside FGX's, and docs/PROVENANCE.md, LICENSE and vendor/README.md
  record it.
  
  Two of the port's deltas were ProDOS-era and their reason is gone, so
  novi follows upstream (vendor/pdpsrc/bsd/novi) again:
  
  - The scratch files and the cut file are unlinked as soon as mkstemp
    returns them, upstream's scratch() and make_cutfile().  The port kept
    the names and unlinked at close because ProDOS freed an unlinked
    file's blocks at once; UFS -- and FGX's ProDOS driver -- now keep an
    open file's blocks until its last close.  A hard kill no longer
    leaves files in /tmp.
  - buf_save stats the original and fchmods the temporary before the
    rename, as upstream does.  The port dropped both because ProDOS had
    no permission bits; without them a save turned a 755 file into 0600.
  
  The deltas that remain are for speed and for the console: no ftruncate
  per keystroke, the bulk read the redraw uses, the screen shadow, and
  the sgtty branch taking __FGX__.  terminal.h, which carries the shadow's
  two declarations, gains the header and PROVENANCE row it lacked.
  
  The man page's caveats describe today's system: ^C reaches novi as the
  position report (the console honors RAW mode now), and a save is
  atomic except on a ProDOS volume, whose rename removes the target
  first (pd_rename).

- kernel: per-process CPU time and the load average
  2.11BSD's hardclock charges each tick to the running process
  (sys/kern_clock.c:78-90): `u.u_ru.ru_utime++' in user mode,
  `u.u_ru.ru_stime++' in system mode, nothing when there is no process.
  The heartbeat now does the same into two TCB fields, TCB_Utime and
  TCB_Stime, which take the place of the unused TCB_WakeTime and
  TCB_LastRun.  They live in the TCB rather than the u-area because the
  heartbeat reaches the task table in the kernel bank and cannot follow
  the u-area's far pointer; it finds the running task by _kCurPid.
  Task_Alloc clears both for a new process, as fork clears u_ru.
  
  procs(2) records grow from 42 to 54 bytes: the effective uid (U_Uid,
  2.11BSD's p_uid), the priority, and the user and system ticks.
  struct procinfo in <fgx.h> follows.
  
  The load average is 2.11BSD's (sys/vm_sched.c): every fifth lbolt,
  vmmeter's `time.tv_sec % 5 == 0', _Vm_Loadav counts the runnable tasks
  and applies loadav():
  
      avg[i] = (cexp[i] * (avg[i]-(n<<8)) + (((long)n)<<16)) >> 8;
  
  with cexp 0353, 0373, 0376.  Multiplied out the numerator is
  cexp*avg + 256*n*(256-cexp), whose second term is a multiple of 256, so
  the routine computes ((cexp*avg) >> 8) + (256-cexp)*n, one 8x16
  multiply.  Upstream also counts an uninterruptible sleep; FGX records no
  such flag, so a task blocked in the disk path is not counted.
  
  vm.loadavg (VM_LOADAVG) now answers with struct loadavg, as
  kern_sysctl.c's vm_sysctl builds it from avenrun with fscale 256;
  <sys/resource.h> gains the structure, from 2.11BSD's h/resource.h.

- fcc: a prototype parameter declared as an array of any type
  K&R A.10.1: "If a parameter is declared to have type `array of type,'
  the declaration is adjusted to read `pointer to type'".  The named
  `T name[]...' shape in a prototype was taken by the multi-dimensional
  array path, which knows int and char and refused every other base with
  "multi-dim param base must be int or char"; 2.11BSD getloadavg(3)
  declares `double loadavg[]'.  A single dimension of any other base now
  falls through to the scalar path, whose decay arm already adjusts it to
  a pointer.  A multi-dimensional array of another base is still refused.
  
  Fixture M45/param_array: long and struct array parameters indexed and
  written through as pointers.

- libc: getloadavg(3)
  2.11BSD vendor/2.11BSD/usr/lib/libc/gen/getloadavg.c (8.1.1, 1/15/95),
  vendored with this, verbatim in the body: the vm.loadavg sysctl's
  averages divided by its fscale.  Its own member, being double
  arithmetic only its callers should link.  <stdlib.h> declares it, as
  2.11BSD's does; the cat page is 2.11BSD's.

- libtermlib: tgetstr copies the capability into the caller's area
  2.11BSD termcap.c: "the strings are placed in area, which is a ref
  parameter which is updated" -- tdecode() copies the decoded string to
  *area, NUL-terminates it and advances *area past it.  FGX's tgetstr
  returned a pointer into its built-in vt100 table and left *area alone,
  so a caller that keeps only its area found nothing there: top(1) sizes
  and copies out the bytes tgetstr used and stopped with "not enough data
  space for terminal capabilities".  The string is now copied as upstream
  copies it.  Every caller in the tree passes an area of 20 to 2048 bytes
  against capabilities of a few bytes each.

- cp(1): 2.11BSD's, verbatim
  vendor/2.11BSD/usr/bin/cp.c (4.13, 10/11/85) in place of a reduced
  port.  The old one created every target with mode 0, so a copied
  program was not executable, and had no -i, -r or -p; its header gave
  the reasons as no opendir, fchmod or utimes in libc, all of which libc
  now has.  Upstream creates the target with the source's mode and
  fchmods one that exists.

- yes(1): 2.11BSD's, verbatim
  vendor/2.11BSD/usr/ucb/yes.c (5.1, 5/31/85).  The port printed five
  lines and stopped, its header saying SIGPIPE delivery in a pipeline was
  unspecified.  It is delivered: `yes | head -2' prints two lines and yes
  ends on SIGPIPE.  The shell then reports 141, as 2.11BSD's sh does --
  await() keeps the first nonzero status it reaps (service.c:287).

- w(1): the load averages in the heading
  The heading carries upstream's load-average clause again
  (vendor/2.11BSD/usr/ucb/w.c:168), from getloadavg(3) now that the
  kernel keeps the averages; uptime(1), the same program, prints it too.
  JCPU and PCPU stay out: upstream's JCPU adds each process's u_cru, the
  CPU time of finished children, which the kernel does not keep.  The man
  page's description and BUGS follow.

- top(1): Dave Plummer's process monitor for 2.11BSD
  From davepl/pdpsrc bsd/top at commit f489ca9, vendored unmodified at
  vendor/pdpsrc/bsd/top with the bsd/pdp11_unistd.h it includes.  Its
  author states his pdpsrc code is BSD-2-Clause; LICENSE, vendor/README
  and docs/PROVENANCE.md say so.
  
  screen.c, screen.h and format.h are verbatim.  top.c keeps upstream's
  display, sorting, keys and timing and changes where the numbers come
  from.  Upstream reads the proc table, cp_time and every u-area through
  nlist(3), /dev/kmem, /dev/mem and /dev/swap, which FGX does not have
  (apple/fgx#538).  Here:
  - the process table is procs(2), each record with its uid, priority and
    user and system ticks;
  - cp_time is vm.cp_time and the clock rate kern.clockrate;
  - memory is vm.meter's resident and free pages, FGX having no
    hw.physmem, and swap is reported as none.
  procs(2) copies every record in one call, so upstream's validation
  re-read and its unavailable and swapped states go.  NI is 0
  (setpriority(2) stores nothing), TEXT is `-', DATA is the heap's
  high-water break and STACK the bank-0 reservation; a row's history is
  keyed by pid and takes only a growing tick count, there being no start
  time per process.  The man page is new, from upstream's README.
  
  MAME test top: a CPU-bound copy of yes under a name nothing types runs
  for eight seconds, then top -s 2 until an injected q.  top_check.py
  reads the last frame: the 1-minute load average is not 0.00, the busy
  row's TIME is at least a second and its DTIME is not 0.00.  With the
  heartbeat's charging and _Vm_Loadav disabled all three fail.

- fcc: storage class specifiers and qualifiers after the type
  K&R A.8: "the declaration-specifiers consist of a sequence of type and
  storage class specifiers", and its grammar takes them in any order:
  
      declaration-specifiers:
          storage-class-specifier declaration-specifiers-opt
          type-specifier declaration-specifiers-opt
          type-qualifier declaration-specifiers-opt
  
  parse_type_spec took static, extern, register, auto, const and volatile
  only before the type, so 2.11BSD tee.c's `int register r,w,p;' stopped at
  `register' with "expected ';'".  The specifiers after the base type are
  now consumed for every base, and a `static' among them makes a local
  static exactly as a leading one does: build_decl hands it to
  parse_static_local, which now takes the parsed TypeSpec, so `int static
  n = 1;' and `static int n = 1;' compile to the same code.  `int typedef
  T;' is still refused.
  
  Fixture M45/spec_order: the orders tee and its neighbors use, and a
  trailing-static counter with an initializer that an auto would reset;
  it fails with the static hand-off removed.

- libc: telldir(3) and seekdir(3)
  From 2.11BSD vendor/2.11BSD/usr/lib/libc/gen/telldir.c and seekdir.c
  (5.2, 3/9/86), vendored with this.  Upstream's interface: telldir names
  a position and "Only values returned by telldir should be passed to
  seekdir".  Upstream's position is lseek(dd_fd) less what is still
  buffered; a FGX DIR is the whole directory read at opendir (dir.c), so
  the position is the cursor into that snapshot and seekdir sets it.  A
  reopened, unchanged directory lists in the same order, so a position
  carries across closedir and opendir, which is how du(1) uses it.
  
  One new member, telldir.c, after dir.c; <sys/dir.h> declares both.

- userland: tail, tee, comm, split, tsort, rev, expand, unexpand, printf, sum, tty, dd, du
  The 2.11BSD text and file tools FGX lacked, each the vendored source
  verbatim behind the provenance header, with its 2.11BSD cat page, in
  /bin:
  
      vendor/2.11BSD/usr/ucb/{tail,expand,unexpand}.c
      vendor/2.11BSD/usr/bin/{tee,dd,du}.c
      vendor/2.11BSD/usr/usr.bin/{comm,split,tsort,rev,sum,tty}.c
      vendor/2.11BSD/usr/usr.bin/printf/printf.c
  
  Two deltas:
  - dd's BIG is 32767.  number(big) takes `big' as an undeclared, so int,
    parameter and is passed the long 2147483647.  The PDP-11 stores a
    long's high word first, so 2.11BSD's dd read 32767; the 65816 stores
    the low word first, so dd read -1 and answered every argument with
    "dd: argument 1 out of range".  32767 is the bound dd had on its own
    machine.
  - du's `long curoff' starts at 0, not NULL.  2.11BSD's NULL is a bare 0;
    FGX's is ((char *)0), and a pointer converts to a long only by a cast
    (K&R A.6.6).
  
  tee needed fcc to accept `int register', and du needed telldir(3) and
  seekdir(3); both land in the commits before this one.
  
  MAME test texttools runs each tool from a staged script, its needles
  outputs rather than typed text; it goes red with dd's BIG at its upstream
  value.

- gen.py: fcc flags keep their quoting
  rebase_flags split a tool's flags with shlex and joined them back with
  spaces, so a flag that carried quotes lost them: diff(1)'s
  -DDIFF='"/bin/diff"' reached fcc as -DDIFF=/bin/diff, an expression
  rather than a string.  The tokens are now joined with shlex.join.  No
  existing tool's command line changes.

- include: <assert.h>
  2.11BSD's assert.h (4.2 85/01/21), verbatim: assert(ex) prints the file
  and line to stderr and exits 1 when ex is false, and NDEBUG compiles it
  away.  patch(1) includes it.

- fcc: a struct's pointer field initialized by an address plus a constant
  A pointer field in a brace initializer took &global, a global name, a
  member or a constant subscript, and stopped at a following `+' or `-':
  2.11BSD sort's `struct field proto = { nofold+128, zero+128, ... }' died
  "expected ',' between struct field inits".  K&R A.7.19: "Initializers
  must evaluate either to a constant or to the address of a previously
  declared external or static object plus or minus a constant."  The
  scalar pointer initializer already took the displacement; the field path
  now does too, scaled by the pointee as pointer arithmetic is (A.7.7), and
  folded into the relocation's addend like a member offset.
  
  Fixture M45/field_ptr_disp: char and int pointer fields with + and -,
  the int one scaling by 2, and the int after them landing in its own
  member.  Returns 42 in MAME.

- fcc: __LINE__ and __FILE__
  K&R A.12.10: "__LINE__ A decimal constant containing the current source
  line number.  __FILE__ A string literal containing the name of the file
  being compiled."  fcc defined neither, and 2.11BSD's assert(), which
  patch(1) calls, names both.  Each is replaced where the preprocessor
  meets it, so a use inside a macro body reports the line the macro is
  used on, as assert() needs, and __FILE__ is the path fcc was given.
  
  Fixture M45/predef_line_file: __LINE__ bare and through a macro, and the
  end of __FILE__.  Returns 42 in MAME.

- fcc: an element of a global array of struct pointers keeps its struct
  `struct line *file[2]; ... file[0][i].value' (2.11BSD diff, diffreg.c)
  died "subscripting a struct pointer here has no known stride".  Reading
  an element of a global pointer array typed it as the pointer but dropped
  the struct, which the same read of a local array keeps, so the second
  subscript had no size to scale by.  K&R A.7.3.1: "E1[E2] is identical
  (by definition) to *((E1)+(E2))", and the sum scales by the struct's size
  as for any struct pointer.  The global arm now carries the struct, as
  the local arm and the pointer-to-pointer arm below it do.
  
  Fixture M45/gptr_struct_arr: reads and a store through file[k][i] on a
  three-int struct, where a stride of 2 would land on the wrong member.
  Returns 42 in MAME.

- fcc: a static local declared as a function pointer
  `static int (*hupval)(),(*intval)();' (2.11BSD patch, util.c's
  set_signals) died "expected name in static-local decl": the static-local
  declarator took stars, a name and subscripts, and never the
  parenthesized function-pointer form that block-scope autos and
  file-scope globals both accept.  K&R A.4.1: "Static objects may be local
  to a block or external to all blocks, but in either case retain their
  values across exit from and reentry to functions and blocks."  A static
  local function pointer is now the file-scope fn-ptr global, under the
  static-local alias, with that global's optional initializer.  The hidden
  global's mangled name is made by one helper the two arms share.
  
  Fixture M45/static_fnptr: two in one list set on one call and called on
  the next, and a third initialized to a function.  Returns 42 in MAME.

- include: <a.out.h> over FGX's executable header
  2.11BSD's a.out.h names the header `struct exec' and tests it with
  N_BADMAG(x), true when x.a_magic is not an executable's magic.  diff(1)
  calls that on the first block of each file to decide whether it is
  binary.  FGX's header is the one include/loader.s describes, sixteen
  bytes beginning "FGX2" or "FGX3", so struct exec is that magic and the
  rest of the header, and N_BADMAG checks for those two.  Upstream's
  PDP-11 magics, overlay headers and N_*OFF macros describe a format FGX
  does not have and are not carried.

- fgxfs: files staged under /usr/libexec are executable
  install_mode gives 0755 to files staged into the executable directories
  and 0644 to the rest.  /usr/libexec is where 2.11BSD installs the
  programs other programs run -- diff(1)'s diffh, diff3(1)'s diff3 (their
  Makefiles' `install' targets) -- and a 0644 diffh answered "Permission
  denied" when diff -h executed it.

- userland: sort, find, xargs, diff, diff3, patch, pr
  From 2.11BSD, each with its cat page.  sort, find, xargs, diff, pr and
  patch are in /bin; diff's diffh and diff3's comparison program are in
  /usr/libexec as their Makefiles install them, and /bin/diff3 is the
  upstream shell script that drives it.  pr is here because diff -l pipes
  through it.  patch is Larry Wall's, under his terms (LICENSE).
  
  diff, diffh, diff3, pr and patch are verbatim.  The deltas:
  - sort and diff build with -Dpdp11, as tcsh does: 2.11BSD's pdp11 arms
    are its 16-bit-int ones.  sort's MEM is 16*2048 there and 128*2048
    otherwise, which overflows a 16-bit int to 0 and left sort looping on
    brk() for ever; diff counts a directory's entries before allocating.
  - find's twelve predicates from glob() to ok() read their node through
    private structs that overlay struct anode on the PDP-11's equal-size
    function pointer, int and pointer.  On FGX the function pointer is four
    bytes, every field read the wrong word, and -name matched nothing.
    They take the struct anode mk() built and cast L and R back.
  - xargs lets the command line take ARG_MAX / 2 rather than ARG_MAX - 4K:
    NCARGS is 5120 on 2.11BSD and 768 on FGX, where the subtraction went
    negative and every run ended "insufficient space for command".
  - diff.h defines its globals in each file that includes it, so diff
    links them as commons.
  
  find's fast-find database is not ported: updatedb is a csh script that
  calls awk and mail, which FGX does not have, and bigram and code exist
  only to serve it.
  
  MAME test texttools2 runs each tool from a staged script; find's needle
  went red with the predicates still reading the PDP-11 overlay.

- fcc: a call may pass more arguments than a VARARGSn definition names
  lint's VARARGSn comment on a definition was recorded as n_fixed, but the
  argument count check ignored it, so a call that passed more arguments than
  the definition names died with "expects N arguments".  2.11BSD ftp's
  command(fmt, args) is marked VARARGS1 and reaches its printf arguments by
  walking up from &args.  K&R A.7.3.2 (p.163) says "The number of arguments
  must be the same as the number of explicitly described parameters" only
  when the declaration in scope is new-style; for an old-style one, "The
  effect of the call is undefined if the number of arguments disagrees with
  the number of parameters in the definition".  The check now stands aside
  when the definition carries the marker.  Arguments are pushed right to
  left, so the named parameters sit at fixed offsets and the extras lie
  above them.
  
  The marker was also lost when a preprocessor directive stood between it
  and the definition, as ftp's #ifdef pyr does.  scan_tok gave the marker to
  the token it was starting before it knew the token was a directive, and
  the directive's own rescan then cleared it.  A directive now passes the
  marker on to the next real token, and raw-mode tokens (#if expressions,
  macro bodies) never take it.
  
  Fixture M45/varargs_lint.c: a VARARGS1 definition behind an #ifdef, called
  with three arguments, sums them through &args.

- fcc: a block-scope extern declaration carries its struct type
  A block-scope `extern' declaration of a name no file-scope declaration had
  introduced was entered as a global with its type code and element count
  only: no struct id, no struct size, no unsigned flag and no function
  signature.  Pointer arithmetic on such an array then died with "internal:
  struct-pointer stride with unknown struct id".  2.11BSD ftp's help()
  declares `extern struct cmd cmdtab[];' inside the function and steps
  through it with `c = cmdtab + j * lines + i'.
  
  K&R A.11.2 (p.188): "If it does include extern, and an external
  declaration for is active in the scope surrounding the block, then the
  identifier has the same linkage as the external declaration, and refers to
  the same object or function; but if no external declaration is visible,
  its linkage is external."  The declaration names the program's object, so
  the global now records the declared type whole, as the file-scope path
  does.
  
  Fixture M45/blk_extern_struct.c: a block-scope extern struct array,
  defined later in the file, indexed by pointer arithmetic.

- provenance: the check sees a port before it is committed
  check_provenance.py looked only at files git tracks.  A port is checked
  while it is being written, before it is added, so a new file passed
  unseen; and committing it changed no input of the build stamp, so the
  check never ran again.  2.11BSD diff's diffdir.c and diffreg.c reached
  main that way with no registry rows, through two green gates.
  
  The scan now takes untracked files too (git ls-files --cached --others
  --exclude-standard), so git's ignore rules still keep build products out,
  and the stamp's input list gains each new file as soon as build.ninja is
  regenerated.  The two diff rows are added.

- libc: herror(3)
  2.11BSD's herror.c from lib/libc/net, verbatim in the body: herror()
  writes its argument and the message for h_errno to standard error in one
  writev(2), and h_errlist and h_nerr are the message table.  h_errno
  already lives in netdb.c, which the gethostbyname resolver sets; herror
  follows it in the aggregate.  ftp(1) calls it when a host name does not
  resolve.

- include: <arpa/ftp.h>
  2.11BSD's arpa/ftp.h (5.4), verbatim: the FTP reply classes, and the
  type, form, structure and mode codes ftp(1) uses.

- userland: ftp
  2.11BSD's ftp(1) from usr/ucb/ftp, every file verbatim behind its
  provenance header, installed as /bin/ftp with its cat page.  ftp_var.h
  defines its globals in every file, so they link as commons, and the code
  is packed across segments (about 125 KB in all).
  
  The linker's stack model asks for 89 pages, 22,714 bytes, which is more
  than the 83-page cap, so it is clamped.  The deepest path that does not
  recurse is 3,281 bytes; the rest is the reserve for the recursive paths
  (glob, macros).
  
  The ftp test runs ftp from a staged script: help prints the command
  table, status reports the defaults, and an open to a port nothing listens
  on is refused over loopback.  No server is involved, so nothing is
  transferred.

- net: bind(2) to port 0 picks the port
  2.11BSD in_pcbbind chooses the local port at bind when the caller asks
  for port 0 (vendor/2.11BSD/usr/sys/netinet/in_pcb.c:97, `if (lport == 0)
  do { ... head->inp_lport++ ...'), so getsockname(2) can name it before
  listen(2).  Both of FGX's bind arms recorded the 0 instead: net_op_bind's
  hardware path and _Loop_BindTry.  ftp(1)'s initconn binds its data socket
  to port 0 and sends getsockname's answer in a PORT command, so it sent
  `PORT a,b,c,d,0,0' and vsftpd answered `500 Illegal PORT command'.  Both
  arms now take _Sock_EphemPort's next port when the caller's is 0.
  
  _Sock_EphemPort's counter is seeded to 49152 only when the Uthernet card
  initializes, so with no card the first two picks were 0 and 1.  The
  picker now applies the range test itself, as in_pcbbind's loop does
  (`if (head->inp_lport++ < IPPORT_RESERVED || ...) head->inp_lport =
  IPPORT_RESERVED'): a counter below 49152, never seeded or wrapped,
  restarts there.
  
  loopprobe -0 binds port 0 on the wildcard and on 127.0.0.1; both ports
  must be at least 1024 and differ, and a connect to the loopback port must
  reach its listener.  Before the fix it printed `zero ports wild 0 loop 0'.
  The bindzero test runs it.

- net: the W5100's socket 0 serves connections when capture does not hold it
  _W5_SockAlloc handed out sockets 1..3 and kept socket 0 back for
  /dev/bpf0, because the W5100 runs MACRAW only on socket 0.  bpf is not
  loaded by default, so the machine had three hardware sockets for every
  connection: inetd's telnet listener, ntpd and an ftp control connection
  used them all, and ftp's data connection failed with ENOBUFS.
  
  The allocator now hands out 1..3 first and socket 0 last.  bpf_open
  claims socket 0 through the same bitmap, _w5SockInUse, and answers EBUSY
  while a connection holds it; bpf_close gives it back.  bpf reaches the
  bitmap through its kernel exports.  The W5100 interrupt handler records
  a ready bit per socket and wakes socket sleepers, and nothing reads
  socket 0's bit as capture data, so a connection on socket 0 only gains
  interrupt-driven wakeups.

- ftp: passive mode, from 4.4BSD-Lite2
  2.11BSD's ftp makes every data connection by listening on a local port
  and sending its address in a PORT command, so the server connects back.
  Behind NAT that cannot work: MAME's Uthernet is NAT'd behind the host,
  the address FGX sends is not the one the server sees the control
  connection come from, and vsftpd answers `500 Illegal PORT command'.
  
  4.4BSD-Lite2's ftp (8.x) added passive mode: the `passive' command
  toggles it, initconn sends PASV and connects to the address the server
  returns, and dataconn hands back that connected socket instead of
  accepting one.  Those pieces are taken verbatim into ftp.c, cmds.c,
  cmdtab.c, main.c and ftp_var.h; 2.11BSD's getreply already saves the
  PASV reply in pasv[] for its proxy command.  As in Lite2, passive mode
  starts off.  The Lite2 ftp sources are vendored, from the CSRG archive's
  GitHub copy, and its man text for `passive' is added to the cat page.
  
  Measured against a vsftpd 3.0.5 server through the emulated Uthernet:
  in passive mode `ls' lists and a binary `get' of a 1,110,016-byte file
  matches the host's copy (sum 59370 1084).  The ftp test toggles passive
  mode; no server is reachable from the gate, so no transfer is tested
  there.

- ftp: passive mode is on by default
  Active mode cannot work behind NAT: the server is told to connect back to
  an address it cannot reach, and one it does not see the control
  connection come from.  MAME's Uthernet is always behind NAT, so with
  4.4BSD-Lite2's default every session needed `passive' before its first
  transfer.  ftp now starts in passive mode, as later BSD ftp does;
  `passive' turns it off for a server that refuses PASV, which prints
  `Passive mode refused.'  The man page and the provenance row record the
  difference from Lite2.
  
  Measured against vsftpd through the emulated Uthernet with no `passive'
  typed: ls lists, and a binary get matches the host's copy.

- fcc: # and ## in macro replacement
  fcc's preprocessor died on `#' inside a #define body.  K&R A.12.3
  (p.189): "if an occurrence of a parameter in the replacement token
  sequence is immediately preceded by #, string quotes (") are placed
  around the corresponding parameter, and then both the # and the
  parameter identifier are replaced by the quoted argument"; "each ## is
  deleted, together with any white space on either side, so as to
  concatenate the adjacent tokens and form a new token"; and "Unless the
  parameter in the replacement sequence is preceded by #, or preceded or
  followed by ##, the argument tokens are examined for macro calls, and
  expanded as necessary".
  
  A macro body is tokenized in raw mode, which now yields `#' and `##' as
  tokens.  At expansion the call keeps each argument as written beside its
  expanded form: a parameter after `#' becomes a string spelling the
  unexpanded argument, with one space where the source had white space and
  string and character literals re-escaped; a parameter beside `##' is
  substituted unexpanded; then each `##' joins its neighbors by re-scanning
  their joined spelling, which must give one token.  An empty argument
  leaves the other side alone.  An object-like body's `##' is applied once
  at #define.  #define refuses `##' at the start or end of a replacement
  ("## may not appear at the beginning or end") and a `#' not followed by
  a parameter.
  
  2.11BSD's uipc_domain.c builds unixdomain and inetdomain with the
  pre-ANSI x/**/domain; A.12 replaces a comment with a single space, so the
  net-mux port writes `##' there.
  
  Fixture M46/pp_paste.c: cat(x, ONE) pastes the unexpanded name, xcat
  expands first, and #x quotes an argument holding a string literal.
  Rejects: ## at either end, # before a non-parameter.

- fcc: an extern declaration may name an incomplete struct
  `extern struct domain inetdomain;' before struct domain is complete was
  refused ("by-value struct global requires complete type").  K&R A.8.3
  (p.173): "Objects with an incomplete structure or union type may be
  mentioned in contexts where their size is not needed, for example in
  declarations (not definitions), for specifying a pointer, or for creating
  a typedef, but not otherwise."
  
  An extern declaration of such an object is now accepted, and the check
  moves to where a size is needed.  When the struct completes, every
  global of that type still without a size takes the struct's size.  A
  definition still needs a complete type, and while the type is incomplete
  `.' on the object ("member of an object of incomplete struct type") and
  sizeof ("sizeof an object of incomplete struct type") are refused.
  2.11BSD's netinet/in.h declares inetdomain this way.
  
  Fixture M46/extern_incomplete.c: the extern precedes the struct, the
  object is defined after it, and sizeof and member access see the whole
  type.  Rejects: a member and sizeof of an object whose struct never
  completes.

- fcc: a whole struct array element is a struct value
  `ip_srcrt.route[i] = dst;', with route an array of struct in_addr, was
  refused ("struct-array element LHS requires '.field'"), and so was an
  element on the right ("struct-array indexed access requires '.field'").
  K&R A.7.17 (p.169): in simple assignment "One of the following must be
  true: ... both operands are structures or unions of the same type".
  
  On the left, the statement-level fast paths for `x.arr[i]' and
  `p->arr[i]' now hand a whole-element store to the expression layer,
  which copies structs, as they already do for a struct-valued subfield.
  On the right, an element with no `.' is the element's address node
  typed as the struct, since fcc carries a struct value as its address;
  a first version wrapped it in a dereference, and the struct store then
  used the element's first word as the source address.
  
  Fixture M46/struct_elem_assign.c: stores into a global's array member, a
  local array and an array member through a pointer, from a struct and
  from another element, with the neighbors untouched; an element also
  passes by value as an argument.

- fcc: an address plus a constant in an array-of-pointers initializer
  `char *tp[] = { t+4 };' was refused ("expected ',' or '}' in init
  list"), and so were `&t[2]' and `int *ip[] = { iarr+3 };'.  K&R A.7.19
  (p.170): "the unary & operator may be applied to external or static
  objects, and to external and static arrays subscripted with a constant
  expression", and "Initializers must evaluate either to a constant or to
  the address of a previously declared external or static object plus or
  minus a constant."
  
  The char*[] and T*[] item parsers keep their checks on the item and then
  hand it to sfld_ptr_addr_init, which #45 taught the struct-field form:
  `&g', an array name, `&g[k]', `&g.m', and `+ k' or `- k' scaled by the
  pointee.  The item packs the global's index in the low 16 bits and the
  byte offset in the high 16, as a pointer struct field does, and both
  array emitters now decode that and emit label+offset.  The offset is
  read sign-extended in all three emitters, so `t - 1' is a displacement
  of -1 rather than 65535.
  
  Fixture M46/ptrarr_addr_disp.c: char*[] and int*[] tables with plain,
  subscripted and displaced items, the int ones scaling by two.

- fcc: a bit-field reached through a pointer or a member chain is its bits
  A bit-field reached any way but `s.f' on a named struct was read and
  written as its whole containing word.  `x->c', `p->w.b', `q->r->w.b' and
  `p->arr[i].b' loaded the word without shifting or masking, and stores
  through the member-chain walker wrote the value over the neighboring
  fields: `hp->w.b = 9' compiled to one word store of 9.  The same code
  came out of main's compiler.  K&R A.8.3 (p.173): a field member "is
  interpreted as an object of integral type of the specified length in
  bits".  2.11BSD's IP and TCP headers are bit-fields (ip_hl:4, ip_v:4;
  th_off:4, th_x2:4), read and set through pointers.
  
  The member-chain walker records a bit-field leaf on the chain head, and
  the chain's load and plain store extract and merge its bits through the
  address the walker computes.  The arrow-to-struct-value load and store
  (N_AV_SCALAR, S_AV_STORE), the element-member paths, and every member
  load and word store done through a far pointer at a field's byte offset
  go through two helpers, emit_fpr_deref_member and
  emit_fpr_deref_store_wordmember, which handle a bit-field and are
  otherwise the existing code.  So op= and ++/-- on those paths read and
  write the field's bits.  The cumulative-offset member that indexed
  member chains synthesize now keeps the field's bit position.  A
  statement storing to an array element's bit-field goes to the
  expression layer.  Through the uniform walker, op= and ++/-- on a
  bit-field leaf are refused rather than compiled as a word.  Fields stay
  unsigned, as the direct paths already treat them (A.8.3: "whether an
  int field is treated as signed is implementation-dependent").
  
  Fixture M46/bitfield_access.c: each of seven ways of reaching a field
  writes it and reads it back, the neighboring fields keep their values,
  and a wide value keeps only the field's bits.

- fcc: & of any lvalue, but not of a bit-field or a register variable
  `&' took a list of operand shapes, and 2.11BSD's socket and IP code
  spells three it did not have: IA_SIN's
  `&(((struct in_ifaddr *)ia)->ia_addr)', sblock's `&(sb)->sb_flags' with
  sb itself `&so->so_snd', and sorwakeup's `&(so)->so_rcv' with so itself
  `inp->inp_socket'.  K&R A.7.4.2 (p.164): "The operand must be an lvalue
  referring neither to a bit-field nor to an object declared as register,
  or must be of function type"; A.7.3.3 makes `E1->MOS' an lvalue "if the
  type is not an array type", whatever expression E1 is.
  
  A parenthesized group followed by `->' or `[', inside any number of
  wrapping parentheses, is now read as a value and the chain after it as an
  address, the mechanism the cast and call arms already use.  Groups the
  older arms compile -- a bare name, `(*p)', a cast straight after the `&'
  -- keep their code, so every existing program compiles as before.  `&*p'
  is p (A.7.4.3 makes `*p' an lvalue).
  
  The two refusals A.7.4.2 requires had never been made: `&' of a bit-field
  and of a variable declared register compiled.  `register' is now kept on
  the type specifier and carried to locals and K&R parameters.  Only the
  variable's own storage is refused -- `&r', and `&r.m' or `&r[i]' on a
  struct or array; through a register pointer, `&p->m' and `&p[i]' name
  the object it points to, as 2.11BSD's kern_subr.c and tcsh's sh.dir.c
  take them.  A bit-field is refused on the direct paths and wherever a
  chain's address is taken.
  
  Fixture M46/addrof_lvalue.c: the three 2.11BSD shapes with and without a
  wrapping pair of parentheses, &p->arr[2], &a[1].addr, &*p, and & through
  a register pointer.  Rejects: & of a bit-field directly and through a
  chain, & of a register variable.

- fcc: a function may return a struct by value
  K&R A.10.1: "A function may return an arithmetic type, a structure, a
  union, a pointer, or void, but not a function or an array."  2.11BSD's
  in.c returns a struct in_addr from in_makeaddr().
  
  The caller passes the address of a temporary of its own as a hidden
  parameter 0; the callee copies the returned value through it and returns
  that address, which the caller then holds as the struct value.  Each call
  gets its own temporary, so two calls in one expression, a recursive call
  and a discarded call are all safe.  Calls through a function pointer carry
  the struct in the signature (FnSig.sret_sid), and a member of the result
  (`f().x', `(*fp)().y') reads through the returned address.
  
  A struct-returning definition after an implicit int declaration of the
  same name is refused.  The --sigs sidecar skips struct-returning
  functions, as it skips struct parameters: struct ids are local to a
  translation unit.
  
  docs/userland-abi.md gives the convention.

- fcc: a call through a function pointer at the end of a member chain
  K&R A.7.3.2: "The postfix expression (after possible explicit
  declaration and pointer generation, Par.A7.1) must be of type ``pointer
  to function returning T,'' for some type T".  Nothing restricts how the
  pointer is reached.
  
  A function-pointer member one or more `.' hops past an arrow carried no
  signature, so `(*p->s.fn)(x)', `(p->s.fn)(x)' and `p->s.fn(x)' died on
  "expected ';'".  2.11BSD's netinet/if_ether.c calls
  `(*ac->ac_if.if_output)(&ac->ac_if, m, &sa)'.  The leaf now carries the
  member's signature, and a call may follow it directly.

- fcc: a typedef may name an array of known size
  K&R A.8.9: "A typedef declaration attributes a type to each name among
  its declarators in the usual way (see Par.A.8.6).  Thereafter, each such
  typedef name is syntactically equivalent to a type specifier keyword for
  the associated type."  2.11BSD's pdp/seg.h declares
  `typedef struct segm_reg mapinfo[2];'.
  
  The typedef records its element count, and a declaration through the
  name gets that array: a global, a local or a struct member is sized by
  it, a parameter declared with it is a pointer, and sizeof of the name is
  the whole array.  A sizeless array typedef keeps completing at each use
  from its initializer.
  
  A comment on call_add_sret no longer nests a comment opener.

- fcc: a struct function may return the struct a pointer points to
  K&R A.7.4.3: "The unary * operator denotes indirection, and returns the
  object or function to which its operand points. ... If the type of the
  expression is ``pointer to T,'' the type of the result is T."  2.11BSD's
  netinet/in.c ends in_makeaddr() with `return (*(struct in_addr *)&addr);'.
  
  A struct value is its address, so the value of `*p' is p itself, which
  is how an assignment already reads `s = *p'.  The return of a
  struct-returning function refused `*p' as not being a struct.

- fcc: sizeof of `*' applied to any expression
  K&R A.7.4.8: "The operand is either an expression, which is not
  evaluated, or a parenthesized type name."  2.11BSD's uipc_syscalls.c
  copies out `sizeof (*uap->anamelen)' bytes.
  
  `sizeof *E' and `sizeof (*E)' took only a bare name after the stars, so
  `*p->m', `*(p->m)' and the like died on "expected ')'".  Any other
  operand is now built as an expression and sized by the type it points to
  (A.7.4.3: "If the type of the expression is ``pointer to T,'' the type
  of the result is T"), so a struct or a char pointee has its own size
  rather than that of the value a load leaves.

- fcc: a struct function declared before its definition passes the hidden pointer
  K&R A.10.1: "A function may return an arithmetic type, a structure, a
  union, a pointer, or void".  A declaration at block scope, as 2.11BSD's
  netinet/ip_icmp.c declares `extern struct in_addr in_makeaddr();', or
  one beside other declarators in a file-scope list (`struct s gs, f();')
  recorded the struct as a plain return type, so a call before the
  definition passed no hidden temporary and the callee copied its value
  through whatever lay in parameter 0.  Both declarations now mark the
  function as returning a struct by value, as its definition does.

- fcc: a call of a struct function needs the struct complete
  K&R A.8.3: "Objects with an incomplete structure or union type may be
  mentioned in contexts where their size is not needed, for example in
  declarations (not definitions), for specifying a pointer, or for
  creating a typedef, but not otherwise."
  
  A call reserves a temporary of the returned struct in the caller's
  frame.  Called while the struct was still incomplete, the temporary had
  no size and the callee wrote the value over the caller's frame.  The
  call is refused until the struct is complete.

- fcc: a pointer to or an array of an array typedef is refused
  K&R A.8.9: "each such typedef name is syntactically equivalent to a type
  specifier keyword for the associated type".  `typedef long A[4]; A x[2];'
  declares an array of arrays and `A *p' a pointer to an array, which the
  declarator does not represent: x was sized as two ints and p was indexed
  through its own storage.  Both are refused rather than compiled at the
  wrong size.

- fcc: ++ and -- on a bit-field step its bits in value position too
  K&R A.7.4.1: "The operand is incremented ++ or decremented -- by 1.  The
  value of the expression is the value after the incrementation", and
  A.7.3.4 gives postfix the value before; A.8.3 makes a field "an object of
  integral type of the specified length in bits".
  
  `++p->b', `p->b++', `s.b--' and the like, used for their value, bumped
  the whole containing word and yielded it, changing the neighboring
  fields; through a longer member chain they were refused.  Both now read
  the field, step it, store it back into its own bits and yield the new or
  the old field value; the field wraps within its width.

- fcc: --shared-data, for code banks over one data bank
  An FGXM module's C runs with DBR on its own bank, so an indirect call moves DBR
  to the callee and restores it afterwards.  --shared-data is for several code
  banks that share one data bank: DBR is that bank in all of them, so the call
  reads the target's bank from the pointer for the RTL frame and leaves DBR
  alone.  Everything else about --module-bank stands, including MOD_FN_PTR cells.
  
  K&R A.7.3.2 (p.163): "The ANSI standard blesses the practice of some existing
  compilers by permitting the same syntax for calls to functions and to functions
  specified by pointers."  A direct call between these banks leaves DBR alone, so
  a call through a pointer must too.
  
  A tentative definition across these banks needs nothing new: --commons and
  gen_commons already implement A.10.2.

- fcc: a pointer initializer in a module gets a stamped cell
  `char *p = "x"', `int *q = &g' and `&arr[1]' in a data initializer emitted
  FGX2_LONG_PTR or LIBC_DATA_PTR, which fgx_ld patches.  A module has no linker
  and include/macros.s defines neither macro for it, so such a file could not
  assemble as a module.  No kernel C met this until the network code, whose
  inetdomain names inetsw.  Under --module-bank the cell is now MOD_FN_PTR: the
  offset resolves at assembly and _Mod_StampFnPtrs writes the image's bank.
  
  K&R A.7.19 (p.170): "Initializers must evaluate either to a constant or to the
  address of a previously declared external or static object plus or minus a
  constant."

- net: code banks over one data bank, linked at load
  An FGXM module's C runs with DBR on its own bank, so it cannot name another
  module's global, and 2.11BSD's network layers share theirs throughout.  These
  modules share a data bank.  tools/build_bsdnet.py takes a translation unit list
  and fcc's output and writes bsdnetd, holding all the data, and bsdnet0-2, holding
  the code.  A call between code banks arrives at a stub in the caller's bank whose
  JML adds no stack frame, so the callee's RTL returns straight to the caller.
  
  Each module records its bank in bsdnetd; bsdnet2 stamps the stubs when it loads
  and enters bsdnet_init.  The import and export lists come from fcc's output, and
  tentative definitions coalesce through gen_commons as K&R A.10.2 asks.
  
  The netprobe test, at kernel.netprobe = 1, runs globals both ways, a tentative
  definition in two files, a direct call, a call through a cell in the data bank,
  string literals, pointer initializers and the runtime's scratch across banks.
  Built with --module-bank instead of --shared-data it reports case 4, the call
  through a cell.
  
  The modules are staged but no boot loads them.  They take ordinals 8-11, so
  MOD_BANK_MAX is 12.  They also filled the loader's extent table, so _modExtBank
  packs to a byte per entry and MOD_EXT_MAX is 20; shortening one diagnostic pays
  for it, and the core bank went from 12 bytes free to 10.

- fcc tests: run_reject finds shared_data_flag from any directory
  The gate runs it from the repository root.

- vendor: the 2.11BSD network sources
  usr/sys/net, netinet and the uipc_ files with the headers they read, pristine,
  from examples/2.11BSD.

- net: port 2.11BSD's network sources and write the machine seam
  Every file of the port set compiles: net/, netinet/ and sys/uipc_*, compiled but
  not yet linked.
  
  The configuration symbol is fgx, not pdp11.  With fcc's 4-byte pointers the pdp11
  arm is wrong: ih_pad, ipq_pad and ipf_pad (netinet/ip_var.h) pad 2-byte pointers
  up to the VAX layout, so here they would misplace every overlaid IP header, and
  BYTE_ORDER would be PDP_ENDIAN.  fgx takes the VAX layout and the pdp11 word-size
  choices, per site; docs/PROVENANCE.md lists each one.
  
  h/mbuf.h has MMINOFF 10 and MTAIL 4, so MLEN is 114 where a VAX has 112.  dtom,
  mtod, cltom, mtocl and MTOCL go through long, because a pointer no longer fits an
  int.  mtod adds m_off within the bank: h/mbuf.h's MCLGET stores a 16-bit
  difference, which wraps for a cluster below its mbuf.
  
  pdp/net_mac.h's supervisor-space calls become direct calls.  h/user.h and h/proc.h
  are reduced to the fields read.  FREAD, FWRITE, FDEFER and FMARK come from
  4.3BSD-Reno sys/file.h and fcntl.h.

- fcc: an unsigned member stays unsigned through every access path
  N_ARROW_CHAIN and N_AV_SCALAR dropped the member's signedness, so (x)->off and
  x->in.v read an unsigned short as signed: $FF80 widened to long as $FFFFFF80, and
  compared and shifted as a negative number.  Every BSD macro spells its argument
  with parentheses, so `(m)->m_off >= MSIZE' in h/mbuf.h's M_HASCL answered wrong
  for a cluster stored as a wrapped offset.
  
  K&R A.7.3.3 (p.164): "The result refers to the named member of the structure or
  union to which the pointer expression points, and the type is the type of the
  member".
  
  A green mutation found it: replacing mtod's 16-bit add with a 32-bit one should
  carry into the next bank, and did not, because the offset had been sign extended
  back to the right answer.  The kernel's own C changes too, so the ufs and ufsdir
  function-pointer tables move.

- net: link the stack; mbufs run
  All of net/, netinet/ and the socket layer but uipc_syscalls.c and uipc_usrreq.c
  link into four code banks over the data bank, and the last module to load runs
  mbinit and domaininit.  AF_UNIX stays out of the domain list until its code links.
  
  The code is 182 KB and the data image 41 KB, 35 KB of that the mbuf pool, so five
  banks in all.  MOD_BANK_MAX is 13 and MOD_EXT_MAX 24; shortening two loader
  messages pays for it, and the core bank has 20 bytes free.
  
  machine/net_kern.c gives the code its kernel routines through the same kc_ seam
  the other modules use; cpfromkern and mfkd keep pdp/net_copy.s's interface.  What
  later phases replace is in machine/s2_stubs.c.  timeout is empty for now, so no
  timer fires yet.
  
  netprobe now checks the data model on the machine: sizeof(struct mbuf) is 128,
  struct ipovly and struct ip are 20, struct tcpiphdr is 40, and struct inpcb,
  tcpcb and socket fit an mbuf; dtom undoes mtod; a cluster reached through a
  wrapped m_off stays in its bank; the pool exhausts at its count and refills; and
  m_copy, m_adj and m_pullup give the right bytes.  A 32-bit mtod reports case 18.

- net: spl, in_cksum, and MGET at interrupt level
  The 65816 has one mask, so splimp and splhigh set I and return the I bit as it
  was, as kc_spltty does; splx restores it.  splnet masks nothing.  On the PDP-11 it
  holds off the network software interrupt, and here netintr runs only at the
  kernel's deferred-work drain, which kernel code reaches only by sleeping, as it
  does upstream.  Masking through TCP processing would stop the VBL.
  check_spl_balance now covers the network files for splimp and splhigh.
  
  in_cksum is 65816 assembly with upstream's odd-byte handling (pdp/in_cksum.c),
  checked on the machine against values computed independently, across split and
  empty mbufs.
  
  MGET's `(ms&0340) <= 0100' reads a PDP priority, and spl returns a bit here, so
  the test was always true and an interrupt-level M_DONTWAIT ran the protocol
  drains.  It tests the bit now.
  
  The wait channel is an address's low 16 bits.  The kernel's fixed channels are
  $FFxx, so an assembly check keeps the data image below them, which leaves aliases
  only with other modules' address channels, whose sleepers re-test.

- net: netintr runs at the deferred-work drain
  schednetisr sets netisr under upstream's own splimp, and setsoftnet marks the
  summary word the kernel's drain already tests, at syscall exit and in the idle
  loop.  The drain enters the tty bank as it does for soft output; after kc_ttdrain
  the tty bank calls netintr through a vector, which is empty until the network
  modules load.  No C context is live at those sites, so the shared kernel-C
  register file is free, and a kernel with no network modules pays no new test.
  
  netintr is pdp/net_trap.s's loop in C, with its IP and RAW arms, and it must not
  sleep, as a software interrupt must not.
  
  The core bank is untouched.  The two doors are tty-bank slots, and a module takes
  the kernel bank from SYS_KCALL's bank-0 JML cell.
  
  netprobe checks that schednetisr is not synchronous, that netintr runs after the
  syscall returns, and that a pass scheduling itself runs again inside the same
  entry.  Without the loop the last of those fails.
  
  Latency is the drain's: about 67 ms past a compute-bound C program, whose
  safepoint yields every four VBLs.  Assembly and goto-formed loops wait for their
  next syscall.

- net: measure the kernel stack under the network code
  tools/net_stack_depth.py walks fcc's output for frames, pushes and calls, with a
  table for the calls through pointers.  The deepest netintr chain is 515 bytes and
  sosend 391, against kernel.kstk's 1024.  Both include PRU_CONTROL paths a real call
  cannot reach and a guess for the driver, so S2 measures on the machine.

- net: the cluster array has room for its alignment
  mbinit aligns the cluster pool with `(xmbutl | CLBYTES-1) + 1', which wastes a
  whole cluster when the array is already aligned.  uipc_mbuf.c's slack is 7 mbufs,
  896 of the 1024 bytes that takes, so in one layout out of eight the last cluster
  ran up to 128 bytes past the array into the next global.  The current layout
  happened to be safe, and any new tentative definition could move it.  Upstream
  has the same arithmetic; XMBUTL_SLACK is a full cluster under fgx.
  
  netprobe case 19 checks the size and where the pool actually landed.

- net: a partial set of network modules is refused by name
  The last module to load walked every module's link entry.  One that never loaded
  left a zero link and a zero bank, so the walk transferred to bank 0, offset 0, and
  that crash erases its own evidence.  A missing file, a refused module or a short
  modload command was enough.
  
  It now names the missing module and fails its init, and a code module that finds
  no bsdnetd fails too rather than reporting success.  The netpartial test loads
  partial sets and checks the machine survives.

- netpartial: the assertion is not satisfied by its own command line
- net: netintr runs on a stack of its own
  The drain reaches netintr from the idle loop as well as from syscall exit, and
  the idle loop stands on the 512-byte scheduler stack, which the static chain
  already nearly fills.  FGX_STK_NET is 1024 bytes directly below it in the mapped
  $D000 bank; check_bank0_geometry.py holds the placement.  netintr_enter moves S
  there, sets fcc's stack floor for it so an overflow halts through _fcc_stkoflow,
  opens interrupts, and restores all three on the way out.  2.11BSD's sleep() has
  no counterpart for this check: net_kern.c's sleep panics by name when netintr is
  running, since a second entry would overwrite the first on the one stack.
  
  bsdnet_init paints the stack and hooks the drain first, because its initializers
  may schedule.  check_mx now covers bsdnetd.  kernel.netprobe's value reaches the
  compile: 2 and 3 select the halting cases, netstkovf and netsleep.

- net: callouts, ticked from netintr
  machine/net_callout.c is timeout, untimeout and softclock from 2.11BSD's
  sys/kern_clock.c, on a table of 20 private to the network modules.  There is no
  clock interrupt to charge each tick, so net_charge takes the ticks that have
  passed, in netintr and before each insertion: without the second, a new entry
  was charged for time before it was armed and fired up to 8 ticks early.
  
  The heartbeat marks the drain every 8th tick, 11 bytes in core, so timers run on
  a quiet machine.  A kernel with no network modules pays one kc_ttdrain scan 7.5
  times a second.  mfkd's lbolt called kc_ticks with no buffer; it passes one now.

- net: lo0 comes up, and an ICMP echo crosses the real IP path
  bsdnet_init now follows netstart() in 2.11BSD's sys/sys_net.c: mbinit, loattach,
  ifinit and domaininit at splimp, then 127.0.0.1 on lo0 through in_control's
  SIOCSIFADDR, which upstream leaves to ifconfig.
  
  The probe sends an echo through ip_output, looutput, ipintr and icmp_input, and
  sees the request and the reply counted, then has a bad IP header checksum refused
  with no answer.  A lo0 echo reaches 330 bytes of netintr's stack from its paint,
  against 469 from net_stack_depth.py, which now leaves PRU_CONTROL out of the walk
  and follows raw_usrreq to rip_output and net_softclock to its timers.

- net: the W5100's bus for the network modules
  machine/w5_asm.s holds the chip primitives the driver is written over: the lock
  net.mod's U2_LOCK takes, register reads and writes, and copies to and from the
  rings.  They address the chip through X, long-indexed from slot 0's addresses,
  so one routine serves any slot with no patch table.  The kernel's bus state is
  reached with DBR on the live kernel bank.
  
  The network modules now hold kernel addresses, so they carry the build identity
  as net.mod and bpf.mod do, from their own list in gen_kernel_exports.py.

- net: the MACRAW driver
  net/if_w5.c is an Ethernet ifnet over the W5100's socket 0, shaped after deoutput,
  destart, deread, deget and deioctl in 2.11BSD's pdpif/if_de.c, now vendored.
  MACRAW with the MAC filter is $44 in Sn_MR and the frame's 2-byte header includes
  itself; MR's ping block goes on so icmp_input answers pings rather than both.
  
  Attach claims socket 0 from the kernel's allocator, as bpf_open does, and with no
  card or the socket held the stack carries on with lo0 alone and says so.  The
  address and netmask are those DHCP left in the chip.
  
  Nothing runs from the interrupt: the ISR now marks the drain as well as disarming
  itself, 3 bytes in core, and netintr drains.  w5rint takes 8 frames a pass and asks
  for another.  A length the ring cannot hold reopens the socket and counts an
  error, and a frame with no mbuf to go into is skipped and counted.  It also polls,
  so a lost interrupt costs 133 ms.
  
  W5100 datasheet v1.1.6 is silent on MACRAW beside open sockets and on the MAC
  filter bit, which is from Linux's w5100.c and the W5100S manual.

- fcc: a struct argument is a copy whatever the declaration says
  K&R A.7.3.2: "In preparing for the call to a function, a copy is made of each
  argument; all argument-passing is strictly by value."  fcc made the copy only when
  the parameter's type was in scope.  Through an old-style declaration or a call
  before the definition, it pushed the 2-byte address of the struct while the callee
  read the value from the same slots.  2.11BSD's in.h declares `u_long in_netof();'
  and route.c's inet_hash calls in_netof(sin->sin_addr), so every network route was
  filed under garbage and rtalloc answered ENETUNREACH.
  
  With no parameter type, the argument's own struct type now gives the size.  The
  "by-value struct argument not yet supported in a variadic call" reject goes too:
  fcc treats `()' as variadic, so it stood in the way of exactly these calls, and the
  fixture reads a struct back through va_arg.
  
  va_arg(ap, struct s) needed one more: A.7.2, "A parenthesized expression is a
  primary expression whose type and value are identical to those of the unadorned
  expression", and `s = (*p);' was refused where `s = *p;' was not.  It now takes
  the same pointer.
  
  Fixture M46/struct_arg_olddecl.

- net: ARP and an echo on the wire
  The probe sends an ICMP echo to the gateway the chip holds.  arpresolve holds the
  frame, the ARP reply releases it, and the reply comes back through w5rint, ipintr
  and icmp_input.  A burst of 45 echoes with the drain held overruns the 2 KB ring:
  33 frames arrive, the near-full ring is counted, and the machine answers afterward.
  netnoreply aims at an unused address, and arptimer clears the entry unanswered.
  
  netftp gets a 1,110,016-byte file through ftp's passive mode over the chip's own
  TCP while the stack holds socket 0, and its size and sum(1) match the host's copy,
  so the emulated chip routes by port beside MACRAW.  It needs the shipping rc.local:
  the suite's starts inetd and ntpd, which leave ftp no socket for data.

- bpf: netdump reads packets again, and watches the kernel stack
  /dev/bpf0 is a record device with no d_read, and since record devices are refused
  at _Chardev_Bulk rather than looped, every read of it answered EIO without reaching
  the driver: netdump listened and never printed a packet.  bpf_dread is cdevsw's
  d_read, one whole record through vfs.mod's uiomove, as _PtyM_DRead is.
  
  With the kernel network stack attached, socket 0 is the stack's.  bpf_open finds
  VT_BSDNET and reads a ring of 8 records that net/if_w5.c fills from both w5rint and
  w5start, instead of claiming the socket.  A full ring counts into BPF_Sat, so
  netdump's "[saturated N]" keeps its meaning, and with no stack, or a stack with no
  driver, capture is direct as before.  The ring is in the network modules' data, so
  a boot without them pays 2 bytes of heap.

- netprobe: the wire samples see what the same netintr entry did
  The samples ran in np_hook, before ipintr, so an answer that arrived in this entry
  waited for the next one and every round trip read one poll period.  np_tail runs
  after the loop.  The probe also reports how long the burst took to drain.

- net: a torn read of the receive count does not cost the ring
  The chip updates Sn_RX_RSR as frames land.  Two byte reads across a change to the
  high byte come back 256 short, the head frame's length then exceeds the count, and
  the socket was reopened with every queued frame lost.  w5rint now reads until two
  reads agree, as WIZnet's reference drivers do.

- net_stack_depth: the socket calls a process makes, measured
  The calls run on the caller's 1024-byte kernel slot, which cannot switch
  stacks because sbwait sleeps on it.  A UDP sendto walks to 766 bytes,
  about 890 with the entry and an interrupt frame; sendit's 16-entry iovec
  array is 300 of them.  TCP's worst sendto is 826 and is recorded for S4.
  The walk now uses the W5100 driver's real frames in place of a guess.

- libc: the socket errnos 2.11BSD's network stack answers
  EINPROGRESS, EALREADY, EPROTONOSUPPORT, ESOCKTNOSUPPORT, EPFNOSUPPORT,
  ENETDOWN, ENETUNREACH, ENETRESET, ECONNABORTED, ESHUTDOWN, ETOOMANYREFS,
  EHOSTDOWN and EHOSTUNREACH, with 2.11BSD's numbers (usr/sys/h/errno.h)
  and syserrlst's messages in 4.3BSD-Reno's wording (sys/errno.h), which is
  the same for all thirteen.  strerror(ENETUNREACH) answered "Unknown
  error: 51"; M11/lc_errno now checks it.

- bsdnet: a process inside the stack -- sleep, signals, setjmp, errno
  sleep() is 2.11BSD's (sys/kern_synch.c): a signal that breaks a sleep
  above PZERO leaves EINTR in u_error and longjmps to u.u_qsave, where
  uipc_syscalls.c's setjmp arms catch it; an ordinary wakeup leaves 0.  u is
  one global, so the caller's copy is kept across the sleep in a slot of its
  own, by pid, sized from kernel.nproc: sleep is at the bottom of the deepest
  socket call and its stack has no room for a copy.  u_ofile moves to the
  end so the copy stops short of it.
  
  setjmp and longjmp are the kernel's, after pdp/mch_xxx.s, in libc's layout
  less the signal mask: S, D, DBR, the return address, fcc's frame cells and
  its callee-saved band.  Probe case 51 longjmps out of a recursion and reads
  a local by an address taken afresh, which goes wrong if _fcc_fb is not
  restored.
  
  suser() sets EPERM as sys/sys_net.c's does, and the stack's EWOULDBLOCK is
  EAGAIN, userland's one would-block errno; case 52 fails the build if they
  differ.

- bsdnet: sogetnam and sogetpeer pass pr_usrreq real null pointers
  Both call through so_proto->pr_usrreq, which has no prototype, with bare
  0s for its unused mbuf arguments.  K&R A.7.3.2: "The effect of the call
  is undefined if the number of arguments disagrees with the number of
  parameters in the definition of the function, or if the type of an
  argument after promotion disagrees with that of the corresponding
  parameter."  A 0 is an int, which on the PDP-11 is a pointer's size and
  here is half of one, so udp_usrreq read its arguments shifted and freed a
  stray mbuf: getsockname(2) on a kernel socket panicked mfree.  They are
  (struct mbuf *)0 now; no other call through a function pointer in the
  port passes a bare 0.

- bsdnet: a process's socket call, into uipc_syscalls.c's bodies
  bn_sysent is net.mod's way in: a far pointer in bsdnetd's bn_sys cell,
  called with a block naming the syscall's registers on the caller's
  kernel stack.  It runs kernel C's register page and the data bank, and
  bn_sys.c turns FGX's libc argument blocks into the struct a each body of
  2.11BSD's uipc_syscalls.c reads through u.u_ap: bind, connect, sendto,
  recvfrom, send, recv, setsockopt, getsockname, getpeername, shutdown.
  read and write are sys_generic.c's sorw, select is sys_socket.c's
  soo_select, which arms sb_sel so a datagram wakes the selector, and
  close is soclose.  pdp/trap.c's syscall() is the model for the entry:
  one setjmp, through which a sleep a signal breaks returns its EINTR.
  
  The descriptor stays net.mod's, so getf() answers one static file
  standing for it and falloc and ufalloc are panics nothing reaches:
  socket creation calls socreate directly.  copyin, copyout, uiomove
  (sys/kern_subr.c) and netcopyout (pdp/net_copy.s) copy through far
  pointers.  selwakeup wakes FGX's one select channel, and sosend's
  SIGPIPE is posted to the calling process.  MSG_DONTWAIT, which FGX's
  <sys/socket.h> has and 2.11BSD does not, is SS_NBIO for the call.
  
  sys_socket.c is vendored verbatim; uipc_syscalls.c now links, in
  bsdnet3 with the rest of this.

- net: a UDP socket is the kernel's when the network modules are loaded
  socket(AF_INET, SOCK_DGRAM) with bsdnetd registered takes a descriptor
  tagged XPORT_KSO, owning no chip socket, and asks the network modules
  for a struct socket, whose offset the record keeps over SOCK_FAddr.
  Every op on such a descriptor -- bind, connect, sendto, recvfrom, send,
  recv, setsockopt, getsockname, getpeername, read, write, shutdown,
  select's status and FIONREAD, the SIOCGIF ioctls and close -- goes to
  net_kso.s first, ahead of the AF_UNIX and loopback arms, and from there
  to the kernel's stack; listen and accept answer EOPNOTSUPP and EINVAL as
  udp_usrreq and accept would.  Without the modules nothing changes.
  
  loopprobe -u runs the cases over lo0 and netudp runs it.  FIONREAD on a
  datagram socket counts the sender's address as 2.11BSD's sbappendaddr
  does, so seven bytes read as 23.

- fcc: a struct argument written `*p' is the whole struct
  K&R A.7.4.3: "If the type of the expression is ``pointer to T,'' the type
  of the result is T."  A.7.3.2: "In preparing for the call to a function,
  a copy is made of each argument; all argument-passing is strictly by
  value."  fcc types a dereference for a scalar read, so with p a struct
  pointer, f(*p) pushed the struct's first word and the callee read the
  rest of its parameter from the caller's stack.  It did so through an
  old-style declaration and through a prototype alike.  2.11BSD's
  if_ether.c arpresolve calls in_broadcast(*destip); in_broadcast saw half
  of 255.255.255.255, and every broadcast became an ARP request for it.
  
  A `*p' argument whose pointee is a struct is now walked as the pointer
  and copied as any struct argument is.  Fixture M46/struct_arg_deref: a
  parameter, a register parameter, a global pointer, *(w + 1), a 6-byte
  struct, and a prototype; it returned 63 before.  Goldens 777/777.

- fcc: a store through an element of an array of struct pointers
  `ms[k]->m_len = x' died "expected '='" while `return (ms[k]->len)' compiled.
  K&R A.7.3.1: "A postfix expression followed by an expression in square
  brackets is a postfix expression"; A.7.3.3 makes that followed by an
  arrow and an identifier a postfix expression too, and A.7.17 asks of the
  left operand only that it be a modifiable lvalue.  The statement layer
  had no store arm for an index followed by an arrow.  It now routes the
  shape to the lvalue walker, gated on the base being an array of struct
  pointers, so no shape that already had an arm moves: =, op= and ++ all
  reach it.
  
  Fixture M46/store_index_arrow: local and global arrays, a long member and
  a computed index.  Goldens 778/778.

- bsdnet: a checksum's overlay is cleared whole
  udp_input, udp_output, tcp_input, tcp_template and tcp_respond zero the
  IP overlay's two queue pointers (ih_next, ih_prev) before in_cksum sums
  the header as bytes.  A pointer fcc stores is its offset and its bank;
  the fourth byte is the pad and is left as it was.  On a received datagram
  that byte still held the high byte of ip_len, so every UDP datagram
  longer than 255 bytes failed its checksum -- a DHCP OFFER among them --
  and passed on lo0 only while small.  IH_CLRQ (ip_var.h) clears the eight
  bytes with bzero on fgx and keeps upstream's assignment elsewhere.

- libc: the resolver waits for its answer with select
  _dns_resolve polled recvfrom 90 times a try for an EAGAIN, which a
  datagram socket's receive does not give: it waits for a datagram, as
  2.11BSD's soreceive does, so a lookup whose nameserver never answered
  waited for ever.  Each try now waits 1.5 s in select and reads only when
  something has arrived.  recvfrom was also passed its fromlen as the
  integer 16 where it takes a pointer and writes back through it.
  
  ntpd's test stages a resolv.conf naming a nameserver no route reaches, so
  its lookups really query: with none the resolver returned before
  recvfrom and the old one passed too.

- net: the network modules at every boot, an address, and routes
  /etc/rc loads bsdnetd and bsdnet0-3 after net and before /etc/netstart,
  so dhclient's socket is the kernel's, as every UDP socket now is; a
  machine with no card still has lo0.
  
  With no address in the chip, w5 takes 0.0.0.0, as early BOOTP clients
  were configured: in_ifinit routes network 0 to the interface, and
  in_netof(255.255.255.255) is 0, so a DISCOVER to the broadcast address
  leaves through w5 from 0.0.0.0 and the server's broadcast reply is ours
  in ip_input.  dhclient asks for that broadcast reply.  A host route for
  255.255.255.255 to the interface keeps a later DISCOVER off the default
  route once there is an address.  The default route goes through the
  chip's gateway register.  rtrequest deletes a route only when its gateway
  matches, so the driver keeps the gateway and address it routed by and
  deletes those first.  Inbound ARP is dropped while the address is 0.0.0.0:
  in_arpinput would take every RFC 5227 probe for a duplicate of it.
  
  SYS_IFCONFIG's set writes the chip as before and then tells the stack,
  which reads the address back from the chip (BNOP_IFCHANGED), past
  in_control's suser check, since the chip already has it.
  
  dhclient waits for a reply with select and what is left of its timeout,
  since a receive now waits for a datagram.
  
  Probe cases 54 and 55, on the card in netw5: an address off the net goes
  through the gateway, the broadcast address through the host route, and a
  new gateway replaces the default route.  netw5 stages rc.netlate, rc.in
  without the network modules, so they load after DHCP as its wire cases
  need.  Cases 57 and 58 check in_cksum over chains against a flat sum.

- loopprobe, unixprobe: their UDP sockets are the kernel stack's
  unixprobe's idle-socket check makes the socket non-blocking first, since
  a datagram socket's recvfrom waits for a datagram as soreceive's does,
  and a send with no card answers ENETUNREACH: lo0 is always there, so
  in_pcbconnect picks it and ip_output reports the missing route.
  loopprobe's setsockopt checks get 2.11BSD's answers: SO_LINGER with an
  int is EINVAL (sosetopt wants a struct linger), and a level other than
  SOL_SOCKET on a UDP socket is EINVAL from ip_ctloutput.  loopprobe -u
  gains a 300-byte datagram, more than one mbuf holds.

- bsdnet: ifioctl passes pr_usrreq its command as a pointer
  ifioctl's default arm hands an interface ioctl the socket's protocol
  does not know to pr_usrreq as (so, PRU_CONTROL, cmd, data, ifp), with
  cmd an int.  pr_usrreq has no prototype, and K&R A.7.3.2: "the effect
  of the call is undefined if ... the type of an argument after promotion
  disagrees with that of the corresponding parameter."  udp_usrreq and
  in_control read three mbuf pointers; the int is half of one here, so
  data and ifp arrived shifted and SIOCGIFADDR answered EADDRNOTAVAIL for
  every interface.  The command goes as (struct mbuf *)cmd, as
  sys_socket.c's soo_ioctl already passes it.
  
  ifcprobe expects lo0's flags as 2.11BSD's if_loop.c leaves them, UP and
  LOOPBACK: loattach never sets IFF_RUNNING.

- loopprobe, ntpd: datagrams across processes, signals and daemons
  loopprobe -u adds four cases on the kernel's UDP:
    eintr  a receive a SIGALRM interrupts answers EINTR, the handler has
           run, and the socket still works;
    two    a child sleeps in recv while the parent's connected send draws
           ECONNREFUSED from the port unreachable; then the child gets its
           own datagram and its own errno;
    fork   a socket shared across fork survives the child's close;
    size   a 200-byte datagram read with 50 bytes gives 50 and drops the
           rest, and a send over the send buffer's limit is EMSGSIZE.
  loopprobe -s sends a syslog record to 127.0.0.1:514, and netudp runs it
  against syslogd -u and expects the record on the console.
  
  ntpd's test stages an ntp.conf with a numeric peer, 127.0.0.2, beside a
  named server the resolver cannot reach, and ntpdc asks ntpd for its
  peer table over lo0 and prints the peer.  ntpd sends no reply at all
  when it has no peers.

- bsdnet: the W5100 interface is wz0
  The ifnet was named "w5".  2.11BSD's ifunit (net/if.c) takes the first
  digit of a name as its unit, so the "w50" SIOCGIFCONF reports parsed as
  interface "w", unit 5, matched nothing, and SIOCGIFFLAGS answered ENXIO:
  ntpd logged "get interface flags: Device not configured" on every boot
  with a card.  "wz" carries no digit, as 2.11BSD's own drivers' names
  (il, qe, de) do not.

- netprobe: the wire cases wait for the lease; the tests load at boot
  With the network modules loading at boot, the probe reached its wire
  cases before dhclient had put a gateway in the chip and echoed to
  0.0.0.0.  The wire start now waits in state 13 until GAR is set, and
  runs the route cases (54, 55) again there, since at init there is no
  gateway to route through.
  
  The tests written when the modules were loaded by hand:
    netw5, netnoreply  boot the release rc and read what the boot loaded;
                       netw5 also checks ntpd finds its interfaces
    netprobe           reads the boot's log
    netbusy, netstkovf,
    netsleep           stage the release rc less the network modules, so
                       the command's modload is still the trigger
    netdumptap         the same, and its workload takes a lease under
                       netdump so the probe's ARP and echo are watched
    netftp             runs on the standard image; with the probe its
                       name lookup could fall in the probe's undrained
                       burst

- net: UDP is the kernel stack's alone
  A datagram socket no longer opens one of the W5100's sockets.  The chip's
  UDP transport is gone: _Udp_OpenAt, _Udp_SendCore, _Udp_RecvCore,
  _Udp_PortShare and _Udp_Connect, the XPORT_UDP arms of the transport
  seams, _So_Send's peer handling, getpeername's datagram arm, and
  _So_UdpPeer, _So_UdpPeerLoad, _So_UdpFrom and _Sock_HwShared.  Without
  the network modules socket(AF_INET, SOCK_DGRAM) answers EPROTONOSUPPORT,
  which is 2.11BSD's socreate (sys/uipc_socket.c) when no protosw matches.
  
  SO_REUSEADDR is accepted and no longer stored: its only reader was the
  chip's port sharing.  The boot init no longer writes socket 0 as a UDP
  socket to 255.255.255.255:67, which it never opened.
  
  ifconfig's options line, ifconfig(8), networking.md and modules.md say
  UDP is the kernel stack's.  loopprobe -n opens one UDP socket, and
  netudp_nomod runs it without the modules.

- bsdnet: the transmitter sends queued frames back to back
  w5start ended its pass when the chip was still sending the previous
  frame, and the next one waited for a later netintr entry.  It now polls
  the free count up to 130 times, 3 ms at the 23 us a read measures, over
  the 1.2 ms a full frame takes on a 10 Mb wire, and only past that leaves
  the rest for the next pass.
  
  Probe case 56 queues five full 1066-byte echo requests to the gateway
  with the transmitter held, releases them and counts all five out in one
  w5start.  MAME's uthernet2 reports the ring free as soon as SEND is
  issued, so there the case passes with no wait at all; it discriminates
  only on hardware.

- mame_test: Uthernet II tests run alone
  Every emulated Uthernet II has the same MAC, 00:08:dc:f6:00:01, so two
  card tests run in parallel lease the same address from the LAN's DHCP
  server and take each other's frames: the kernel stack logs a duplicate
  IP address, and DNS replies go to the other machine.  A manifest whose
  mame_slots name uthernet2 now joins the serial tail, after the parallel
  batch drains, as timing tests and save-state users do.

- net: a kernel socket forward keeps its caller's descriptor
  _Kso_Do and _Kso_DoIoctl hand a socket call to the kernel's stack, which
  may sleep: socreate's m_getclr(M_WAIT) waits on mfree when mbufs run
  out.  Another process's call meanwhile rewrites the shared
  _sockTmpOff, and socket(2) read it after the forward to store the new
  struct socket and to fill the FCB, so it could write into another
  process's descriptor and leave its own record without a socket.  Both
  forwards now keep the caller's _sockTmpOff on the stack and put it back
  before returning, which covers socket(2) and close(2)'s free of the
  descriptor after soclose.

- bsdnet: a socket call has its slot's stack floor
  fcc's stack guard compares S against _fcc_stkfloor on the kernel-C
  page, which is 0 for a process's kernel calls, so a socket call that
  ran off its kernel slot wrote into the slot below.  bn_sysent now sets
  the floor to the running task's slot base (_kCurKStkBase, exported to
  the network modules) plus FCC_STK_FLOOR_MARGIN, and restores the
  page's floor at return; swtch already saves the band holding it per
  task.
  
  kernel.netprobe = 5 makes the first socket call recurse, and
  netkstkovf asserts it halts through _fcc_stkoflow with the floor of
  the slot it ran on.

- bsdnet: sendit takes its name and rights in mbufs
  2.11BSD's sendit builds the destination name and the access rights in
  two MSIZE buffers on the kernel stack, 256 bytes of a 300-byte frame.
  On a process's 1024-byte kernel slot that left TCP's deepest sendto 28
  bytes short of the 128-byte margin.  sendit now gets them through
  sockargs, from 4.3BSD-Reno's kern/uipc_syscalls.c (m_get(M_WAIT, type),
  EINVAL past MLEN), less Reno's COMPAT_43 arm and its sa_len store, and
  frees both on every return, including the interrupted one.
  
  net_stack_depth.py --check walks bn_sys, adds 60 bytes of entry and 64
  of interrupt frame, and fails under 128 spare: 996 of 1024 before,
  854 after.  socreate, sogetnam and sogetpeer join the indirect-call
  table as pr_usrreq callers.

- fs: _Fcb_Alloc returns in its caller's mode
  Its header said it returned with M=1 and X=0 and no PLP, and a caller
  in net_loop.s repeated it.  Every exit is a PLP, so the caller's M and
  X come back; code written to the header ran its 8-bit stores as 16-bit
  instructions.  The header and the caller's comment say so now.

- net: a datagram socket's FCB names its struct socket
  A UDP socket on the kernel stack took one of net.mod's twelve socket
  descriptors only to hold the struct socket's address.  The FCB now
  holds it, in FCB_SockSo (FstPriv+0, two bytes), as 2.11BSD's f_data
  holds a socket; FCB_SockIdx moves to FstPriv+2 for the transports that
  still use the table.  socket(2) makes the struct socket, then the FCB
  (_Kso_Socket), and closes it again if the process has no descriptor
  left.  _Sock_FdToDesc leaves the fd's socket in _sockTmpSo, which
  read, write, select, close and every socket call test first, so these
  sockets are as many as memory holds.
  
  Every ioctl on such a socket goes to soo_ioctl (sys/sys_socket.c):
  FIONBIO sets SS_NBIO on the socket, FIONREAD stores so_rcv.sb_cc as
  the int FGX's ioctl takes where 2.11BSD's is a long, SIOCATMARK
  reads SS_RCVATMARK, and FIOASYNC and the process-group ioctls answer
  ENOTTY as the kernel did.  The descriptor's SOCK_NB no longer reaches
  the stack.
  
  loopprobe -u case many opens twenty UDP sockets in one process and
  reads a datagram from each; it failed at the ninth before, on EMFILE
  from the full table.  The core bank has 0 bytes free after this.

- libc: listen passes its backlog, accept names the peer
  listen(2) took only the descriptor and sent the kernel a backlog of 0,
  and accept(2) took only the listener and never filled in the peer's
  address, though <sys/socket.h> declares both with 2.11BSD's arguments.
  listen now passes the backlog in X, which 2.11BSD's solisten sizes
  so_qlimit from.  accept asks the new socket's getpeername for the name
  when the caller passes one, and cuts it to *addrlen as 2.11BSD's
  accept() does.
  
  <sys/socket.h> gains SO_LINGER and struct linger, from 2.11BSD's
  sys/socket.h.

- bsdnet: listen and accept on the kernel stack
  BNOP_LISTEN runs 2.11BSD's listen() (sys/uipc_syscalls.c) with the
  caller's backlog.  BNOP_ACCEPT runs accept() whole: soacc1's wait,
  the descriptor, soqremque and soaccept.  net.mod has taken the FCB
  before the call, as accept() takes its descriptor before the dequeue,
  so falloc and ufalloc hand accept() a static struct file and the new
  socket comes back from its f_socket; an accept that fails after the
  dequeue closes the socket.  The name is left to the caller's libc.

- net: TCP sockets are the kernel stack's
  With the network modules loaded, socket(AF_INET, SOCK_STREAM) makes a
  2.11BSD struct socket that its FCB names, like a UDP one, so TCP
  connections are as many as memory holds.  listen(2) forwards with the
  backlog.  accept(2) on a kernel socket takes the new FCB first, then
  waits and dequeues on the stack, then names the socket in the FCB;
  an accept with no descriptor left answers EMFILE and leaves the
  connection queued, and an accept the stack refuses gives the FCB back.
  Every shutdown(2) how goes to net.mod now, so a kernel socket's
  SHUT_RD reaches soshutdown; for the chip's sockets net.mod answers it
  as the kernel did.
  
  loopprobe -t runs TCP cases over lo0: 10 KB each way, a non-blocking
  connect, a refused connect, data written and closed at once, a reset
  from SO_LINGER 0 with ECONNRESET, EPIPE and SIGPIPE, a listener
  shared across fork, MSG_OOB, and the names of both ends (nettcp).
  loopprobe -m holds 16 connections open at once and moves 1 KB each
  way on each (tcpmany): it stopped at the second before, on the
  loopback rings' one pending connection.  Plain loopprobe's listener
  sets SO_REUSEADDR, since a run right after another meets TIME_WAIT;
  its MSG_OOB refusal checks go with the rings that refused, and a
  connect on a listener expects soconnect's EOPNOTSUPP.

- telnet: urgent data as 2.11BSD sends it
  TCP carries urgent data now, so telnet's send(MSG_OOB) and its
  SIOCATMARK recv are 2.11BSD's again (usr/ucb/telnet.c): the in-band
  fallback on EOPNOTSUPP and its PROVENANCE note go.

- bsdnet: a pool for sixteen connections
  An idle TCP connection holds 8 mbufs, 4 at each end (socket, inpcb,
  tcpcb and header template), and a listener 3, so 16 connections and
  their listener hold 131 of the 170 2.11BSD's PDP-11 pool gave.
  NMBUFS is 280 under fgx, where the pool lives in the network modules'
  data bank rather than a mapped window; bsdnetd's data now runs to
  $E5C2 of its bank.
  
  loopprobe -m adds two cases after the 16 connections.  backlog makes 8
  connects against a backlog of 2 with nobody accepting, and all 8 are
  accepted within 30 seconds, sonewconn having dropped the SYNs past
  3 * so_qlimit / 2 for the clients to retransmit.  exhaust opens TCP
  sockets in five children until something runs out, then closes them
  all, twice: the second round must make as many as the first.  The
  system file table runs out first (NFILE 64, ENFILE at 39); with the
  pool halved for a control, ENOBUFS comes at 26 in both rounds, and a
  socket(2) that finds the pool empty waits in socreate until a close
  frees one, as 2.11BSD's does.  The parent's accepts time out, so a
  child that stops cannot hang the test.

- libc: bind, connect and sendto pass the name's length
  bind(2) and connect(2) dropped their addrlen and the kernel took 16
  bytes, a sockaddr_in, so an AF_UNIX path longer than 13 characters was
  cut and bound a different name.  Both pass addrlen in Y, which the
  call left unused.  sendto(2) packed only an IPv4 address and port;
  its block now carries the sockaddr's own offset, bank and length too
  (words 7-9), so a path can be named per datagram.

- vfs: an AF_UNIX name records its socket
  unp_nameop's v_un carried net.mod's descriptor slot plus one, and the
  vnode a bound socket holds was kept in a 12-entry table indexed by that
  slot.  The caller is now 2.11BSD's uipc_usrreq.c in the network
  modules, so v_un carries the socket itself, its offset in their data
  bank, and the table pairs socket and vnode, NFILE entries, a bound
  socket being an open file.  A bind takes its entry before the walk,
  which sleeps, and gives it back on any failure; an unbind finds it by
  socket.  4.3BSD-Reno's unp_bind and unp_connect, which the function
  carries, are otherwise unchanged.
  
  KSVC_UNPNAME takes the path's bank in Y rather than assuming the
  syscall caller's, since the name now comes from the network modules'
  mbuf or stack.

- bsdnet: AF_UNIX on uipc_usrreq.c
  The unix domain joins domaininit and uipc_usrreq.c and uipc_proto.c
  link, in bsdnet0.  The file-system half is 2.11BSD's supervisor-to-
  kernel calls (sys/sys_kern.c): unpbind, unpconn and unpdet go to the
  kernel's unp_nameop through kc_unpname and KSVC_UNPNAME, with
  unp_inode holding the socket as the mark that it is bound, and iput
  has nothing to release.
  
  Access rights answer EOPNOTSUPP: PRU_SEND refuses a message carrying
  them, and unp_externalize, unp_dispose and unp_gc have nothing to do,
  because upstream passes struct file pointers and an FGX descriptor is
  an FCB these modules cannot name.
  
  bind and connect take libc's name length, or the family's whole
  sockaddr for a binary that passes none, and sendto the caller's own
  sockaddr, so an AF_UNIX path reaches unp_bind and unp_connect whole.

- net: AF_UNIX sockets are the kernel stack's
  socket(AF_UNIX, ...) makes a 2.11BSD struct socket that its FCB names,
  datagram or stream; without the network modules there is no AF_UNIX,
  EPROTONOSUPPORT.  net.mod's unp.s is no longer reached.
  
  unixprobe -s runs the stream type and the names: a pair moving 8 KB
  each way to end of file, ECONNREFUSED from a bound socket that does
  not listen and from a closed socket's name, EADDRINUSE on a second
  bind, and 20 datagram sockets bound at once.  unixprobe's positive
  control asks for SOCK_RAW, EPROTONOSUPPORT, now that SOCK_STREAM
  exists, and a sendto naming a path on a connected socket expects
  uipc_usrreq.c's EISCONN.  unix(4) describes the family as it is.

- net: raw sockets and ping on the kernel stack
  socket(AF_INET, SOCK_RAW, ...) makes a 2.11BSD struct socket on
  raw_ip.c, so ping goes through the kernel's ICMP like everything else;
  without the network modules there is no raw socket,
  EPROTONOSUPPORT.  The chip's IPRAW socket is no longer reached.
  
  A raw socket hands up the whole IP datagram (rip_input), and its
  recvfrom blocks, so ping reads its reply past the IP header, ip_hl
  words in, prints the TTL from it, and waits for a reply in select for
  up to a second.  Every ICMP message the host receives arrives on the
  socket, ping's own echo request among them when it pings 127.0.0.1,
  so only an echo reply with its id and seq counts, as before.  A raw
  socket is root's (raw_usrreq.c, SS_PRIV), so ping is installed setuid
  root, as 2.11BSD's Makefile installs it (usr/bin/ping/Makefile:30).
  
  pingloop pings 127.0.0.1 three times over lo0; it timed out three
  times before.

- libc: the resolver's nameserver address names its family
  _dns_resolve built the nameserver's sockaddr_in with AF_INET in byte 1.
  sin_family is a short, stored low byte first, so the family read as
  0x0200 and the kernel stack's in_pcbconnect refused the address: every
  name lookup failed and ftp(1) answered "Unknown host".  The chip's UDP
  core read only the port and address, which is why it never showed.
  
  AF_INET now goes in byte 0.

- inetd: a listener is bound once and accepts forever
  Every TCP socket is the kernel stack's, where accept(2) leaves the
  listener listening, as 2.11BSD's does.  inetd's main loop goes back to
  upstream's: no re-arm after each accept, and no budget of three wire
  listeners, which was the W5100's socket count.  A service that cannot
  be bound is still carried as down and retried every RETRY_SECS.
  
  ROADMAP's "who re-arms a TCP listener" item is answered by this and
  removed.

- ifconfig: no offload options line
  The W5100 no longer carries IP, ARP, TCP or ICMP: its socket 0 is a
  MACRAW frame pipe under the kernel stack, so the options=<TCP4,...> line
  described hardware nobody uses.  The interface shows name and flags,
  then ether and inet, as BSD's does.

- net: the chip transports and the socket table retire
  Every socket is a 2.11BSD struct socket on the kernel stack, reached
  from its FCB through FCB_SockSo.  What the stack replaced goes:
  
  - net.mod's socket-descriptor table and its twelve-entry cap
    (SOCKD_MAX, FCB_SockIdx, the core's table allocation);
  - the W5100's TCP and IPRAW cores and their socket allocator
    (net_xport.s, the hardware-socket half of net.s);
  - the loopback rings (net_loop.s) and the AF_UNIX rings (unp.s), in
    net.mod and their core-bank halves;
  - the core's per-call socket scratch, the select and ioctl paths that
    read it, and close's table teardown.
  
  net.mod's ops now forward to the stack or answer EBADF; the pipe
  shims it still needs are net_kcall.s.  net.mod is 2,838 bytes, and
  the core bank has 525 bytes free where it had none.
  
  The chip's socket 0 keeps the whole of its buffer memory: RMSR and
  TMSR are $03, 8 KB each way, the MACRAW ring is 8 KB in if_w5.c and
  bpf, and the attach line reports the receive size it reads from the
  chip ("rx 8192").
  
  uipc_usrreq.c and uipc_proto.c move to bsdnet bank 2: bank 0 overflows
  at kernel.netprobe 1.
  
  tools/check_net_retired.py fails the build if a definition of any
  retired name comes back.  check_sock_argblk.py holds libc's argument
  block against bn_sys.c, the one remaining reader.  The sleep-safety
  checker's block-save case is the pipe scratch, the live block.

- loopprobe: a bulk mode, and comments for the kernel stack
  -b sends 1 MB over lo0 from a child writer to a reader that counts
  it, prints "BULK <bytes>", and exits 0 only if every byte arrived; run
  under time(1) it gives a loopback transfer's rate.
  
  The comments that explained each case by the loopback rings, the
  W5100's slots and the descriptor table now say what the case asserts
  on the kernel stack.  No assertion changes.

- net: the stack's bcopy is 2.11BSD's, in assembly
  bcopy was a C byte loop in net_kern.c.  It is now 65816 assembly in
  net_asm.s, after 2.11BSD's libc pdp/gen/bcopy.s, which is vendored with
  this change: the length is unsigned, and an overlapping move is handled,
  copied backward when the destination is above the source.  MVN moves
  forward and MVP backward, seven cycles a byte; the bank operands are
  patched in place, as uio_copy.s does in the VFS bank.  The C loop only
  ever copied forward, so a move to a higher address in the same buffer
  overwrote its own source.
  
  A 1 MB TCP transfer over lo0 under MAME takes 28.6 s, from 41.0 s.
  
  netprobe case 7 checks bcopy across banks and overlapping either way.
  netprobe.json reads the network lines with grep: more modules load after
  the stack than when it was written, and tail -10 no longer reaches them.

- kernel: an exec laid over its own stack keeps its new home
  A task whose new stack range lands on other tasks' ranges is given a
  home, and so is every task under it (_Uimg_Overlap, then _Uimg_Walk at
  UI_COMMIT or UI_DEFER).  At pass 3, in exec, the new range may also lie
  on the placer's own old range, and the walk gave that a home too.  A
  pid has one home, so Uimg_HomeAlloc replaced the new range's home with
  one for the old range, and Task_FreeStack freed it with the old range.
  The task then ran on a shared range with no home, and the next park or
  restore halted with "uimg: no home for pid N".  login exec'ing the
  shell after a telnet login took this path.
  
  The commit walk now passes over the placer: its old range is freed when
  exec finishes and never needs a home.  2.11BSD has no counterpart; the
  homes are FGX's bank-0 stack overlay.

- ROADMAP: point at #48, the unseeded HEAP_LIM cell
- forkpair: lim takes the HEAP_LIM seed a dynamic program starts with
  forkpair lim required the HEAP_LIM cell to read $FFF8 at start and in an
  exec'd copy.  That is the loader's seed, and it holds only for a static
  program: the shared-library binder lowers the cell to the lowest library
  core (toolchain/lib/libc_c/ld_bind.c), and libc_init lowers it again to
  its blocks.  forkpair is dynamic, so it started at $F523 and the mode
  failed on every image since.
  
  The mode now takes the value it starts with as its seed: at most $FFF8
  and not below the break.  The exec'd copy is given that value and must
  start with it, rather than with the $E000 its parent left in the cell.

- net: interface and route ioctls reach the stack, and an interface has a link address
  An ioctl on a socket that bn_sys.c does not answer itself now goes to
  2.11BSD's soo_ioctl (sys/sys_socket.c), whose tail sends an 'i' command
  to ifioctl, an 'r' command to rtioctl, and the rest to the protocol's
  PRU_CONTROL.  SIOCADDRT and SIOCDELRT were answered by ifioctl as an
  interface name before, ENXIO.
  
  SIOCGIFCONF returns, after an interface's addresses, its link-level
  address, as 4.3BSD-Reno's ifconf does (net/if.c, net/if_dl.h, vendored):
  an AF_LINK sockaddr_dl with the interface's place in the list, its
  type, and for an ethernet its arpcom's address.  2.11BSD's sockaddr is a
  fixed 16 bytes with a u_short family, so the fields from sdl_index on
  are Reno's and the name, which ifr_name carries, is left out.
  
  Userland gains the setter ioctls (low 16 bits, as the getters),
  <net/route.h> with struct rtentry, <net/if_dl.h>, and AF_LINK.
  ifcprobe -l checks the route ioctls and the link address on lo0.

- libc: inet_makeaddr, inet_network and getnetbyname
  2.11BSD's usr/lib/libc/inet/inet_maddr.c and inet_network.c and
  net/getnent.c and getnbyname.c, verbatim and vendored, with their
  declarations: struct netent in <netdb.h>, the two inet functions in
  <arpa/inet.h>, and the address-class macros of 2.11BSD's netinet/in.h
  (IN_CLASSA_NET and the rest) in <netinet/in.h>.  ifconfig(8) reads a
  host or network name through them.
  
  Fixture M11/lc_inetnet: inet_makeaddr in each class, inet_network on
  dotted, hex and junk input.  It did not compile before (no declaration
  of inet_makeaddr).  The oracle gains its 42; the rest of oracle.json is
  re-sorted, unchanged.

- ifconfig: 2.11BSD's, on the kernel stack's interfaces
  ifconfig is 2.11BSD's usr/sbin/ifconfig/ifconfig.c (4.20.1): one
  interface, its flags, metric, inet address, netmask, broadcast and
  destination through the SIOCGIF* and SIOCSIF* socket ioctls.  The FGX
  ifconfig it replaces read and set net.mod's interface table through
  SYS_IFCONFIG and listed every interface when given none; upstream takes
  exactly one.
  
  Its deltas: XNS is compiled out, the kernel having no NS family;
  NEXTARG takes the pdp11 value; the netmask prints with %lX, libc's
  printf being 4.3BSD-Reno's, where %X is an int and 2.11BSD's is a long;
  and a status line shows the interface's link-level address as an ether
  line, from the AF_LINK entry SIOCGIFCONF returns.
  
  ifconfig(8) is upstream's page with a BUGS section for those, and for
  what 2.11BSD itself does: an interface marked down still carries what
  the routing table sends it, as neither ip_output nor the loopback driver
  tests IFF_UP.

- libc: nlist, after 2.11BSD
  nlist(3) is 2.11BSD's usr/lib/libc/gen/nlist.c, with the a.out offset
  routines of pdp/gen/nsym.c beside it, both verbatim and vendored.  It
  reads a 2.11BSD name list: <sys/exec.h> is upstream's a.out header and
  <nlist.h> upstream's struct nlist.  a.out.h's N_BADMAG, N_TXTOFF,
  N_SYMOFF and N_STROFF sit in nsym.c rather than <a.out.h>, which
  describes FGX's own executables.
  
  <nlist.h> drops n_filler, which pads a two-byte pointer out to the
  union's four bytes; a pointer is four bytes here already, so a program's
  struct nlist and the one nlist reads agree without it.

- kernel: /dev/mem and /dev/kmem, and the stack's name list in /netnix
  /dev/mem and /dev/kmem are 2.11BSD's mmrw minors 0 and 1
  (usr/sys/pdp/mem.c, vendored), in a module, mem.mod, loaded at boot.
  The 65816 has no MMU, so both are upstream's kmem arm,
  uiomove((caddr_t)uio->uio_offset, c, uio), through vfs.mod's uiomove: the
  file offset is the 24-bit address.  The I/O window, $C000-$CFFF of banks
  $00, $01, $E0 and $E1, answers EFAULT, since a read there switches the
  machine's state, and a move stops short of it and of a bank's end.  The
  nodes are character devices 23 and 24, 0640 root:kmem as upstream
  installs them; CHARDEV_MAX goes from 24 to 32 to hold them.  mem(4) is
  upstream's page with the FGX notes.
  
  route(8)'s flushroutes finds the stack's tables with nlist("/netnix")
  and reads `netdata' from /unix for where the network's data is.  On FGX
  the stack's data is one bank, loaded where the boot puts it, so the
  build writes /netnix as a name list only (tools/mknetnix.py): a 2.11BSD
  a.out header and one symbol per label of bsdnetd's data image, each
  value its offset in that bank.  sysctl kern.netdata (KERN_NETDATA 25)
  answers the bank as an address, found through the module registry
  (Mod_FindVtable, VT_BSDNET), 0 with no stack loaded; read-only.
  
  kmemprobe reads the stack's rthashsize through all three, is refused the
  I/O window, writes and reads back a byte of its own through /dev/mem,
  and as uid 1 is refused /dev/kmem.

- klogprobe: the module-bank refusal reads `cannot place'
  The probe makes a fresh kernel log line by loading pty a second time and
  looks for the refusal in what /dev/klog delivers.  The kernel's message
  is `pty: cannot place' since 59684ff took ` in the module bank' off it to
  make room in the core bank; the probe still looked for the longer text,
  so its "fresh kernel line was delivered" case failed on every run since.

- fcc: an element of a braced struct-array initializer may elide its braces
  2.11BSD route(8)'s name list ends `{ "_rthashsize" }, "", };' and fcc
  died "expected '{' for struct-array element": it decided braced or flat
  once for the whole list, from the first element.  K&R A.8.7: "If the
  initializer for a subaggregate does not begin with a left brace, then
  only enough elements from the list are taken into account for the
  members of the subaggregate; any remaining members are left to
  initialize the next member of the aggregate of which the subaggregate is
  a part."  So the question is each element's own: one with no '{' now
  takes its leaves from the list, as the flat form does, and a short one
  before the closing '}' zero-fills the rest, as a short braced element
  already did.
  
  Fixture M46/struct_array_elide: a bare last element, and a bare element
  between two braced ones.  It did not compile before.

- libc: inet_lnaof and getnetbyaddr
  2.11BSD's usr/lib/libc/inet/inet_lnaof.c and net/getnbyaddr.c, verbatim
  and vendored, with their declarations.  route(8) names a network and a
  host part through them.  Fixture M11/lc_inetnet takes inet_lnaof in each
  address class; it did not compile before.

- route: 2.11BSD's, -f through /dev/kmem
  route is 2.11BSD's usr/sbin/route/route.c: add, delete and change of a
  host or net route through SIOCADDRT and SIOCDELRT, and -f, which flushes
  every gateway route.  The FGX route it replaces only stored a gateway in
  net.mod's interface table.
  
  -f reads the routing hash tables out of the stack.  Upstream's pdp11 arm
  takes the network's data address from /unix and the tables' offsets
  from /netnix; the __FGX__ arm beside it takes the address from sysctl
  kern.netdata, the offsets from the /netnix the build writes, and the
  bytes from /dev/kmem, and uses a pointer read from the stack as the
  24-bit address it already is.  <sys/mbuf.h> gives userland the stack's
  mbuf layout to read them with.
  
  The other deltas: XNS is compiled out; the dotted-quad formatter's C()
  takes the pdp11 arm, an int being 16 bits here too, where the other arm
  hands sprintf's %u a long; and savestr's fprintf gains the stderr
  upstream's call leaves out.
  
  ifcprobe -s says whether a datagram to an address leaves, and routecmd
  drives add, delete and -f on lo0 with it.

- dhclient: the lease goes in through ifconfig's and route's ioctls
  dhclient finds its interface and MAC through SIOCGIFCONF, the first one
  with an Ethernet link-level address or the one named, and sets a lease
  as ifconfig(8) and route(8) would: SIOCSIFNETMASK, then SIOCSIFADDR, then
  SIOCSIFBRDADDR, then the default route with SIOCADDRT.  The last lease's
  default route is deleted first, through the gateway /etc/dhcp.lease now
  keeps on its second line, since rtrequest deletes only a route whose
  gateway matches.  An interface with no address yet is given 0.0.0.0
  before the DISCOVER, as early BOOTP clients configured.  It used
  SYS_IFCONFIG, which wrote net.mod's interface table and the chip's
  address registers, and the stack read the address back from the chip.
  
  That read-back goes: w5address, w5setaddr and BNOP_IFCHANGED.  The host
  route for 255.255.255.255 they kept moves into w5ioctl's SIOCSIFADDR arm
  (deioctl's), because in_pcbconnect sends INADDR_BROADCAST to the primary
  interface's broadcast address and the primary is lo0.  MACRAW reads none
  of the chip's address registers, so nothing writes them.
  
  The netprobe's wire cases take the gateway from the default route rather
  than the chip, and case 55 is now one default route after the lease.  On
  the Uthernet (netw5) a boot lease and a second dhclient both bind, with
  one default route and the broadcast host route through the address.

- telnet_loopback: the connect needle is telnet's escape-character line
  telnet prints `Connected to 127.0.0.1.' and `Escape character is '^]'.'
  from status(), which tn() calls only after connect() succeeds
  (src/userland/telnet/telnet.c, 2.11BSD usr/ucb/telnet.c).  The
  backgrounded telnetd prints `telnetd: listening' after its listen(),
  and that line can land in the middle of the client's first one, which
  split the `Connected to' needle while the session itself reached
  `login:'.  The escape-character line is the same fact on a line of its
  own.  `telnet: connect' and `No connection.' are now asserted absent;
  aimed at a port with no listener, the test goes red on both.

- net: SYS_IFCONFIG and its interface table retire; the card is wz0
  An interface is now configured only as in 2.11BSD: through socket
  ioctls answered by ifioctl and rtioctl (net/if.c, net/route.c), on the
  struct ifnet the W5100 driver attaches as wz0.  The FGX interface
  table that stood beside it goes: syscall 70 (SYS_IFCONFIG) answers
  ENOSYS, net.mod's ifconfig op is retired with its number kept, and
  include/ifnet.s, src/kernel/ifconfig_sys.s, libfgx's ifctl(),
  jump-table slot 27 (SYS_NETKC_W5WRITEIP) and BNOP_IFCHANGED are
  removed.  The card is no longer named u2sN anywhere.
  
  The Ethernet address stays the kernel's: src/kernel/hwaddr.s derives
  00:08:DC:F6:00:<slot> at the card's probe, applies /etc/hwaddr.conf,
  and writes it to the chip's SHAR, where if_w5.c reads it at attach.
  The boot line is `net: slot N mac=...'.
  
  unixprobe finds the card through SIOCGIFCONF.  The M37 sockops fixture
  exercises a failing listen() where it called ifctl().
  tools/check_net_retired.py names every retired symbol and the word
  u2s1.
  
  The core bank has 961 bytes free, from about 520.

- libc: sendmsg and recvmsg
  2.11BSD's struct msghdr goes in <sys/socket.h>, verbatim, with the two
  calls' declarations.  The wrappers, in a member of their own
  (sendmsg.c), pass the header's bank and offset with the descriptor and
  the flags as system calls 131 and 132; the kernel reads the header
  whole, pointers and all, and recvmsg writes msg_namelen and
  msg_accrightslen back.  2.11BSD numbers them 28 and 27.
  
  Fixture M37/sockops calls both on a bad descriptor; it did not compile
  before (no struct msghdr).  Its oracle value goes from 42 to 52.

- fcc: a subscript that reads through a pointer keeps its base's bank
  K&R A.7.3.1: "The expression E1[E2] is identical (by definition) to
  *((E1)+(E2))."  The element is E1's, in E1's bank.
  
  A pointer base's bank waits in _fcc_ptr+2 while its subscript is
  evaluated, and fcc staged it again only when the subscript made a
  call.  A subscript that reads through another pointer -- fdp[ap[1]] --
  loads that pointer's bank into the same cell, so the element was read
  at the base's offset in the subscript pointer's bank.  With both in one
  bank the two agree and nothing shows; the far kernel's file table and
  the core bank's argument block are in different banks, and the
  descriptor lookup there found nothing.
  
  ir_ptr_bank_clobbered_since replaces the call-only test at the four
  restage sites: a call, a pointer local's load, or any store to
  _fcc_ptr+2 in the subscript restages the base's bank from its slot,
  and a base restaged that way stays out of the img pairs, as one after
  a call already did.
  
  Fixture M46/ptrptr_index_regptr: the table in the data bank, the index
  array a stack local in bank 0.  It returned 1 before and returns 42.
  M27/pidx_mutidx's golden changes for the same reason (its subscript
  loads p and q), and its comment says so.

- unix: descriptors pass over AF_UNIX, as 2.11BSD passes them
  sendmsg(2)'s msg_accrights carries descriptors; unp_internalize turns
  each into a reference held by the message, unp_externalize installs it
  as a new descriptor of the receiver, and unp_dispose and unp_gc close a
  file whose only reference is a message nobody will read.  The routines
  are 2.11BSD's, usr/sys/sys/uipc_usrreq.c, and the file calls they make
  are its usr/sys/sys/sys_kern.c's: fadjust, fpfetch, fpflags, unpdisc and
  unpgc1, with GETF, ufavail and ufalloc.
  
  The file table is the kernel's (src/kernel/vfs/vfs_file.c), so the
  network modules name a file by a handle, its index plus one, and a
  rights record holds handles, two bytes each, as upstream's holds
  two-byte struct file pointers.  The calls are ops of one far-bank
  routine, unp_fileop, reached through KSVC_UNPFILE and far slot 82.
  f_count counts the message's reference, and so does the FCB's
  FCB_RefCount, from which close(2) decides teardown.  struct file gains
  f_fcb, the FCB the open file is: f_data names the vnode once one is
  open.  A file the collector discards is closed by close(2)'s own path,
  on a descriptor taken for it.
  
  System calls 131 and 132 carry sendmsg and recvmsg to the stack's
  upstream bodies.  A socket call can now run inside another -- closing a
  discarded socket from within a close -- so bn_sys keeps the outer
  call's u-area state per level and hands its answer back in bn_ret.
  
  unixprobe -r passes /etc/rc's descriptor and reads it in the receiver
  after the sender has closed its own; -r gc does that 150 times with the
  receiver closed unread.  unix(4) documents descriptor passing, and its
  BUGS line says a process with every descriptor open cannot discard.

- libc: a socket name is as long as AF_UNIX's
  getsockname(2), getpeername(2), accept(2) and recvfrom(2) copy
  min(*len, the name's length) bytes and write that count back, as
  2.11BSD's uipc_syscalls.c does (getsockname, getpeername, recvit).
  A name is no longer limited to a 16-byte sockaddr, and a short
  buffer gets a short copy rather than EINVAL.
  
  - getsockname and getpeername pass the caller's length in Y; the
    kernel returns the length it wrote.  accept takes the peer's
    name through getpeername.
  - recvfrom's arg block carries the caller's `from' offset, bank and
    length (words 4-6); bn_sys.c hands them to recvit and writes the
    cut length back.  check_sock_argblk checks those three words.
  - PRU_SOCKADDR is 4.3BSD-Reno's (kern/uipc_usrreq.c): 2.11BSD's is
    an empty case, and its getsockname(2) page says an AF_UNIX name
    is inaccessible.  unp_connect gives the accepted socket a copy of
    the listener's name, as Reno's does, so the connecting side's
    getpeername answers the listener's path.
  - A datagram sender's name stays one struct sockaddr, as 2.11BSD's
    sbappendaddr stores it, so recvfrom returns at most 16 bytes of
    it.  unix(4) BUGS says so.
  
  unixprobe -n binds two stream sockets to 40-character paths.
  getsockname, getpeername and accept return the whole 42 bytes; a
  16-byte buffer gets 16 with the next byte untouched; recvfrom gets
  16 bytes, and 8 from an 8-byte buffer.  The kernel ignoring the
  caller's length fails it (`sockname16 42').  loopprobe's short-buffer
  case asserts the short copy.  getsockname(2) and getpeername(2) are
  rewritten from 2.11BSD's pages.

- loopprobe: -m knows a connection by its data, not its accept order
  The 16-connection case read connection i's bytes from the i-th
  accepted socket.  accept(2) returns connections in the order their
  handshakes complete (2.11BSD uipc_socket2.c soqinsque appends to the
  listener's queue when the final ACK arrives), and a late ACK lets a
  later connect finish first.  The faster assembly bcopy moved the
  timing, and three runs in four failed with `MANY FAIL recv i': the
  i-th accepted socket held connection i+1's pattern, byte for byte.
  
  Each connection's bytes are tfill's pattern for its index, so the
  server reads the index from the first byte, checks the whole 1 KB
  against that pattern, refuses an index it has already seen, and
  answers with the pattern the child expects on that connection.
  A server answering with the wrong pattern fails (`MANY FAIL back 0').

- fs: open(2) on a full file table answers ENFILE, not ENXIO
  _Fs_RootOpen takes a descriptor with _Fcb_Alloc before it asks the
  root, and when that failed it answered zero, its "not mine".
  _Sys_Open reads zero as "no root mounted" and turns it into ENXIO,
  so an open that met a full system file table, or a process with all
  thirty descriptors, failed with ENXIO.  It now answers _Fcb_Alloc's
  errno: ENFILE from the file table, as 4.3BSD-Reno's falloc
  (kern/kern_descrip.c), EMFILE for the process, as its ufalloc, or
  ENOMEM.  @al_full sets only A's low byte, so the answer is masked.
  
  loopprobe -m gains a round: six children open /etc/rc until the
  table is full; one must see ENFILE, the parent's own open must answer
  ENFILE, and after one child closes a file the parent's next open
  succeeds.  Before the fix every child and the parent got ENXIO
  (`FILES full -1, open -1 errno 6').

- select: a pipe is ready by its ring, not always
  select(2) answered every pipe readable and writable, so a timed
  select on an empty pipe returned 1 at once and the read after it
  blocked.  In 2.11BSD a pipe is a socket pair and soo_select answers
  from the buffer (uipc_socket2.c soreadable, sowriteable).  A pipe's
  select arm, _SelOp_Pipe, now does the same from its ring: readable
  with bytes resident or every writer gone (the read answers EOF),
  writable while the ring can grow toward PIPE_MAX_BUFSZ or has room,
  or with every reader gone (the write answers EPIPE).
  
  A pipe op that moves bytes or closes an end now also wakes a
  select(2) blocked on WCHAN_SELECT, when there is one, as pty.mod's
  _Pty_Wake does; net.mod imports _nSelSleepers for it.
  
  pipegrow gains a select part: an empty pipe times out with 0, the
  write end is writable, a resident byte is readable, and with the
  writer closed the read end is readable and the read answers EOF.
  Pipes on the old always-ready arm fail it (`FAIL sel-empty r=1').

- sched: a fork child asleep on a network resource releases its parent
  A snapshot fork child is pinned on its parent's addresses until it
  releases them (SEF_FORKREL), and _sleep releases on the way to
  blocking.  _sleepUn does not, because its waits end by themselves:
  exec's disk reads and buffer locks.  The network stack's sleep at or
  below PZERO went to _sleepUn too, and one of those waits -- m_more's
  wait for an mbuf (2.11BSD uipc_mbuf.c, SLEEP(&mfree, PZERO-1)) --
  ends only when another process frees one.
  
  Measured with loopprobe -m at NFILE 128: five children make sockets
  until the mbufs run out, two sleep in m_more, and the machine wedged.
  The task table showed pids 2, 4 and 32 READY on the address range a
  BLOCKED, unreleased child held, pick_next refusing each through
  Uimg_CanRun, and the scheduler idling.  The siblings that would have
  closed their sockets could never run.
  
  _sleepUnRel is _sleepUn that calls Img_Release first, reached as
  KSVC_SLEEPUNR through the modules' kc_sleepr; the network stack's
  uninterruptible sleep uses it.  The DP-sleep checker knows the new
  sleep and allowlists the shim.  With it the same run finishes: the
  children wait for mbufs, the parent's timed select runs out, and
  their closes wake the waiters.

- bsdnet: a socket call nests per process
  A nested socket call -- close(2) on a socket from inside another
  socket call, when unp_discard closes a descriptor a message held --
  saves the outer call's u_error, u_r, u_ap, u_qsave and getf() file.
  The depth that decided "nested" was one global count, so a process
  asleep inside a socket call (accept, recv, an mbuf wait) made the
  next process's call look nested: it saved and restored another
  process's state, and a fifth sleeper panicked `bn_sys: nested too
  deep'.
  
  bn_in[pid] says whether this process is already inside a call, and
  the save is a local of bn_nested, so only a nested call pays its
  stack: unixrights, which nests, peaks at 810 of 1024 bytes on a
  slot either way.  Only the socket of the getf() file is saved; its
  type is always DTYPE_SOCKET.

- vfs: NFILE 128, so sockets meet the mbuf pool first
  A socket is a file and takes no vnode.  An idle TCP connection is two
  file structs and eight mbufs, so the 280 mbufs hold about 33
  connections and 66 files, and at NFILE 64 the file table ran out
  first: loopprobe -m's exhaustion round stopped at 39 sockets on
  ENFILE.  At 128 the mbufs run out first, as on 2.11BSD: 90 sockets,
  then socreate waits for an mbuf (uipc_socket.c, m_getclr(M_WAIT)),
  and a second round makes 90 again.  The round now fails if ENFILE
  comes first.  VNODE_POOL stays sized for files.
  
  The file arena is 8,384 bytes of heap, from 6,592; the far bank has
  2,963 bytes free, from 3,347, for unp_bound's rows.  vfslayout's
  golden carries the new NFILE.

- libc: a resolver try ends on its deadline, not on a quiet socket
  _dns_resolve waited 1.5 s in select and started that wait again after
  every datagram that was not its answer, so a sender putting anything on
  the query's port at least every 1.5 s kept gethostbyname waiting
  forever.  Each try now ends 1.5 s after its send, select waiting only for
  what is left, as dhclient's wait_reply does.  2.11BSD's res_send
  (lib/libc/net/res_send.c) restarts its full timeout on each stray reply
  (`goto wait'); this is FGX's divergence.
  
  loopprobe -h asks for a name while a child on 127.0.0.1:53 sends a junk
  datagram every second for 12 s, and netudp runs it with resolv.conf
  naming lo0: `DNS FAIL deadline 16' before, `DNS OK' after.

- bsdnet: MSG_DONTWAIT is the call's, not the socket's
  bn_sys turned a call's MSG_DONTWAIT into SS_NBIO on the shared struct
  socket for the length of the call, so a call that slept part way -- in
  sblock behind another sender, or in sosend's M_WAIT mbuf wait -- left
  the socket non-blocking for every other process using it, and their
  plain recv or send answered EAGAIN.  sosend and soreceive
  (sys/uipc_socket.c) now test the flag beside SS_NBIO for that call
  alone, and bn_sys passes the caller's flags through.  2.11BSD has no
  MSG_DONTWAIT; socket.h carries FGX's 0x80.
  
  netudp's nbio case is the witness: soreceive ignoring the flag blocks
  it to the frame cap.

- bsdnet: printf fills in its arguments, as 2.11BSD's prf does
  The network stack's printf logged its format string alone, so its
  messages read `%s: %s'.  net_kern.c now carries 2.11BSD's printf, prf
  and printn (sys/subr_prf.c): the arguments walked from the first one's
  address, %s stepping over a pointer's two ints, numbers in upstream's
  capital digits, and %d unsigned as upstream's is.  Output goes to the
  log a line at a time through kc_printstr.  %b and the terminal argument
  are left out; nothing in the stack uses them.
  
  netprobe logs `bsdnet: printf ok 42 1F 12345678', which netprobe.json
  asserts; before, the line read `bsdnet: printf %s %d %x %X'.  netprobe6
  moves to bsdnet bank 1: bank 0 overflowed at kernel.netprobe 1.

- ntpd: a new peer starts at stratum UNSPECIFIED
  make_new_peer (2.11BSD usr.sbin/ntp/ntpd.c) set every field of a peer
  but its stratum, so until the peer answered, ntpdc's table and the
  stratum of a reference clock's packets carried whatever malloc left
  there: 32 for the never-answering 127.0.0.2 in the ntpd test.  The peer
  now starts at UNSPECIFIED, ntp.h's 0, which the selection code already
  ranks below every real stratum (STRMCMP).
  
  ntpdc.0 gains a BUGS paragraph: delay, offset and dispersion travel
  from ntpd as 32-bit milliseconds, so an offset past 24.8 days wraps.
  
  The ntpd test asserts the peer's line reads `wildcard          0';
  before, it read `wildcard         32'.

- net: a socket call waits for the stack to be up, not for bsdnetd
  net.mod's _Kso_Call found bsdnetd's vtable and called through its
  bn_sys cell, the far pointer to bn_sysent.  bsdnetd is found the moment
  it loads, but bn_sysent lives in bsdnet3 and the cell's stub is stamped
  only when the last module links, so a socket call made while bsdnet1-3
  were still loading jumped through an unstamped pointer into bank 0, and
  the BRK loop that followed wiped the machine.  Loading the network
  modules by hand from a shell crashed whenever another process's socket
  call fell in that window.
  
  The cell now starts 0 and bsdnet_init's last act, bn_ready, fills it --
  only when bsdnet_init returns 0, so a stack that logged BROKEN is not
  entered either.  _Kso_Call answers EPROTONOSUPPORT for a 0 cell, as it
  already did with no bsdnetd at all.
  
  Found with a read tap on $00:0000: the fetch came from _Kso_Call's RTL
  with bsdnetd registered and the cell unusable.  The reproducing command
  crashed 4 runs in 4 (and 2 in 2 before the S5 Task 10 commits); with the
  fix 2 in 2 pass, and the fix less _Kso_Call's check crashes again.

- netbusy: netdump holds socket 0 while the modules load
  netbusy's netdump ran with no count, so it stopped after 5000 empty
  reads -- or, with a count of 1, at the first frame the card saw -- and
  gave socket 0 back before modload ran; the driver then attached and the
  test failed on `w5: attached'.  netdump 30000 keeps capturing, and the
  wait before modload is 8 s, so the driver finds socket 0 held and says
  `w5: socket 0 busy'.

- mame_test: capture_writes can tap reads, late, at a PC
  A capture_writes entry takes "kind": "r" to tap reads, opcode fetches
  included, with its stack window starting 32 bytes below S, where an
  RTS or RTL's pulled address still sits; "from_frame" to ignore hits
  before a frame; and "pc_max" to keep only hits whose PB:PC is at most a
  value.  A read tap on address 0 with pc_max 3 catches the fetch of a
  jump through a null pointer and not the firmware's data reads there.

- net: the socket calls' comments describe the kernel stack
  loader.s's listen, accept, recvfrom, connect and shutdown entries
  described the W5100's TCP: a backlog ignored, a listener detached on
  accept, a non-blocking recvfrom, and a shutdown that could not stop
  receiving.  They now say what 2.11BSD's uipc_syscalls.c bodies do, and
  docs/userland-abi.md is regenerated from them.  libc's shutdown comment
  names soshutdown; net.s and main.s no longer mention SYS_IFCONFIG.

- kernel: the W5100 interrupt no longer wakes every select
  The interrupt handler set _kSockWakePending on each interrupt, and swtch
  turned it into a wake of WCHAN_SOCK and of WCHAN_SELECT.  That served
  the chip's own TCP sockets, where an interrupt meant a socket event.
  Socket 0 is MACRAW now, so the interrupt fires for every broadcast and
  multicast frame on the wire, and each one woke every process blocked in
  select to rescan its descriptors: syslogd, inetd and ntpd ran once per
  frame.  Nothing sleeps on WCHAN_SOCK since the chip transports went, and
  the stack wakes a selector when data reaches its socket, as 2.11BSD's
  sbwakeup does (sys/uipc_socket2.c) through selwakeup.
  
  The flag, the two swtch sites that read it and WCHAN_SOCK are removed.
  The idle loop keeps its 60 Hz rescan of block-forever selects.
  
  Under MAME with 142-byte broadcasts arriving at 20 a second, cat of 150
  lines to the console took 853 frames before and 577 after; main, and
  this tree on a quiet network, take about 385.

- wz0: a frame the stack cannot use is dropped at its header
  w5rint copied every frame from the chip's ring into mbufs and only then
  let w5input free the ones that were neither IP nor ARP.  The W5100's MAC
  filter also passes every multicast frame, which on a LAN with mDNS,
  LLMNR and IPv6 neighbors is most of what arrives, and ip_input discards
  those after the copy.
  
  A frame to a group address other than broadcast, or of a type other than
  IP or ARP, is now passed over in the ring once its 14-byte header has
  been read: no copy, no mbuf.  This is the filter 2.11BSD's interface had
  in hardware: pdpif/if_de.c leaves DE_DO_MULTI undefined and sets the
  board's mode to MOD_TPAD|MOD_HDX, so the DEUNA delivers its own address
  and broadcast only, and deread knows the type before deget.  While bpf
  is open every frame still takes the whole path, so netdump shows the
  wire.
  
  Measured under MAME with a build that also dropped the test frames,
  since multicast from the host does not reach the emulated card: with
  100 broadcasts a second, cat of 150 lines took 445 frames against 1837
  without the drop and 385 on a quiet network.  The multicast test itself
  has not run against multicast traffic.

- klog: a reader and a select are released when the kernel logs
  Nothing woke /dev/klog's reader when a message was written.  A blocked
  read slept on lbolt and saw the message up to a second later, and a
  select on the device was released only by the idle loop's 60 Hz rescan
  of every selector.
  
  _Klog_Wake is 2.11BSD's logwakeup (sys/subr_log.c), which wakes the
  reader and calls selwakeup, and which upstream calls from printf
  (sys/subr_prf.c).  The ring's writer here also runs at interrupt time,
  where the scheduler table must not be walked, so the wake is performed
  where lbolt's is, at syscall return and in the idle loop, when the
  ring's head has moved since the last one.  The reader sleeps on
  WCHAN_KLOG.  klog(4) BUGS states the remaining difference: a tick late
  at most, not at the write.

- wz0: a frame put in the bpf ring wakes a select on it
  bpf's poll answers from the tap ring, and nothing woke a selector when
  the driver added a record: the idle loop's rescan of every selector was
  what noticed.  w5_tap calls selwakeup, as a BSD bpf_wakeup does.
  netdump reads without select, so nothing shipped depended on it.

- sched: the idle loop no longer wakes every select 60 times a second
  swtch's idle arm woke WCHAN_SELECT on every pass as a net under sources
  that did not wake it themselves.  Each process blocked in a select with
  no timeout was switched in, rescanned its descriptors and slept again
  every tick: with inetd, syslogd and ntpd that was about 12.5 ms of each
  16.7 ms tick on an otherwise idle machine.
  
  Every source now wakes the channel when its state changes, as 2.11BSD's
  do through selwakeup: sockets (sowakeup, sys/uipc_socket2.c), pipes
  (sys/sys_pipe.c), tty lines (ttwakeup and ttyowake, sys/tty.c), the pty
  master (ptcwakeup, sys/tty_pty.c), the keyboard at swtch, and since the
  two previous commits /dev/klog and bpf.  The net is removed.
  
  A ping from another host to an idle machine under MAME averaged 22 ms
  with the net and 9.7 ms without.  The suite gives the same result both
  ways.

- signal: a signal posted to a sleeper wakes that process only
  A signal posted to a blocked process released every process sleeping on
  the same wait channel.  Every nanosleep shares one channel, and one that
  is released before its deadline answers EINTR, so a ^C typed on one
  terminal ended a sleep(1) running on another: an interrupt in a telnet
  session made `sleep 130' on the console exit with status 1.  A select
  or a tty read woken the same way looked again and slept again; a
  nanosleep cannot tell the wake was not its own.
  
  _Kill_Apply now marks the target runnable and clears its wait channel,
  and leaves the channel's other sleepers alone.  That is 2.11BSD's
  psignal (usr/sys/sys/kern_sig.c), whose `run:' arm is
  
  	if (p->p_pri > PUSER)
  		p->p_pri = PUSER;
  	setrun(p);
  
  for the one process the signal is for.

- pty: an ioctl on the master is the slave line's
  A pty master passed three commands to its slave's line -- TIOCGWINSZ,
  TIOCSWINSZ and TIOCFLUSH -- and refused the rest with ENOTTY.  A login
  daemon holds only the master, so it could not read or set the session's
  modes or special characters: 2.11BSD telnetd's mode(), interrupt() and
  sendbrk() all failed, and an Interrupt Process from the client put a
  DEL in the session's input instead of its interrupt character.
  
  Every command the master's own switch does not take now goes to the
  slave's line, as 2.11BSD's ptyioctl does (usr/sys/sys/tty_pty.c): it
  answers TIOCPKT, TIOCUCNTL and TIOCREMOTE for the controller and gives
  everything else to `error = ttioctl(tp, cmd, data, flag)'.
  
  kc_ttioctl is told when the controller is asking and does what ptyioctl
  does first for it:
  
  	case TIOCSETP:
  	case TIOCSETN:
  	case TIOCSETD:
  		while (getc(&tp->t_outq) >= 0)
  			;
  		break;
  
  The controller is the only reader of that queue, so the ttywait those
  commands reach would otherwise wait on the caller.
  
  kc_ttioctl also loses a second, unreachable return statement.

- telnetd: ported from 2.11BSD
  telnetd(8) is now 2.11BSD's (usr/libexec/telnetd/telnetd.c 5.20.3) in
  place of a program written after it.  What that brings:
  
  - The relay sleeps in select(2) on the connection and the pty, where it
    polled both and slept a tick.
  - Output to either side is buffered and flushed as the side accepts it;
    a short write to the pty no longer loses the rest.
  - The option machinery is upstream's: BINARY and TIMING MARK are
    answered, and BINARY puts the line in raw mode.
  - The TELNET commands are acted on: Interrupt Process, Break, Abort
    Output, Erase Character, Erase Line, Are You There, and Data Mark
    with TCP urgent data in both directions.
  - The session ends on SIGCHLD from the child, and utmp, wtmp and the
    pty's modes and owner are put back by upstream's rmut().
  
  It differs from upstream as follows, each marked in the source and
  listed in telnetd(8) BUGS.  The child is `getty -T type', not `login -h
  host -p', because login(1) here only authenticates; the peer's name is
  not looked up and upstream's banner is left to getty.  The slave is not
  revoked with vhangup(2), which does not exist here.  NAWS is negotiated
  and set with TIOCSWINSZ, which this telnetd predates.  The listener
  upstream compiles under DEBUG runs when a port is given, on every
  address, so /etc/inetd.conf starts it as plain `telnetd' and the -i
  flag is gone.  It prints nothing of its own to standard output.
  
  telnet_loopback asserts `login:', which is getty's prompt carried
  through the relay, in place of the two lines telnetd used to print.

- select: an object wakes the select that is waiting on it
  select(2) slept on one channel and every source woke the whole channel:
  a byte arriving on one socket made every selecting process runnable, and
  each one scanned its descriptors and slept again.  With inetd, syslogd
  and ntpd running, each exchange between telnetd and a shell waited
  behind three such passes, about half of the time between a keystroke
  and its echo.
  
  It is now 2.11BSD's arrangement (usr/sys/sys/sys_generic.c).  A select
  that finds an object not ready leaves its process there, and the object
  wakes that process when it becomes ready:
  
  	selwakeup(p, coll)
  		if (coll) {
  			nselcoll++;
  			wakeup((caddr_t)&selwait);
  		}
  		if (p) {
  			if (p->p_wchan == (caddr_t)&selwait)
  				setrun(p);
  			else if (p->p_flag & P_SELECT)
  				p->p_flag &= ~P_SELECT;
  		}
  
  select1's test before it sleeps is ported with it, so a wake that comes
  between the scan and the sleep is not lost:
  
  	if ((u.u_procp->p_flag & P_SELECT) == 0 || nselcoll != ncoll)
  		goto retry;
  
  The selector is recorded where upstream records it:
  
  - A socket buffer's sb_sel, by sbselqueue (sys/uipc_socket2.c), which
    was already in the tree and recorded one shared process for all.
  - A tty line's t_rsel and t_wsel, by ttyselect (sys/tty.c), whose two
    recording arms were left out; ttwakeup, ttyowake and ttyflush pass the
    selector and the collision bit again.  The console's select asks
    ttyselect too, where it asked ttnread.
  - A pty master's pt_selr and pt_selw, by ptcselect, and ptcwakeup(tp,
    flag) wakes them from ptsstart, ptsread, ptsstop and the slave's
    close (sys/tty_pty.c).
  
  A pipe, /dev/klog and bpf record no selector and wake through
  selwakeup's collision arm, which releases every select as before.
  
  The scheduler no longer wakes every select on each context switch while
  the keyboard ring holds a byte.  A key reaches its line's selector
  through ttwakeup.
  
  Measured from another host over telnet, in MAME, with inetd, syslogd,
  ntpd and cron running: the time from a keystroke to its echo, median of
  300, went from 100 ms to 67 ms.  Login to a shell prompt with TERM set
  by the client went from 33 s to 3 s.
  
  Two kernel services are added for modules, KSVC_SELWAKEUP and
  KSVC_SELWAITING.

- select: a select with a timeout sleeps until its deadline
  A select given a timeout never slept.  It scanned its descriptors,
  yielded, and scanned again until something was ready or the time had
  passed, so a daemon waiting in one (ntpd, between polls) stayed runnable
  and took a turn at every context switch.
  
  It now sleeps as an untimed select does, on the select channel, and the
  clock ends the sleep.  This is select1's sleep in 2.11BSD
  (usr/sys/sys/sys_generic.c), where the one call serves both cases:
  
  	timo = hzto(&atv);
  	if (timo == 0)
  		timo = 1;
  	...
  	error = tsleep(&selwait, PSOCK | PCATCH, timo);
  
  The deadline is kept in the sleeper's SE_WakeTime, and
  _Timer_WakeExpired, which ended nanosleep's sleeps, ends a sleep on the
  select channel as well.  A select with no timeout stores a time that
  does not come.  The sleeper scans once more when it wakes and returns 0
  when the deadline has passed.
  
  Measured from another host over telnet, in MAME, with inetd, syslogd,
  ntpd and cron running: the time from a keystroke to its echo, median of
  300, went from 67 ms to 51 ms.

- telnetd: a window size after a terminal type, and a resize, take effect
  The window size option is this port's addition to 2.11BSD's telnetd, and
  two things it needs were missing.
  
  A suboption was read from where the last one's reader had stopped.
  2.11BSD's telnetd receives one suboption in a session, the terminal
  type, so nothing came of it there.  Here a window size that followed a
  terminal type was read as that terminal type again, and a second window
  size as the first, so a client that reported its type got no window
  size and no client's resize was seen.  A suboption now starts an empty
  buffer, as in 4.3BSD-Reno's telnetd (libexec/telnetd/state.c, telrcv):
  
  	case SB:
  		state = TS_SB;
  		SB_CLEAR();
  		continue;
  
  With resizes arriving, the first one after the shell had taken the
  terminal stopped telnetd: the slave is its controlling terminal, and
  TIOCSWINSZ from a process outside the foreground group raises SIGTTOU.
  2.11BSD's rlogind sets a window size the same way and says what to do
  (libexec/rlogind/rlogind.c, protocol()):
  
  	/*
  	 * Must ignore SIGTTOU, otherwise we'll stop
  	 * when we try and set slave pty's window shape
  	 * (our controlling tty is the master pty).
  	 */
  	(void) signal(SIGTTOU, SIG_IGN);
  
  telnetd now does.  Both files are vendored with this change.

- telnetd, login: the session is `login -h host -p', as in 2.11BSD
  telnetd ran getty with the terminal type as an argument, and getty
  handed it to login the same way.  It now does what 2.11BSD's telnetd
  does (libexec/telnetd/telnetd.c, doit and telnet): looks the client up
  with gethostbyaddr, falling back to its address, puts the terminal type
  in the child's environment as TERM, runs
  
  	execl("/bin/login", "login", "-h", host,
  					terminaltype ? "-p" : 0, 0);
  
  and sends the banner "that getty never gave", which names FGX and the
  host.  /etc/issue is no longer shown to a telnet client.
  
  login takes the two options from 2.11BSD's login (bin/login/login.c):
  
  - -h host, for the super-user only, is recorded in utmp, so who(1)
    shows where a session comes from.  A name in the local domain is
    recorded without the domain.
  - -p keeps the environment.  Without it the environment is emptied.
    HOME, SHELL and USER are set either way; TERM and PATH are set only
    if not already there, which is how the client's terminal type
    survives.
  
  login also gives the terminal to the user, as upstream does after the
  utmp record:
  
  	(void)chown(ttyn, pwd->pw_uid,
  	    (gr = getgrnam(TTYGRPNAME)) ? gr->gr_gid : pwd->pw_gid);
  	(void)chmod(ttyn, 0620);
  
  telnetd sets the slave to mode 0 before the session, so without this a
  user who was not root could not open the terminal by name.
  
  The -T option of login and getty, which carried the terminal type, is
  removed.  Not taken from upstream's login: -f, lastlog, the message of
  the day and mail notice, the login timeout, and the clearing of the
  window size on a line that is not a network login.

- vhangup(2), and telnetd revokes the slave before the session gets it
  The system had no vhangup, so telnetd gave a session a pty slave that
  processes of the session before it could still have open, and left it
  that way when the session ended.
  
  vhangup is 2.11BSD's (usr/sys/sys/sys_inode.c):
  
  	vhangup()
  	{
  		if (!suser())
  			return;
  		if (u.u_ttyp == NULL)
  			return;
  		forceclose(u.u_ttyd);
  		if ((u.u_ttyp->t_state) & TS_ISOPEN)
  			gsignal(u.u_ttyp->t_pgrp, SIGHUP);
  	}
  
  and forceclose with it, which takes FREAD and FWRITE from every open
  file on the device, so that a read or write through one answers EBADF.
  It is system call 133.  The permission test is in the core kernel, the
  walk of the file table in the far bank beside the descriptor check that
  reads those bits, and the signal in the tty bank.
  
  One difference: a process's controlling terminal is kept as a line and
  not as a device number, so the files of every character device that is
  that line are revoked.
  
  telnetd calls it where 2.11BSD's does (libexec/telnetd/telnetd.c): in
  doit, between two opens of the slave,
  
  	(void)signal(SIGHUP, SIG_IGN);
  	vhangup();
  	(void)signal(SIGHUP, SIG_DFL);
  	t = open(line, O_RDWR);
  
  and in cleanup, when the session has ended.
  
  vhangup(2)'s manual page is 2.11BSD's.  A test, vhup, opens a slave as
  its controlling terminal, writes to it, calls vhangup, and requires
  EBADF from the descriptor it held and a working write from a new open.

- ROADMAP: an exec holds the machine for its load (flux-gs/fgx#49)
  execve reads the whole image inside one system call, and the kernel is not
  preempted, so neither another process nor the network's deferred input runs
  until it returns.  Under MAME the first tcsh after boot is one 5 second call.
  The issue carries the measurement.

- resolver: a negative answer from the nameserver ends the lookup
  gethostbyname(3) and gethostbyaddr(3) treated a reply that carried a
  response code, or no record of the type asked for, as if it were not a
  reply at all: they waited out the try, sent the query again, and gave up
  only after three tries of 1.5 s.  A lookup of a name or address that does
  not exist took 4.5 s to fail, though the nameserver had said so at once.
  
  telnetd looks up the client's address before it prints its banner, so a
  client with no entry in /etc/hosts and no PTR record waited about 5 s for
  "FGX (host)".  Under MAME, connect to banner for such a client is 5.5 s
  before and 0.95 s after; a client in /etc/hosts was 1.0 s throughout.
  
  A reply whose id matches the query now ends the lookup with whatever it
  says.  A reply with another id, or one too malformed to read, is still
  waited past.  This is what 2.11BSD does: res_send() in
  lib/libc/net/res_send.c discards only `id != anhp->id' ("response from
  old query, ignore it") and returns every other reply, and res_query()
  turns the response code into h_errno.
  
  FGX reports every failure as HOST_NOT_FOUND, where res_query() gives
  TRY_AGAIN for SERVFAIL and NO_DATA for a name with no such record.


### Documentation

- The 2026-10-23 whole-system profile, and performance is active again
  One tool at a time on a 93 KB input, every sampled bank attributed: the
  C library's stdio, the compiler's output and the write path, which the
  earlier exec-heavy workloads could not show.  The profile records the
  method, the baseline on v2.2.0, the ranked causes and what landed;
  ROADMAP's performance section points at it, with the 2.11BSD stdio port
  and saved text next.

- The stdio design records the compiler work that followed the port
- The stdio design records the Reno doprnt port
- The stdio design records the putc expansion work
- The stdio design records the putc codegen work
- The stdio design records the rest of the putc work
  Sections 10 and 11: the dead TAX and the member reached through Y, their sizes and frames, and why the reload of p on the line-buffered arm stays.

- The stdio design records the ls and printf profile
  Section 11: what the printf loop and ls -l spent their time on before and after the long-constant, digit and bcopy changes, and what is left. Section 12: the next levers.

- The stdio design records the callee-saved direct-page band
  Section 12: what the band is, what it bought and what it did not, and why recursive functions stay out.  Section 13: struct pointers in the band next.

- The networking-without-a-socket-limit design
  The W5100 runs TCP and UDP in four hardware sockets, so the machine can
  hold four network endpoints at once; a busy multiuser session needs 15 to
  25.  Connections cannot be swapped on and off the chip, because their TCP
  state lives inside it.  The design moves the connections into the kernel:
  2.11BSD's own networking code, with the Uthernet II as one ifnet driver on
  its MACRAW socket 0, so sockets are limited by memory and nothing above
  the driver knows which card is fitted.
  
  It records the chip's MACRAW and IPRAW behavior as the emulator implements
  it, today's measured throughput and per-byte costs, and the phases S0 to
  S5.  It replaces Track B's S1-S3 and the earlier Backend B plans; the
  ROADMAP entry points to it.

- The net-mux S0 plan, fcc prerequisites for the 2.11BSD network port
  Eight tasks: an audit of the whole port set under fcc, sorting each
  failure into the compiler's or the machine seam's; # and ## in macro
  replacement; extern of an incomplete struct; struct assignment into an
  array element; an address plus a constant in an array-of-pointers
  initializer; & of any lvalue; struct return by value through a hidden
  caller pointer; and a closing re-run of the audit with the gate.

- Net-mux S0 audit of the port set
  The 23 files the design ports, compiled as 2.11BSD's CURLY kernel
  compiles them.  Besides the known items it found two more compiler
  gaps -- a call through a function pointer at the end of a member chain,
  and a typedef of a sized array -- added as Tasks 7a and 7b, and widened
  Task 6 to the & shapes the sources use.  The rest are machine-seam gaps
  for S1.

- # and ## are no longer an open fcc gap
- Net-mux S0 is done
- A pointer to or an array of an array typedef is an open fcc gap
- Net-mux S1 plan
  Machine seam and packaging for the 2.11BSD network stack: several code banks over one shared data bank, a new fgx configuration symbol in place of pdp11, mbufs for 4-byte pointers, spl, in_cksum, netintr at the deferred-work drain, and a measured kernel stack depth.

- Net-mux S1 done
  The design records the shared data bank, the fgx configuration symbol, what splnet
  and the drain rely on, what S2 inherits, and that S0's compile claim was made
  under the wrong arm.

- Netintr's idle-loop stack is S2's first question
  netintr can run on the scheduler's 512-byte stack in the idle loop, not only on a
  task's 1024 bytes, and the deepest static chain is about 460 bytes.  The design
  states the three choices and that S2 picks one before protocol code runs from the
  drain.

- Net-mux S2 plan
  Substrate running: netintr on its own stack, callouts, lo0, the W5100 MACRAW
  driver, ARP and an ICMP echo on the wire, bpf as a tap, and a hardware image for
  the run the design requires before S3.

- The net-mux S2 heartbeat mark keeps its constant, and Task 7 measures it
- Net-mux S2 measured, and what S3 inherits
- Net-mux S2's commands for the real-hardware run
- Net-mux hardware throughput, and what MAME's numbers are worth
  On a real IIgs with an Uthernet II, hardware-socket ftp runs at 9.9 KB/s
  to /dev/null and to disk alike, on main and on this branch with the
  stack unloaded, and at 9.6 KB/s with the stack loaded.  MAME ran the same
  transfer at 99 KB/s, so the design's throughput estimates were built on
  an emulator about ten times faster than the card.

- Net-mux S3 plan, UDP on the kernel stack
  Eight tasks: the syscall path's stack depth first, then the u area,
  kernel setjmp and errno; net.mod forwarding UDP descriptors to
  2.11BSD's uipc_syscalls.c; the modules at every boot with DHCP through
  0.0.0.0 and a default route; the programs on it; the chip's UDP core
  deleted; back-to-back transmit; and a hardware image.  Seven calls the
  design leaves open are listed for review.

- Net-mux S3 plan, revised after review
  uipc_syscalls.c links whole, so u_ofile, netoff and getf stay and
  falloc/ufalloc are panics; sleep() stores EINTR before the longjmp, as
  kern_synch.c does; the kernel setjmp saves fcc's frame cells; select goes
  through soo_select so sb_sel is armed; the resolver, dhclient and
  unixprobe leave EAGAIN polling in the task that makes blocking UDP the
  default; a broadcast host route keeps a second DHCP run off the default
  route; the old gateway is remembered for SIOCDELRT; inbound ARP is
  dropped while the address is 0.0.0.0; suser() sets EPERM.

- Sendit's frame is its two stack mbufs, not an iovec array
- Net-mux S3 measured, and the real-hardware run
  The design records S3 done under MAME: the deepest process kernel slot
  under a UDP workload is 740 of 1024 bytes (474 without the modules),
  the modules take 252,325 bytes in five banks and leave 23 of the
  pool's 56 banks free at idle, and the echo round trip is 7-8 ticks
  with the transmit wait as without it.  S4 inherits the descriptor
  table, net_kso.s, bn_sys.c's falloc and ufalloc, TCP's deepest send,
  and the card's two names: wz0 to the kernel stack, u2s1 to ifconfig.
  
  The hardware page names what to check on a real IIgs: the lease, ntpd
  and ntpdc, syslogd -u from another machine, ping from another subnet,
  ftp's rate, netdump, and on the probe image the transmit wait.
  
  ntpnet's ifcprobe expects the card as wz0, the name SIOCGIFCONF gives
  it now that the interface ioctls reach the kernel stack.

- Net-mux S3 hardware results
  The S3 run on a IIgs with a TransWarp, an MDT and an Uthernet II: the
  lease, NTP, syslog over UDP, ping from another subnet and ftp all
  worked.  Two hard freezes during the first sessions did not reproduce
  on the hardware or under MAME and are recorded unexplained.

- Net-mux S3 ftp checksum matched
- Net-mux, what must land before the campaign PR
- Net-mux S4 plan
- Net-mux, the socket call's stack floor is done
- Net-mux S4 measured, and the real-hardware run
  The design records S4 done under MAME.  The deepest process kernel
  slot under TCP is 720 of 1024 bytes; the stack's five banks hold
  275,961 bytes and net.mod 2,838; the core bank has 525 bytes free.
  1 MB over lo0 takes 41.0 s, 25 KB/s, and the profile settles the
  checksum: in_cksum is 5.7% of the samples, under the 15% that would
  fold it into the copy, while the stack's C bcopy, a byte loop, is
  30.2%.  S5 inherits that copy, descriptor passing over AF_UNIX, the
  14-character sender name, and NFILE.
  
  The hardware page asks for the attach line's buffer size, telnet from
  the Mac, ftp's rate on the kernel's TCP, sixteen connections at once,
  ping both ways, syslog over /dev/log and UDP, and netdump.

- Net-mux S4 remeasured with the assembly bcopy
  The 1 MB lo0 transfer takes 28.6 s, 36 KB/s.  Its largest cost is now
  the kernel's _Img_Xchg, 41.5% of samples: the test's writer is the
  reader's forked child, so the two share an image bank and every switch
  between them exchanges the data image.  in_cksum is 7.0%, under the 15%
  at which the design would fold it into the copy.
  
  ROADMAP's Performance campaign lists the routines 2.11BSD keeps in
  machine code, to review against FGX's C counterparts.

- The net-mux S5 plan
- S5 plan takes /dev/mem, /dev/kmem and nlist, so route -f is upstream's
- Net-mux S5 measured, and the real-hardware run
  The design records S5 done under MAME and the calls its plan made, as
  built: a rights record holds handles to the VFS file table's struct
  file, which gains f_fcb, in place of the plan's FCB offsets.  Every item
  listed before the campaign PR is done.  The core bank has 630 bytes
  free and the far bank 2,963 with NFILE 128; the stack's five banks hold
  281,305 bytes, net.mod 2,514 and mem.mod 428.  1 MB over lo0 takes
  27.5 s, 37 KB/s.
  
  networking.md describes the kernel stack: sockets limited by memory,
  bpf as a tap, the interfaces wz0 and lo0, and descriptor passing.
  
  The hardware page asks for ifconfig wz0 and its ether line, route -f
  and route add, dhclient by hand, a static address from netstart's
  commented lines, descriptor passing, and S4's steps once more.

- A script for the net-mux S5 hardware run
  /root/s5run.sh runs the IIgs side of every step on the S5 hardware page,
  prompts for the Mac's side and the screen-only checks, logs everything to
  /root/s5run.log and sends the log to the Mac with nc.  syslogd is restarted
  with -u between two tee segments, outside any pipe.

- The S5 run script says why syslogd restarts outside the pipe
  Inside `( ... ) 2>&1 | tee', 2.11BSD sh keeps its own output on fd 11 as a
  dup of fd 2 (sh/xec.c, TPAR: rename(dup(2), output)), and dup2 leaves the new
  descriptor inheritable (sys/kern_descrip.c dup2: u_pofile & ~UF_EXCLOSE).  A
  daemon started there inherits the pipe's write end and the reader never sees
  its end.

- The S5 run script runs ftp on the terminal
  Inside the script's `( ... ) 2>&1 | tee', ftp's standard output is a
  pipe, and login() in ftp.c (2.11BSD usr/ucb/ftp) prints the Name prompt
  with printf and no fflush, so the prompt stayed in stdio's buffer while
  ftp waited for the answer.  ftp now writes to /dev/tty, and the script
  asks for the transfer line it printed.

- The S5 run script starts inetd before the pipe
  When inetd was not already running, the script started it inside
  `( ... ) 2>&1 | tee', where it inherited the pipe at sh's fd 11 (2.11BSD
  sh xec.c TPAR) and kept it, so tee never saw the end of its input and the
  first segment never finished.  inetd now starts before the pipe.

- The S5 run script prints each boot module line once
  Its dmesg filter matched every bsdnet module line twice, once as a
  module line and once as a bsdnet line.

- Net-mux S5 on real hardware
  Every S5 step passed on a IIgs with an Uthernet II.  Sixteen telnet
  connections give two logins: FGX has two pty pairs (include/pty.s), where
  2.11BSD's tty_pty.c has NPTY 16; the stack held all sixteen.  The run
  script's pty step now says so.  Open: ^Z in ftp under tcsh over telnet
  hangs the machine, and interactive and console speed have fallen on this
  branch.


### Tests

- tests: a scripted command may hold a double quote or a bracket
  The plugin read input_script with Lua patterns: `"([^"]*)"' stopped at
  the first \" and skipped the whole entry without a word, so under
  FGX_MAME_PRIMARY=inject a command such as `echo MARK""DONE' was never
  typed and the run went to its frame cap; and `%b[]' would miscount a
  [ or ] inside a command.  A small scanner now reads each [frame, "text"]
  entry and steps over escapes, and \" and \/ are un-escaped with the rest.
  
  run.py's account of inject mode is corrected too: the bytes go through
  the key latch one per frame, not into the ring in a single frame, and
  the profile sampler arms before the typing, so a profile carries one
  frame per character of the command.

- A manifest can boot the root as a power cut leaves it

## [2.2.0] - 2026-10-22

### Build

- The provenance check has its own stamp, over the files it reads
  check_provenance ran inside the kernel checks, whose stamp's inputs are
  the kernel listings.  A change to a userland source alone never re-ran
  it, so a new port went unregistered through a green build until the
  kernel next changed.
  
  The check now names its own inputs (--inputs: the registry, every file a
  row names, every tracked .c under the ported directories, the cited
  sources and the vendored files rows claim), and build/.provenance_checked
  is built from that list as part of `all`.  docs/PROVENANCE.md is an input
  to build.ninja, so a new row regenerates the list.


### Changed

- kernel: block devices take 2.11BSD's major and minor, through a bdevsw
  A block dev_t is now a major and a minor (2.11BSD usr/sys/h/types.h:17-23,
  in src/kernel/vfs/fsparam.h), and bio_strategy dispatches on the major
  through bdevsw[], the call 2.11BSD's bread makes (usr/sys/sys/ufs_bio.c:38).
  The SmartPort disks are major 0, so /dev/sd0-sd7 keep their numbers; the
  RAM disk is major 1, and /dev/ram0 is minted as 256.  The minor is the
  driver's unit.
  
  Every block driver reaches the disk through kc_blkio, so a bdevsw entry
  carries the driver's slice of the kernel device table -- its first row and
  unit count, include/fs.s's BDEV_* -- where upstream's carries d_strategy and
  the rest; vfs.mod's bank has 65 bytes left and no room for a strategy
  routine per driver.  A major past the table is ENXIO in bio_strategy, in
  spec_open and in getmdev, which carries Reno's check again (2.11BSD
  ufs_mount.c:346); a unit past the driver's count is ENXIO in bio_strategy.
  
  Dev_Init attaches at most BDEV_NSD (8) SmartPort disks, one per /dev/sd
  node, and the RAM disk takes row BDEV_RAM_ROW (8) outright.  It had scanned
  upward from row 8 for a free row while /dev/ram0 named row 8 alone, so a
  machine with more than eight SmartPort units put it where its node did not
  reach.
  
  ufs_devname names a mounted device by its major, so df and mount print
  /dev/ram0 for a UFS RAM disk rather than /dev/sd8.

- kernel: the boot log names each disk and bus as BSD's attach lines do
  The SmartPort scan's lines follow NetBSD's autoconfiguration shape
  (sys/scsi/cd.c: "cd%d at %s%d targ %d lun %d: %s"): the device first, then
  where it was found, then what it is.  A SmartPort bus is spN, after the
  order Dev_Init registers them; boot bus first.
  
      sp0 at slot 7
      sd0 at sp0 unit 1: 63999 blocks (31999KB)
      sp1 at slot 5
      sd1 at sp0 unit 2: 40960 blocks (20480KB)
  
  They replace "blk: dev 01: s7,d2 (attaching sd1) ..." and "bus 1: slot 5
  entry=$C50D", which led with the kernel's device-table index and named the
  unit by slot and drive.

- kernel: a SmartPort CD-ROM attaches as /dev/cd0, read-only
  The SmartPort scan reads each unit's device information block (status code
  $03, Apple IIGS Firmware Reference p.123) and attaches one whose device type
  is $05, "SCSI CD-ROM" (SmartPort Technical Note #4), as a cd unit rather
  than an sd one, as BSD attaches by the device's own type.  A unit that does
  not implement code $03 is asked code $00 and attaches as a disk, as before.
  
  cd is block major 2, its units rows 9-12 of the device table (BDEV_CD_ROW0,
  BDEV_NCD), and /dev/cd0-cd3 are minted 400.  Its bdevsw entry is read-only:
  a write is EROFS, NetBSD 0.9's cdstrategy answer (sys/scsi/cd.c).  A drive
  with no disc -- the general status byte's "disk in drive" bit clear -- is
  attached offline and logged
  
      cd0 at sp0 unit 2: empty
  
  rather than with the block count the card reports for it, 17352 on MAME's
  Apple SCSI CD-ROM.  With a disc it is logged with its size.  The Apple II
  SCSI Card presents the disc's ProDOS partition as 512-byte blocks, so a
  ProDOS CD mounts with mount_prodos -o ro /dev/cd0; ISO 9660 does not mount
  yet.
  
  mame-hd.sh -cdrom FILE loads a disc into MAME's drive on the SCSI card.

- kernel: a CD-ROM with 2048-byte sectors reads as 512-byte blocks
  The Apple II SCSI Card presents a disc with no ProDOS partition whole, in
  the drive's 2048-byte sectors, and its ReadBlock then returns the first 512
  bytes of SECTOR b rather than block b -- the card reads the whole sector
  and discards the rest (its ROM, bank 1 $CEBB).  SmartPort Technical Note #5:
  "For devices with a block size other than 512 bytes, use the SmartPort Read
  and Write calls."
  
  At attach a CD-ROM unit is asked the card's STATUS $06, the unit's block
  size (big-endian; ROM STATUS table at offset $11E1).  A 2048-byte unit is
  marked DEV_FLAG_SEC2K and its size given in 512-byte blocks, and Blk_Read
  serves it through the block cache's read-ahead with a run of one sector:
  one extended Read of 2048 bytes, addressed by sector (block >> 2, which the
  card puts into the SCSI READ unconverted), fills the four cache slots of
  blocks 4s..4s+3.  Every layer above still sees 512-byte blocks, as SunOS
  4.1.3's sr.c divides its block number by 4 (sys/sundev/sr.c:974).  A read
  the read-ahead cannot do fails with EIO rather than fall back to ReadBlock.
  
  The size is read once, at attach; an empty drive does not answer and is
  taken as 512.  The CD attach moves into its own routine, _dev_attachCd.

- kernel: isofs, the ISO 9660 filesystem type, and mount_isofs(8)
  isofs.mod mounts an ISO 9660 volume read-only: a CD on /dev/cd0, or an
  image on any block device.  It is netbsd-0-9's sys/isofs in FGX's VFS terms,
  in prodos.mod's shape -- its own module bank, vfs.mod reached through
  generated import shims, vfssw[MOUNT_ISOFS] filled at load -- with 4.4BSD-Lite2
  cd9660's node numbering, name handling and recording dates.  Both trees are
  vendored.
  
      mount_isofs /dev/cd0 /mnt
  
  Names are handed up as Lite2 hands them, "README.TXT;1" as readme.txt, and
  lookup takes either case and an optional ;version.  Every node is root's,
  mode 0555.  mount_isofs loads isofs.mod with modload when mount(2) answers
  ENODEV, as mount_prodos does.
  
  Upstream defects not carried: netbsd-0-9 numbered every node by its extent,
  so empty files were one node (Lite2's isodirino numbers a file by its
  directory record); its lookup passed iso_iget a pointer into a buffer it had
  released for `..'; it read an interleaved file's gaps as data (refused here
  with EIO); and Lite2 read a recording date's zone offset unsigned, so zones
  west of Greenwich were never applied.  Every block number, size and offset
  is a long, upstream's being int.
  
  readdir renders each 128 bytes of directory into one DIRBLKSIZ block, since
  FGX's getdirentries needs block-aligned offsets; a directory's stat size is
  that rendered length.  The module loader's bank table grows to eight
  ordinals for isofs.mod's bank.  Rock Ridge is not yet read.

- isofs: Rock Ridge names, modes, owners, times and symbolic links
  A volume whose root "." record opens with SP and carries an ER field naming
  Rock Ridge is read through its System Use fields: NM names, PX modes,
  owners and link counts, TF times, and SL symbolic links, which readlink
  returns.  A directory relocated past ISO 9660's eight levels is found where
  its CL field points, and its ".." follows PL to the parent it really has, so
  pwd climbs out of it.  CE continuation areas are followed.  This is
  4.4BSD-Lite2's cd9660_rrip.c; netbsd-0-9's read only the first NM field,
  ignored CE and assumed Rock Ridge on every volume.
  
  ER accepts RRIP 1.12's IEEE_P1282 and IEEE_1282 as well as RRIP 1.09's
  RRIP_1991A, the only identifier Lite2 knew; current mastering tools write
  the newer ones.  A Rock Ridge name longer than MAXNAMLEN (63) falls back to
  the ISO 9660 name, Lite2's own fallback for a name too long for its buffer.
  A Rock Ridge name is matched exactly, case and all.

- tools: the kernel listing parser reads the label column after the address
  parse_listing took the text after a line's LAST '|' as its label column.
  Merlin's absolute-address prefix puts a '|' in the operand, so
  `LDA |_Sys_IoctlCmd' read as a definition of _Sys_IoctlCmd at the LDA's
  address.  The first such line in listing order won: every module that bakes
  the symbol would have been given the wrong address, and the build identity
  the two generators compute disagreed ($E3F5 against the kernel's $F8A8).
  
  The label is now the first token of the column after the address, and a
  line whose column starts with white space carries no label.  A self-test
  holds both cases and runs with the other generators' self-tests.

- fcc: a scalar's initializer may sit in braces
  K&R A8.7: "The initializer for a pointer or an object of arithmetic type
  is a single expression, perhaps in braces."  fcc refused the braces at
  file scope ("brace-initializer requires int[N], ...") and failed to parse
  them in a block or as a static local.  SunOS eject.c's
  `char *default_dev = { "/dev/rfd0c" };' is the shape.
  
  All three declaration sites now take the braces off, parse the expression
  as before, and accept the trailing comma A8.7's grammar allows in a list.
  Fixture M37/bracescalar covers each site and reads the values back at run
  time.

- kernel: a CD-ROM takes another disc once it is unmounted, and ejects
  A CD-ROM row is marked DEV_FLAG_STALE when nothing holds the drive, and
  the next Blk_Read probes it again before trusting what attach recorded:
  the card is asked to rescan (CONTROL $1F, so its own partition and block
  size tables are rebuilt), then the sector size (STATUS $06) and the DIB,
  as at attach.  A drive found empty stays stale, so the read after a disc
  goes in probes once more; a drive empty at boot starts stale.  This is
  netbsd-0-9's cdopen (sys/scsi/cd.c), which checks the unit and loads its
  parameters on every open, done on the first read after the medium may
  have changed.
  
  What marks it is the block device's close.  spec_close's VBLK arm calls
  the bdevsw d_close Reno names there; netbsd-0-9's cdclose releases the
  drive (cd_prevent_unit(unit, PR_ALLOW, ...)), and FGX's half is
  KSVC_BLKSTALE, which marks the row and drops the block cache.  isofs and
  ProDOS unmounts now close their device first, as 4.4BSD-Lite2's
  cd9660_unmount and Reno's ufs_unmount do, which also drops the old disc's
  buffers.
  
  spec_ioctl gains Reno's block arm, `(*bdevsw[major(dev)].d_ioctl)', by
  the staged road kc_cdioctl uses: KSVC_BLKIOCTL carries netbsd-0-9's
  CDIOCEJECT (cdioctl, _IO('c', 24) less the size bits) to the card's
  CONTROL $04 and marks the row stale.  Anything else is ENOTTY.  A mounted
  disc cannot be ejected this way because it cannot be opened: spec_open
  answers EBUSY through mountedon.
  
  _dev_rawStatus/_dev_status gain _dev_call, the command in X, for the
  CONTROL calls.  kc_blkstale/kc_blkioctl live in modules/common/kc_blkdev.s,
  PUT by ufsdir.mod alone.
  
  The renumbering of units a rescan can cause, when a new disc has more
  ProDOS partitions than the last, is not handled.

- eject(1), from SunOS 4.1.3
  vendor/SunOS-4.1.3/usr.bin/eject.c, with its man page.  The devices are
  /dev/cd0 to /dev/cd3 (nicknames cd, cdrom, cd0-cd3) and the ioctl is
  CDIOCEJECT from a new <sys/cdio.h>.  FGX has no raw CD-ROM device, so the
  block device is opened, and try_unmount runs before the open because a
  block device with a filesystem mounted on it cannot be opened.  The mount
  table comes from getmntinfo(3) and the unmount is 2.11BSD's umount(2) on
  the special file.  -q reads the first block, since an empty drive opens
  here.  -f cannot eject a disc that will not unmount, which the man page's
  BUGS section says.

- block: an offline drive does not downgrade its bus
  A failed extended read cleared the bus's extended and multi-block flags
  for the rest of the boot, on any error, because a standard-only device
  that does not answer an unknown command times out with a bus or I/O error
  rather than BADCMD.  An empty CD-ROM answers a read with OFFLINE, so one
  read of an empty drive downgraded the card: the drive stayed unreadable
  after a disc went in, its 2048-byte sectors having no standard-call path,
  and every other device on the card fell back to single-block reads.
  
  OFFLINE ($2F, "The device is off line or no disk is in drive") and DISKSW
  ($2E, "Media has been swapped (extended calls only)") are answers only a
  device that took the call can give (Firmware Reference Table 7-6, p.156).
  Both _SP_ReadBlock's extended arm and _SP_ReadBlockN now return them as
  the read's EIO and leave the bus as it is; every other error downgrades
  it as before.

- eject(1) is registered in the provenance table
  A third-party row for src/userland/eject/eject.c, from SunOS 4.1.3
  vendor/SunOS-4.1.3/usr.bin/eject.c, and the SPDX marker the row names.

- block: an extended read that answers DISKSW is asked again
  DISKSW ($2E, "Media has been swapped (extended calls only)", Firmware
  Reference Table 7-6, p.156) reports a medium change to the first extended
  call that can see it.  The boot program reads with standard calls, so the
  kernel's first extended read -- the root mount's -- is that call.  Since
  OFFLINE and DISKSW became the read's EIO, a card giving that notice failed
  the root mount, and the boot ended with `init load failed: errno=$06'.
  Before, any extended error downgraded the bus and the standard retry read
  the block.
  
  _SP_ReadBlock now reissues an extended read that answers DISKSW, once; a
  second DISKSW in a row is taken as any other error and downgrades the bus.
  OFFLINE is the read's EIO only for a CD-ROM, whose empty drive answers it
  and whose 2048-byte sectors have no standard-call path; a disk's OFFLINE
  downgrades the bus, as every other error does.

- login(1): the login PATH carries /usr/fgx/bin
  login set PATH=:/bin:/usr/bin:/sbin, while init seeds the same default
  with /usr/fgx/bin, the system tool directory (dmesg, vmstat, slotscan,
  font, color and the rest).  A shell started by init found those tools by
  name; one started by login(1) did not, so dmesg was "not found" after a
  console login.
  
  2.11BSD's login sets PATH from _PATH_DEFPATH (usr/bin/login/pathnames.h:22,
  "/bin:/usr/ucb:/usr/bin:/usr/games:"), which names the system's own tool
  directory, /usr/ucb, beside /bin and /usr/bin.  login's PATH is now
  init's.

- rtcread: the battery clock's frame, as the kernel reads it at boot
  /testbin/rtcread prints the six bytes SYS_RTCREAD returns (Misc Tools
  ReadTimeHex): seconds, minutes, hours, the year less 1900, and the day and
  month counted from zero.  tod_init rejects a frame outside 1970-2099 with
  "Invalid time in real time clock", and this shows the frame it rejected.

- kernel: the DOC is quieted before interrupts are enabled
  The firmware's sound-interrupt vector ($E1002C) starts out at a system
  failure, $08FF unclaimedSndIntErr, until something claims it.  Sound_Init
  halted the DOC's oscillators only after the CLI in Toolbox_InstallHB, so an
  oscillator left with its interrupt enabled by whatever ran before the
  kernel could interrupt in between and stop the machine.  The boot failed
  that way intermittently on a IIgs with a TransWarp GS.
  
  Sound_Init now runs before the CLI, and after halting every oscillator,
  which clears its interrupt enable, it drains the Oscillator Interrupt
  register: an oscillator that had already reached the end of its
  wavetable keeps IRQ asserted until $E0 is read (Apple IIgs Hardware
  Reference pp.106-107, Table 5-3).

- boot: stage 1 quiets the DOC before anything can take an interrupt
  The firmware's sound-interrupt vector ($E1002C) starts out at a system
  failure, $08FF unclaimedSndIntErr.  A IIgs with a TransWarp GS stopped
  that way intermittently before the kernel was up, straight after the
  accelerator's power-on splash; a warm restart then booted normally.
  Stage 1 masks interrupts, but the firmware and Toolbox calls between it
  and the kernel run with whatever interrupt state they choose.
  
  Straight after its SEI, stage 1 now halts all 32 oscillators, which
  clears their interrupt enables, and reads the Oscillator Interrupt
  register until bit 7 says none is pending, discarding the first read as
  the DOC's one-cycle read lag requires (Apple IIgs Hardware Reference
  pp.106-107).  The Sound Control register's volume bits are kept.

- kernel: the super hi-res page is black before it is shown
  _ConfigureHardware turned on super hi-res and left the console to clear
  it at _BootScreen, so in between the display showed whatever the frame
  buffer, SCBs and palettes held.  On an unaccelerated IIgs that gap lasts
  seconds.  The page, SCBs and palettes ($E1:2000-$9FFF) are now zeroed
  first, which is black.

- dev: every SmartPort bus decides extended calls from its own card
  Blk_DetectCaps asked $CnFB and the devices' DIB subtypes of the boot bus
  alone, and _dev_registerBus left every other bus's flags at zero, so a
  second card was driven with standard calls whatever it supported.  A
  CD-ROM with 2048-byte sectors has no standard-call path, so on any card
  but the boot one it could not be read; a IIgs can hold an extended card
  and a standard one at once.
  
  _dev_enumBus now decides it for each further bus from the DIBs the walk
  reads anyway: the card's $CnFB bit 7, then every answering device's DIB
  subtype bit 7 (Firmware Reference p.142), with at least one answering
  and none lacking a DIB -- Blk_DetectCaps's rule.  A bus that qualifies
  gets BS_FLAG_EXT and BS_FLAG_MB and says so in the boot log, "spN:
  extended SmartPort".
  
  A CD-ROM's attach no longer asks for the DIB a second time: the first
  four bytes of the enumeration's DIB are kept across the block-size
  STATUS.  A card may take seconds over each STATUS to an empty drive.

- kernel: the console comes up before the storage probe
  The console started after Blk_Init and Dev_Init, so the attach lines
  reached the screen only in the ring replay, and a card that is slow to
  answer STATUS -- an empty CD-ROM drive behind an Apple High-Speed SCSI
  Card, for half a minute -- showed as a blank screen with nothing said.
  _BootScreen and the RAM floor check now run straight after the hardware
  summary, once the heap, the far bank and the boot program's font are in
  place, and each attach line appears as its device is found, as BSD's
  autoconfiguration prints them.

- kernel: the CPU speed is measured with interrupts enabled
  A TransWarp GS with its AppleTalk/IRQ option on "will slow down to the
  appropriate speed whenever the interrupts are disabled (the IRQ Disable
  flag is set)" (TransWarp GS User's Manual p.14).  _MeasureCPUSpeed ran
  under the boot SEI, so on such a card the boot line reported 2.5 MHz
  while user code, which runs with interrupts enabled, ran at 15.4; with
  the option off it read 15.4.
  
  The probe now enables interrupts for its two VBL periods and restores
  the boot's P after.  Nothing of FGX's is on the IRQ vector yet and stage
  1 has quieted the DOC; a firmware VBL interrupt, if one is armed, costs
  the count a few hundred cycles of the ~33 ms it spans.

- kernel: /dev/null reads and writes in bulk, as 2.11BSD's mmrw does
  /dev/null's chardev vtable had no d_read or d_write, so spec_chwrite
  moved every discarded byte through its own one-byte uiomove and a
  kc_cdwrite seam crossing, and a read found end of file the same way.
  Output to /dev/null cost more than output to a file: `od -c' of a 7.7 KB
  file took 27.1 s to /dev/null and 16.8 s to the root (#22).
  
  The bulk ops are 2.11BSD's mmrw minor 2 (usr/sys/pdp/mem.c:58-67): a
  read is end of file at once, and a write consumes every region whole --
  iov_base += c, iov_len -= c, uio_offset += c, uio_resid -= c -- stepping
  over an emptied region as mmrw's loop does.  A uio that runs out of
  regions with bytes still owed, mmrw's panic, is EIO.  include/chardev.s
  gains the uio_iov, uio_iovcnt and struct iovec offsets the walk reads.
  
  The same `od -c' now takes 15.8 s to /dev/null, and `cat' of the file
  0.3 s, from 3.0.

- dev: the boot log names every SmartPort device and each bus's call set
  Each attach line now carries the device's own ID string and type from its
  device information block (Firmware Reference p.123; type names from
  SmartPort Technical Note #4), as NetBSD 0.9's scsi_probe
  (sys/scsi/scsiconf.c) prints a target's inquiry strings and type:
  
      sp0 at slot 7
      sd0 at sp0 unit 1: <SEAGATEST225N1> hard disk, 63999 blocks (31999KB)
      cd0 at sp0 unit 2: <SONYCD-ROMCDU-80> CD-ROM, empty
      sp0: 2 units, extended SmartPort, multi-block reads
  
  Each bus prints its line before its units and a capability line after
  them: the unit count its port reports, and whether the block driver makes
  extended or standard calls to it. That line replaces the boot bus's
  "blk: extended SmartPort - multi-block read path" line, which only ever
  described the boot bus.
  
  A unit that answers but is not attached says why rather than vanishing:
  "sp1 unit 1: <DISK 3.5> 3.5-inch disk, no media", or "not attached,
  every unit number in use" past sd7 or cd3.
  
  The boot bus is enumerated like every other one, from unit 1; its unit 1
  is the boot disk Blk_Init registered as row 0. Blk_DetectCaps, its DIB
  walk and Blk_LogBootDev are gone, and the boot bus's extended-call
  decision is the same per-bus rule the others use.

- console: a write's full-screen scrolls move the pixels once (#27)
  Every newline at the bottom row moved the whole screen, about 30 KB of
  pixels, so output that scrolled cost one full-screen move per line.
  
  While a write(2) to the console is open (_Vc_WriteEnter, Con_WriteArm),
  a full-screen scroll now advances the cell ring and clears the new row
  as before but only counts the pixel move. Rendering skips the pixels and
  records the topmost row it would have drawn. When the write ends
  (_Vc_WriteLeave, Con_WriteDone), _Con_FlushPending moves the rows still
  on screen up by the count with one MVN and renders every row from the
  topmost exposed or dirty row down; a screenful or more renders the whole
  viewport. The other pixel writers, Con_Clear, a partial-region scroll
  and Con_ScrollRegionDown, flush first. A console with a module renderer,
  and one a task has claimed with SYS_SCREEN_CTL, are not armed.
  
  cat of a 1,100-line file takes 17.6 s in MAME instead of 68.7 s. A
  writer that sends one line per write(2) still pays a move per line.
  
  The conscroll test compares the framebuffer with the cell buffer after
  a scrolling cat, and fails when the flush moves the pixels without
  rendering the rows it exposed.

- console: a pending scroll outlives the write and is drawn 100 ms on (#27)
  A program that writes one line per write(2) -- anything on line-buffered
  stdio, which is every filter writing to a terminal -- still moved the
  whole screen once per line, because each write drew what it owed when it
  ended.
  
  Con_WriteDone now leaves a pending scroll pending, and the next write's
  scrolls add to it. _Vc_WriteLeave starts a clock the first time it sees
  one (_Con_StampScroll, _kConPendTick), and _Con_DrainScroll, called
  beside _Tty_DrainOutPend at every syscall return and in swtch's idle
  loop, draws it through the new Con_DrainPending once it is
  CON_SCROLL_TICKS (6) old. The screen is current within 100 ms of the
  last write with nothing reading the console; any other render state
  stops the clock.
  
  sed -n 1,400p of a man page takes 25.2 s in MAME instead of 40.0 s, and
  cat of 1,100 lines 16.1 s instead of 17.6 s.
  
  conscroll and conpaint both fail with the drain disabled.

- more(1): the page goes out through stdio, not a write(2) per byte
  putch() wrote every byte of the page with its own write(1, &c, 1), so a
  page cost one system call per character. It is putchar() now, as 2.11BSD
  more's putch() is (usr/ucb/more/more.c), the --More-- prompt goes through
  fputs(), and stdout is flushed before the key is read, as upstream's
  prompt() does. One 784-byte page went from 4.0 s to 1.1 s in MAME, 0.7 s of
  which is starting more and clearing the screen.

- console: erasing the whole screen does not repaint blank cells
  ESC[2J cleared the super hi-res page to the background color and then
  rendered every cell, all of them blank. A blank cell draws only its
  background unless inverse or underline marks it, so the repaint now runs
  only for those attributes, or when a module's renderer owns the screen.
  A clear(1) takes 0.2 s instead of 0.3 s in MAME.


### Documentation

- The root and fgx accounts' default password, fgx
  CONFIGURING.md gains a "Logins and passwords" section: the console is a root shell, the other consoles and telnet ask for a login, and both root and fgx have the password fgx; change them with passwd(1) before networking or telnet.  The README's first-boot note names the password.

- Mount_isofs(8), and CD-ROMs mount as ISO 9660
  mount_isofs(8) describes the command, name translation, Rock Ridge and what
  is not read: Joliet names, a disc's later sessions and interleaved files.
  CONFIGURING.md's CD-ROM paragraph says an ISO 9660 disc mounts with it, and
  modules.md lists isofs.mod in bank ordinal 7.

- The scanline console's phases 2-4 are deferred; the scroll batching is in (#27)

### Tests

- testdata: colours.ans, an 80x25 chart of every colour pair the card shows
  /testdata/colours.ans fills the Second Sight card's console with the 16 x 16
  matrix of colour pairs, each cell labelled with its VGA attribute byte
  bg<<4|fg, written as ANSI.SYS art writes them: 30-37 and 40-47, bold for a
  bright foreground and blink for a bright background (iCE colour).  Beside
  each row is its colour as a foreground in code page 437 blocks; below are the
  shade ramp in all sixteen colours, samples of SGR 7, 4, 38;5, 48;2 and
  90-107, single-line box drawing, half blocks and the high glyphs, inside a
  double-line box.
  
  Lines end in CR LF, since ansicat sets LLITOUT, and none reaches column 80;
  the last row has no line end, so the screen does not scroll.  A ^Z and a
  SAUCE record (80x25, iCE colour) follow.  tools/mkcolours_ans.py writes it.
  
      ansicat /testdata/colours.ans > /dev/ttyv3
  
  ansi.ans stays as ssansi's fixture: its rows are built so each lands on one
  attribute byte the check script can read.

- testdata: the color chart leaves the last row to the prompt and shows the graphics block
  colours.ans now ends after row 23 with a line end, so the shell's prompt
  lands on row 24 and the screen does not scroll; it had ended on row 24
  with none, the prompt began at column 79, and the title bar scrolled off.
  
  The box's second row is code page 437's whole graphics block, $B0-$DF,
  then $F0-$FE, in place of the accented letters and Greek.  The SGR samples
  are labelled in words (256-color, 24-bit, aixterm fg/bg) rather than by
  their parameters, which read as unparsed sequences.  Black's name in the
  right-hand column is shown in white, since black on black cannot be read.

- tests: isofs mounts a Rock Ridge volume and reads it
  tests/isofs mounts tools/testdata/isofs/rrtest.hdv on /dev/sd1 with
  mount_isofs and checks Rock Ridge names, a name past MAXNAMLEN falling back
  to its ISO 9660 name, a PX mode, an SL link, a directory of several blocks,
  a file across seven sectors, and a directory Rock Ridge relocated past eight
  levels, in and out again with pwd.  With Rock Ridge detection turned off,
  seven of its arms go red.
  
  The volume is written by pycdlib, an independent writer, and committed with
  the script that regenerates it.  It is padded with 16 zero sectors, as
  mkisofs and xorriso pad: a volume's last sector reads as an I/O error on
  MAME's Apple SCSI CD-ROM.

- tests: specops holds the block switch's close and ioctl to their driver
  spec_close's VBLK arm now ends in the driver close, kc_blkstale, and
  spec_ioctl's in kc_blkioctl.  The fixture stubs both with call counters:
  a last close reaches the driver with its own dev (160, 161), a close while
  an alias still holds the device does not (166), and an ioctl returns the
  driver's answer, 0 or ENOTTY, so no constant passes both (162-165).
  Section 7's note that the last-close branch was unobservable goes, now
  that the branch has a driver to call.

- tests: exit_on_prompt can settle before the final dump (#27)
  The console draws a pending scroll up to 100 ms after the last write, so
  a check that reads the framebuffer at exit could find the sentinel in
  the CharBuf before the pixels caught up. exit_on_prompt takes
  settle_frames, the frames to run on after the count is reached before
  the final dump; conscroll settles 30.


## [2.1.0] - 2026-10-20

### Build

- A zone written into .fgx_tz after the first build is used
  gen.py named .fgx_tz as a regen input only when the file existed when it
  ran, so a .fgx_tz created after the first build was never read: the
  image kept a UTC /etc/localtime until gen.py was re-run by hand.  gen.py
  now creates an empty .fgx_tz when there is none -- empty is UTC, as
  absent was -- and always names it as an input, so writing a zone into it
  regenerates build.ninja.

- /etc/version no longer reads dirty on a clean tree
  make_ufsboot.sh appends `+' to /etc/version when git sees untracked
  files, and it runs inside ninja, which holds .ninja_lock in the source
  root for the whole build.  .ninja_lock was not ignored, so every image
  was stamped dirty -- the published fgx-2.0.0.fs says `v2.0.0+'.  It is
  ignored now; a fresh clone's image reads v2.0.0-18-ge0760c4.


### Changed

- kernel: the IIgs clock is not written back unless asked
  machdep.disable_rtc_set is 1 by default.  FreeBSD 2.2.8 declares it
  `int disable_rtc_set;' (sys/i386/isa/clock.c:101), so 0, and resettodr()
  (clock.c:776) writes the battery clock from settimeofday(2) and from a
  write to machdep.adjkerntz.  On a IIgs that clock belongs to the machine
  and GS/OS reads it too: with an image in the wrong zone, a time set by
  ntpd or date(1) was written into it hours out, and adjkerntz -i wrote it
  at every boot.  Clearing the variable restores FreeBSD's write-back.
  
  At a daylight saving change, adjkerntz -a now moves the kernel's offset
  and leaves the IIgs clock as it was; adjkerntz(8), date(1) and
  settimeofday(2) state the divergence.

- boot: hardware modules, inetd and ntpd are turned on in /etc/rc.local
  /etc/rc loads what every machine needs -- ld, net (sockets and pipe(2)),
  ramdisk (it finds the Control Panel's RAM disk itself), pty, klog, fpsim
  -- and sources /etc/rc.local last, as 2.11BSD's rc ends with
  `/etc/rc.local' (usr/etc/rc).  rc.local ships with serial, bpf, sscon,
  cda, inetd and ntpd commented out, as 2.11BSD's usr/etc/rc.local ships
  `#timed'; removing the `#' turns one on at the next boot.  It is sourced
  rather than run, so it sees $INET from /etc/netstart without an export.
  inetd, which served telnet as root from /testbin on every image, now
  starts only from rc.local and only with a network.
  
  When /etc/localtime is UTC and /etc/wall_cmos_clock exists, rc says the
  zone is not set and that the IIgs clock is being read as UTC.
  
  modload.conf lists the same defaults, with the optional modules named in
  comments.  check_modload_lists.py reads rc.in followed by rc.local, as rc
  runs them, so an rc.local line turned on without its modload.conf entry
  fails the build.
  
  The suite tests the optional devices and daemons, so run.py stages
  tools/mame_test/rc.local, which turns all of them on, over /etc/rc.local
  before every test's own stage_files, and hashes it into the verdict key.
  modimage_check.py takes the modules that file loads into its roster, so
  the loaded-image comparison covers the same ten modules as before.

- ramdisk: the formatter's writes set the block latches Blk_Write would
  _RamDisk_WriteDirBuf enters _RamWrBody directly rather than through
  Blk_Write, and the body reads _blkCurHi and _blkCurBufBank, which
  Blk_Read and Blk_Write latch per call and leave set.  A UFS read before
  the module loaded had left the vfs_bio arena's bank latched, so the
  directory was copied from that bank instead of _fsDirBuf: the format
  reported success, set FormatFlag, and left block 2 all zeros, which
  mount_prodos then refused as "not a ProDOS volume".  The writes now
  clear _blkCurHi, _blkCurBufBank and _blkSrcPool first, as Blk_Write does
  for a 16-bit block in the kernel bank.

- ramdisk: battery RAM decides; the ROM's own MakeDisk on an 8 MB ROM 03
  ramdisk.mod allocated a 1 MB buffer of its own on every boot, whatever
  the Control Panel said: it read rdMinRam and then clamped to a 1 MB
  floor, so a machine with no RAM disk configured got one anyway.  It now
  follows GS/OS 6.0.1:
  
  - adopt the buffer at the bank-$E1 rendezvous (ram5.aii Startup:
    "see if there is a RAMdisk installed or not");
  - if there is none, have the ROM make it where ProBoot.src's CreateRAM5
    does -- ROM 3, no RAM5 handle, MaxDiskParm ($E102F7) non-zero and
    NumBanks ($E11624) >= $80, "a ROM 3 bug that fails to create RAM5 if
    you have 8 Megs of RAM" -- by its entry: A = $81, B = $E1, a 32-byte
    DP frame, JML $FC/14D1 with a pushed RTL and $00BC-1 for MakeDisk's
    RTS.  CreateRAM5 then resets the machine; this carries on and adopts;
  - mark an empty Pascal RAM5 unformatted (ram5.aii NukeIfEmptyPascal:
    block 2 word 0 = 0, +$006 = $5204, +$010 file count = 0);
  - otherwise log `ramdisk: none' and make nothing.
  
  The disk is formatted by RamDisk_Format, not by the ROM.  ram5.aii's
  FormatIfNeeded calls $FC/159D from inside GS/OS; called from FGX it
  writes an empty Pascal volume (measured: block 2 reads
  00 00 06 00 00 00 04 'RAM5', FormatFlag $FFFF).
  
  Measured on MAME's 8 MB ROM 03 with BRAM $36/$37 = 8: `ramdisk: 512
  blocks @ bank $38 (made)', 256 KB as asked.  With BRAM $36/$37 = 0:
  `ramdisk: none'.
  
  The disk registers at device row 8, the first row no /dev/sdN node
  names, so /dev/ram0 always names it.  Not the last row: a mount on rows
  29..31 crashes the machine (rows 1, 7, 8, 15, 16, 23, 24, 27 and 28
  mount; 29, 30 and 31 jump to $00:0000), which is a block-layer defect of
  its own.
  
  RamDisk_Create and the 1 MB floor are gone; ROMVersion joins the
  module's kernel exports and _kFgxUserID leaves them.

- boot: the RAM disk is mounted writable on /ram5 as /dev/ram0
  gen.py mints `b /dev/ram0 8', the row ramdisk.mod registers in, and the
  image carries the mount point /ram5.  /etc/rc runs
  `mount_prodos -o write /dev/ram0 /ram5' after the modules load, and says
  `ram5: /dev/ram0 mounted on /ram5' when it does; on a machine with no
  RAM disk the device row is empty, the mount fails, and nothing is said.
  mount_prodos loads prodos and prodosw itself.  CONFIGURING.md describes
  the RAM disk; modules.md gives the module's behaviour.

- ramdisk: the rows-29..31 note names its issue, flux-gs/fgx#4
- mount: the listing names each filesystem's type
  mount(8) with no arguments now prints the type first inside the
  parentheses, as the 4.4BSD-Lite2 descendants (FreeBSD, macOS) do:
  
      /dev/sd0 on / (ufs)
      /dev/sd1 on /mnt (prodos, read-only)
  
  2.11BSD's prmount (vendor/2.11BSD/usr/sbin/mount/mount.c) prints only
  the flags, which left a ProDOS mount looking like a UFS one; Reno's and
  netbsd-0-9's do the same.  The name is f_type from getmntinfo(3) through
  upstream's own INITMOUNTNAMES table, which badvfstype already used.
  mount -v prints the same line.
  
  ufsmount's needles now carry `(ufs', and pdmount lists its read-only
  ProDOS mount.

- rc: comments at 2.11BSD's density
  /etc/rc keeps every command and drops the essays, so it reads like
  2.11BSD's usr/etc/rc: a header, upstream's own fsck warning, and a
  one-line note where a step is not self-explanatory.  229 lines to 93.
  
  What the removed comments said, for the record:
  - ld.mod and ldload run first because every program but the static set
    (init, getty, login, sh, fsck, mount, ifconfig, modload, ldload,
    test, echo, hostname, mv, tar, ln) is dynamic.  ldload exiting 1 (a
    listed library failed) lets the boot go on; any other status stops rc
    before fsck, and init starts the static console shell regardless.
  - fsck runs without upstream's -t /_FSCK_TMP_FILE: that names a scratch
    file on the root, which setup() refuses, and the maps for a
    32000-block root fit in memory.
  - The root is mounted read-only by the kernel (ufs_mountroot), so the
    remount follows the check.  utmp is emptied here, as 4.3BSD-Reno's rc
    does, because 2.11BSD's init cannot do it on a read-only root.
  - rc runs with "/" as its descriptors (2.11BSD init.c runcom), so each
    visible line names /dev/console.
  - rc waits up to 15 s for /var/run/syslog.pid so syslogd's replay of the
    boot log is not delivered to the console shell a second time.

- etc: rc.local, modload.conf and netstart at 2.11BSD's density
  The same trim as /etc/rc: every command and every commented-out
  command stays, the explanations go to a line or none.
  
  What the removed comments said, for the record:
  - modload.conf is read by /etc/rc, not the kernel: Mod_LoadConf reads
    through Fs_ReadN, which answers EBADF for a root descriptor.
    tools/check_modload_lists.py holds rc's two modload lines and
    rc.local's enabled ones equal to it.  ufsprobe is last because it
    runs its cases from mod_init and some need pty.mod; the image carries
    it only in a probe build.
  - klog is /dev/klog, the kernel log ring syslogd reads; fpsim is fcc's
    soft double as one shared copy, without which a double operation
    raises SIGILL.
  - rc.local is sourced, so it sees $INET from netstart; FGX never writes
    the IIgs clock back (machdep.disable_rtc_set is 1).
  - netstart's INET mirrors 2.11BSD's; dhclient exits nonzero without a
    lease, and renewing means running dhclient again.

- ci: every push to main publishes its image on a rolling pre-release
  The build now also runs on pushes to main, and a third job publishes the
  image as fgx-main-<sha>.fs on the `main-latest' pre-release.  It moves
  that tag to the commit, and deletes all but the newest three images
  (MAIN_KEEP).  Release assets are stored outside git, so this does not
  grow the repository.  The vX.Y.Z releases are unchanged, and a
  pre-release is never GitHub's Latest, so the newest version stays the
  default download.
  
  Checkout fetches full history, so /etc/version in a main image is
  `git describe' against the v* tags (v2.0.0-5-g712de08) rather than a
  bare hash.
  
  The README links the pre-release; RELEASING.md and BUILDING.md describe it.


### Documentation

- Configuring a machine -- the clock and time zone, devices, services
  docs/CONFIGURING.md covers what a running machine starts and how to
  change it: choosing a time zone (/etc/localtime from
  /usr/share/zoneinfo), why the IIgs clock is read as UTC until then, the
  battery-clock policy and daylight saving, turning on ntpd; the serial,
  bpf, sscon and cda modules and how to load them from /etc/rc.local; and
  inetd.  The README points first-boot users at it, and BUILDING describes
  .fgx_tz and FGX_TZ for building an image with a zone already set.

- Support terms, the community channel, and a bug report form
  The README says no support is offered or implied, that questions get an
  answer where possible and contributions are welcome, and points to #fgx
  on the Apple II Infinitum Slack for discussion and to GitHub Issues for
  bugs.  A new "Reporting bugs" section lists what a report needs.
  
  .github/ISSUE_TEMPLATE/bug_report.yml is a GitHub issue form asking for
  the FGX version (image file and uname -r), where it happens, the full
  hardware description or emulator settings, a detailed explanation, the
  steps to reproduce it in Ample or MAME, and screenshots.  config.yml
  keeps blank issues and links questions to the Slack.
  
  CONTRIBUTING.md points to the form and the channel, and no longer says
  CI builds only releases: it builds release tags and main.

- The README's acknowledgements
  FGX's own code was written from scratch, almost entirely with Claude
  Code, with feedback from ChatGPT.  The section thanks those who published
  Apple IIgs source as reference material, above all the GNO Consortium;
  the developers and maintainers of 2.11BSD; the BSD heritage of
  4.3BSD-Reno and NetBSD; SunOS 4.1.3, whose shared library model FGX
  adopted; and the [cCc] crew and extended family.

- The issue templates name the Slack channel without linking its signup page
  The bug form's note says to ask questions in #fgx on the Apple II Infinitum Slack as plain text, and config.yml drops its contact link, which GitHub cannot show without a URL.

- The README and CONTRIBUTING name the Slack channel without linking its signup page

### Tests

- Per-test battery RAM, and a test for the Control Panel RAM disk
  A manifest's "bram" key sets battery-RAM parameters ({"36": 8, ...},
  the Toolbox Reference's numbers) in the test's copy of the BRAM and
  rewrites the checksum the ROM checks: the 16-bit sum of bytes 0..251,
  then the sum ^ $AAAA, as gsport's clk_calculate_bram_checksum computes
  it.  The self-test reproduces the checksum stored in a real BRAM, and
  fails when the loop steps by two.
  
  ramdisk asks for a 256 KB RAM disk and checks that it is made, mounted
  on /ram5 as /dev/ram0, and written: the staged rc.local writes /ram5/b1
  during the boot.  It does not cover keeping the disk across a soft
  reboot; a warm_reset_frame run made the disk again and stalled at the
  system logger, and that is unmeasured here.


## [2.0.0] - 2026-10-15

The first release from the GitHub repository, whose history starts here.
Earlier history is archived; references of the form `apple/fgx#N` in the tree
name issues in that earlier tracker.

### Changed

- **Breaking:** binaries and disk images from 1.x do not run unchanged.  The
  syscall ABI and the on-disk layout changed in this series; rebuild from
  source and boot `fgx-2.0.0.po`.
- The root filesystem is 2.11BSD's UFS, mounted through 4.3BSD-Reno's VFS,
  buffer cache and name cache, and checked by `fsck` at boot.
- Programs share their code, and the C library and libfgx are shared
  libraries loaded once at boot; libcurses, libtermlib and libutil load when
  a program first needs them.
- Up to 32 processes; job control and the full BSD signal set; TCP, UDP and
  Unix-domain sockets; syslogd, cron and inetd (telnet logins) start at boot.
- A Second Sight card adds a fourth virtual console (Option-4).
