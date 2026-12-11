;==============================================================================
; console_altscreen.s - Alt-screen save/restore for full-screen apps.
;
; Public:
;   Con_EnterAltScreen   Save state + the first screenful of ring rows, Con_Clear,
;                        cursor to (0,0), follow off. Caller drives the
;                        screen freely.
;
;   Con_ExitAltScreen    Restore those ring rows + saved state,
;                        rebuild font tables (alt session may have changed
;                        fg/bg), Con_RenderAll.  Rows that are wider than when
;                        the entry saved them come back blank.
;
; State model: one level of save/restore (not stackable). A second
; Con_EnterAltScreen before Exit will overwrite the prior save.
;
; Backup memory layout (all owned by include/memmap.s):
;   CON_ALT_SAVE              saved state words (16 B, bank $02); +0 is the
;                             row stride the snapshot was taken at, and zero
;                             while the console is not in the alternate screen;
;                             +14 the count, less one, of the bytes each buffer
;                             saved
;   CON_ALT_CBUF/ABUF/FGBUF/BGBUF  saved CharBuf/AttrBuf/FgBuf/BgBuf ring rows
;                             0..visible rows-1, _Con_ScreenBytesM1 + 1 bytes
;                             each, in CON_ALT_SLOT-sized slots (console bank)
;
; Limitation: only the first screenful of ring rows is preserved. If the alt
; session scrolls into the ring, the scrollback history beyond it is clobbered
; and NOT restored. Full CharBuf isolation is
; a Phase 7 concern (needs bank $03 for backup storage).
;==============================================================================

;------------------------------------------------------------------------------
; Con_EnterAltScreen - save state + the first screenful of ring rows, clear,
; cursor (0,0), follow off.
;------------------------------------------------------------------------------
Con_EnterAltScreen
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

                ; Snapshot CharBuf's first screenful -> CON_ALT_CBUF.
                REP     #$30
                LDX     #$0000              ; src = $030000 CON_CHARBUF
                LDY     #{CON_ALT_CBUF-$030000} ; dst = CON_ALT_CBUF
                LDA    |_Con_ScreenBytesM1  ; count - 1
_kcm001         MVN     $03,$03
                SEP     #$20
                _DBRK
                REP     #$20

                ; Snapshot AttrBuf: $032000 -> CON_ALT_ABUF.
                REP     #$30
                LDX     #$2000
                LDY     #{CON_ALT_ABUF-$030000}
                LDA    |_Con_ScreenBytesM1
_kcm002         MVN     $03,$03
                SEP     #$20
                _DBRK
                REP     #$20

                ; Snapshot FgBuf: $034000 -> CON_ALT_FGBUF.
                REP     #$30
                LDX     #$4000
                LDY     #{CON_ALT_FGBUF-$030000}
                LDA    |_Con_ScreenBytesM1
_kcm003         MVN     $03,$03
                SEP     #$20
                _DBRK
                REP     #$20

                ; Snapshot BgBuf: $036000 -> CON_ALT_BGBUF.
                REP     #$30
                LDX     #$6000
                LDY     #{CON_ALT_BGBUF-$030000}
                LDA    |_Con_ScreenBytesM1
_kcm004         MVN     $03,$03
                SEP     #$20
                _DBRK
                REP     #$20

                ; Default alt posture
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
; Con_ExitAltScreen - restore CharBuf snapshot + state, rebuild font, repaint.
;------------------------------------------------------------------------------
Con_ExitAltScreen
                REP     #$30
                LDA    |CON_ALT_SAVE+0          ; zero: not in the alternate
                BNE     @xa_in                  ;   screen, so nothing was saved
                RTS                             ;   and nothing is restored
@xa_in          CMP     _Con_RowBytes           ; rows wider than the snapshot's:
                BNE     @xa_state               ;   see @xa_wider
                ; Restore CharBuf's first screenful from CON_ALT_CBUF.
                LDX     #{CON_ALT_CBUF-$030000}
                LDY     #$0000
                LDA    |CON_ALT_SAVE+14
_kcm005         MVN     $03,$03
                SEP     #$20
                _DBRK
                REP     #$20

                ; Restore AttrBuf: CON_ALT_ABUF -> $032000.
                REP     #$30
                LDX     #{CON_ALT_ABUF-$030000}
                LDY     #$2000
                LDA    |CON_ALT_SAVE+14
_kcm006         MVN     $03,$03
                SEP     #$20
                _DBRK
                REP     #$20

                ; Restore FgBuf: CON_ALT_FGBUF -> $034000.
                REP     #$30
                LDX     #{CON_ALT_FGBUF-$030000}
                LDY     #$4000
                LDA    |CON_ALT_SAVE+14
_kcm007         MVN     $03,$03
                SEP     #$20
                _DBRK
                REP     #$20

                ; Restore BgBuf: CON_ALT_BGBUF -> $036000.
                REP     #$30
                LDX     #{CON_ALT_BGBUF-$030000}
                LDY     #$6000
                LDA    |CON_ALT_SAVE+14
_kcm008         MVN     $03,$03
                SEP     #$20
                _DBRK
                REP     #$20

@xa_state       ; Restore state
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
                LDA    |CON_ALT_SAVE+0
                CMP     _Con_RowBytes
                BEQ     @xa_render
                ; @xa_wider: a primary display with more columns arrived during
                ; the alt session, and the snapshot is in rows of the old
                ; width.  The screen it saved cannot come back; it is blank.
                STZ    |CON_VT_STATE+VT_TOP_ROW
                JSR     _Con_FillCharBuf
                JSR     _Con_FillAttrBuf
@xa_render      STZ    |CON_ALT_SAVE+0          ; out of the alternate screen
                JMP     Con_RenderAll

;==============================================================================
; END console_altscreen.s
;==============================================================================
