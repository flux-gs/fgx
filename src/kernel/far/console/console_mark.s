;==============================================================================
; console_mark.s - cells shown inverted that are not: what the console mouse has
; selected, and its pointer on the SHR (src/modules/conmouse).
;
; THE CELLS KEEP THEIR ATTRIBUTES.  A mark is only in the pixels: the attribute is
; turned over while the cell is drawn and put back, so whatever draws the cell
; next draws it as it is.  Con_HideCursor, which every write to the console goes
; through first, takes the marks away, so none is ever scrolled.
;
; A cell is its number on the screen, row by row from the top left corner.
;==============================================================================

                MX      %00

;------------------------------------------------------------------------------
; Con_Mark - A = the first cell selected, X = the one after the last (the same:
; none), Y = the pointer's cell + 1, or 0.  Draws the cells that change.  Does
; nothing while the console is suspended (render state 3).  DBR = this bank;
; clobbers A, X, Y and what _Con_RenderCell does.
;------------------------------------------------------------------------------
Con_Mark        MX      %00
                STA    |_cmNew
                STX    |_cmNew+2
                STY    |_cmNew+4
                LDA    |CON_VT_STATE+VT_RENDER_STATE
                AND     #$00FF
                CMP     #3
                BNE     @cm_go
                RTS
@cm_go          JSR     Con_DrainPending        ; a scroll that is owed first
                LDX     #4
@cm_swap        LDA    |_conMark,X              ; the old ones, and the new are in
                STA    |_cmOld,X                ;   force: the cells are drawn by
                LDA    |_cmNew,X                ;   them
                STA    |_conMark,X
                DEX
                DEX
                BPL     @cm_swap
                LDA    |_cmOld                  ; from nothing, or to nothing: as if
                CMP    |_cmOld+2                ;   it began where the other does
                BNE     @cm_wasnone
                LDA    |_cmNew
                STA    |_cmOld
                STA    |_cmOld+2
@cm_wasnone     LDA    |_cmNew
                CMP    |_cmNew+2
                BNE     @cm_isnone
                LDA    |_cmOld
                STA    |_cmNew
                STA    |_cmNew+2
@cm_isnone      LDA    |_cmOld                  ; between the beginnings
                LDX    |_cmNew
                JSR     _Con_Redraw
                LDA    |_cmOld+2                ; and between the ends
                LDX    |_cmNew+2
                JSR     _Con_Redraw
                LDA    |_cmOld+4
                CMP    |_cmNew+4
                BEQ     @cm_done
                TAX                             ; where the pointer was
                BEQ     @cm_new
                DEC
                JSR     _Con_Redraw
@cm_new         LDA    |_cmNew+4                ; and is
                TAX
                BEQ     @cm_done
                DEC
                JSR     _Con_Redraw
@cm_done        RTS

;------------------------------------------------------------------------------
; Con_Unmark - all marks away, before something is written.  From Con_HideCursor.
;------------------------------------------------------------------------------
Con_Unmark      MX      %00
                LDA    |_conMark
                CMP    |_conMark+2
                BNE     @cu_have
                LDA    |_conMark+4
                BEQ     @cu_none
@cu_have        LDA    |CON_VT_STATE+VT_RENDER_STATE
                AND     #$00FF
                CMP     #3
                BEQ     @cu_none
                LDA     #1
                STA    |_conMarkGone
                DEC
                TAX
                TAY
                JSR     Con_Mark
@cu_none        RTS

;------------------------------------------------------------------------------
; _Con_Redraw - A and X two cells, either first: draw from the lower up to and
; without the higher.
;------------------------------------------------------------------------------
_Con_Redraw     MX      %00
                STX    |_cmTo
                CMP    |_cmTo
                BCC     @rd_order
                STA    |_cmTo
                TXA
@rd_order       STA    |_cmCell
@rd_next        LDA    |_cmCell
                CMP    |_cmTo
                BCS     @rd_done
                JSR     _Con_MarkAt             ; X = its offset
                STX    |_cmAt
                SEP     #$20
                MX      %10
_kcb057         LDAL    CON_ATTRBUF,X
                STA    |_cmAttr
                REP     #$20
                MX      %00
                LDA    |_cmCell                 ; the pointer turns a selected cell
                INC                             ;   back
                CMP    |_conMark+4
                BEQ     @rd_ptr
                JSR     _Con_InMark
                BCC     @rd_draw
                BRA     @rd_turn
@rd_ptr         JSR     _Con_InMark
                BCS     @rd_draw
@rd_turn        LDX    |_cmAt
                SEP     #$20
                MX      %10
                LDA    |_cmAttr
                EOR     #$20                    ; the I bit
_kcb058         STAL    CON_ATTRBUF,X
                REP     #$20
                MX      %00
@rd_draw        LDA    |_cmRow
                LDX    |_cmCol
                JSR     _Con_RenderCell
                LDX    |_cmAt
                SEP     #$20
                MX      %10
                LDA    |_cmAttr
_kcb059         STAL    CON_ATTRBUF,X
                REP     #$20
                MX      %00
                INC    |_cmCell
                BRA     @rd_next
@rd_done        RTS

; _Con_InMark - C=1: _cmCell is selected.  Clobbers A.
_Con_InMark     MX      %00
                LDA    |_cmCell
                CMP    |_conMark
                BCC     @im_no
                CMP    |_conMark+2
                BCS     @im_after
                SEC
                RTS
@im_after       CLC
@im_no          RTS

; _Con_MarkAt - A = a cell -> _cmRow, _cmCol, and X = its offset in the buffers.
_Con_MarkAt     MX      %00
                LDX     #0
@ma_row         CMP     _Con_RowBytes
                BCC     @ma_col
                SBC     _Con_RowBytes
                INX
                BRA     @ma_row
@ma_col         STA    |_cmCol
                STX    |_cmRow
                TXA
                JSR     _Con_LogicalRowFromVp
                JSR     _Con_RingOffset
                CLC
                ADC    |_cmCol
                TAX
                RTS

;------------------------------------------------------------------------------
; Con_Cell - A = a cell -> A = its character, and its attribute byte above it.
; Con_Size - A = columns, X = rows, Y = bit 15 the A2FPGA card shows them, bit 0
; something was written since the last call, and took marks away.
;------------------------------------------------------------------------------
Con_Cell        MX      %00
                JSR     _Con_MarkAt
                SEP     #$20
                MX      %10
_kcb060         LDAL    CON_ATTRBUF,X
                XBA
_kcb061         LDAL    CON_CHARBUF,X
                REP     #$20
                MX      %00
                RTS

Con_Size        MX      %00
                LDA    |_conPrimary
                AND     #$8000
                ORA    |_conMarkGone
                TAY
                STZ    |_conMarkGone
                LDX     _Con_VisRows
                LDA     _Con_RowBytes
                RTS

_conMark        DS      6                       ; as Con_Mark was given them
_conMarkGone    DS      2                       ; Con_Unmark has taken some away
_cmNew          DS      6
_cmOld          DS      6
_cmCell         DS      2
_cmTo           DS      2
_cmRow          DS      2
_cmCol          DS      2
_cmAt           DS      2
_cmAttr         DS      2
