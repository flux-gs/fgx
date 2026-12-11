;==============================================================================
; a2fcon.s - FGXM module: the console on an A2FPGA card in slot 3.
;
; The card answers a constant signature, A2FG at $C0B0-$C0B3, while its
; register window is locked, so finding it writes nothing.  With the window
; open, its register file gives the identity block and a table of text modes;
; this module takes the 8-pixel-wide mode with the most columns whose field
; fills the 1280x720 picture at a whole-number scale, and only modes 80
; columns wide, the width the console core draws.
;
; The card's driver guide is the authority for every sequence here:
; a2fpga-ccc, boards/a2n20v2-GS/docs/GS_EXTENSIONS.md, "Operating-system
; driver guide".  Design: docs/history/plans/2026-12-10-a2fpga-console-design.md.
;
; SECOND SIGHT SHARES SLOT 3.  sscon's probe writes to $C0B0, which would
; turn this card's picture off once its window is open, so sscon loads first
; (/etc/rc.local) and this module leaves slot 3 alone when sscon has a
; console (_kVcCard).
;
; DBR DISCIPLINE.  mod_init is entered with DBR = the kernel bank and
; brackets PHB/PHK/PLB ... PLB around everything, so this bank's statics are
; read DBR-relative; a kernel static is read with the kernel bank in DBR,
; taken from the anchor.  No code byte is patched.
;==============================================================================

                MX      %11
                PUT     modplace.s
                ORG     MODP_ORG

;------------------------------------------------------------------------------
; Jump-table slots (fixed bank-0 ABI; see include/modules.s).
;------------------------------------------------------------------------------
KFGX_ANCHOR     EQU     $00032C             ; loader-written live kernel bank
MOD_JT_BASE     EQU     $00032E
SYS_KCALL       EQU     MOD_JT_BASE+$12     ; X = service number
KSVC_LOGSTRNE   EQU     2                   ; A = bank-rel string ptr, no EOL
KSVC_LOGDEC16   EQU     3                   ; A = value, decimal
KSVC_LOGEOL     EQU     5                   ; end the line
KSVC_CONPRIMARY EQU     65                  ; A = table offset, Y = table bank

;------------------------------------------------------------------------------
; KERNEL DIRECT-PAGE CELLS (include/dpmap.s).  A hook may clobber only what the
; SHR routine at its site clobbers: _conScratch4-6, _conTmp2 and _conFontPtr
; are what every one of the five takes, and no hook here touches _conTmp0 or
; _conTmp1, which the scroll sites read back afterwards.
;------------------------------------------------------------------------------
_conScratch4    EQU     $D8                 ; cell offset in the ring buffers
_conScratch5    EQU     $DA                 ; the card's column
_conScratch6    EQU     $DC                 ; cells left in the run
_conTmp2        EQU     $E6                 ; the card's (screen) row
_conFontPtr     EQU     $E8                 ; +0 the cell's flags, +1 its attr

A2_RING         EQU     100                 ; the console's ring rows (CON_BUF_ROWS)

                PUT     ../../../include/a2fpga.s

A2_IDBYTES      EQU     128                 ; identity block + mode table read

;------------------------------------------------------------------------------
; Kernel statics, as bank-relative offsets read with the kernel bank in DBR.
; GENERATED from the kernel build listing every build.
;------------------------------------------------------------------------------
                PUT     kernel_exports.s

;------------------------------------------------------------------------------
; FGXM header v2 (40 bytes).
;------------------------------------------------------------------------------
a2fcon_hdr      ASC     'FGXM'                          ; +0  magic
                DFB     <MODP_ORG                       ; +4  load lo
                DFB     >MODP_ORG                       ; +5  load mid
                DFB     ^MODP_ORG                       ; +6  load hi
                DFB     $02                             ; +7  header format v2
                DA      mod_init-$050000                ; +8  entry, bank-rel
                DA      a2fcon_end-a2fcon_text          ; +10 text bytes
                DA      0                               ; +12 bss bytes
                DA      a2fcon_vtdir-a2fcon_text        ; +14 vtdir offset
a2fcon_modname  ASC     'a2fcon'                        ; +16 module name
                DS      16-*+a2fcon_modname             ;     NUL-pad to 16
                DA      $0000                           ; +32 module version
                DA      KERN_BUILD_ID                   ; +34 kernel build id
                DS      4                               ; +36 reserved

a2fcon_text     EQU     *

VT_END          EQU     $0000
a2fcon_vtdir    ASC     'VTDR'                          ; no vtables
                DA      VT_END

;==============================================================================
; mod_init - Mod_Load JSLs here with DBR = KERNEL bank and MX %00.
;
; Returns C=1 in every case.  Without the card, or with Second Sight's
; console in slot 3, it says nothing: the module ships loaded on every
; machine.
;==============================================================================
mod_init        MX      %00
                PHB
                PHK
                PLB                                     ; DBR = this bank
                SEP     #$20
                MX      %10
                LDAL    KFGX_ANCHOR                     ; the live kernel bank
                PHA
                PLB                                     ; DBR = kernel bank
                REP     #$20
                MX      %00
                LDA    |_kVcCard
                PHK
                PLB                                     ; DBR = this bank
                CMP     #0
                BNE     @mi_out                         ; Second Sight has slot 3
                JSR     _A2_Probe
                BCC     @mi_out                         ; no card
                JSR     _A2_Identify
                BCS     @mi_mode
                LDA     #_a2MsgNoMode
                JSR     _A2_LogLine
                BRA     @mi_out
@mi_mode        JSR     _A2_Setup               ; palette, mode, a clear page
                JSR     _A2_Register
                BCS     @mi_up
                JSR     _A2_Release
                LDA     #_a2MsgTaken
                JSR     _A2_LogLine
                BRA     @mi_out
@mi_up          ; "a2fcon: 80x45 in slot 3"
                LDA     #_a2MsgUp
                LDX     #KSVC_LOGSTRNE
                JSL     SYS_KCALL
                LDA     _a2Cols
                LDX     #KSVC_LOGDEC16
                JSL     SYS_KCALL
                LDA     #_a2MsgX
                LDX     #KSVC_LOGSTRNE
                JSL     SYS_KCALL
                LDA     _a2Rows
                LDX     #KSVC_LOGDEC16
                JSL     SYS_KCALL
                LDA     #_a2MsgSlot
                JSR     _A2_LogLine
@mi_out         PLB
                SEC
                RTL

;------------------------------------------------------------------------------
; _A2_Probe - two passes of 8-bit reads at $C0B0-$C0B3 must both give A2FG.
; Reads only.  C=1 when the card answered.  DBR = this bank.
;------------------------------------------------------------------------------
_A2_Probe       MX      %00
                SEP     #$20
                MX      %10
                LDY     #2                              ; passes
@pb_pass        LDX     #0
@pb_byte        LDAL    A2F_CTL,X
                CMP     _a2Sig,X
                BNE     @pb_no
                INX
                CPX     #4
                BCC     @pb_byte
                DEY
                BNE     @pb_pass
                REP     #$20
                MX      %00
                SEC
                RTS
@pb_no          REP     #$20
                MX      %00
                CLC
                RTS

;------------------------------------------------------------------------------
; _A2_Unlock - the unlock key to A2F_GUARD.  M=1; interrupts already off,
; since the key expires about 76 microseconds after its first byte.
;------------------------------------------------------------------------------
_A2_Unlock      MX      %10
                LDA     #$00
                STAL    A2F_GUARD
                LDA     #$A2
                STAL    A2F_GUARD
                LDA     #$5A
                STAL    A2F_GUARD
                LDA     #$C3
                STAL    A2F_GUARD
                RTS

;------------------------------------------------------------------------------
; _A2_Identify - read the identity block, check it, and choose the mode.
; C=1 with _a2Mode, _a2Cols and _a2Rows set; C=0 when the card has no mode
; this module can use.  The window is closed again on return.  MX %00,
; DBR = this bank.
;
; The features: cell attributes, the hardware cursor, hardware scroll and
; single-cell writes (bits 0-3), and the register-file font port (bit 11).
;
; The identity block (register file $0000): A2FG, the format version at
; $04, the mode table's offset at $05, the feature bitmap at $0D-$0E, the
; entry count at $0F and the entry size at $10.  An entry: mode number,
; columns, rows, cell width, cell height, flags.  The offsets and sizes are
; the card's, not constants, so later formats can append fields.
;------------------------------------------------------------------------------
_A2_Identify    MX      %00
                PHP
                SEI
                SEP     #$20
                MX      %10
                JSR     _A2_Unlock
                LDA     #0
                STAL    A2F_IDXLO
                STAL    A2F_IDXHI
                LDX     #0
@id_rd          LDAL    A2F_DATA                        ; auto-increments
                STA     _a2Id,X
                INX
                CPX     #A2_IDBYTES
                BCC     @id_rd
                LDA     #0
                STAL    A2F_GUARD                       ; close the window
                PLP                                     ; interrupts, MX %00
                MX      %00
                ; The block is the card's: the signature, format 1, and the
                ; features the console needs (above).
                SEP     #$20
                MX      %10
                LDX     #0
@id_sig         LDA     _a2Id,X
                CMP     _a2Sig,X
                BNE     @id_noSep
                INX
                CPX     #4
                BCC     @id_sig
                LDA     _a2Id+A2F_R_FORMAT
                CMP     #1
                BNE     @id_noSep
                LDA     _a2Id+$0D
                AND     #$0F
                CMP     #$0F
                BNE     @id_noSep
                LDA     _a2Id+$0E                       ; the font port, bit 11
                AND     #$08
                BNE     @id_known
@id_noSep       REP     #$20
                MX      %00
                CLC
                RTS
@id_known       MX      %10
                REP     #$20
                MX      %00
                STZ     _a2Cols
                STZ     _a2Rows
                LDA     _a2Id+$0F
                AND     #$00FF
                STA     _a2N                            ; entries left
                LDA     _a2Id+$05
                AND     #$00FF
                TAX                                     ; X = the entry
@id_ent         LDA     _a2N
                BNE     @id_more
                BRL     @id_done
@id_more        DEC     _a2N
                TXA
                CLC
                ADC     #6
                CMP     #A2_IDBYTES+1
                BCC     @id_inRead
                BRL     @id_done                        ; past what was read
@id_inRead      LDA     _a2Id+3,X                       ; cell width 8
                AND     #$00FF
                CMP     #8
                BNE     @id_next
                LDA     _a2Id+5,X                       ; attributes, cursor,
                AND     #$0007                          ;   hardware scroll
                CMP     #$0007
                BNE     @id_next
                LDA     _a2Id+1,X                       ; 80 columns: the
                AND     #$00FF                          ;   console core's width
                CMP     #80
                BNE     @id_next
                ; Whole-number scale: a 640x360 field doubled, or 1280x720.
                ASL
                ASL
                ASL                                     ; field width
                STA     _a2W
                JSR     _A2_FieldH                      ; A = field height
                CMP     #360
                BNE     @id_one
                LDA     _a2W
                CMP     #640
                BEQ     @id_take
                BRA     @id_next
@id_one         CMP     #720
                BNE     @id_next
                LDA     _a2W
                CMP     #1280
                BNE     @id_next
@id_take        LDA     _a2Id+1,X                       ; more columns than
                AND     #$00FF                          ;   the one taken?
                CMP     _a2Cols
                BCC     @id_next
                BEQ     @id_next
                STA     _a2Cols
                LDA     _a2Id+2,X
                AND     #$00FF
                STA     _a2Rows
                LDA     _a2Id,X
                AND     #$00FF
                STA     _a2Mode
@id_next        LDA     _a2Id+$10                       ; the entry size
                AND     #$00FF
                STA     _a2T
                TXA
                CLC
                ADC     _a2T
                TAX
                BRL     @id_ent
@id_done        LDA     _a2Cols
                BEQ     @id_no
                SEC
                RTS
@id_no          CLC
                RTS

;------------------------------------------------------------------------------
; _A2_FieldH - X = an entry's offset in _a2Id -> A = rows x cell height.
; Preserves X.  MX %00, DBR = this bank.
;------------------------------------------------------------------------------
_A2_FieldH      MX      %00
                LDA     _a2Id+4,X                       ; cell height
                AND     #$00FF
                TAY
                LDA     _a2Id+2,X                       ; rows
                AND     #$00FF
                STA     _a2T
                LDA     #0
@fh_L           CPY     #0
                BEQ     @fh_done
                CLC
                ADC     _a2T
                DEY
                BRA     @fh_L
@fh_done        RTS

;------------------------------------------------------------------------------
; _A2_LogLine - A = string: the string, then the end of the line.  DBR = this
; bank.
;------------------------------------------------------------------------------
_A2_LogLine     MX      %00
                LDX     #KSVC_LOGSTRNE
                JSL     SYS_KCALL
                LDX     #KSVC_LOGEOL
                JSL     SYS_KCALL
                RTS

;------------------------------------------------------------------------------
; _A2_Setup - with the window open: the palette, the chosen mode selected,
; and its page cleared.  The window stays open for the uptime, as the card's
; guide allows.  MX %00, DBR = this bank.
;
; THE PALETTE is xterm's 256 colors reduced to RGB444: the sixteen system
; colors, the 6x6x6 cube on xterm's levels 0, 95, 135, 175, 215, 255 (4-bit
; 0, 6, 8, 10, 13, 15), and the 24 grays 8 + 10n.  An entry is two writes,
; GB and then R, which commits it.
;------------------------------------------------------------------------------
_A2_Setup       MX      %00
                ; one screen's cells, and the bottom row's index
                LDA     _a2Rows
                DEC
                STA     _a2RowsM1
                LDY     _a2Rows
                LDA     #0
@su_cells       CLC
                ADC     _a2Cols
                DEY
                BNE     @su_cells
                STA     _a2Cells
                PHP
                SEI
                SEP     #$20
                MX      %10
                JSR     _A2_Unlock
                LDA     #<A2F_R_PALETTE
                STAL    A2F_IDXLO
                LDA     #>A2F_R_PALETTE
                STAL    A2F_IDXHI
                LDX     #0
@su_sys         LDA     _a2Sys16,X              ; GB
                STAL    A2F_DATA
                LDA     _a2Sys16+1,X            ; R
                STAL    A2F_DATA
                INX
                INX
                CPX     #32
                BCC     @su_sys
                STZ     _a2R
@su_r           STZ     _a2G
@su_g           STZ     _a2B
@su_b           LDX     _a2G
                LDA     _a2Lvl,X
                ASL
                ASL
                ASL
                ASL
                LDX     _a2B
                ORA     _a2Lvl,X                ; GB
                STAL    A2F_DATA
                LDX     _a2R
                LDA     _a2Lvl,X                ; R
                STAL    A2F_DATA
                INC     _a2B
                LDA     _a2B
                CMP     #6
                BCC     @su_b
                INC     _a2G
                LDA     _a2G
                CMP     #6
                BCC     @su_g
                INC     _a2R
                LDA     _a2R
                CMP     #6
                BCC     @su_r
                LDX     #0
@su_gray        LDA     _a2Gray,X
                ASL
                ASL
                ASL
                ASL
                ORA     _a2Gray,X               ; GB
                STAL    A2F_DATA
                LDA     _a2Gray,X               ; R
                STAL    A2F_DATA
                INX
                CPX     #24
                BCC     @su_gray
                LDA     _a2Mode                 ; enable, auto-increment, the
                ORA     #$88                    ;   format, page 0 shown and
                STA     _a2Ctl                  ;   drawn ($8B for 80x45)
                STAL    A2F_CTL
                PLP                             ; interrupts back, MX %00
                MX      %00
                JMP     _A2_ClearPage

;------------------------------------------------------------------------------
; _A2_ClearPage - every cell of the page a space, color 7 on 0, through the
; streaming port, then wait for the card's queue to drain.  Single writes, so
; interrupts stay on.  MX %00, DBR = this bank.
;------------------------------------------------------------------------------
_A2_ClearPage   MX      %00
                SEP     #$20
                MX      %10
                LDA     #0
                STAL    A2F_SPLO
                STAL    A2F_SPHI
                STAL    A2F_SPX
                LDY     _a2Cells
@cp_cell        LDA     #$20                    ; a space, a raw glyph
                STAL    A2F_STREAM
                LDA     #7
                STAL    A2F_STREAM
                LDA     #0
                STAL    A2F_STREAM
                LDA     #$05                    ; raw glyph, eighth column
                STAL    A2F_STREAM
                DEY
                BNE     @cp_cell
                LDY     #0                      ; a bound: a card that never
@cp_wait        LDAL    A2F_GUARD               ;   drains does not hang the
                AND     #A2F_BUSY               ;   boot
                BEQ     @cp_done
                DEY
                BNE     @cp_wait
@cp_done        REP     #$20
                MX      %00
                RTS

;------------------------------------------------------------------------------
; _A2_Register - the table's bank bytes and size, _kCardC0B0, then
; KSVC_CONPRIMARY.  C=1 registered.  MX %00, DBR = this bank.
;------------------------------------------------------------------------------
_A2_Register    MX      %00
                SEP     #$20
                MX      %10
                PHK
                PLA
                STA     _a2Table+2
                STA     _a2Table+5
                STA     _a2Table+8
                STA     _a2Table+11
                STA     _a2Table+14
                STA     _a2Table+17
                STA     _a2Table+20
                LDA     _a2Cols
                STA     _a2Table+21
                LDA     _a2Rows
                STA     _a2Table+22
                REP     #$20
                MX      %00
                LDA     _a2Ctl
                AND     #$00FF
                JSR     _A2_SetCardC0B0
                SEP     #$20
                MX      %10
                PHK
                PLA
                REP     #$20
                MX      %00
                AND     #$00FF
                TAY
                LDA     #_a2Table
                LDX     #KSVC_CONPRIMARY
                JSL     SYS_KCALL
                RTS

;------------------------------------------------------------------------------
; _A2_Release - registration refused: the IIgs's own video back on HDMI, the
; window locked, _kCardC0B0 0.  MX %00, DBR = this bank.
;------------------------------------------------------------------------------
_A2_Release     MX      %00
                PHP
                SEI
                SEP     #$20
                MX      %10
                LDA     #A2F_PASSTHRU
                STAL    A2F_CTL
                LDA     #0
                STAL    A2F_GUARD
                PLP
                MX      %00
                LDA     #0
                JMP     _A2_SetCardC0B0

;------------------------------------------------------------------------------
; _A2_SetCardC0B0 - A -> _kCardC0B0, in the kernel bank.  MX %00, DBR = this
; bank in and out.
;------------------------------------------------------------------------------
_A2_SetCardC0B0 MX      %00
                PHA
                SEP     #$20
                MX      %10
                LDAL    KFGX_ANCHOR
                PHA
                PLB                                     ; DBR = kernel bank
                REP     #$20
                MX      %00
                PLA
                STA    |_kCardC0B0
                PHK
                PLB
                RTS

;==============================================================================
; THE HOOKS.  Entered from the far bank's sites with DBR = the far bank, MX
; %00; each brackets PHB/PHK/PLB ... PLB and returns RTL.  The table and the
; register conventions: src/kernel/far/console/console_backend.s.
;==============================================================================

;------------------------------------------------------------------------------
; _A2_RenderRow - A = viewport row, X = ring row, Y = VT_TOP_ROW.  The row's
; cells to the card's screen row, which the card maps through its origin.
;------------------------------------------------------------------------------
_A2_RenderRow   MX      %00
                PHB
                PHK
                PLB
                STA     _conTmp2                        ; screen row
                TXA
                JSR     _A2_Mul80
                STA     _conScratch4
                STZ     _conScratch5                    ; column 0
                LDA     _a2Cols
                STA     _conScratch6
                JSR     _A2_Cells
                PLB
                RTL

;------------------------------------------------------------------------------
; _A2_RenderCell - A = viewport row, X = column, Y = ring row.
;------------------------------------------------------------------------------
_A2_RenderCell  MX      %00
                PHB
                PHK
                PLB
                STA     _conTmp2                        ; screen row
                STX     _conScratch5                    ; column
                TYA
                JSR     _A2_Mul80
                CLC
                ADC     _conScratch5
                STA     _conScratch4
                LDA     #1
                STA     _conScratch6
                JSR     _A2_Cells
                PLB
                RTL

;------------------------------------------------------------------------------
; _A2_Clear - Y = VT_TOP_ROW.  The whole page blank; the rows the console keeps
; are drawn again by their next render.
;------------------------------------------------------------------------------
_A2_Clear       MX      %00
                PHB
                PHK
                PLB
                JSR     _A2_ClearPage
                PLB
                RTL

;------------------------------------------------------------------------------
; _A2_ScrollUp - A = top, X = bottom, Y = VT_TOP_ROW after the ring advance.
; The full screen: the ring moved, so the card's origin moves a row with it,
; and the caller draws the row revealed.  A region: its rows are drawn again
; from the ring, as the card's cells cannot be moved.
; _A2_ScrollDown - the same, the origin moving back a row.
;------------------------------------------------------------------------------
_A2_ScrollUp    MX      %00
                PHB
                PHK
                PLB
                CMP     #0
                BNE     @su_region
                CPX     _a2RowsM1
                BNE     @su_region
                LDA     _a2Origin
                INC
                CMP     _a2Rows
                BCC     @su_org
                LDA     #0
@su_org         STA     _a2Origin
                JSR     _A2_SetOrigin
                PLB
                RTL
@su_region      JSR     _A2_Rows
                PLB
                RTL

_A2_ScrollDown  MX      %00
                PHB
                PHK
                PLB
                CMP     #0
                BNE     @sd_region
                CPX     _a2RowsM1
                BNE     @sd_region
                LDA     _a2Origin
                BNE     @sd_dec
                LDA     _a2Rows
@sd_dec         DEC
                STA     _a2Origin
                JSR     _A2_SetOrigin
                PLB
                RTL
@sd_region      JSR     _A2_Rows
                PLB
                RTL

;------------------------------------------------------------------------------
; _A2_Cursor - A = column, X = viewport row, Y = 1 show / 0 hide: the card's
; hardware cursor, a steady block, moved by CURSOR_COL, CURSOR_ROW and
; CURSOR_CTL in one interrupt-off run.  The card applies it at its next
; vertical blank.  B holds the column while A sets the index.
;------------------------------------------------------------------------------
_A2_Cursor      MX      %00
                PHP
                SEI
                SEP     #$20
                MX      %10
                XBA                                     ; the column into B
                LDA     #<A2F_R_CURSOR
                STAL    A2F_IDXLO
                LDA     #>A2F_R_CURSOR
                STAL    A2F_IDXHI
                XBA
                STAL    A2F_DATA                        ; CURSOR_COL
                TXA
                STAL    A2F_DATA                        ; CURSOR_ROW
                TYA
                BEQ     @cu_ctl                         ; 0: off
                LDA     #$01                            ; on, steady, block
@cu_ctl         STAL    A2F_DATA                        ; CURSOR_CTL
                PLP
                RTL

;------------------------------------------------------------------------------
; _A2_Font - A = the glyph block's offset, Y = its bank (95 glyphs of 8 bytes,
; $20-$7E); X = the line-drawing glyphs' offset in DBR's bank (31, for $60-$7E
; of that set).  Every glyph to the card's font port, register file
; $1000 + glyph*8: the ASCII glyphs at $20-$7E, the line-drawing set at
; $E0-$FE (where _A2_Cells puts it), $7F and $FF blank.  The port takes a row
; as the console font keeps it, the leftmost pixel in bit 7.
;------------------------------------------------------------------------------
_A2_Font        MX      %00
                STA     _conFontPtr                     ; [_conFontPtr]: ASCII
                STX     _conScratch4                    ; [_conScratch4]: DEC
                SEP     #$20
                MX      %10
                TYA
                STA     _conFontPtr+2
                PHB
                PLA
                STA     _conScratch4+2                  ; the far bank
                REP     #$20
                MX      %00
                LDX     #$20
                LDY     #0
@fn_asc         LDA     #0                              ; the glyph block
                JSR     _A2_Glyph
                INX
                CPX     #$7F
                BCC     @fn_asc
                LDA     #2                              ; $7F blank
                JSR     _A2_Glyph
                LDX     #$E0
                LDY     #0
@fn_dec         LDA     #1                              ; the line drawing
                JSR     _A2_Glyph
                INX
                CPX     #$FF
                BCC     @fn_dec
                LDA     #2                              ; $FF blank
                JSR     _A2_Glyph
                RTL

;------------------------------------------------------------------------------
; _A2_Glyph - X = glyph, Y = its offset in the source, A = 0 the glyph block,
; 1 the line-drawing glyphs, 2 blank.  Its index, then eight rows to the port,
; with interrupts off for the run.  Advances Y by 8 for a source glyph.
; MX %00 in and out; X preserved.
;------------------------------------------------------------------------------
_A2_Glyph       MX      %00
                PHP
                SEI
                PHA                                     ; the source
                TXA
                AND     #$001F
                ASL
                ASL
                ASL
                SEP     #$20
                MX      %10
                STAL    A2F_IDXLO                       ; (glyph*8) bits 7:0
                REP     #$20
                MX      %00
                TXA
                LSR
                LSR
                LSR
                LSR
                LSR
                CLC
                ADC     #>A2F_R_FONT
                SEP     #$20
                MX      %10
                STAL    A2F_IDXHI                       ; $10 + glyph/32
                REP     #$20
                MX      %00
                PLA                                     ; the source, as pushed
                SEP     #$20
                MX      %10
                PHX
                LDX     #8
                CMP     #1
                BEQ     @gl_dec
                BCS     @gl_blank
@gl_asc         LDA     [_conFontPtr],Y
                STAL    A2F_DATA
                INY
                DEX
                BNE     @gl_asc
                BRA     @gl_done
@gl_dec         LDA     [_conScratch4],Y
                STAL    A2F_DATA
                INY
                DEX
                BNE     @gl_dec
                BRA     @gl_done
@gl_blank       LDA     #0
@gl_bl          STAL    A2F_DATA
                DEX
                BNE     @gl_bl
@gl_done        PLX
                PLP
                RTS

;------------------------------------------------------------------------------
; _A2_Rows - A = top, X = bottom, Y = VT_TOP_ROW: viewport rows top..bottom
; drawn from ring rows (Y + row) mod A2_RING.  DBR = this bank.
;------------------------------------------------------------------------------
_A2_Rows        MX      %00
                PHY                                     ; 5,S the top ring row
                PHX                                     ; 3,S the bottom
                PHA                                     ; 1,S the row
@rw_row         LDA     1,S
                CLC
                ADC     5,S
                CMP     #A2_RING
                BCC     @rw_ring
                SBC     #A2_RING
@rw_ring        JSR     _A2_Mul80
                STA     _conScratch4
                LDA     1,S
                STA     _conTmp2
                STZ     _conScratch5
                LDA     _a2Cols
                STA     _conScratch6
                JSR     _A2_Cells
                LDA     1,S
                INC
                STA     1,S
                CMP     3,S
                BCC     @rw_row
                BEQ     @rw_row
                PLA
                PLA
                PLA
                RTS

;------------------------------------------------------------------------------
; _A2_SetOrigin - _a2Origin to the card's SCROLL_ORIGIN.  DBR = this bank.
;------------------------------------------------------------------------------
_A2_SetOrigin   MX      %00
                PHP
                SEI
                SEP     #$20
                MX      %10
                LDA     #<A2F_R_ORIGIN
                STAL    A2F_IDXLO
                LDA     #>A2F_R_ORIGIN
                STAL    A2F_IDXHI
                LDA     _a2Origin
                STAL    A2F_DATA
                PLP
                MX      %00
                RTS

;------------------------------------------------------------------------------
; _A2_Mul80 - A = A x 80, on the stack.
;------------------------------------------------------------------------------
_A2_Mul80       MX      %00
                PHA
                ASL
                ASL
                CLC
                ADC     1,S                             ; x5
                ASL
                ASL
                ASL
                ASL                                     ; x80
                STA     1,S
                PLA
                RTS

;------------------------------------------------------------------------------
; _A2_Cells - _conScratch6 cells from ring offset _conScratch4 to the card's
; screen row _conTmp2 from column _conScratch5, by single-cell writes: the
; column and row once, then four bytes a cell.  Interrupts off for the run.
; The ring is read with the live console bank in DBR; this bank again on exit.
;
; A cell: byte 0 the glyph -- the character, or $80 above it for the
; line-drawing set's $60-$7E, a control code blank; byte 1 the foreground, the
; bright half for bold; byte 2 the background; byte 3 the card's flags: raw
; glyph and eighth column always, bold, underline, inverse and blink from the
; attribute byte.
;------------------------------------------------------------------------------
_A2_Cells       MX      %00
                PHP
                SEI
                SEP     #$20
                MX      %10
                LDA     #<A2F_R_CELL
                STAL    A2F_IDXLO
                LDA     #>A2F_R_CELL
                STAL    A2F_IDXHI
                LDA     _conScratch5
                STAL    A2F_DATA                        ; CELL_COL
                LDA     _conTmp2
                STAL    A2F_DATA                        ; CELL_ROW
                LDAL    KFGX_ANCHOR
                PHA
                PLB                                     ; DBR = kernel bank
                LDA    |_kConsoleBank
                PHA
                PLB                                     ; DBR = console bank
                LDX     _conScratch4
@c_cell         LDA    |$2000,X                         ; CON_ATTRBUF
                STA     _conFontPtr+1
                LDA    |$0000,X                         ; CON_CHARBUF
                BIT     _conFontPtr+1                   ; G: the line-drawing set
                BPL     @c_plain
                CMP     #$60
                BCC     @c_plain
                CMP     #$7F
                BCS     @c_plain
                ORA     #$80
                BRA     @c_b0
@c_plain        CMP     #$20
                BCC     @c_blank
                CMP     #$7F
                BCC     @c_b0
@c_blank        LDA     #$20
@c_b0           STAL    A2F_DATA                        ; CELL_B0
                LDA    |$4000,X                         ; CON_FGBUF
                PHA
                LDA     _conFontPtr+1
                AND     #$10                            ; bold: the bright half
                BEQ     @c_fg
                PLA
                CMP     #8
                BCS     @c_fgB
                ORA     #8
@c_fgB          PHA
@c_fg           PLA
                STAL    A2F_DATA                        ; CELL_B1
                LDA    |$6000,X                         ; CON_BGBUF
                STAL    A2F_DATA                        ; CELL_B2
                LDA     #$05                            ; raw glyph, column 7
                STA     _conFontPtr
                LDA     _conFontPtr+1
                BIT     #$10
                BEQ     @c_nb
                LDA     #$08                            ; bold
                TSB     _conFontPtr
                LDA     _conFontPtr+1
@c_nb           BIT     #$20
                BEQ     @c_ni
                LDA     #$20                            ; inverse
                TSB     _conFontPtr
                LDA     _conFontPtr+1
@c_ni           BIT     #$40
                BEQ     @c_nu
                LDA     #$10                            ; underline
                TSB     _conFontPtr
                LDA     _conFontPtr+1
@c_nu           BIT     #$01
                BEQ     @c_nk
                LDA     #$40                            ; blink
                TSB     _conFontPtr
@c_nk           LDA     _conFontPtr
                STAL    A2F_DATA                        ; CELL_B3: stores it
                INX
                DEC     _conScratch6
                BEQ     @c_done
                JMP     @c_cell
@c_done         PHK
                PLB                                     ; DBR = this bank
                PLP
                RTS

;------------------------------------------------------------------------------
; Strings and statics.  Every routine reaches them under mod_init's
; PHB/PHK/PLB.
;------------------------------------------------------------------------------
_a2Sig          ASC     'A2FG'                          ; MODBANK-OK: _A2_Probe and _A2_Identify under mod_init's bracket
_a2MsgUp        ASC     'a2fcon: ',00
_a2MsgX         ASC     'x',00
_a2MsgSlot      ASC     ' in slot 3',00
_a2MsgNoMode    ASC     'a2fcon: the card in slot 3 has no usable text mode or font port',00
_a2MsgTaken     ASC     'a2fcon: the console is already on another display',00

; The registration table (console_backend.s, Con_SetPrimary): seven routines,
; their bank bytes the assembled $05 until _A2_Register relocates them, then
; the columns and rows.
_a2Table        DA      _A2_RenderRow                   ; MODBANK-OK: written by _A2_Register under mod_init's bracket
                DFB     ^_A2_RenderRow
                DA      _A2_RenderCell
                DFB     ^_A2_RenderCell
                DA      _A2_Clear
                DFB     ^_A2_Clear
                DA      _A2_ScrollUp
                DFB     ^_A2_ScrollUp
                DA      _A2_ScrollDown
                DFB     ^_A2_ScrollDown
                DA      _A2_Cursor
                DFB     ^_A2_Cursor
                DA      _A2_Font
                DFB     ^_A2_Font
                DFB     0                               ; +21 columns
                DFB     0                               ; +22 rows

; xterm's sixteen system colors as RGB444 ($0RGB): GB is the low byte, R the
; high.
_a2Sys16        DA      $0000,$0C00,$00C0,$0CC0,$000E,$0C0C,$00CC,$0DDD ; MODBANK-OK: _A2_Setup under mod_init's bracket
                DA      $0777,$0F00,$00F0,$0FF0,$055F,$0F0F,$00FF,$0FFF
_a2Lvl          DFB     0,6,8,10,13,15                  ; MODBANK-OK: the cube's levels; _A2_Setup
_a2Gray         DFB     0,1,2,2,3,3,4,5,5,6,6,7         ; MODBANK-OK: the grays 232-255; _A2_Setup
                DFB     8,8,9,9,10,10,11,12,12,13,13,14

_a2Id           DS      A2_IDBYTES                      ; MODBANK-OK: the identity block; _A2_Identify under mod_init's bracket
_a2Mode         DS      2                               ; MODBANK-OK: the chosen mode number; under mod_init's bracket
_a2Cols         DS      2                               ; MODBANK-OK: its columns; under mod_init's bracket
_a2Rows         DS      2                               ; MODBANK-OK: its rows; under mod_init's bracket
_a2N            DS      2                               ; MODBANK-OK: table entries left; _A2_Identify
_a2W            DS      2                               ; MODBANK-OK: a field's width; _A2_Identify
_a2T            DS      2                               ; MODBANK-OK: scratch; _A2_Identify and _A2_FieldH
_a2RowsM1       DS      2                               ; MODBANK-OK: the bottom row; the hooks, under their brackets
_a2Cells        DS      2                               ; MODBANK-OK: one screen's cells; _A2_ClearPage under a bracket
_a2Ctl          DS      2                               ; MODBANK-OK: the mode's $C0B0 value; mod_init's bracket
_a2Origin       DS      2                               ; MODBANK-OK: the card's SCROLL_ORIGIN; the scroll hooks
_a2R            DS      2                               ; MODBANK-OK: palette loop; _A2_Setup
_a2G            DS      2                               ; MODBANK-OK: palette loop; _A2_Setup
_a2B            DS      2                               ; MODBANK-OK: palette loop; _A2_Setup

a2fcon_end      EQU     *

;==============================================================================
; END a2fcon.s
;==============================================================================
