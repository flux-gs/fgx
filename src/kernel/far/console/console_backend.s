;==============================================================================
; console_backend.s - a second place for the pixels to come from.
;
; The VT102 layer works on the cell ring and touches pixels at five sites:
; Con_RenderRow, _Con_RenderCell, Con_Clear, Con_ScrollRegionUp and
; Con_ScrollRegionDown.  Each site tests _conBackendOn and, when a module has
; registered its renderer, calls it through a JSL whose operand Con_SetBackend
; wrote; otherwise the SHR renderer runs as it always has.  A same-bank long
; call is not allowed (tools/check_selfbank_jsl.py), which is why the SHR
; routines are reached by JMP and the module's by a patched JSL rather than
; both through one vector.
;
; The module's routines are entered with DBR = this bank and MX %00, get what
; they need in registers so they never read the VT state, and RTL.  The table
; a module registers is five 3-byte routine addresses:
;
;   +0   RenderRow    A = viewport row, X = ring row, Y = VT_TOP_ROW
;   +3   RenderCell   A = viewport row, X = column,   Y = ring row
;   +6   Clear        Y = VT_TOP_ROW
;   +9   ScrollUp     A = top, X = bottom, Y = VT_TOP_ROW, already advanced
;   +12  ScrollDown   A = top, X = bottom, Y = VT_TOP_ROW
;
; The cells a module renders hold ANSI colour indexes (console_vtcolor.s), so
; its colours are its own: the SHR palette is the SHR's.
;
; A module reaches Con_SetBackend through SYS_KCALL service KSVC_CONBACKEND
; (include/modules.s), which the core forwards through far slot
; KFAR_CON_SETBACKEND.  That makes it the display of VC_CARD alone.
;
; A module can instead be the PRIMARY display (Con_SetPrimary, through
; KSVC_CONPRIMARY and far slot KFAR_CON_SETPRIMARY): every console draws
; through it in place of the SHR, the one on screen at a time, and two more
; entries give it the cursor and the font.  Its table and the rules are at
; Con_SetPrimary.
;==============================================================================

                MX      %00

;------------------------------------------------------------------------------
; Con_SetBackend - A = table offset, Y = table bank.  DBR = this bank.
;
; Writes the five JSL operands and marks VC_CARD as the console the module
; displays.  Clobbers A, X, Y, _libcTmp2.
;------------------------------------------------------------------------------
Con_SetBackend  MX      %00
                LDX     #15                     ; five entries
                JSR     _Con_PatchSites
                ; The card displays VC_CARD.  Con_LoadVCState turns the render
                ; sites toward the module whenever that console's state is
                ; live, which a write bracket makes it; the SHR keeps showing
                ; its own console, untouched.  The core's registration arm
                ; repaints VC_CARD's ring onto the card if the console already
                ; holds a session.
                SEP     #$20
                MX      %10
                LDA     #$80
                STA    |_conVcDisplay+VC_CARD
                REP     #$20
                MX      %00
                RTS

;------------------------------------------------------------------------------
; Con_SetPrimary - A = table offset, Y = table bank -> C=1 registered, C=0
; refused.  DBR = this bank.
;
; THE PRIMARY DISPLAY shows every console, the one on screen at a time, in
; place of the SHR.  Its table is the five routines above, then
;
;   +15  Cursor  A = column, X = viewport row, Y = 1 show / 0 hide
;   +18  Font    A = glyph block offset, Y = its bank in the low byte.
;                Y bit 15 clear: 95 glyphs of 8 bytes from $20, and X =
;                Font_DEC_Graphics's offset in DBR's bank (31 glyphs, $60-$7E
;                in the line-drawing set); Y bit 14 set when that is the
;                console's default, which a display may show as its own.
;                Y bit 15 set: a 16-row font, 126 glyphs of 16 bytes -- $20-$7E,
;                then the line-drawing set's 31 -- and X unused.
;   +21  columns (byte)   +22  rows (byte)   +23  cell height (byte): 16
;                for a display that takes 16-row fonts
;   +24  Take    the display is the console's again: its mode and its colors,
;                whatever a program had made of them
;
; Refused while any module already displays a console, and for a size the
; console core cannot draw: 80 or 160 columns, 25 to 45 rows.  On success every
; console draws through the module (_conPrimary; _conBackendOn for the
; console loaded now, as Con_LoadVCState sets it for the others), the cells
; keep 256 colors (_conColors256), the visible row count is the display's, and
; the module is handed the console font.  The caller re-lays out each console
; (Con_ApplyGeometry) and repaints.  Clobbers A, X, Y, _libcTmp2.
;------------------------------------------------------------------------------
Con_SetPrimary  MX      %00
                STA     _libcTmp2
                SEP     #$20
                TYA
                STA     _libcTmp2+2
                REP     #$20
                LDA    |_conPrimary             ; one display at a time
                ORA    |_conVcDisplay
                ORA    |_conVcDisplay+2
                BNE     @sp_no
                LDY     #21
                LDA     [_libcTmp2],Y           ; columns: 80, or 160 (the
                AND     #$00FF                  ;   arrays hold 50 rows of 160)
                TAX
                CPX     #80
                BEQ     @sp_cols
                CPX     #160
                BNE     @sp_no
@sp_cols        INY
                LDA     [_libcTmp2],Y           ; rows
                AND     #$00FF
                CMP     #25
                BCC     @sp_no
                CMP     #46                     ; the alt-screen slots hold
                BCS     @sp_no                  ;   one screen of 160 x 45
                PHA                             ; rows
                INY
                LDA     [_libcTmp2],Y           ; cell height
                AND     #$00FF
                STA    |_conPrimCellH
                INY
                LDA     [_libcTmp2],Y
                STA    |_Con_HkTake+1           ; lo, hi
                INY
                LDA     [_libcTmp2],Y
                STA    |_Con_HkTake+2           ; hi, bank
                PHX                             ; columns
                LDA     _libcTmp2+2
                AND     #$00FF
                TAY
                LDA     _libcTmp2
                LDX     #21                     ; seven entries
                JSR     _Con_PatchSites
                LDA     _Con_VisRows
                STA    |_conOldRows
                LDA     _Con_RowBytes
                STA    |_conOldCols
                PLA
                JSR     _Con_SetCols
                PLA
                JSR     _Con_SetVisRows
                LDA     #$8080
                STA    |_conPrimary
                STA    |_conColors256
                STA    |_conBackendOn           ; the console loaded now, too
                JSR     _Con_CallFont
                SEC
                RTS
@sp_no          CLC
                RTS

;------------------------------------------------------------------------------
; _Con_PatchSites - A = table offset, Y = table bank, X = entries x 3: writes
; that many JSL operands, entry i at table+3i to the site _Con_HkSites[i]
; names, lo/hi as a word and the bank as a byte.  Clobbers A, X, Y,
; _libcTmp2.
;------------------------------------------------------------------------------
_Con_PatchSites MX      %00
                STX    |_conHkEnd
                STA     _libcTmp2
                SEP     #$20
                TYA
                STA     _libcTmp2+2
                REP     #$20
                LDY     #0
@sb_site        PHY
                TYA
                ; site index = Y/3: Y runs 0,3,6,... and the site table is
                ; indexed by word, so the site word is at (Y/3)*2.
                LDX     #0
@sb_div         CMP     #3
                BCC     @sb_haveIdx
                SBC     #3                      ; C is set
                INX
                INX
                BRA     @sb_div
@sb_haveIdx     LDA     _Con_HkSites,X
                TAX                             ; X = operand address in this bank
                PLY
                LDA     [_libcTmp2],Y           ; routine lo, hi
                STA     |$0000,X
                INY
                INY
                LDA     [_libcTmp2],Y           ; routine bank in the low byte
                SEP     #$20
                STA     |$0002,X
                REP     #$20
                INY
                CPY    |_conHkEnd
                BCC     @sb_site
                RTS

;------------------------------------------------------------------------------
; Con_ApplyGeometry - the loaded console takes the primary display's size.
; Wider rows lay its ring out again (_Con_Restride).  Otherwise the rows newly
; on screen, _conOldRows .. _Con_VisRows-1, are cleared in its ring (they held
; the oldest scrollback).  Either way its scroll region is the whole screen
; again and the cursor stays where it is.  MX %00, DBR = this bank.
;------------------------------------------------------------------------------
Con_ApplyGeometry MX    %00
                LDA     _Con_RowBytes           ; a wider row: the ring is laid
                CMP    |_conOldCols             ;   out again, every cell but
                BEQ     @ag_same                ;   the old screen's blank
                JSR     _Con_Restride
                BRA     @ag_region
@ag_same        LDA    |_conOldRows
@ag_row         CMP     _Con_VisRows
                BCS     @ag_region
                PHA
                JSR     _Con_LogicalRowFromVp   ; A = ring row
                JSR     _Con_ClearRingRow
                LDA     1,S
                JSR     _Vt_FillAttrRow_At
                PLA
                INC
                BRA     @ag_row
@ag_region      SEP     #$20
                MX      %10
                LDA     #0
                STA    |CON_VT_STATE+VT_SR_TOP
                LDA     _Con_VisRowsM1
                STA    |CON_VT_STATE+VT_SR_BOT
                REP     #$20
                MX      %00
                RTS

;------------------------------------------------------------------------------
; _Con_Restride - the loaded console takes the stride _Con_SetCols has just set.
; The screen it had, _conOldRows rows of 80 from VT_TOP_ROW, becomes rows 0.. of
; the new ring, in columns 0-79; every other cell is blank in the current
; attributes, as an erase leaves it, and the scrollback is gone.  VT_TOP_ROW = 0,
; VT_BUF_ROWS = _Con_BufRows.  MX %00, DBR = this bank.  Clobbers A, X, Y,
; _conScratch0-7.
;------------------------------------------------------------------------------
_Con_Restride   MX      %00
                LDA    |CON_VT_STATE+VT_TOP_ROW
                STA     _conScratch4            ; the old screen's top ring row
                LDA    |_conOldRows
                STA     _conScratch5            ; its rows
                LDA     _Con_RowBytes
                SEC
                SBC     #80
                STA     _conScratch6            ; a new row past column 79
                LDA     #$20
                LDX     #$0000
                JSR     @rs_array               ; CharBuf: spaces
                LDA    |CON_VT_STATE+VT_ATTR
                LDX     #$2000
                JSR     @rs_array
                LDA    |CON_VT_STATE+VT_FG
                LDX     #$4000
                JSR     @rs_array
                LDA    |CON_VT_STATE+VT_BG
                LDX     #$6000
                JSR     @rs_array
                STZ    |CON_VT_STATE+VT_TOP_ROW
                LDA     _Con_BufRows
                STA    |CON_VT_STATE+VT_BUF_ROWS
                JMP     _Con_MapIdentity        ; rows 0.. hold the screen
                ; One array, at X, through CON_RELAY: its screen rows out, every
                ; cell blanked with the byte in A, the rows back in at the new
                ; stride.  Runs with DBR = the console bank, so everything it
                ; reads outside that bank is in _conScratch.
@rs_array       AND     #$00FF
                STA     _conScratch3
                XBA
                ORA     _conScratch3
                STA     _conScratch3            ; the blank, twice
                STX     _conScratch7            ; the array
                TXA
                CLC
                ADC     #8000
                STA     _conScratch2            ; its end
                PHB
                SEP     #$20
_cfp1135        LDAL    _kConsoleBank           ; core-bank static (low byte)
                PHA
                PLB
                REP     #$20
                LDY     #{CON_RELAY-$030000}
                LDA     _conScratch5
                STA     _conScratch0
@rs_out         LDA     _conScratch5            ; the old screen's row r, in
                SEC                             ;   the ring of 100 rows of
                SBC     _conScratch0            ;   80 it was laid out in,
                CLC                             ;   where the row map keeps it
                ADC     _conScratch4
                CMP     #100
                BCC     @rs_ring
                SBC     #100
@rs_ring        PHY
                JSR     _Con_StoreRow
                JSR     _Con_Mul80
                PLY
                CLC
                ADC     _conScratch7
                TAX
                LDA     #40
                STA     _conScratch1
@rs_outw        LDA    |$0000,X
                STA    |$0000,Y
                INX
                INX
                INY
                INY
                DEC     _conScratch1
                BNE     @rs_outw
                DEC     _conScratch0
                BNE     @rs_out
                LDA     _conScratch3
                LDX     _conScratch7
@rs_fill        STA    |$0000,X
                INX
                INX
                CPX     _conScratch2
                BCC     @rs_fill
                LDX     #{CON_RELAY-$030000}
                LDY     _conScratch7
                LDA     _conScratch5
                STA     _conScratch0
@rs_in          LDA     #40
                STA     _conScratch1
@rs_inw         LDA    |$0000,X
                STA    |$0000,Y
                INX
                INX
                INY
                INY
                DEC     _conScratch1
                BNE     @rs_inw
                TYA
                CLC
                ADC     _conScratch6
                TAY
                DEC     _conScratch0
                BNE     @rs_in
                PLB
                RTS

;------------------------------------------------------------------------------
; _Con_PlaceCursor - the primary display's cursor follows the loaded console:
; at its cursor while DECTCEM shows it, hidden otherwise.  Nothing without a
; primary display, or while the console is suspended (render state 3).
; MX %00, DBR = this bank.  Clobbers A, X, Y.
;------------------------------------------------------------------------------
_Con_PlaceCursor MX     %00
                BIT    |_conPrimary
                BPL     @pc_done
                LDA    |CON_VT_STATE+VT_RENDER_STATE
                AND     #$00FF
                CMP     #3
                BEQ     @pc_done
                LDA    |CON_VT_STATE+VT_CURSOR_VISIBLE
                AND     #$0001
                TAY
                LDX    |CON_VT_STATE+VT_CUR_ROW
                LDA    |CON_VT_STATE+VT_CUR_COL
_Con_HkCursor   JSL     $000000                 ; operand written by Con_SetPrimary
@pc_done        RTS

;------------------------------------------------------------------------------
; _Con_CallFont - hand the primary display the font it shows: a 16-row font
; loaded for it, or the console's 8-row glyph block and the line-drawing
; glyphs, flagged as Con_SetPrimary's table says.  MX %00, DBR = this bank.
; Clobbers A, X, Y.
;------------------------------------------------------------------------------
_Con_CallFont   MX      %00
                LDX     #Font_DEC_Graphics
                BIT    |_conFont16On            ; a 16-row font: its own block,
                BPL     @cf_8                   ;   line drawing included
                LDA     CON_FONT16_PTR+2
                AND     #$00FF
                ORA     #$8000
                TAY
                LDA     CON_FONT16_PTR
                BRA     @cf_call
@cf_8           LDA     CON_FONT_LONG_PTR+2
                AND     #$00FF
                TAY
                LDA     CON_FONT_LONG_PTR       ; not the heap block that `font
                CMP     CON_FONT_DATA_PTR       ;   <name>' loads into: the
                BNE     @cf_dflt                ;   default
                LDA     CON_FONT_LONG_PTR+2
                EOR     CON_FONT_DATA_PTR+2
                AND     #$00FF
                BEQ     @cf_named
@cf_dflt        TYA
                ORA     #$4000
                TAY
@cf_named       LDA     CON_FONT_LONG_PTR
@cf_call
_Con_HkFont     JSL     $000000                 ; operand written by Con_SetPrimary
                RTS

;------------------------------------------------------------------------------
; Con_CardVideo - A = 0: HDMI shows the IIgs's own video, for a task that
; draws on the SHR; otherwise the card's console again, its colors with it.
; Only while a card is the primary display: _kCardC0B0 holds its console mode's
; $C0B0 value, which its module sets.  With A = 0 it is one register write, so
; it may run at any time, and returns Z=1 when no card is.  MX %00; clobbers A,
; X, Y.
;------------------------------------------------------------------------------
Con_CardVideo   MX      %00
                TAY
_cfp1134        LDAL    _kCardC0B0              ; core-bank static
                AND     #$00FF
                BEQ     @cv_done                ; no card console
                CPY     #0
                BNE     @cv_take
                LDA     #A2F_PASSTHRU
                SEP     #$20
                STAL    A2F_CTL
                REP     #$20
@cv_done        RTS
@cv_take
_Con_HkTake     JSL     $000000                 ; operand written by Con_SetPrimary
                RTS

;------------------------------------------------------------------------------
; The operand addresses, in the table's order: the five drawing sites, then
; the primary display's cursor and font.
;------------------------------------------------------------------------------
_Con_HkSites    DA      _Con_HkRenderRow+1
                DA      _Con_HkRenderCell+1
                DA      _Con_HkClear+1
                DA      _Con_HkScrollUp+1
                DA      _Con_HkScrollDown+1
                DA      _Con_HkCursor+1
                DA      _Con_HkFont+1

;==============================================================================
; END console_backend.s
;==============================================================================
