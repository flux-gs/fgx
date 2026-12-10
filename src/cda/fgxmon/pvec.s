*==============================================================================
* pvec.s -- the vectors panel.
*
* First the state the Desk Manager called fgxmon in, and the values the menu
* owns while it is open: os_kind and the GS/OS entry (cda.mod sets both from
* SaveAll to RestAll) and the video and memory switches (the Desk Manager's).
* Those are labeled `(menu)': what FGX left is in the Desk Manager's save
* area, which is the ROM's.
*
* Then the 27 vectors the user may change, $E1/0000-$E1/0068, four bytes each,
* named as Apple's own equates name them (System 6.0.1, GS.OS/Common/
* hw.equ.src, `important vectors the user may change').  Each is a JML; its
* target is named as FGX's handler when it is the one FGX installs there
* ($E1/0010, src/kernel/sim.s; $E1/0014, src/kernel/far/far.s), and otherwise
* by where it points: the ROM (banks $FC-$FF, a ROM 03 machine's 256 KB; a
* ROM 01 machine's 128 KB is $FE-$FF), a kernel bank, or `unknown'.  A vector
* FGX installs that points elsewhere, or is not a JML, is a finding, and so is
* 40-column text ($C01F, read once), since this screen is drawn for 80.
*==============================================================================

VEC_COUNT       EQU     27
RD80VID         EQU     $E0C01F                 ; bit 7: 80-column text
VEC_NAME_COL    EQU     10
VEC_TGT_COL     EQU     40
VEC_WHO_COL     EQU     50

; VecFill -- the panel.
VecFill         MX      %00
                JSR     EntryRow
                LDX     #sOsKind                ; the menu's values
                LDA     #$00BC
                JSR     MenuByte
                JSR     LineNew
                LDX     #sGsosEnt
                JSR     PutS
                LDA     #$00A8
                STA     P1
                LDA     #$00E1
                STA     P1+2
                JSR     Read4
                JSR     Put4
                LDX     #sMenu
                JSR     PutS
                JSR     BodyAdd
                LDX     #sStateReg
                LDA     #$C068
                JSR     MenuSwitch
                LDX     #sShadow
                LDA     #$C035
                JSR     MenuSwitch
                LDX     #sNewVid
                LDA     #$C029
                JSR     MenuSwitch
                LDX     #sRd80
                LDA     #$C01F
                JSR     MenuSwitch
                JSR     LineNew
                LDX     #sVecHead
                JSR     PutS
                JSR     LineInv
                JSR     BodyAdd
                STZ     VecN
@vf_l           JSR     VecRow
                INC     VecN
                LDA     VecN
                CMP     #VEC_COUNT
                BNE     @vf_l
                SEP     #$20                    ; this screen is 80 columns
                MX      %10
                LDAL    RD80VID
                REP     #$20
                MX      %00
                BIT     #$0080
                BNE     @vf_done
                JSR     LineNew
                LDX     #s40Col
                JSR     PutS
                JMP     FindLine
@vf_done        RTS

; MenuByte -- a row `<X's label>  $E1/00xx  $vv  (menu)' for the byte at $E1:A.
MenuByte        MX      %00
                STA     P1
                LDA     #$00E1
                STA     P1+2
                PHX
                JSR     LineNew
                PLX
                JSR     PutS
                SEP     #$20
                MX      %10
                LDA     [P1]
                REP     #$20
                MX      %00
                JSR     FmtHex2
                LDX     #sMenu
                JSR     PutS
                JMP     BodyAdd

; MenuSwitch -- the same for the I/O switch $E0:A, which it names.
MenuSwitch      MX      %00
                STA     P1
                LDA     #$00E0
                STA     P1+2
                PHX
                JSR     LineNew
                PLX
                JSR     PutS
                SEP     #$20
                MX      %10
                LDA     [P1]
                REP     #$20
                MX      %00
                JSR     FmtHex2
                LDX     #sMenu
                JSR     PutS
                JMP     BodyAdd

; Read4 -- the four bytes at P1 into VBytes.
Read4           MX      %00
                LDA     [P1]
                STA     VBytes
                LDY     #2
                LDA     [P1],Y
                STA     VBytes+2
                RTS

; Put4 -- VBytes as four hex bytes.
Put4            MX      %00
                LDY     #0
@p4_l           LDA     VBytes,Y
                JSR     FmtHex2
                LDA     #' '
                JSR     PutC
                INY
                CPY     #4
                BNE     @p4_l
                RTS

; VecRow -- vector VecN.
VecRow          MX      %00
                JSR     LineNew
                LDX     #sE1Pfx
                JSR     PutS
                LDA     VecN
                ASL     A
                ASL     A
                STA     P1
                JSR     FmtHex2
                LDA     #$00E1
                STA     P1+2
                LDA     #VEC_NAME_COL
                JSR     PadTo
                LDA     VecN
                ASL     A
                TAX
                LDA     VecNames,X
                TAX
                JSR     PutS
                LDA     #VEC_TGT_COL
                JSR     PadTo
                JSR     Read4
                LDA     VBytes
                AND     #$00FF
                CMP     #$005C                  ; JML
                BEQ     @vr_jml
                JSR     Put4
                LDX     #sUnknown
                JSR     PutS
                JSR     BodyAdd
                LDA     KernOk                  ; one FGX installs is a JML
                BEQ     @vr_nf
                LDA     VecN
                LDY     #sIrqName
                CMP     #4
                BEQ     @vr_find
                LDY     #sCopName
                CMP     #5
                BEQ     @vr_find
@vr_nf          RTS
@vr_jml         LDA     VBytes+1                ; the target
                STA     P1
                LDA     VBytes+3
                AND     #$00FF
                STA     P1+2
                JSR     FmtAddr
                LDA     #VEC_WHO_COL
                JSR     PadTo
                LDA     KernOk                  ; one FGX installs?
                BEQ     @vr_where
                LDA     VecN
                CMP     #4
                BNE     @vr_cop
                LDA     #_KernIrq_Dispatch
                LDX     KBank
                LDY     #sIrqName
                BRA     @vr_fgx
@vr_cop         CMP     #5
                BNE     @vr_where
                LDA     #_Trap_CopStub
                LDX     KBank
                INX                             ; the far bank
                LDY     #sCopName
@vr_fgx         STY     T3
                CMP     P1
                BNE     @vr_bad
                CPX     P1+2
                BNE     @vr_bad
                LDX     #sFgx
                JSR     PutS
                LDX     T3
                JSR     PutS
                JMP     BodyAdd
@vr_bad         LDX     #sNotFgx                ; the row, and the finding
                JSR     PutS
                JSR     BodyAdd
                LDY     T3
@vr_find        STY     T3
                JSR     LineNew
                LDX     #sVecWord
                JSR     PutS
                LDA     VecN
                ASL     A
                ASL     A
                JSR     FmtHex2
                LDA     #' '
                JSR     PutC
                LDA     VecN
                ASL     A
                TAX
                LDA     VecNames,X
                TAX
                JSR     PutS
                LDX     #sIsNot
                JSR     PutS
                LDX     T3
                JSR     PutS
                JMP     FindLine
@vr_where       LDA     P1+2                    ; where it points: the ROM is
                CMP     #$00FC                  ;   $FC-$FF on a ROM 03 machine
                BCC     @vr_kern
                LDX     #sFirmware
                BRA     @vr_put
@vr_kern        LDX     AnchorOk
                BEQ     @vr_unk
                SEC
                SBC     KBank
                BCC     @vr_unk
                CMP     #3
                BCS     @vr_unk
                ASL     A
                TAX
                LDA     KBankWords,X
                TAX
                BRA     @vr_put
@vr_unk         LDX     #sUnknown
@vr_put         JSR     PutS
                JMP     BodyAdd

KBankWords      DA      sKernBank,sFarBank,sTtyBank
VecNames        DA      sV00,sV04,sV08,sV0C,sV10,sV14,sV18,sV1C
                DA      sV20,sV24,sV28,sV2C,sV30,sV34,sV38,sV3C
                DA      sV40,sV44,sV48,sV4C,sV50,sV54,sV58,sV5C
                DA      sV60,sV64,sV68
sV00            ASC     'tool locator 1',$00
sV04            ASC     'tool locator 2',$00
sV08            ASC     'user tool locator 1',$00
sV0C            ASC     'user tool locator 2',$00
sV10            ASC     'interrupt manager',$00
sV14            ASC     'COP manager',$00
sV18            ASC     'abort manager',$00
sV1C            ASC     'system death manager',$00
sV20            ASC     'AppleTalk interrupt',$00
sV24            ASC     'serial port interrupt',$00
sV28            ASC     'scan line interrupt',$00
sV2C            ASC     'sound interrupt',$00
sV30            ASC     'VBL interrupt',$00
sV34            ASC     'mouse interrupt',$00
sV38            ASC     '1/4 second interrupt',$00
sV3C            ASC     'keyboard interrupt',$00
sV40            ASC     'ADB response byte interrupt',$00
sV44            ASC     'ADB SRQ interrupt',$00
sV48            ASC     'desk accessory interrupt',$00
sV4C            ASC     'flush buffer interrupt',$00
sV50            ASC     'key micro interrupt',$00
sV54            ASC     '1 second interrupt',$00
sV58            ASC     'external VGC interrupt',$00
sV5C            ASC     'other interrupt',$00
sV60            ASC     'cursor update',$00
sV64            ASC     'increment busy flag',$00
sV68            ASC     'decrement busy flag',$00
sOsKind         ASC     'os_kind      $E1/00BC  $',$00
sGsosEnt        ASC     'GS/OS entry  $E1/00A8  ',$00
sStateReg       ASC     'STATEREG     $C068     $',$00
sShadow         ASC     'SHADOW       $C035     $',$00
sNewVid         ASC     'NEWVIDEO     $C029     $',$00
sRd80           ASC     'RD80VID      $C01F     $',$00
s40Col          ASC     'the menu has 40-column text on ($C01F), and FGXmon draws 80',$00
sMenu           ASC     '  (menu)',$00
sVecHead        ASC     'VECTOR    NAME                          TARGET    WHOSE',$00
sE1Pfx          ASC     '$E1/00',$00
sFgx            ASC     'FGX ',$00
sIrqName        ASC     '_KernIrq_Dispatch',$00
sCopName        ASC     '_Trap_CopStub',$00
sNotFgx         ASC     "not FGX's handler",$00
sVecWord        ASC     'vector $E1/00',$00
sIsNot          ASC     " is not FGX's ",$00
sFirmware       ASC     'firmware',$00
sKernBank       ASC     'kernel bank',$00
sFarBank        ASC     'far bank',$00
sTtyBank        ASC     'tty bank',$00
sUnknown        ASC     'unknown',$00
