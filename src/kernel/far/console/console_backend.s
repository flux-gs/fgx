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
;   +18  Font    A = glyph block offset, Y = its bank (95 glyphs of 8 bytes,
;                from $20); X = Font_DEC_Graphics's offset in DBR's bank
;                (31 glyphs, $60-$7E in the line-drawing set)
;   +21  columns (byte)   +22  rows (byte)
;
; Refused while any module already displays a console, and for a size the
; console core cannot draw: 80 columns, 25 to 45 rows.  On success every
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
                LDA     [_libcTmp2],Y           ; columns
                AND     #$00FF
                CMP     #80
                BNE     @sp_no
                INY
                LDA     [_libcTmp2],Y           ; rows
                AND     #$00FF
                CMP     #25
                BCC     @sp_no
                CMP     #46                     ; the alt-screen slots hold
                BCS     @sp_no                  ;   one screen of 160 x 45
                PHA
                LDA     _libcTmp2+2
                AND     #$00FF
                TAY
                LDA     _libcTmp2
                LDX     #21                     ; seven entries
                JSR     _Con_PatchSites
                LDA     _Con_VisRows
                STA    |_conOldRows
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
; The rows newly on screen, _conOldRows .. _Con_VisRows-1, are cleared in its
; ring (they held the oldest scrollback), and its scroll region is the whole
; screen again.  The cursor stays where it is.  MX %00, DBR = this bank.
;------------------------------------------------------------------------------
Con_ApplyGeometry MX    %00
                LDA    |_conOldRows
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
; _Con_CallFont - hand the primary display the console font: the active
; glyph block and the line-drawing glyphs.  MX %00, DBR = this bank.
; Clobbers A, X, Y.
;------------------------------------------------------------------------------
_Con_CallFont   MX      %00
                LDA     CON_FONT_LONG_PTR+2
                AND     #$00FF
                TAY
                LDX     #Font_DEC_Graphics
                LDA     CON_FONT_LONG_PTR
_Con_HkFont     JSL     $000000                 ; operand written by Con_SetPrimary
                RTS

;------------------------------------------------------------------------------
; Con_CardVideo - A = 0: HDMI shows the IIgs's own video, for a task that
; draws on the SHR; otherwise the card's console again.  Only while a card is
; the primary display: _kCardC0B0 holds its console mode's $C0B0 value, which
; its module sets.  One register write, so it may run at any time.  MX %00;
; clobbers A, Y.
;------------------------------------------------------------------------------
Con_CardVideo   MX      %00
                TAY
_cfp1134        LDAL    _kCardC0B0              ; core-bank static
                AND     #$00FF
                BEQ     @cv_done                ; no card console
                CPY     #0
                BNE     @cv_set
                LDA     #A2F_PASSTHRU
@cv_set         SEP     #$20
                STAL    A2F_CTL
                REP     #$20
@cv_done        RTS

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
