*==============================================================================
* pcon.s -- the console panel: which virtual console is on the screen and
* which has the keyboard, the console engine's render state, the task that
* holds the screen through SYS_SCREEN_CTL, and Super Hi-Res's SCB 0 and
* palette 0 as FGX left them.  Those are read from bank $01, where FGX draws
* and the shadowing copies to $E1: under the menu $E1's SCBs and palettes
* read zero (measured), which is why cda.mod asks for a console repaint when
* the menu closes.  The live video switches belong to the menu while it is
* open and are labeled so (pvec.s says why).
*
* _kVcActive, _kVcFocus, _kConsoleBank and _screenOwner are core statics
* (include/memmap.s); the render state is VT_RENDER_STATE in CON_VT_STATE, the
* far bank's first static (include/console.s, src/kernel/far/far.s).
*==============================================================================

CON_COL_VAL     EQU     20
SHR_SCB0        EQU     $9D00                   ; bank $01, FGX's copy
SHR_PAL0        EQU     $9E00

; ConFill -- the panel.
ConFill         MX      %00
                LDX     #sCActive
                LDA     #_kVcActive
                JSR     ConVc
                LDX     #sCFocus
                LDA     #_kVcFocus
                JSR     ConVc
                JSR     LineNew                 ; the render state
                LDX     #sCRender
                JSR     PutS
                LDA     #CON_COL_VAL
                JSR     PadTo
                LDA     #CON_VT_STATE+VT_RENDER_STATE
                STA     P0
                LDA     KBank
                INC     A                       ; the far bank
                STA     P0+2
                LDA     [P0]
                AND     #$00FF
                STA     WV
                CMP     #4
                BCS     @cf_rsx
                PHA
                JSR     PutDec16
                LDA     #' '
                JSR     PutC
                PLA
                ASL     A
                TAX
                LDA     RenderWords,X
                TAX
                JSR     PutS
                BRA     @cf_rsdone
@cf_rsx         LDA     #'$'
                JSR     PutC
                LDA     WV
                JSR     FmtHex2
                LDX     #sSpUnknown
                JSR     PutS
@cf_rsdone      JSR     BodyAdd
                JSR     LineNew                 ; who holds the screen
                LDX     #sCOwner
                JSR     PutS
                LDA     #CON_COL_VAL
                JSR     PadTo
                LDA     #_screenOwner
                JSR     KWord
                BNE     @cf_owner
                LDX     #sNone
                JSR     PutS
                BRA     @cf_owndone
@cf_owner       STA     WV
                JSR     TaskTables
                LDX     #sPidWord
                JSR     PutS
                LDA     WV
                JSR     PutDec16
                LDA     #' '
                JSR     PutC
                LDA     #'('
                JSR     PutC
                LDA     WV
                JSR     PutName
                LDA     #')'
                JSR     PutC
@cf_owndone     JSR     BodyAdd
                JSR     LineNew                 ; the console's framebuffer bank
                LDX     #sCBank
                JSR     PutS
                LDA     #CON_COL_VAL
                JSR     PadTo
                LDA     #'$'
                JSR     PutC
                LDA     #_kConsoleBank
                JSR     KWord
                JSR     FmtHex2
                JSR     BodyAdd
                JSR     LineNew                 ; SCB 0
                LDX     #sCScb
                JSR     PutS
                LDA     #CON_COL_VAL
                JSR     PadTo
                LDA     #SHR_SCB0
                STA     P1
                LDA     #$0001
                STA     P1+2
                LDA     [P1]
                AND     #$00FF
                PHA
                LDA     #'$'
                JSR     PutC
                PLA
                PHA
                JSR     FmtHex2
                PLA
                AND     #$0080
                BEQ     @cf_320
                LDX     #s640
                BRA     @cf_mode
@cf_320         LDX     #s320
@cf_mode        JSR     PutS
                JSR     BodyAdd
                LDA     #SHR_PAL0               ; palette 0, eight words a row
                STA     P1
                LDX     #sCPal
                JSR     ConPal
                LDA     #SHR_PAL0+16
                STA     P1
                LDX     #sCPal2
                JSR     ConPal
                LDX     #sNewVid
                LDA     #$C029
                JSR     MenuSwitch
                LDX     #sShadow
                LDA     #$C035
                JMP     MenuSwitch

; ConVc -- a row `<X's label>  VC n (ttyvn)' for the core word at offset A.
ConVc           MX      %00
                PHA
                PHX
                JSR     LineNew
                PLX
                JSR     PutS
                LDA     #CON_COL_VAL
                JSR     PadTo
                PLA
                JSR     KWord
                STA     WV
                LDX     #sVcWord
                JSR     PutS
                LDA     WV
                JSR     PutDec16
                LDX     #sTtyv
                JSR     PutS
                LDA     WV
                JSR     PutDec16
                LDA     #')'
                JSR     PutC
                JMP     BodyAdd

; ConPal -- a row of eight palette words from $01:P1, labeled X.
ConPal          MX      %00
                PHX
                JSR     LineNew
                PLX
                JSR     PutS
                LDA     #CON_COL_VAL
                JSR     PadTo
                LDA     #$0001
                STA     P1+2
                LDY     #0
@cp_l           LDA     [P1],Y
                JSR     FmtHex4
                LDA     #' '
                JSR     PutC
                INY
                INY
                CPY     #16
                BNE     @cp_l
                JMP     BodyAdd

RenderWords     DA      sRImm,sRArmed,sRScroll,sRSusp
sCActive        ASC     'active (on screen)',$00
sCFocus         ASC     'focus (keyboard)',$00
sCRender        ASC     'render state',$00
sCOwner         ASC     'screen owner',$00
sCBank          ASC     'console bank',$00
sCScb           ASC     'SCB 0 ($01:9D00)',$00
sCPal           ASC     'palette 0 $01:9E00',$00
sCPal2          ASC     '          $01:9E10',$00
sVcWord         ASC     'VC ',$00
sTtyv           ASC     ' (ttyv',$00
sNone           ASC     'none',$00
sRImm           ASC     'immediate',$00
sRArmed         ASC     'armed (a console write is open)',$00
sRScroll        ASC     'a full-screen scroll is pending',$00
sRSusp          ASC     'suspended (the screen is claimed)',$00
s640            ASC     ' (640 mode)',$00
s320            ASC     ' (320 mode)',$00
