;==============================================================================
; console_buffer.s - ring-buffer internals.
;
; Internal helpers (not exposed):
;   _Con_RingOffset(A=logical_row) -> A = byte offset into CharBuf (row*80)
;   _Con_ClearRingRow(A=logical_row) -> fills CharBuf[row*80..+80] with $20
;
; Scratch usage:
;   _conTmp0     (word): working row offset
;==============================================================================

;------------------------------------------------------------------------------
; _Con_LogicalRowFromVp - A (16-bit) = vpRow (0..CON_VIS_ROWS-1).
; Returns A (16-bit) = logical ring row (0..CON_BUF_ROWS-1).
;------------------------------------------------------------------------------
_Con_LogicalRowFromVp
                CLC
                ADC    |CON_VT_STATE+VT_TOP_ROW
                CMP    |CON_VT_STATE+VT_BUF_ROWS
                BCC     @lrv_done
                SBC    |CON_VT_STATE+VT_BUF_ROWS
@lrv_done       RTS

;------------------------------------------------------------------------------
; _Con_RingOffset - A = logical row (0..VT_BUF_ROWS-1).
; Returns A = byte offset from CharBuf of the storage row that holds it
; (_Con_StoreRow's, times _Con_RowBytes).
; Caller responsible for bounds-checking / modulo.
; Preserves X, all DP scratches. Clobbers Y.
;------------------------------------------------------------------------------
_Con_RingOffset
                JSR     _Con_StoreRow
                JSR     _Con_Mul80
                BIT     _Con_Wide               ; rows of 160: twice that
                BPL     @ro_done
                ASL
@ro_done        RTS

;------------------------------------------------------------------------------
; _Con_Mul80 - A = A x 80.  Preserves X, all DP scratches.  Clobbers Y.
; Uses stack-relative addressing to avoid aliasing _conTmp0 with scroll callers.
;------------------------------------------------------------------------------
_Con_Mul80
                PHA                         ; save row on stack (row*80 = row*5 << 4)
                ASL                         ; A = row * 2
                ASL                         ; A = row * 4
                CLC
                ADC     1,S                 ; A = row*4 + row = row*5
                ASL                         ; * 10
                ASL                         ; * 20
                ASL                         ; * 40
                ASL                         ; * 80
                TAY                         ; Y = row * 80
                PLA                         ; pop saved row (discard, restores SP)
                TYA                         ; A = row * 80
                RTS

;------------------------------------------------------------------------------
; _Con_StoreRow - A = ring row -> A = the row of the four arrays that holds it,
; CON_ROWMAP's entry.  A scroll region moves by turning its rows' entries
; (_Con_ShiftRegionUp, console_scroll.s), not by copying their cells; a full
; ring fill puts the map back to identity (_Con_MapIdentity).  MX %00;
; preserves X and Y.
;------------------------------------------------------------------------------
_Con_StoreRow   PHX
                TAX
                SEP     #$20
_kcb054         LDAL    CON_ROWMAP,X
                REP     #$20
                AND     #$00FF
                PLX
                RTS

;------------------------------------------------------------------------------
; _Con_MapPut - A = ring row, Y = the storage row it is to show.  MX %00;
; clobbers A, X.
; _Con_MapIdentity - every ring row its own storage row.  MX %00; clobbers A,
; X.
;------------------------------------------------------------------------------
_Con_MapPut     TAX
                TYA
                SEP     #$20
_kcb055         STAL    CON_ROWMAP,X
                REP     #$20
                RTS

_Con_MapIdentity
                LDX     #0
                SEP     #$20
@mi_L           TXA
_kcb056         STAL    CON_ROWMAP,X
                INX
                CPX     #100
                BCC     @mi_L
                REP     #$20
                RTS

;------------------------------------------------------------------------------
; _Con_ClearRingRow - A = logical row.  Fills that row's CHARBUF with $20.
; Every caller follows it with _Vt_FillAttrRow_At, which fills the row's
; ATTRBUF, FGBUF and BGBUF with the current attribute and colors, so those
; three are left to it.
;
; The first byte is written directly with STAL CON_CHARBUF,X, then MVN
; copies it across the rest of the row.  _DBRK after the MVN: it leaves
; DBR = the destination bank (the console bank), and the caller's next
; absolute reads are DBR-relative.
;------------------------------------------------------------------------------
_Con_ClearRingRow
                JSR     _Con_RingOffset     ; A = the row's cell offset
                TAX
                SEP     #$20
                LDA     #$20
_kcb001         STAL    CON_CHARBUF,X
                REP     #$20
                TXA
                INC
                TAY                         ; Y = dst = src + 1
                LDA     _Con_RowBytesM2     ; count - 1
_kcm009         MVN     $03,$03             ; CHARBUF[X+1..] = CHARBUF[X]
                SEP     #$20
                _DBRK                       ; MVN left DBR = console bank
                REP     #$20
                RTS

;------------------------------------------------------------------------------
; _Con_FillAttrBuf - boot-time init of the per-cell attribute arrays.
;   CON_ATTRBUF  -> 0       (no flags set; B/I/U/G cleared)
;   CON_FGBUF    -> _conFg  (caller-set per-mode default fg palette idx)
;   CON_BGBUF    -> _conBg  (caller-set per-mode default bg palette idx)
;
; Uses long addressing + intra-bank-$03 MVN; safe to call anytime.
;------------------------------------------------------------------------------
_Con_FillAttrBuf
                SEP     #$20
                ; ATTRBUF -> 0
                LDA     #0
_kcb005         STAL    CON_ATTRBUF
                REP     #$30
                LDX     #$2000              ; src = $032000 (ATTRBUF byte 0)
                LDY     #$2001              ; dst = $032001
                LDA     #7998               ; 8000 - 2
_kcm013         MVN     $03,$03
                ; FGBUF -> VT_FG.  _DBRK FIRST: MVN left DBR on $03, and the
                ; read below is DBR-relative.  As a direct-page cell this was
                ; bank-immune; as a far-bank static it is not.
                SEP     #$20
                _DBRK
                LDA    |CON_VT_STATE+VT_FG
_kcb006         STAL    CON_FGBUF
                REP     #$30
                LDX     #$4000              ; src = $034000 (FGBUF byte 0)
                LDY     #$4001
                LDA     #7998
_kcm014         MVN     $03,$03
                ; BGBUF -> VT_BG.  _DBRK first, same reason as above.
                SEP     #$20
                _DBRK
                LDA    |CON_VT_STATE+VT_BG
_kcb007         STAL    CON_BGBUF
                REP     #$30
                LDX     #$6000              ; src = $036000 (BGBUF byte 0)
                LDY     #$6001
                LDA     #7998
_kcm015         MVN     $03,$03
                ; Restore DBR = kernel-bank (MVN clobbered it)
                SEP     #$20
                _DBRK
                REP     #$20
                RTS

;==============================================================================
; END console_buffer.s
;==============================================================================
