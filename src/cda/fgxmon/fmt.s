*==============================================================================
* fmt.s -- numbers as fgxmon prints them, appended at Line's cursor.
* Parent design section 4: a value is printed the way a person reads it.
*==============================================================================

; FmtHex4 -- A as four hex digits.  FmtHex2 -- A's low byte as two.
FmtHex4         MX      %00
                PHA
                XBA
                JSR     FmtHex2
                PLA
FmtHex2         MX      %00
                PHA
                LSR     A
                LSR     A
                LSR     A
                LSR     A
                AND     #$000F
                TAX
                LDA     HexDigits,X
                JSR     PutC
                PLA
                AND     #$000F
                TAX
                LDA     HexDigits,X
                JMP     PutC

HexDigits       ASC     '0123456789ABCDEF'

; UDiv32 -- Num = Num / A, Rem = the remainder.  A must be under $8000, so the
; partial remainder fits sixteen bits.  Keeps Y.
UDiv32          MX      %00
                STA     T0
                STZ     Rem
                LDX     #32
@v_l            ASL     Num
                ROL     Num+2
                ROL     Rem
                LDA     Rem
                SEC
                SBC     T0
                BCC     @v_n
                STA     Rem
                INC     Num
@v_n            DEX
                BNE     @v_l
                RTS

; FmtDec -- Num, unsigned, in decimal.  Num is consumed.
FmtDec          MX      %00
                LDY     #0
@d_l            LDA     #10
                JSR     UDiv32
                LDA     Rem
                CLC
                ADC     #'0'
                SEP     #$20
                MX      %10
                STA     DigBuf,Y
                REP     #$20
                MX      %00
                INY
                LDA     Num
                ORA     Num+2
                BNE     @d_l
@d_o            DEY
                LDA     DigBuf,Y
                JSR     PutC
                CPY     #0
                BNE     @d_o
                RTS

; FmtTicks -- Num ticks of 60 Hz as `15062 (4m 11s)'.  Num is consumed.
FmtTicks        MX      %00
                LDA     Num
                STA     TkSave
                LDA     Num+2
                STA     TkSave+2
                JSR     FmtDec
                LDX     #sOpenP
                JSR     PutS
                LDA     TkSave
                STA     Num
                LDA     TkSave+2
                STA     Num+2
                LDA     #60
                JSR     UDiv32                  ; seconds
                LDA     #60
                JSR     UDiv32                  ; minutes, Rem = s
                LDA     Rem
                STA     TkS
                LDA     #60
                JSR     UDiv32                  ; hours, Rem = m
                LDA     Rem
                STA     TkM
                LDA     Num
                ORA     Num+2
                BEQ     @k_noh
                JSR     FmtDec
                LDX     #sHours
                JSR     PutS
                BRA     @k_m
@k_noh          LDA     TkM
                BEQ     @k_s
@k_m            LDA     TkM
                STA     Num
                STZ     Num+2
                JSR     FmtDec
                LDX     #sMins
                JSR     PutS
@k_s            LDA     TkS
                STA     Num
                STZ     Num+2
                JSR     FmtDec
                LDX     #sSecs
                JMP     PutS

; FmtDecC -- Num in decimal with a comma every three digits.  Num is consumed.
FmtDecC         MX      %00
                LDY     #0
@dc_l           LDA     #10
                JSR     UDiv32
                LDA     Rem
                CLC
                ADC     #'0'
                SEP     #$20
                MX      %10
                STA     DigBuf,Y
                REP     #$20
                MX      %00
                INY
                LDA     Num
                ORA     Num+2
                BNE     @dc_l
@dc_o           DEY
                LDA     DigBuf,Y
                JSR     PutC
                TYA                             ; digits left
                BEQ     @dc_done
@dc_m3          CMP     #3
                BCC     @dc_nm
                SBC     #3
                BRA     @dc_m3
@dc_nm          CMP     #0
                BNE     @dc_o
                LDA     #$2C                    ; ','
                JSR     PutC
                BRA     @dc_o
@dc_done        RTS

; FmtBytes -- Num bytes as `45,801 bytes (44.7 KB)', the KB from 1 KB up.
FmtBytes        MX      %00
                LDA     Num
                STA     BySave
                LDA     Num+2
                STA     BySave+2
                JSR     FmtDecC
                LDX     #sBytes
                JSR     PutS
                LDA     BySave+2
                BNE     @fb_kb
                LDA     BySave
                CMP     #1024
                BCC     @fb_done
@fb_kb          LDA     BySave                  ; tenths of a KB: bytes*10/1024
                ASL     A
                STA     ByTmp
                LDA     BySave+2
                ROL     A
                STA     ByTmp+2                 ; *2
                LDA     ByTmp
                STA     Num
                LDA     ByTmp+2
                STA     Num+2
                ASL     Num
                ROL     Num+2
                ASL     Num
                ROL     Num+2                   ; *8
                LDA     Num
                CLC
                ADC     ByTmp
                STA     Num
                LDA     Num+2
                ADC     ByTmp+2
                STA     Num+2                   ; *10
                LDA     #1024
                JSR     UDiv32
                LDA     #10
                JSR     UDiv32
                LDA     Rem
                STA     ByTenth
                LDX     #sOpenP
                JSR     PutS
                JSR     FmtDecC
                LDA     #'.'
                JSR     PutC
                LDA     ByTenth
                CLC
                ADC     #'0'
                JSR     PutC
                LDX     #sKbClose
                JSR     PutS
@fb_done        RTS

sBytes          ASC     ' bytes',$00
sKbClose        ASC     ' KB)',$00
sOpenP          ASC     ' (',$00
sHours          ASC     'h ',$00
sMins           ASC     'm ',$00
sSecs           ASC     's)',$00
