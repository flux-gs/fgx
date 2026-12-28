;==============================================================================
; a2fcon.s - FGXM module: the console on an A2FPGA card, in any slot.
;
; The card answers at $C0B0-$C0BF, slot 3's I/O space, whatever slot it is in:
; it decodes the address lines itself.  Nothing tells software which slot that
; is, so the messages name the address.
;
; The card answers a constant signature, A2FG at $C0B0-$C0B3, while its
; register window is locked, so finding it writes nothing.  With the window
; open, its register file gives the identity block and a table of text modes;
; this module takes the 8-pixel-wide mode with the most columns whose field
; fills the 1280x720 picture at a whole-number scale, and only modes 80 or 160
; columns wide, the widths the console core draws: 160x45 in 8x16 cells where
; the card has it, 80x45 in 8x8 cells doubled where it does not.
;
; The card's driver guide is the authority for every sequence here:
; a2fpga/boards/a2n20v2-GS/docs/GS_EXTENSIONS.md, "Operating-system driver
; guide".
;
; SECOND SIGHT IN SLOT 3 HAS THE SAME ADDRESSES.  sscon's probe writes to
; $C0B0, which would turn this card's picture off once its window is open, so
; sscon leaves them alone once this module has the console (_kCardC0B0), and this one when sscon
; has one (_kVcCard).  /etc/rc loads this module first.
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

A2_CHUNK        EQU     16                  ; cells a run writes with interrupts
                                            ;   off, at most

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
; console at $C0B0, it says nothing: the module ships loaded on every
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
                BNE     @mi_out                         ; Second Sight is at $C0B0
                JSR     _A2_Probe
                BCC     @mi_out                         ; no card
                JSR     _A2_Identify
                BCS     @mi_mode
                LDA     #_a2MsgNoMode
                JSR     _A2_LogLine
                BRA     @mi_out
@mi_mode        JSR     _A2_Tables              ; _A2_Cells's lookups
                JSR     _A2_Setup               ; palette, mode, a clear page
                JSR     _A2_SetOrigin           ; 0: only Apple Reset clears the
                                                ;   card's, and a restart is none
                JSR     _A2_MapInit             ; the row map, identity
                JSR     _A2_Register
                BCS     @mi_up
                JSR     _A2_Release
                LDA     #_a2MsgTaken
                JSR     _A2_LogLine
                BRA     @mi_out
@mi_up          ; "a2fcon: 160x45 at $C0B0"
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
@pb_byte        LDAL    A2F_CTL,X                       ; prime the locked response
                LDAL    A2F_CTL,X                       ; compare only the repeat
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
; single-cell writes (bits 0-3), and the register-file font port (bit 11);
; a mode in 8x16 cells needs the 16-row font port too (bit 12).  The cell
; fill (bit 13) and the row map (bit 14) are used when they are there
; (_a2Fill, _a2RowMap).
;
; The identity block (register file $0000): A2FG, the format version at
; $04, the mode table's offset at $05, the feature bitmap at $0D-$0E, the
; entry count at $0F and the entry size at $10.  An entry: mode number,
; columns, rows, cell width, cell height, flags.  The offsets and sizes are
; the card's, not constants, so later formats can append fields.
;
; The console's ring follows the width: its arrays are 8,000 bytes, so 100
; rows of 80 or 50 of 160 (_a2Ring).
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
@id_rd          LDAL    A2F_DATA                        ; prime this identity byte
                TXA                                     ; read increments the index
                STAL    A2F_IDXLO                       ; rewind within page zero
                LDAL    A2F_DATA                        ; keep the repeat, now X+1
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
                LDA     _a2Id+$0E                       ; the cell fill, bit 13
                AND     #A2F_FEAT_FILL
                STA     _a2Fill
                LDA     _a2Id+$0E                       ; the row map, bit 14
                AND     #A2F_FEAT_ROWMAP
                STA     _a2RowMap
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
@id_nx          BRL     @id_next                        ; (in branch range)
@id_inRead      LDA     _a2Id+3,X                       ; cell width 8
                AND     #$00FF
                CMP     #8
                BNE     @id_nx
                LDA     _a2Id+5,X                       ; attributes, cursor,
                AND     #$0007                          ;   hardware scroll
                CMP     #$0007
                BNE     @id_nx
                LDA     _a2Id+4,X                       ; 8x8 cells, or 8x16
                AND     #$00FF                          ;   with the 16-row
                CMP     #8                              ;   font port
                BEQ     @id_cols
                CMP     #16
                BNE     @id_nx
                LDA     _a2Id+$0E
                AND     #A2F_FEAT_FONT16
                BEQ     @id_nx
@id_cols        LDA     _a2Id+1,X                       ; 80 or 160 columns:
                AND     #$00FF                          ;   the console core's
                CMP     #80                             ;   widths
                BEQ     @id_width
                CMP     #160
                BNE     @id_next
@id_width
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
                LDA     _a2Id+4,X
                AND     #$00FF
                STA     _a2CellH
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
                LDX     #100                            ; the ring's rows
                CMP     #160
                BCC     @id_ring
                LDX     #50
@id_ring        STX     _a2Ring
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
                JSR     _A2_Show
                JMP     _A2_ClearPage

;------------------------------------------------------------------------------
; _A2_Show - the console's palette and mode, once the card has done what it was
; told: the console begins, or takes the display back from a program that drew
; on the card.  MX %00, DBR = this bank.
;------------------------------------------------------------------------------
_A2_Show        MX      %00
                PHP
                SEI
                SEP     #$20
                MX      %10
                JSR     _A2_Unlock
                PLP
                MX      %00
                LDX     #0
@sh_wait        LDAL    A2F_GUARD
                AND     #A2F_BUSY+$20
                BEQ     @sh_still
                DEX
                BNE     @sh_wait
@sh_still       PHP
                SEI
                SEP     #$20
                MX      %10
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
                LDA     _a2Mode                 ; a mode from 8 up is extended:
                CMP     #8                      ;   armed at $010A, then format
                BCC     @su_ctl                 ;   111
                LDA     #<A2F_R_ARM
                STAL    A2F_IDXLO
                LDA     #>A2F_R_ARM
                STAL    A2F_IDXHI
                LDA     _a2Mode
                STAL    A2F_DATA
                LDA     #$07
@su_ctl         ORA     #$88                    ; enable, auto-increment, the
                STA     _a2Ctl                  ;   format, page 0 shown and
                STAL    A2F_CTL                 ;   drawn ($8B 80x45, $8F 160x45)
                PLP                             ; interrupts back, MX %00
                MX      %00
                RTS

;------------------------------------------------------------------------------
; _A2_ClearPage - every cell of the page a space, color 7 on 0: one cell and
; the card's fill where it has one, the streaming port where it does not;
; then wait for the card's queue to drain.  MX %00, DBR = this bank.
;------------------------------------------------------------------------------
_A2_ClearPage   MX      %00
                LDA     _a2Fill
                BEQ     @cp_stream
                PHP                                     ; the card's fill: a
                SEI                                     ;   blank at (0,0), then
                SEP     #$20                            ;   the rest of the page
                MX      %10
                LDA     #<A2F_R_CELL
                STAL    A2F_IDXLO
                LDA     #>A2F_R_CELL
                STAL    A2F_IDXHI
                LDA     #0
                STAL    A2F_DATA                        ; CELL_COL
                STAL    A2F_DATA                        ; CELL_ROW
                LDA     #$20
                STAL    A2F_DATA
                LDA     #7
                STAL    A2F_DATA
                LDA     #0
                STAL    A2F_DATA
                LDA     #$05
                STAL    A2F_DATA                        ; stored and latched
                PLP
                MX      %00
                LDA     _a2Cells
                DEC
                JSR     _A2_Fill
                JMP     _A2_Wait
@cp_stream      SEP     #$20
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
                STA     _a2Table+26
                LDA     _a2Cols
                STA     _a2Table+21
                LDA     _a2Rows
                STA     _a2Table+22
                LDA     _a2CellH
                STA     _a2Table+23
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
                JSR     _A2_MulCols
                STA     _conScratch4
                JSR     _A2_Row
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
                JSR     _A2_MulCols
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
@su_region      LDY     _a2RowMap
                BEQ     @su_rows
                LDY     #0                              ; up
                JSR     _A2_MapRot
                PLB
                RTL
@su_rows        JSR     _A2_Rows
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
@sd_region      LDY     _a2RowMap
                BEQ     @sd_rows
                LDY     #1                              ; down
                JSR     _A2_MapRot
                PLB
                RTL
@sd_rows        JSR     _A2_Rows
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
; _A2_Take - the display is the console's again (Con_CardVideo).  What it showed
; is drawn by the caller.
;------------------------------------------------------------------------------
_A2_Take        MX      %00
                PHB
                PHK
                PLB
                JSR     _A2_Show
                PLB
                RTL

;------------------------------------------------------------------------------
; _A2_Font - A = the glyph block's offset, Y = its bank in the low byte.  Y
; bit 15 clear: 95 glyphs of 8 bytes, $20-$7E, and X = the line-drawing
; glyphs' offset in DBR's bank (31, for $60-$7E of that set); bit 14 set when
; that is the console's default, which 8x16 cells show as the card's own,
; the embedded Spleen (_a2Spleen).  Y bit 15 set: 126 glyphs of 16 bytes,
; the line-drawing set's after the ASCII.  Every glyph to the card's font port
; for the mode's cells:
; the ASCII glyphs at $20-$7E, the line-drawing set at $E0-$FE (where
; _A2_Cells puts it), $7F and $FF blank.  The port takes a row as the console
; font keeps it, the leftmost pixel in bit 7.  8x8 cells: register file
; $1000 + glyph*8.  8x16 cells: $2000 + glyph*16, an 8-row font's rows each
; twice.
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
                PHB
                PHK
                PLB                                     ; DBR = this bank
                REP     #$20
                MX      %00
                LDA     #8                              ; an 8-row font
                STA     _a2SrcRows
                TYA
                BMI     @fn_16                          ; a 16-row font
                AND     #$4000                          ; the console's default,
                BEQ     @fn_go                          ;   which 8x16 cells show
                LDA     _a2CellH                        ;   as the card's own:
                CMP     #16                             ;   Spleen
                BCC     @fn_go
                LDA     #_a2Spleen
                STA     _conFontPtr
                SEP     #$20
                MX      %10
                PHK
                PLA
                STA     _conFontPtr+2
                REP     #$20
                MX      %00
@fn_16          LDA     #16                             ; its line drawing after
                STA     _a2SrcRows                      ;   its 95 ASCII glyphs
                LDA     _conFontPtr
                CLC
                ADC     #95*16
                STA     _conScratch4
                SEP     #$20
                MX      %10
                LDA     _conFontPtr+2
                STA     _conScratch4+2
                REP     #$20
                MX      %00
@fn_go          STZ     _a2Twice                        ; 8 rows in 16-row
                LDA     _a2CellH                        ;   cells: each twice
                CMP     _a2SrcRows
                BEQ     @fn_once
                BCC     @fn_once
                INC     _a2Twice
@fn_once        LDX     #$20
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
                PLB
                RTL

;------------------------------------------------------------------------------
; _A2_Glyph - X = glyph, Y = its offset in the source, A = 0 the glyph block,
; 1 the line-drawing glyphs, 2 blank.  Its index, then the font's rows
; (_a2SrcRows) to the port, each twice when _a2Twice, with interrupts off for
; the run.  Advances Y by _a2SrcRows for a source glyph.  MX %00 in and out;
; X preserved.
;------------------------------------------------------------------------------
_A2_Glyph       MX      %00
                PHP
                SEI
                PHA                                     ; the source
                LDA     _a2CellH
                CMP     #16
                TXA
                BCS     @gl_tall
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
                ADC     #>A2F_R_FONT                    ; $10 + glyph/32
                BRA     @gl_hi
@gl_tall        AND     #$000F
                ASL
                ASL
                ASL
                ASL
                SEP     #$20
                MX      %10
                STAL    A2F_IDXLO                       ; (glyph*16) bits 7:0
                REP     #$20
                MX      %00
                TXA
                LSR
                LSR
                LSR
                LSR
                CLC
                ADC     #>A2F_R_FONT16                  ; $20 + glyph/16
@gl_hi          SEP     #$20
                MX      %10
                STAL    A2F_IDXHI
                REP     #$20
                MX      %00
                PLA                                     ; the source, as pushed
                SEP     #$20
                MX      %10
                PHX
                LDX     _a2SrcRows
                CMP     #1
                BEQ     @gl_dec
                BCS     @gl_blank
@gl_asc         LDA     [_conFontPtr],Y
                JSR     @gl_row
                INY
                DEX
                BNE     @gl_asc
                BRA     @gl_done
@gl_dec         LDA     [_conScratch4],Y
                JSR     @gl_row
                INY
                DEX
                BNE     @gl_dec
                BRA     @gl_done
@gl_blank       LDA     #0
@gl_bl          JSR     @gl_row
                DEX
                BNE     @gl_bl
@gl_done        PLX
                PLP
                RTS
@gl_row         STAL    A2F_DATA                        ; a row; twice when
                PHA                                     ;   _a2Twice.  M=1;
                LDA     _a2Twice                        ;   C carries it past
                CMP     #1                              ;   the PLA
                PLA
                BCC     @gl_one
                STAL    A2F_DATA
@gl_one         RTS

;------------------------------------------------------------------------------
; _A2_Rows - A = top, X = bottom, Y = VT_TOP_ROW: viewport rows top..bottom
; drawn from ring rows (Y + row) mod _a2Ring.  DBR = this bank.
;------------------------------------------------------------------------------
_A2_Rows        MX      %00
                PHY                                     ; 5,S the top ring row
                PHX                                     ; 3,S the bottom
                PHA                                     ; 1,S the row
@rw_row         LDA     1,S
                CLC
                ADC     5,S
                CMP     _a2Ring
                BCC     @rw_ring
                SBC     _a2Ring
@rw_ring        JSR     _A2_MulCols
                STA     _conScratch4
                LDA     1,S
                STA     _conTmp2
                JSR     _A2_Row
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
; _A2_MapInit - with the card's row map, _a2Map and the card's map to
; identity: ring row n shows memory row n.  MX %00, DBR = this bank.
;------------------------------------------------------------------------------
_A2_MapInit     MX      %00
                LDA     _a2RowMap
                BEQ     @mi_none
                PHP
                SEI
                SEP     #$20
                MX      %10
                LDA     #<A2F_R_ROWMAP
                STAL    A2F_IDXLO
                LDA     #>A2F_R_ROWMAP
                STAL    A2F_IDXHI
                LDX     #0
@mi_L           TXA
                STA     _a2Map,X
                STAL    A2F_DATA                        ; auto-increments
                INX
                CPX     #64
                BCC     @mi_L
                PLP
                MX      %00
@mi_none        RTS

;------------------------------------------------------------------------------
; _A2_MapRot - A = top, X = bottom (screen rows), Y = 0 up, 1 down: a scroll
; region moves by turning its rows' row-map entries one place, the row that
; leaves at one end becoming the row revealed at the other, which the caller
; draws.  _a2Map is turned first, then each entry is written to the card.
; The card's fill finishes first, as it maps rows as it goes.  MX %00,
; DBR = this bank; clobbers A, X, Y.
;------------------------------------------------------------------------------
_A2_MapRot      MX      %00
                PHX                                     ; 5,S bottom
                PHA                                     ; 3,S top
                PHY                                     ; 1,S direction
                JSR     _A2_Wait
                LDA     1,S
                BNE     @mr_down
                LDA     3,S                             ; up: the top row's
                JSR     _A2_Ring                        ;   memory row goes to
                TAX                                     ;   the bottom
                LDA     _a2Map,X
                PHA                                     ; 1,S it; frame +2
                LDA     5,S                             ; i = top
@mr_uL          CMP     7,S
                BCS     @mr_uEnd
                PHA                                     ; i
                INC
                JSR     _A2_Ring
                TAX                                     ; X = R(i+1)
                LDA     1,S
                JSR     _A2_Ring
                TAY                                     ; Y = R(i)
                SEP     #$20
                MX      %10
                LDA     _a2Map,X
                STA     _a2Map,Y
                REP     #$20
                MX      %00
                PLA
                INC
                BRA     @mr_uL
@mr_uEnd        JSR     _A2_Ring                        ; R(bottom)
                BRA     @mr_put
@mr_down        LDA     5,S                             ; down: the bottom
                JSR     _A2_Ring                        ;   row's memory row
                TAX                                     ;   goes to the top
                LDA     _a2Map,X
                PHA                                     ; 1,S it; frame +2
                LDA     7,S                             ; i = bottom
@mr_dL          CMP     5,S
                BEQ     @mr_dEnd
                BCC     @mr_dEnd
                PHA                                     ; i
                DEC
                JSR     _A2_Ring
                TAX                                     ; X = R(i-1)
                LDA     1,S
                JSR     _A2_Ring
                TAY                                     ; Y = R(i)
                SEP     #$20
                MX      %10
                LDA     _a2Map,X
                STA     _a2Map,Y
                REP     #$20
                MX      %00
                PLA
                DEC
                BRA     @mr_dL
@mr_dEnd        JSR     _A2_Ring                        ; R(top)
@mr_put         TAY
                PLA                                     ; the saved entry
                SEP     #$20
                MX      %10
                STA     _a2Map,Y
                REP     #$20
                MX      %00
                PLY                                     ; drop the direction
                PLA                                     ; top
                PLX                                     ; bottom
                ; Each entry of top..bottom to the card, its index each time:
                ; the region may cross the ring's end.
                PHX                                     ; 3,S bottom
@mr_wL          PHA                                     ; 1,S i
                JSR     _A2_Ring
                TAX
                PHP
                SEI
                SEP     #$20
                MX      %10
                TXA
                STAL    A2F_IDXLO
                LDA     #>A2F_R_ROWMAP
                STAL    A2F_IDXHI
                LDA     _a2Map,X
                STAL    A2F_DATA
                PLP
                MX      %00
                PLA                                     ; i
                CMP     1,S
                BCS     @mr_wDone                       ; the bottom is written
                INC
                BRA     @mr_wL
@mr_wDone       PLX
                RTS

;------------------------------------------------------------------------------
; _A2_Ring - A = screen row -> A = the card's ring row under _a2Origin.
; MX %00, DBR = this bank.
;------------------------------------------------------------------------------
_A2_Ring        MX      %00
                CLC
                ADC     _a2Origin
                CMP     _a2Rows
                BCC     @rg_ok
                SBC     _a2Rows
@rg_ok          RTS

;------------------------------------------------------------------------------
; _A2_Row - the ring row at offset _conScratch4 to the card's screen row
; _conTmp2.  With the card's fill, the cells up to the row's trailing run of
; identical cells are written and the fill repeats the last of them to the
; row's end; without it, every cell is written.  DBR = this bank.
;------------------------------------------------------------------------------
_A2_Row         MX      %00
                STZ     _conScratch5                    ; column 0
                LDA     _a2Cols
                LDX     _a2Fill
                BEQ     @ro_all
                JSR     _A2_RunLen                      ; A = the cells to write
                PHA
                STA     _conScratch6
                JSR     _A2_Cells
                LDA     _a2Cols
                SEC
                SBC     1,S
                PLX
                BEQ     @ro_done                        ; no run left over
                JMP     _A2_Fill
@ro_all         STA     _conScratch6
                JMP     _A2_Cells
@ro_done        RTS

;------------------------------------------------------------------------------
; _A2_RunLen - A = how many of the ring row's cells at _conScratch4 must be
; written so the last one written begins its trailing run of cells equal in
; all four bytes: the index of the run's first cell, plus one.  The ring is
; read with the console bank in DBR; DBR is restored.  MX %00; clobbers X, Y.
;------------------------------------------------------------------------------
_A2_RunLen      MX      %00
                LDA     _conScratch4
                CLC
                ADC     _a2Cols
                DEC
                TAX                                     ; X = the last cell
                TAY                                     ; Y walks back from it
                PHB
                SEP     #$20
                MX      %10
                LDAL    KFGX_ANCHOR
                PHA
                PLB                                     ; DBR = kernel bank
                LDA    |_kConsoleBank
                PHA
                PLB                                     ; DBR = console bank
                ; Each array's last byte twice, a word on the stack, so the
                ; walk compares two cells at a time: 7,S CHARBUF, 5,S
                ; ATTRBUF, 3,S FGBUF, 1,S BGBUF.
                LDA    |$0000,X
                XBA
                LDA    |$0000,X
                REP     #$20
                MX      %00
                PHA
                SEP     #$20
                MX      %10
                LDA    |$2000,X
                XBA
                LDA    |$2000,X
                REP     #$20
                MX      %00
                PHA
                SEP     #$20
                MX      %10
                LDA    |$4000,X
                XBA
                LDA    |$4000,X
                REP     #$20
                MX      %00
                PHA
                SEP     #$20
                MX      %10
                LDA    |$6000,X
                XBA
                LDA    |$6000,X
                REP     #$20
                MX      %00
                PHA
@rw_L           TYA
                SEC
                SBC     _conScratch4
                CMP     #2
                BCC     @rw_bytes                       ; under two cells left
                DEY
                DEY                                     ; the pair before Y
                LDA    |$0000,Y
                CMP     7,S
                BNE     @rw_back
                LDA    |$2000,Y
                CMP     5,S
                BNE     @rw_back
                LDA    |$4000,Y
                CMP     3,S
                BNE     @rw_back
                LDA    |$6000,Y
                CMP     1,S
                BEQ     @rw_L
@rw_back        INY                                     ; not both in the run:
                INY                                     ;   find which, a cell
@rw_bytes       SEP     #$20                            ;   at a time
                MX      %10
@rl_L           CPY     _conScratch4
                BEQ     @rl_done                        ; the whole row is a run
                DEY
                LDA    |$0000,Y                         ; CON_CHARBUF
                CMP    |$0000,X
                BNE     @rl_diff
                LDA    |$2000,Y                         ; CON_ATTRBUF
                CMP    |$2000,X
                BNE     @rl_diff
                LDA    |$4000,Y                         ; CON_FGBUF
                CMP    |$4000,X
                BNE     @rl_diff
                LDA    |$6000,Y                         ; CON_BGBUF
                CMP    |$6000,X
                BEQ     @rl_L
@rl_diff        INY                                     ; the run's first cell
@rl_done        REP     #$20
                MX      %00
                PLX                                     ; drop the four words
                PLX
                PLX
                PLX
                TYA
                SEC
                SBC     _conScratch4
                INC
                PLB
                RTS

;------------------------------------------------------------------------------
; _A2_Fill - A = cells: the card's fill repeats the last stored cell that many
; cells on from CELL_COL.  MX %00, any DBR; clobbers A.
;------------------------------------------------------------------------------
_A2_Fill        MX      %00
                PHP
                SEI
                PHA
                SEP     #$20
                MX      %10
                LDA     #<A2F_R_FILL
                STAL    A2F_IDXLO
                LDA     #>A2F_R_FILL
                STAL    A2F_IDXHI
                PLA
                STAL    A2F_DATA                        ; the count's low byte
                PLA
                STAL    A2F_DATA                        ; the high byte: starts
                PLP
                MX      %00
                RTS

;------------------------------------------------------------------------------
; _A2_Wait - with the card's fill, wait until status bit 0 shows no write
; queued and no fill running, so a cell write or an origin change after a
; fill never overtakes it.  Bounded, so a card that stops answering does not
; hang the console.  MX %00, DBR = this bank; clobbers A, X.
;------------------------------------------------------------------------------
_A2_Wait        MX      %00
                LDA     _a2Fill
                BEQ     @wt_done
                LDX     #0
                SEP     #$20
                MX      %10
@wt_L           LDAL    A2F_GUARD
                AND     #A2F_PENDING
                BEQ     @wt_out
                DEX
                BNE     @wt_L
@wt_out         REP     #$20
                MX      %00
@wt_done        RTS

;------------------------------------------------------------------------------
; _A2_SetOrigin - _a2Origin to the card's SCROLL_ORIGIN.  DBR = this bank.
;------------------------------------------------------------------------------
_A2_SetOrigin   MX      %00
                JSR     _A2_Wait                        ; a fill maps rows by it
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
; _A2_MulCols - A = ring row -> its offset in the console's arrays: the
; storage row the console's row map (CON_ROWMAP, $1F40 in the console bank)
; keeps it in, times the columns (80 or 160).  DBR = this bank.
;------------------------------------------------------------------------------
_A2_MulCols     MX      %00
                PHB
                PHA                                     ; the ring row
                SEP     #$20
                MX      %10
                LDAL    KFGX_ANCHOR
                PHA
                PLB                                     ; DBR = kernel bank
                LDA    |_kConsoleBank
                PHA
                PLB                                     ; DBR = console bank
                REP     #$20
                MX      %00
                PLX
                LDA    |$1F40,X                         ; CON_ROWMAP
                AND     #$00FF
                PLB                                     ; DBR = this bank
                PHA
                ASL
                ASL
                CLC
                ADC     1,S                             ; x5
                ASL
                ASL
                ASL
                ASL                                     ; x80
                LDX     _a2Cols
                CPX     #160
                BCC     @mc_done
                ASL                                     ; x160
@mc_done        STA     1,S
                PLA
                RTS

;------------------------------------------------------------------------------
; _A2_Cells - _conScratch6 cells from ring offset _conScratch4 to the card's
; screen row _conTmp2 from column _conScratch5, by single-cell writes: the
; column and row, then four bytes a cell.  Interrupts are off for at most
; A2_CHUNK cells: at each column that is a multiple of it they are let in
; between two cells, and the index, column and row are sent again, so nothing
; run there can leave the card's index elsewhere.  The ring is read with the
; live console bank in DBR, Y its offset; this bank again on exit.
;
; A cell: byte 0 the glyph -- the character, or $80 above it for the
; line-drawing set's $60-$7E, a control code blank; byte 1 the foreground, the
; bright half for bold; byte 2 the background; byte 3 the card's flags: raw
; glyph and eighth column always, bold, underline, inverse and blink from the
; attribute byte.  Each comes from a table _A2_Tables builds, indexed in X by
; the byte it translates, so B is kept zero for TAX.  The tables are read with
; long loads whose bank bytes mod_init sets to this bank.
;
; _conScratch4 counts the cells left in the chunk; _conScratch5 is the
; chunk's first column.
;------------------------------------------------------------------------------
_A2_Cells       MX      %00
                JSR     _A2_Wait                        ; never ahead of a fill
                PHP
                SEI
                LDY     _conScratch4                    ; Y = the ring offset
                LDA     _conScratch5                    ; the first chunk ends
                AND     #A2_CHUNK-1                     ;   at the next column
                EOR     #$FFFF                          ;   that is a multiple
                SEC                                     ;   of A2_CHUNK
                ADC     #A2_CHUNK
                STA     _conScratch4
                LDA     #0                              ; B = 0
                SEP     #$20
                MX      %10
                JSR     @c_at
                LDAL    KFGX_ANCHOR
                PHA
                PLB                                     ; DBR = kernel bank
                LDA    |_kConsoleBank
                PHA
                PLB                                     ; DBR = console bank
@c_cell         LDA    |$2000,Y                         ; CON_ATTRBUF
                TAX                                     ; MX-B-OK: B is zeroed at entry and at each chunk
_a2LFlg         LDAL    _a2Flg,X                        ; byte 3, by the attribute
                STA     _conFontPtr
                CPX     #$0080                          ; C: the line-drawing set
                LDA    |$0000,Y                         ; CON_CHARBUF
                TAX                                     ; MX-B-OK: B is zeroed at entry and at each chunk
                BCS     @c_dec
_a2LGlA         LDAL    _a2GlA,X
@c_b0           STAL    A2F_DATA                        ; CELL_B0
                LDA     _conFontPtr
                BIT     #$08                            ; bold
                BNE     @c_bold
                LDA    |$4000,Y                         ; CON_FGBUF
@c_b1           STAL    A2F_DATA                        ; CELL_B1
                LDA    |$6000,Y                         ; CON_BGBUF
                STAL    A2F_DATA                        ; CELL_B2
                LDA     _conFontPtr
                STAL    A2F_DATA                        ; CELL_B3: stores it
                INY
                DEC     _conScratch6
                BEQ     @c_done
                DEC     _conScratch4
                BNE     @c_cell
                LDA     _conScratch5                    ; the next chunk's
                ORA     #A2_CHUNK-1                     ;   column
                INC
                STA     _conScratch5
                LDA     #A2_CHUNK
                STA     _conScratch4
                PLP                                     ; the caller's I: let
                PHP                                     ;   interrupts in
                SEI
                SEP     #$20
                LDA     #0
                XBA                                     ; B = 0 again
                JSR     @c_at
                BRA     @c_cell
@c_dec
_a2LGlD         LDAL    _a2GlD,X
                BRA     @c_b0
@c_bold         LDA    |$4000,Y                         ; CON_FGBUF
                TAX                                     ; MX-B-OK: B is zeroed at entry and at each chunk
_a2LBrt         LDAL    _a2Brt,X
                BRA     @c_b1
@c_done         PHK
                PLB                                     ; DBR = this bank
                PLP
                RTS
@c_at           LDA     #<A2F_R_CELL                    ; M=1, any DBR
                STAL    A2F_IDXLO
                LDA     #>A2F_R_CELL
                STAL    A2F_IDXHI
                LDA     _conScratch5
                STAL    A2F_DATA                        ; CELL_COL
                LDA     _conTmp2
                STAL    A2F_DATA                        ; CELL_ROW
                RTS

;------------------------------------------------------------------------------
; _A2_Tables - _A2_Cells's lookups, by the byte each translates, and the
; long loads' bank bytes.  DBR = this bank.  MX %00 in and out.
;   _a2GlA  a character: itself for $20-$7E, a blank for the rest
;   _a2GlD  the same in the line-drawing set: $60-$7E with bit 7 set
;   _a2Brt  a foreground: 0-7 its bright half, 8-15
;   _a2Flg  an attribute: raw glyph and column 7 ($05), bold $10 -> $08,
;           inverse $20 -> $20, underline $40 -> $10, blink $01 -> $40
;------------------------------------------------------------------------------
_A2_Tables      MX      %00
                SEP     #$20
                MX      %10
                PHK
                PLA
                STA     _a2LFlg+3
                STA     _a2LGlA+3
                STA     _a2LGlD+3
                STA     _a2LBrt+3
                LDX     #0
@tb_L           TXA
                CMP     #$20
                BCC     @tb_ab
                CMP     #$7F
                BCC     @tb_aok
@tb_ab          LDA     #$20
@tb_aok         STA     _a2GlA,X
                CPX     #$60
                BCC     @tb_dok
                CPX     #$7F
                BCS     @tb_dok
                ORA     #$80
@tb_dok         STA     _a2GlD,X
                TXA
                CPX     #8
                BCS     @tb_bok
                ORA     #8
@tb_bok         STA     _a2Brt,X
                LDA     #$05
                STA     _a2T
                TXA
                AND     #$10
                BEQ     @tb_nb
                LDA     #$08
                TSB     _a2T
@tb_nb          TXA
                AND     #$20
                BEQ     @tb_ni
                LDA     #$20
                TSB     _a2T
@tb_ni          TXA
                AND     #$40
                BEQ     @tb_nu
                LDA     #$10
                TSB     _a2T
@tb_nu          TXA
                AND     #$01
                BEQ     @tb_nk
                LDA     #$40
                TSB     _a2T
@tb_nk          LDA     _a2T
                STA     _a2Flg,X
                INX
                CPX     #256
                BCC     @tb_L
                REP     #$20
                MX      %00
                RTS

;------------------------------------------------------------------------------
; Strings and statics.  Every routine reaches them under mod_init's
; PHB/PHK/PLB.
;------------------------------------------------------------------------------
_a2Sig          ASC     'A2FG'                          ; MODBANK-OK: _A2_Probe and _A2_Identify under mod_init's bracket
_a2MsgUp        ASC     'a2fcon: ',00
_a2MsgX         ASC     'x',00
_a2MsgSlot      ASC     ' at $C0B0',00
_a2MsgNoMode    ASC     'a2fcon: the card at $C0B0 has no usable text mode or font port',00
_a2MsgTaken     ASC     'a2fcon: the console is already on another display',00

; The registration table (console_backend.s, Con_SetPrimary): seven routines,
; their bank bytes the assembled $05 until _A2_Register relocates them, then
; the columns, the rows and the cell height, and an eighth routine.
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
                DFB     0                               ; +23 cell height
                DA      _A2_Take                        ; +24
                DFB     ^_A2_Take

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
_a2T            DS      2                               ; MODBANK-OK: scratch; _A2_Identify, _A2_FieldH, _A2_Tables
_a2RowsM1       DS      2                               ; MODBANK-OK: the bottom row; the hooks, under their brackets
_a2Cells        DS      2                               ; MODBANK-OK: one screen's cells; _A2_ClearPage under a bracket
_a2Ctl          DS      2                               ; MODBANK-OK: the mode's $C0B0 value; mod_init's bracket
_a2GlA          DS      256                             ; MODBANK-OK: _A2_Tables under mod_init's bracket; _A2_Cells reads it by long load
_a2GlD          DS      256                             ; MODBANK-OK: as _a2GlA
_a2Brt          DS      256                             ; MODBANK-OK: as _a2GlA
_a2Flg          DS      256                             ; MODBANK-OK: as _a2GlA
_a2RowMap       DS      2                               ; MODBANK-OK: nonzero: the card has the row map (feature bit 14); _A2_Identify, read under the hooks' PHK/PLB
_a2Map          DS      64                              ; MODBANK-OK: the card's row map as last written; _A2_MapInit and _A2_MapRot under PHK/PLB
_a2Fill         DS      2                               ; MODBANK-OK: nonzero: the card fills (feature bit 13); _A2_Identify under mod_init's bracket, read under the hooks' PHK/PLB
_a2Origin       DS      2                               ; MODBANK-OK: the card's SCROLL_ORIGIN; the scroll hooks
_a2CellH        DS      2                               ; MODBANK-OK: the mode's cell height, 8 or 16; _A2_Identify, the Font hook
_a2Ring         DS      2                               ; MODBANK-OK: the console's ring rows, 100 or 50; _A2_Rows under its hook's bracket
_a2SrcRows      DS      2                               ; MODBANK-OK: the font's rows a glyph, 8 or 16; the Font hook
_a2Twice        DS      2                               ; MODBANK-OK: nonzero: each row twice (8 rows, 16-row cells); the Font hook

; Spleen 8x16, the card's default font in 8x16 cells: 126 glyphs of 16 rows,
; $20-$7E and then the line-drawing set's $60-$7E.  GENERATED from
; vendor/spleen and vendor/terminus by tools/gen_fnt.py; distributed under
; the SIL Open Font License 1.1 with both copyright notices
; (/lib/fonts/spleen.license, docs/PROVENANCE.md).
                PUT     spleen16.s
_a2R            DS      2                               ; MODBANK-OK: palette loop; _A2_Setup
_a2G            DS      2                               ; MODBANK-OK: palette loop; _A2_Setup
_a2B            DS      2                               ; MODBANK-OK: palette loop; _A2_Setup

a2fcon_end      EQU     *

;==============================================================================
; END a2fcon.s
;==============================================================================
