*==============================================================================
* pmem.s -- the memory panel: 21 rows of 16 bytes from MAddr, in hex and ASCII.
*
* It refuses the I/O window, $C000-$CFFF of banks $00, $01, $E0 and $E1, by
* address: reading there has side effects (the $C080 switches remap the
* language card, $C050 the video mode).  Up and Down move a row, space a page,
* and `g' takes up to six hex digits for a new address; Esc closes the prompt.
*==============================================================================

MEM_ROWS        EQU     BODY_ROWS-1             ; under the header
MEM_PAGE        EQU     16*MEM_ROWS

; MemFill -- the panel's rows from MAddr.
MemFill         MX      %00
                JSR     LineNew                 ; the header: offsets in a row
                LDX     #sMHAddr
                JSR     PutS
                LDA     #10
                JSR     PadTo
                LDY     #0
@mh_l           LDA     #'+'
                JSR     PutC
                TYX
                LDA     HexDigits,X
                JSR     PutC
                LDA     #' '
                JSR     PutC
                INY
                CPY     #16
                BNE     @mh_l
                LDA     #60
                LDX     #sMHAscii
                JSR     PadPutS
                LDA     #70
                LDX     #sMHGo
                JSR     PadPutS
                JSR     LineInv
                JSR     BodyAdd
                LDA     MAddr
                STA     P1
                LDA     MAddr+2
                STA     P1+2
                STZ     T1
@mf_l           JSR     MemRow
                LDA     #16
                JSR     AddP1
                INC     T1
                LDA     T1
                CMP     #MEM_ROWS
                BNE     @mf_l
                LDA     MAddr+2                 ; the language card, in banks 0 and 1
                AND     #$00FE
                BNE     @mf_done
                LDA     MAddr
                CLC
                ADC     #MEM_PAGE
                BCS     @mf_lc                   ; the window wraps past $FFFF
                CMP     #$D000
                BCC     @mf_done
@mf_lc          JSR     LineNew
                LDX     #sLcNote
                JSR     PutS
                SEP     #$20
                MX      %10
                LDAL    STATEREG
                REP     #$20
                MX      %00
                AND     #$00FF
                PHA
                AND     #$0008                  ; RDROM
                BEQ     @mf_ram
                LDX     #sLcRom
                BRA     @mf_which
@mf_ram         LDX     #sLcRam
@mf_which       JSR     PutS
                PLA
                JSR     FmtHex2
                LDX     #sLcMenu
                JSR     PutS
                JSR     FindLine
                LDA     PromptOn
                BEQ     @mf_done
                STZ     FindSet
@mf_done        LDA     PromptOn
                BEQ     @mf_ret
                JMP     PromptShow
@mf_ret         RTS

; MemRow -- one row at P1, appended to the body.
MemRow          MX      %00
                JSR     LineNew
                JSR     FmtAddr
                LDA     #2
                JSR     PutSpaces
                LDA     P1+2                    ; the I/O window?
                AND     #$00FF
                CMP     #$0002
                BCC     @mr_iob
                CMP     #$00E0
                BCC     @mr_read
                CMP     #$00E2
                BCS     @mr_read
@mr_iob         LDA     P1
                CMP     #$BFF1
                BCC     @mr_read
                CMP     #$D000
                BCS     @mr_read
                LDX     #sIoNot
                JSR     PutS
                JMP     BodyAdd
@mr_read        LDY     #0
@mr_hex         SEP     #$20
                MX      %10
                LDA     [P1],Y
                STA     RowBytes,Y
                REP     #$20
                MX      %00
                JSR     FmtHex2
                LDA     #' '
                JSR     PutC
                INY
                CPY     #16
                BNE     @mr_hex
                LDA     #' '
                JSR     PutC
                LDA     #'|'
                JSR     PutC
                LDY     #0
@mr_asc         LDA     RowBytes,Y
                AND     #$007F
                CMP     #$0020
                BCC     @mr_dot
                CMP     #$007F
                BNE     @mr_ch
@mr_dot         LDA     #'.'
@mr_ch          JSR     PutC
                INY
                CPY     #16
                BNE     @mr_asc
                LDA     #'|'
                JSR     PutC
                JMP     BodyAdd

; AddP1 -- P1 += A, carrying into the bank byte.
AddP1           MX      %00
                CLC
                ADC     P1
                STA     P1
                BCC     @ap_done
                LDA     P1+2
                INC     A
                AND     #$00FF
                STA     P1+2
@ap_done        RTS

; MemKeys -- the panel's own keys.  A = the key; C=1 when it used it.
MemKeys         MX      %00
                STA     T3
                LDA     PromptOn
                BEQ     @mk_nav
                LDA     T3                      ; the go-to prompt
                CMP     #$0D
                BEQ     @mk_go
                JSR     HexVal
                BCS     @mk_used1               ; not a hex digit: ignored
                LDX     PromptN
                CPX     #6
                BCC     @mk_digit
@mk_used1       SEC
                RTS
@mk_digit       STA     T3
                LDX     #4                      ; PromptVal = PromptVal*16 + digit
@mk_shift       ASL     PromptVal
                ROL     PromptVal+2
                DEX
                BNE     @mk_shift
                LDA     PromptVal
                ORA     T3
                STA     PromptVal
                INC     PromptN
                JSR     PromptShow
                BRL     @mk_used
@mk_go          STZ     PromptOn
                LDA     PromptN                 ; nothing typed: cancelled, as
                BNE     @mk_val                 ;   Esc cancels it
                BRL     @mk_fill
@mk_val         LDA     PromptVal
                STA     MAddr
                LDA     PromptVal+2
                AND     #$00FF
                STA     MAddr+2
                BRA     @mk_fill
@mk_nav         LDA     T3
                CMP     #'g'
                BEQ     @mk_prompt
                CMP     #'G'
                BEQ     @mk_prompt
                CMP     #K_UP
                BEQ     @mk_up
                CMP     #K_DOWN
                BEQ     @mk_down
                CMP     #K_SPACE
                BEQ     @mk_page
                CLC
                RTS
@mk_prompt      LDA     #1
                STA     PromptOn
                STZ     PromptN
                STZ     PromptVal
                STZ     PromptVal+2
                JSR     PromptShow
                BRL     @mk_used
@mk_up          LDA     #$FFF0                  ; -16
                BRA     @mk_move
@mk_down        LDA     #16
                BRA     @mk_move
@mk_page        LDA     #MEM_PAGE
@mk_move        STA     T3
                LDA     MAddr
                STA     P1
                LDA     MAddr+2
                STA     P1+2
                LDA     T3
                BPL     @mk_add
                LDA     P1                      ; back one row, borrowing
                SEC                             ;   from the bank byte
                SBC     #16
                STA     P1
                BCS     @mk_set
                LDA     P1+2
                DEC     A
                AND     #$00FF
                STA     P1+2
                BRA     @mk_set
@mk_add         JSR     AddP1
@mk_set         LDA     P1
                STA     MAddr
                LDA     P1+2
                AND     #$00FF
                STA     MAddr+2
@mk_fill        LDX     Cur
                JSR     PanelOpen
@mk_used        SEC
                RTS

; PromptShow -- the prompt and what has been typed, on the findings row.
PromptShow      MX      %00
                JSR     LineNew
                LDX     #sGoTo
                JSR     PutS
                LDA     PromptN
                BEQ     @ps_cur
                STA     T2
                LDA     PromptVal               ; the digits typed, from the left
                STA     Num
                LDA     PromptVal+2
                STA     Num+2
                LDY     T2
@ps_dig         DEY
                LDA     Num
                AND     #$000F
                SEP     #$20
                MX      %10
                STA     DigBuf,Y
                REP     #$20
                MX      %00
                LDX     #4
@ps_sh          LSR     Num+2
                ROR     Num
                DEX
                BNE     @ps_sh
                CPY     #0
                BNE     @ps_dig
@ps_out         LDA     DigBuf,Y
                AND     #$000F
                TAX
                LDA     HexDigits,X
                JSR     PutC
                INY
                CPY     T2
                BNE     @ps_out
@ps_cur         LDA     #'_'
                JSR     PutC
                STZ     FindSet
                JMP     FindLine

; HexVal -- A = an ASCII hex digit -> its value, C=0; anything else C=1.
HexVal          MX      %00
                CMP     #'0'
                BCC     @hv_no
                CMP     #'9'+1
                BCC     @hv_dec
                ORA     #$0020
                CMP     #'a'
                BCC     @hv_no
                CMP     #'f'+1
                BCS     @hv_no
                SEC
                SBC     #'a'-10
                CLC
                RTS
@hv_dec         SEC
                SBC     #'0'
                CLC
                RTS
@hv_no          SEC
                RTS

; FmtAddr -- the long address at P1 as `$BB:OOOO'.
FmtAddr         MX      %00
                LDA     #'$'
                JSR     PutC
                LDA     P1+2
                JSR     FmtHex2
                LDA     #':'
                JSR     PutC
                LDA     P1
                JMP     FmtHex4

STATEREG        EQU     $E0C068
sIoNot          ASC     'I/O, not read',$00
sMHAddr         ASC     'ADDRESS',$00
sMHAscii        ASC     'ASCII',$00
sMHGo           ASC     'G go to',$00
sGoTo           ASC     'go to $',$00
sLcNote         ASC     'bank $00/$01 from $D000 is the language card: ',$00
sLcRom          ASC     'ROM (STATEREG $',$00
sLcRam          ASC     'RAM (STATEREG $',$00
sLcMenu         ASC     ', under the menu)',$00
