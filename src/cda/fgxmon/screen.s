*==============================================================================
* screen.s -- fgxmon's line buffer, body store and screen.
*
* Text is built in Line (80 columns, LCol the cursor) and then copied where it
* goes: a body row (BodyAdd), the findings row (FindLine) or a fixed buffer
* (LineCopyX).  Draw assembles Scr from the title, the body rows Top..Top+20,
* the findings and the keys, and ScrBlit copies Scr to the text page.
*
* A PANEL is a fill routine that appends rows with BodyAdd and may set a
* finding with FindLine; PanelOpen runs it after BodyReset.  The first finding
* a fill sets is the one shown.
*==============================================================================

; LineNew -- Line to spaces, cursor to column 0.
LineNew         MX      %00
                LDX     #0
                LDA     #$2020
@n_l            STA     Line,X
                INX
                INX
                CPX     #COLS
                BNE     @n_l
                STZ     LCol
                RTS

; PutC -- the low byte of A at the cursor, if there is room.  Keeps X and Y.
PutC            MX      %00
                PHX
                LDX     LCol
                CPX     #COLS
                BCS     @p_full
                SEP     #$20
                MX      %10
                STA     Line,X
                REP     #$20
                MX      %00
                INC     LCol
@p_full         PLX
                RTS

; PutS -- the NUL-terminated string at X (this bank).  Keeps Y.
PutS            MX      %00
                SEP     #$20
                MX      %10
@s_l            LDA:    $0000,X
                BEQ     @s_done
                REP     #$20
                MX      %00
                JSR     PutC
                INX
                SEP     #$20
                MX      %10
                BRA     @s_l
@s_done         REP     #$20
                MX      %00
                RTS

; PutSpaces -- A spaces.
PutSpaces       MX      %00
                TAX
                BEQ     @sp_done
@sp_l           LDA     #' '
                JSR     PutC
                DEX
                BNE     @sp_l
@sp_done        RTS

; PadTo -- spaces up to column A.
PadTo           MX      %00
                SEC
                SBC     LCol
                BCC     @pt_done
                BEQ     @pt_done
                JMP     PutSpaces
@pt_done        RTS

; PadPutS -- spaces up to column A, then the string at X.
PadPutS         MX      %00
                PHX
                JSR     PadTo
                PLX
                JMP     PutS

; LineCopyX -- Line's 80 columns to the buffer at X (this bank).
LineCopyX       MX      %00
                STX     T0
                LDY     #0
                SEP     #$20
                MX      %10
@c_l            LDA     Line,Y
                STA     (T0),Y
                INY
                CPY     #COLS
                BNE     @c_l
                REP     #$20
                MX      %00
                RTS

; RowFrom -- the 80 columns at X into screen row A.
RowFrom         MX      %00
                STX     T2
                ASL     A
                ASL     A
                ASL     A
                ASL     A
                STA     T3                      ; row*16
                ASL     A
                ASL     A                       ; row*64
                CLC
                ADC     T3
                CLC
                ADC     #Scr
                STA     T3
                LDY     #0
                SEP     #$20
                MX      %10
@r_l            LDA     (T2),Y
                STA     (T3),Y
                INY
                CPY     #COLS
                BNE     @r_l
                REP     #$20
                MX      %00
                RTS

; BodyAddr -- X = the address of body row A.
BodyAddr        MX      %00
                ASL     A
                ASL     A
                ASL     A
                ASL     A
                STA     T2                      ; index*16
                ASL     A
                ASL     A                       ; index*64
                CLC
                ADC     T2
                CLC
                ADC     #Body
                TAX
                RTS

; BodyReset -- no rows, top of the panel, no finding.
BodyReset       MX      %00
                STZ     NRows
                STZ     Top
                STZ     FindSet
                JSR     LineNew
                LDX     #sNoFind
                JSR     PutS
                LDX     #Find
                JMP     LineCopyX

; BodyAdd -- Line as the next body row; past BODY_MAX rows it is dropped.
BodyAdd         MX      %00
                LDA     NRows
                CMP     #BODY_MAX
                BCS     @a_full
                JSR     BodyAddr
                JSR     LineCopyX
                INC     NRows
@a_full         RTS

; FindLine -- Line as the finding, unless the fill already set one.
FindLine        MX      %00
                LDA     FindSet
                BNE     @f_done
                INC     FindSet
                LDX     #Find
                JMP     LineCopyX
@f_done         RTS

; ScrollUp, ScrollDown, ScrollPage -- move the body's window.
ScrollUp        MX      %00
                LDA     Top
                BEQ     @u_done
                DEC     Top
@u_done         RTS

ScrollDown      MX      %00
                LDA     Top
                CLC
                ADC     #BODY_ROWS
                CMP     NRows
                BCS     @dn_done
                INC     Top
@dn_done        RTS

ScrollPage      MX      %00
                LDA     NRows                   ; the last top that fills a page
                SEC
                SBC     #BODY_ROWS
                BCS     @pg_max
                LDA     #0
@pg_max         STA     T0
                LDA     Top
                CLC
                ADC     #BODY_ROWS
                CMP     T0
                BCC     @pg_set
                LDA     T0
@pg_set         STA     Top
                RTS

; Draw -- Scr from the title, the body window, the finding and the keys, then
; the text page from Scr.
Draw            MX      %00
                LDX     #Title
                LDA     #0
                JSR     RowFrom
                STZ     T1
@b_l            LDA     T1
                CLC
                ADC     Top
                CMP     NRows
                BCS     @b_blank
                JSR     BodyAddr
                BRA     @b_put
@b_blank        LDX     #Blank
@b_put          LDA     T1
                INC     A
                JSR     RowFrom
                INC     T1
                LDA     T1
                CMP     #BODY_ROWS
                BNE     @b_l
                LDX     #Find
                LDA     #BODY_ROWS+1
                JSR     RowFrom
                LDX     #KeyLine
                LDA     #BODY_ROWS+2
                JSR     RowFrom
                JMP     ScrBlit

; ScrBlit -- Scr to the text page, as normal (high-bit) characters.
ScrBlit         MX      %00
                LDY     #0
                STZ     T1                      ; row*2
@l_row          LDX     T1
                LDA     RowBase,X
                TAX                             ; the row's offset in the page
                LDA     #40
                STA     T2
                SEP     #$20
                MX      %10
@l_col          LDA     Scr,Y
                ORA     #$80
                STAL    TEXT_AUX,X
                INY
                LDA     Scr,Y
                ORA     #$80
                STAL    TEXT_MAIN,X
                INY
                INX
                DEC     T2
                BNE     @l_col
                REP     #$20
                MX      %00
                INC     T1
                INC     T1
                LDA     T1
                CMP     #ROWS*2
                BNE     @l_row
                RTS

; Each text row's offset in the $0400 page.
RowBase         DA      $0000,$0080,$0100,$0180,$0200,$0280,$0300,$0380
                DA      $0028,$00A8,$0128,$01A8,$0228,$02A8,$0328,$03A8
                DA      $0050,$00D0,$0150,$01D0,$0250,$02D0,$0350,$03D0
