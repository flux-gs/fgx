*==============================================================================
* plog.s -- the log panel: the kernel log ring, oldest to newest, opened at the
* newest line.  When the console is dead or the shell is gone this is the last
* thing the kernel said, and dmesg(1) cannot run to show it.
*
* The ring is KMEM_LOGBUF_SIZE bytes of heap reached through _kLogBufPtr in
* the kernel's direct page; _kernLogHead is the next write and _kernLogWrap is
* 1 once it has wrapped.  The order is _Sys_Dmesg's (src/kernel/syscall.s):
* when wrapped, head to the end and then 0 to head; otherwise 0 to head.  A
* head past the ring is a finding, and the walk is then the whole ring, never
* more.  Lines end at CR or LF and are broken at 80 columns; only the newest
* BODY_MAX rows are kept.
*==============================================================================

KDP_LOGBUF      EQU     CFG_DP_KKERN+_kLogBufPtr

; LogFill -- the panel.
LogFill         MX      %00
                STZ     P1+2                    ; the ring
                LDA     #KDP_LOGBUF
                STA     P1
                LDA     [P1]
                STA     T2
                LDY     #2
                LDA     [P1],Y
                AND     #$00FF
                STA     P1+2
                LDA     T2
                STA     P1
                ORA     P1+2
                BNE     @lf_have
                JSR     LineNew
                LDX     #sNotAlloc
                JSR     PutS
                JMP     BodyAdd
@lf_have        LDA     #_kernLogHead
                JSR     KWord
                STA     LHead
                LDA     #_kernLogWrap
                JSR     KWord
                AND     #$00FF
                STA     LWrap
                LDA     LHead                   ; the order, and its length
                CMP     #KMEM_LOGBUF_SIZE
                BCC     @lf_inring
                JSR     LineNew
                LDX     #sLogHead
                JSR     PutS
                LDA     LHead
                JSR     FmtHex4
                LDX     #sPastRing
                JSR     PutS
                LDA     #KMEM_LOGBUF_SIZE
                JSR     FmtHex4
                LDA     #')'
                JSR     PutC
                JSR     FindLine
                STZ     LStart                  ; the whole ring, from 0
                LDA     #KMEM_LOGBUF_SIZE
                STA     LLen
                BRA     @lf_walk
@lf_inring      STA     LLen                    ; 0 to head
                STZ     LStart
                LDA     LWrap
                BEQ     @lf_walk
                LDA     LHead                   ; head to the end, then 0 to head
                STA     LStart
                LDA     #KMEM_LOGBUF_SIZE
                STA     LLen
@lf_walk        LDA     #1                      ; count the rows, then keep the
                STA     LCount                  ;   newest BODY_MAX of them
                STZ     LRows
                JSR     LogWalk
                STZ     LCount
                LDA     LRows
                SEC
                SBC     #BODY_MAX
                BCS     @lf_skip
                LDA     #0
@lf_skip        STA     LSkip
                JMP     LogWalk

; LogWalk -- LLen bytes of the ring from LStart, wrapping at its end, as rows.
LogWalk         MX      %00
                JSR     LineNew
                STZ     LI
@lw_l           LDA     LI
                CMP     LLen
                BCS     @lw_end
                CLC
                ADC     LStart
                CMP     #KMEM_LOGBUF_SIZE
                BCC     @lw_in
                SEC
                SBC     #KMEM_LOGBUF_SIZE
@lw_in          TAY
                SEP     #$20
                MX      %10
                LDA     [P1],Y
                REP     #$20
                MX      %00
                AND     #$007F
                INC     LI
                CMP     #$000D
                BEQ     @lw_eol
                CMP     #$000A
                BEQ     @lw_eol
                CMP     #$0020
                BCC     @lw_l                   ; NULs and controls: nothing
                JSR     PutC
                LDA     LCol
                CMP     #COLS
                BCC     @lw_l
@lw_eol         JSR     LogRow
                BRA     @lw_l
@lw_end         JMP     LogRow

; LogRow -- the line so far, counted or kept; empty lines are not rows.
LogRow          MX      %00
                LDA     LCol
                BEQ     @lr_done
                LDA     LCount
                BEQ     @lr_keep
                INC     LRows
                BRA     @lr_new
@lr_keep        LDA     LSkip
                BEQ     @lr_add
                DEC     LSkip
                BRA     @lr_new
@lr_add         JSR     BodyAdd
@lr_new         JMP     LineNew
@lr_done        RTS

sLogHead        ASC     'log head $',$00
sPastRing       ASC     ' is past the ring ($',$00
