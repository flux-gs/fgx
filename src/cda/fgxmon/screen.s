*==============================================================================
* screen.s -- fgxmon's line buffer, body store and screen.
*
* Text is built in Line (80 columns, LCol the cursor) and then copied where it
* goes: a body row (BodyAdd), the findings row (FindLine) or a fixed buffer
* (LineCopyX).  Draw assembles Scr and ScrBlit copies it to the text page:
*
*   row 0       the title, an inverse bar
*   row 1       blank
*   rows 2-20   the panel's body rows Top..Top+18; its headers are inverse bars
*   row 21      blank
*   row 22      the finding, an inverse bar, or `no findings'
*   row 23      the keys: each panel's name, its first letter (its key)
*               inverse, and the open panel's whole name inverse
*
* INVERSE is bit 7 of a character in Line and Scr (InvOn/InvOff, LineInv).
* ScrBlit turns it into the text page's inverse codes, which with the
* alternate character set the menu leaves on are $00-$1F for capitals and
* @[\]^_, $20-$3F for the rest of $20-$3F, and $60-$7F for lower case;
* every other character is written as normal, with bit 7 set.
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
                STZ     InvMask
                RTS

; InvOn, InvOff -- what PutC writes next is inverse, or normal.
InvOn           MX      %00
                LDA     #$0080
                STA     InvMask
                RTS
InvOff          MX      %00
                STZ     InvMask
                RTS

; LineInv -- all 80 columns of Line inverse: a bar.
LineInv         MX      %00
                LDX     #0
                SEP     #$20
                MX      %10
@li_l           LDA     Line,X
                ORA     #$80
                STA     Line,X
                INX
                CPX     #COLS
                BNE     @li_l
                REP     #$20
                MX      %00
                RTS

; PutC -- the low byte of A at the cursor, if there is room.  Keeps X and Y.
PutC            MX      %00
                PHX
                LDX     LCol
                CPX     #COLS
                BCS     @p_full
                SEP     #$20
                MX      %10
                AND     #$7F
                ORA     InvMask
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

; FindLine -- Line, as an inverse bar, as the finding, unless the fill already
; set one.
FindLine        MX      %00
                LDA     FindSet
                BNE     @f_done
                INC     FindSet
                JSR     LineInv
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
                LDX     #Blank
                LDA     #1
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
                CLC
                ADC     #BODY_TOP
                JSR     RowFrom
                INC     T1
                LDA     T1
                CMP     #BODY_ROWS
                BNE     @b_l
                LDX     #Blank
                LDA     #BODY_TOP+BODY_ROWS
                JSR     RowFrom
                LDX     #Find
                LDA     #ROWS-2
                JSR     RowFrom
                JSR     KeyMake
                LDX     #KeyLine
                LDA     #ROWS-1
                JSR     RowFrom
                JMP     ScrBlit

; KeyMake -- the key row: each panel's name with its first letter, its key,
; inverse, the open panel's whole name inverse; a refused kernel shows only
; the panels it offers.
KeyMake         MX      %00
                JSR     LineNew
                STZ     KmOff
@km_l           LDX     KmOff
                LDA     PanelTab,X
                BEQ     @km_tail
                STA     T3
                LDA     KernOk
                BNE     @km_show
                LDA     T3
                CMP     #'v'
                BEQ     @km_show
                CMP     #'m'
                BNE     @km_next
@km_show        LDA     #' '
                JSR     PutC
                JSR     InvOn
                LDA     T3
                AND     #$00DF                  ; the letter, in capitals
                JSR     PutC
                LDA     KmOff
                CMP     Cur
                BEQ     @km_cur
                JSR     InvOff
@km_cur         LDX     KmOff                   ; the rest of the name
                LDA     PanelTab+8,X
                TAX
                INX
                JSR     PutS
                JSR     InvOff
@km_next        LDA     KmOff
                CLC
                ADC     #PT_SIZE
                STA     KmOff
                BRA     @km_l
@km_tail        LDA     #' '
                JSR     PutC
                JSR     InvOn
                LDA     #'S'
                JSR     PutC
                JSR     InvOff
                LDX     #sKSave
                JSR     PutS
                JSR     InvOn
                LDA     #'R'
                JSR     PutC
                JSR     InvOff
                LDX     #sKReread
                JSR     PutS
                JSR     InvOn
                LDX     #sKEsc
                JSR     PutS
                JSR     InvOff
                LDX     #sKLeave
                JSR     PutS
                LDX     #KeyLine
                JMP     LineCopyX

sKSave          ASC     'ave ',$00
sKReread        ASC     'eread  ',$00
sKEsc           ASC     'Esc',$00
sKLeave         ASC     ' leave',$00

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
                JSR     CellCode
                STAL    TEXT_AUX,X
                INY
                LDA     Scr,Y
                JSR     CellCode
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

; CellCode -- A (8-bit) = a cell of Scr -> its text-page code.
CellCode        MX      %10
                BMI     @cc_inv
                ORA     #$80                    ; normal
                RTS
@cc_inv         AND     #$7F
                CMP     #$40
                BCC     @cc_done                ; $20-$3F: their own codes
                CMP     #$60
                BCS     @cc_done                ; lower case: $60-$7F
                SEC
                SBC     #$40                    ; capitals and @[\]^_: $00-$1F
@cc_done        RTS
                MX      %00

; Each text row's offset in the $0400 page.
RowBase         DA      $0000,$0080,$0100,$0180,$0200,$0280,$0300,$0380
                DA      $0028,$00A8,$0128,$01A8,$0228,$02A8,$0328,$03A8
                DA      $0050,$00D0,$0150,$01D0,$0250,$02D0,$0350,$03D0
