*==============================================================================
* prpt.s -- `s': every panel, as one text report, into Rpt.
*
* One rendering (the parent design's section 2): each panel's body rows go in
* as the screen shows them, with the inverse bit cleared and trailing spaces
* trimmed, under a `# section <name>' line, and its finding, when it has one,
* follows as `# finding <text>'.  The first line gives the report's schema
* and the kernel, from the title; the last is `# end', after `# truncated'
* when the rows did not fit.  A refused kernel saves the panels it offers.
*
* fgxmon(8), the command, finds the report through RptMagic, the descriptor
* after the CDA header, and prints RptLen bytes of it.  The panel that was
* open is read again afterwards and left where it was scrolled to.
*==============================================================================

RPT_MAX         EQU     24576
RPT_SCHEMA      EQU     1
RPT_TAIL        EQU     32                      ; kept for the closing lines
RPT_LIMIT       EQU     RPT_MAX-RPT_TAIL
TITLE_KERNEL    EQU     7                       ; ` kernel' in the title

; Save -- the report, then the open panel again, and the findings row says so.
Save            MX      %00
                LDA     Cur
                STA     RpCur
                LDA     Top
                STA     RpTop
                STZ     RptLen
                STZ     RpPos
                STZ     RpFull
                STZ     RpLines
                LDA     #COLS
                JSR     RpRoom
                LDX     #sRpHead                ; `# FGXmon report 1 kernel ...'
                JSR     RpStr
                LDA     #RPT_SCHEMA
                JSR     RpDec
                LDX     #Title+TITLE_KERNEL
                LDA     #COLS-TITLE_KERNEL
                JSR     RpRow
                STZ     RpTab
@sv_l           LDX     RpTab
                LDA     PanelTab,X
                BEQ     @sv_end
                LDY     KernOk                  ; a refused kernel: v and m
                BNE     @sv_do
                CMP     #'v'
                BEQ     @sv_do
                CMP     #'m'
                BNE     @sv_next
@sv_do          LDA     #COLS
                JSR     RpRoom
                BCS     @sv_next
                LDX     #sRpSect
                JSR     RpStr
                LDX     RpTab
                LDA     PanelTab+8,X
                TAX
                JSR     RpStr
                JSR     RpNl
                LDX     RpTab
                JSR     PanelOpen
                STZ     RpI
@sv_row         LDA     RpI
                CMP     NRows
                BCS     @sv_find
                JSR     BodyAddr
                LDA     #COLS
                JSR     RpRow
                INC     RpI
                BRA     @sv_row
@sv_find        LDA     FindSet
                BEQ     @sv_next
                LDA     #COLS+12
                JSR     RpRoom
                BCS     @sv_next
                LDX     #sRpFind
                JSR     RpStr
                LDX     #Find
                LDA     #COLS
                JSR     RpRow
@sv_next        LDA     RpTab
                CLC
                ADC     #PT_SIZE
                STA     RpTab
                BRA     @sv_l
@sv_end         LDA     RpFull                  ; the closing lines, in the room
                BEQ     @sv_close               ;   RPT_TAIL kept for them
                LDX     #sRpTrunc
                JSR     RpStr
                JSR     RpNl
@sv_close       LDX     #sRpEnd
                JSR     RpStr
                JSR     RpNl
                LDA     RpPos
                STA     RptLen
                INC     RptSaves
                LDX     RpCur                   ; the panel, as it was
                JSR     PanelOpen
                LDA     RpTop
                CMP     NRows
                BCS     @sv_msg
                STA     Top
@sv_msg         JSR     LineNew                 ; `report saved: ...'
                LDX     #sRpSaved
                JSR     PutS
                LDA     RpLines
                JSR     PutDec16
                LDX     #sRpLines
                JSR     PutS
                LDA     RptLen
                STA     Num
                STZ     Num+2
                JSR     FmtDecC
                LDX     #sRpBytes
                JSR     PutS
                LDA     RpFull
                BEQ     @sv_find2
                LDX     #sRpTrunc2
                JSR     PutS
@sv_find2       STZ     FindSet
                JMP     FindLine

; RpRoom -- C=1, and the report full, unless A more bytes fit under RPT_LIMIT.
RpRoom          MX      %00
                LDX     RpFull
                BNE     @rr_no
                CLC
                ADC     RpPos
                CMP     #RPT_LIMIT+1
                BCC     @rr_ok
                LDA     #1
                STA     RpFull
@rr_no          SEC
                RTS
@rr_ok          CLC
                RTS

; RpRow -- the A columns at X, inverse cleared and trailing spaces trimmed,
; then a newline; the whole row, or nothing when it does not fit.
RpRow           MX      %00
                STX     T2
                STA     T3
@rw_trim        LDA     T3                      ; the last column that is not
                BEQ     @rw_room                ;   a space
                DEC     A
                TAY
                LDA     (T2),Y
                AND     #$007F
                CMP     #' '
                BNE     @rw_room
                DEC     T3
                BRA     @rw_trim
@rw_room        LDA     T3
                INC     A
                JSR     RpRoom
                BCS     @rw_done
                LDY     #0
@rw_l           CPY     T3
                BCS     @rw_nl
                LDA     (T2),Y
                AND     #$007F
                JSR     RpPut
                INY
                BRA     @rw_l
@rw_nl          JMP     RpNl
@rw_done        RTS

; RpStr -- the NUL-terminated string at X, with no newline.
RpStr           MX      %00
                SEP     #$20
                MX      %10
@rs_l           LDA:    $0000,X
                BEQ     @rs_done
                REP     #$20
                MX      %00
                AND     #$00FF
                JSR     RpPut
                INX
                SEP     #$20
                MX      %10
                BRA     @rs_l
@rs_done        REP     #$20
                MX      %00
                RTS

; RpDec -- A in decimal.
RpDec           MX      %00
                STA     Num
                STZ     Num+2
                JSR     LineNew
                JSR     FmtDec
                LDX     #Line
                LDA     LCol
                STA     T3
                STX     T2
                LDY     #0
@rd_l           CPY     T3
                BCS     @rd_done
                LDA     (T2),Y
                AND     #$007F
                JSR     RpPut
                INY
                BRA     @rd_l
@rd_done        RTS

; RpNl -- a newline, counted as a line.
RpNl            MX      %00
                LDA     #$0A
                JSR     RpPut
                INC     RpLines
                RTS

; RpPut -- the byte in A at the report's end.  Keeps X and Y.
RpPut           MX      %00
                PHX
                LDX     RpPos
                SEP     #$20
                MX      %10
                STA     Rpt,X
                REP     #$20
                MX      %00
                INC     RpPos
                PLX
                RTS

sRpHead         ASC     '# FGXmon report ',$00
sRpSect         ASC     '# section ',$00
sRpFind         ASC     '# finding ',$00
sRpTrunc        ASC     '# truncated',$00
sRpEnd          ASC     '# end',$00
sRpSaved        ASC     'report saved: ',$00
sRpLines        ASC     ' lines, ',$00
sRpBytes        ASC     ' bytes; fgxmon prints it after Quit',$00
sRpTrunc2       ASC     ' (truncated)',$00
