;==============================================================================
; console_altscreen.s - Alt-screen save/restore for full-screen apps.
;
; Public:
;   Con_EnterAltScreen   Save state + the rows on screen, Con_Clear,
;                        cursor to (0,0), follow off. Caller drives the
;                        screen freely.
;
;   Con_ExitAltScreen    Blank the ring, restore those rows + the saved
;                        state, Con_RenderAll.  Rows that are wider than when
;                        the entry saved them come back blank.
;
; State model: one level.  A Con_EnterAltScreen in the alternate screen
; clears it and homes the cursor, and keeps the save the first one made, as
; xterm keeps the main screen; one exit returns to it.
;
; Backup memory layout (all owned by include/memmap.s):
;   CON_ALT_SAVE              saved state words (16 B, bank $02); +0 is the
;                             row stride the snapshot was taken at, and zero
;                             while the console is not in the alternate screen;
;                             +14 the count, less one, of the bytes each buffer
;                             saved
;   CON_ALT_CBUF/ABUF/FGBUF/BGBUF  saved CharBuf/AttrBuf/FgBuf/BgBuf: the rows
;                             on screen, from VT_TOP_ROW and across the ring's
;                             end when they run past it, _Con_ScreenBytesM1 + 1
;                             bytes each, in CON_ALT_SLOT-sized slots (console
;                             bank)
;
; THE ROWS ON SCREEN ARE SAVED, WHEREVER THEY ARE IN THE RING.  The session
; then works from ring row 0; a clear (CSI 2 J fills the whole ring) or its
; scrolling may overwrite any row.  The exit blanks the ring, so nothing the
; session wrote is left in it, and copies the saved rows back where they were,
; with VT_TOP_ROW as it was.  The scrollback, the ring's other rows, is not
; saved: after the alternate screen it is blank.
;==============================================================================

;------------------------------------------------------------------------------
; Con_EnterAltScreen - save state + the rows on screen, clear, cursor (0,0),
; follow off.  In the alternate screen already, only clear and home.
;------------------------------------------------------------------------------
Con_EnterAltScreen
                REP     #$30
                LDA    |CON_ALT_SAVE+0          ; nonzero: in the alternate
                BNE     @ea_posture             ;   screen, the save is kept
                ; Save state words
                LDA     _Con_RowBytes
                STA    |CON_ALT_SAVE+0
                LDA    |CON_VT_STATE+VT_TOP_ROW
                STA    |CON_ALT_SAVE+2
                LDA    |CON_VT_STATE+VT_CUR_ROW
                STA    |CON_ALT_SAVE+4
                LDA    |CON_VT_STATE+VT_CUR_COL
                STA    |CON_ALT_SAVE+6
                SEP     #$20
                LDA    |CON_VT_STATE+VT_FOLLOW
                STA    |CON_ALT_SAVE+8
                LDA    |CON_VT_STATE+VT_FG
                STA    |CON_ALT_SAVE+9
                LDA    |CON_VT_STATE+VT_BG
                STA    |CON_ALT_SAVE+10
                LDA    |CON_VT_STATE+VT_G0_CHARSET
                STA    |CON_ALT_SAVE+11
                LDA    |CON_VT_STATE+VT_G1_CHARSET
                STA    |CON_ALT_SAVE+12
                LDA    |CON_VT_STATE+VT_GL
                STA    |CON_ALT_SAVE+13
                REP     #$20
                ; The bytes saved, less one: the exit restores this many, so a
                ; display that grew in between never copies back slot bytes
                ; this entry did not save.
                LDA     _Con_ScreenBytesM1
                STA    |CON_ALT_SAVE+14

                REP     #$30
                LDA    |CON_VT_STATE+VT_TOP_ROW ; the rows on screen ->
                LDX    |CON_ALT_SAVE+14         ;   the slots
                JSR     _Con_AltSpan
                STZ     _conAltDir
                JSR     _Con_AltCopy

@ea_posture     ; Default alt posture
                LDA     #0
                STA    |CON_VT_STATE+VT_CUR_ROW
                STA    |CON_VT_STATE+VT_CUR_COL
                STA    |CON_VT_STATE+VT_TOP_ROW
                SEP     #$20
                LDA     #0
                STA    |CON_VT_STATE+VT_FOLLOW
                STA    |CON_VT_STATE+VT_G0_CHARSET
                STA    |CON_VT_STATE+VT_G1_CHARSET
                STA    |CON_VT_STATE+VT_GL
                REP     #$20
                JMP     Con_Clear

;------------------------------------------------------------------------------
; Con_ExitAltScreen - blank the ring, restore the saved rows + state, repaint.
;------------------------------------------------------------------------------
Con_ExitAltScreen
                REP     #$30
                LDA    |CON_ALT_SAVE+0          ; zero: not in the alternate
                BNE     @xa_in                  ;   screen, so nothing was saved
                RTS                             ;   and nothing is restored
@xa_in          ; Restore state
                LDA    |CON_ALT_SAVE+2
                STA    |CON_VT_STATE+VT_TOP_ROW
                LDA    |CON_ALT_SAVE+4
                STA    |CON_VT_STATE+VT_CUR_ROW
                LDA    |CON_ALT_SAVE+6
                STA    |CON_VT_STATE+VT_CUR_COL
                SEP     #$20
                LDA    |CON_ALT_SAVE+8
                STA    |CON_VT_STATE+VT_FOLLOW
                LDA    |CON_ALT_SAVE+9
                STA    |CON_VT_STATE+VT_FG
                LDA    |CON_ALT_SAVE+10
                STA    |CON_VT_STATE+VT_BG
                LDA    |CON_ALT_SAVE+11
                STA    |CON_VT_STATE+VT_G0_CHARSET
                LDA    |CON_ALT_SAVE+12
                STA    |CON_VT_STATE+VT_G1_CHARSET
                LDA    |CON_ALT_SAVE+13
                STA    |CON_VT_STATE+VT_GL
                REP     #$20
                ; (Bank-$04 PreExp variants for all 16 fg/bg combos are
                ;  pre-built at boot; no rebuild needed across alt-screen
                ;  switches — the renderer just selects a different variant.)
                JSR     _Con_FillCharBuf        ; every row the session may have
                JSR     _Con_FillAttrBuf        ;   written, blank in our colors
                LDA    |CON_ALT_SAVE+0
                CMP     _Con_RowBytes
                BNE     @xa_wider
                LDA    |CON_ALT_SAVE+2          ; the slots -> the rows the
                LDX    |CON_ALT_SAVE+14         ;   screen was on
                JSR     _Con_AltSpan
                LDA     #1
                STA     _conAltDir
                JSR     _Con_AltCopy
                BRA     @xa_render
                ; A primary display with more columns arrived during the alt
                ; session, and the snapshot is in rows of the old width.  The
                ; screen it saved cannot come back; it stays blank.
@xa_wider       STZ    |CON_VT_STATE+VT_TOP_ROW
@xa_render      STZ    |CON_ALT_SAVE+0          ; out of the alternate screen
                JMP     Con_RenderAll

;------------------------------------------------------------------------------
; _Con_AltSpan - A = the screen's top ring row, X = its bytes less one.  Sets
; the span in each array: _conAltOff its first byte, _conAltLen1 the bytes
; from there to the ring's end or all of them, _conAltLen2 the rest, from the
; ring's start (0 when it does not wrap).  The ring is 8,000 bytes at either
; stride (100 rows of 80, 50 of 160).  MX %00, DBR = this bank.
;------------------------------------------------------------------------------
_Con_AltSpan    INX
                STX     _conAltLen1
                STZ     _conAltLen2
                JSR     _Con_RingOffset         ; preserves X
                STA     _conAltOff
                LDA     #8000
                SEC
                SBC     _conAltOff              ; bytes before the ring's end
                CMP     _conAltLen1
                BCS     @as_done
                STA     _conAltLen1
                TXA
                SEC
                SBC     _conAltLen1
                STA     _conAltLen2
@as_done        RTS

;------------------------------------------------------------------------------
; _Con_AltCopy - the span between the ring and the alternate-screen slots, in
; all four arrays: _conAltDir 0 saves (ring -> slot), else restores.  MX %00,
; DBR = this bank.  Clobbers A, X, Y.
;------------------------------------------------------------------------------
_Con_AltCopy    LDX     #6
@ac_arr         PHX
                LDA     _Con_AltBases,X
                STA     _conAltBase
                LDA     _Con_AltSlots,X
                STA     _conAltSlot
                TAY                             ; from the screen's first row
                LDA     _conAltBase             ;   to the ring's end
                CLC
                ADC     _conAltOff
                TAX
                LDA     _conAltLen1
                JSR     @ac_move
                LDA     _conAltLen2             ; the rest, from the ring's
                BEQ     @ac_next                ;   first row
                LDX     _conAltBase
                LDA     _conAltSlot
                CLC
                ADC     _conAltLen1
                TAY
                LDA     _conAltLen2
                JSR     @ac_move
@ac_next        PLX
                DEX
                DEX
                BPL     @ac_arr
                RTS
                ; X = the ring side, Y = the slot side, A = bytes: one MVN,
                ; the other way round when restoring.  MVN leaves DBR = the
                ; console bank; _DBRK puts this bank back.
@ac_move        DEC
                PHA
                LDA     _conAltDir
                BEQ     @ac_go
                PHX
                TYX
                PLY
@ac_go          PLA
_kcm001         MVN     $03,$03
                _DBRK
                RTS

_Con_AltBases   DA      $0000,$2000,$4000,$6000 ; CHARBUF, ATTRBUF, FGBUF, BGBUF
_Con_AltSlots   DA      CON_ALT_CBUF-$030000,CON_ALT_ABUF-$030000
                DA      CON_ALT_FGBUF-$030000,CON_ALT_BGBUF-$030000
_conAltOff      DS      2                       ; the span; _Con_AltSpan
_conAltLen1     DS      2
_conAltLen2     DS      2
_conAltDir      DS      2                       ; 0 save, else restore
_conAltBase     DS      2                       ; _Con_AltCopy's array
_conAltSlot     DS      2                       ;   and slot

;==============================================================================
; END console_altscreen.s
;==============================================================================
