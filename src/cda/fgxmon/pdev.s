*==============================================================================
* pdev.s -- the devices panel: one row per registered character device.
*
* The registry is a heap table of CHARDEV_MAX records, CD_REC_STRIDE bytes
* each, reached through _cdTablePtr in the kernel's own direct page
* (include/chardev.s, include/dpmap.s).  A record's index is its device
* number; a record with no name is an empty slot.
*
* A device's operations are at CD_OpsBank:CD_OpsLo, and its owner is named
* from that address: one of the kernel's three banks, or the loaded module
* whose extent holds it.  The extents are the module loader's record of the
* byte ranges it has loaded, with each range's bank ordinal
* (src/kernel/modload.s, _modExt*); the module is the one modnames.s's
* ModPlace places at the extent's start, or, for an ordinal ModPlace does not
* place (the network stack's), the ordinal's name.  Operations in a bank that
* is neither the kernel's nor a module's, or at an offset no loaded extent
* holds, are a finding: an open of that device calls whatever is there now.
*==============================================================================

                ERR     CD_REC_STRIDE-24        ; DevRow multiplies by 24
KDP_CDTAB       EQU     CFG_DP_KKERN+_cdTablePtr

DEV_COL_NAME    EQU     6
DEV_COL_OWNER   EQU     26
DEV_COL_MINOR   EQU     46
DEV_COL_OPENS   EQU     53
DEV_COL_TTY     EQU     60
DEV_COL_FLAGS   EQU     65

DEV_OK          EQU     0                       ; DevWhy: the owner was named,
DEV_NOBANK      EQU     1                       ;   no module's bank,
DEV_NOEXT       EQU     2                       ;   no loaded module's range

; DevFill -- the panel.
DevFill         MX      %00
                STZ     P0+2                    ; the table
                LDA     #KDP_CDTAB
                STA     P0
                LDA     [P0]
                STA     DevPtr
                LDY     #2
                LDA     [P0],Y
                AND     #$00FF
                STA     DevPtr+2
                JSR     LineNew                 ; the header
                LDX     #sDHDev
                JSR     PutS
                LDA     #DEV_COL_NAME
                LDX     #sDHName
                JSR     PadPutS
                LDA     #DEV_COL_OWNER
                LDX     #sDHOwner
                JSR     PadPutS
                LDA     #DEV_COL_MINOR
                LDX     #sDHMinor
                JSR     PadPutS
                LDA     #DEV_COL_OPENS
                LDX     #sDHOpens
                JSR     PadPutS
                LDA     #DEV_COL_TTY
                LDX     #sDHTty
                JSR     PadPutS
                LDA     #DEV_COL_FLAGS
                LDX     #sDHFlags
                JSR     PadPutS
                JSR     LineInv
                JSR     BodyAdd
                LDA     DevPtr
                ORA     DevPtr+2
                BNE     @df_rows
                JSR     LineNew
                LDX     #sNotAlloc
                JSR     PutS
                JMP     BodyAdd
@df_rows        STZ     DevI
@df_l           JSR     DevRow
                INC     DevI
                LDA     DevI
                CMP     #CHARDEV_MAX
                BNE     @df_l
                RTS

; DevRow -- device DevI's row, if the slot is in use, and its finding.
DevRow          MX      %00
                LDA     DevI                    ; P1 = the record: index * 24
                ASL     A
                ASL     A
                ASL     A
                STA     T0
                ASL     A
                CLC
                ADC     T0
                CLC
                ADC     DevPtr
                STA     P1
                LDA     DevPtr+2
                ADC     #0
                STA     P1+2
                LDA     [P1]                    ; CD_NameLen
                AND     #$00FF
                BNE     @dr_used
                RTS
@dr_used        LDY     #CD_OpsLo
                LDA     [P1],Y
                STA     DevOps
                LDY     #CD_OpsBank
                LDA     [P1],Y
                AND     #$00FF
                STA     DevBank
                JSR     LineNew
                JSR     DevId                   ; ` 20  /dev/cda'
                LDA     #DEV_COL_OWNER
                JSR     PadTo
                LDA     #'$'
                JSR     PutC
                LDA     DevBank
                JSR     FmtHex2
                LDA     #' '
                JSR     PutC
                JSR     DevOwner
                LDA     #DEV_COL_MINOR
                JSR     PadTo
                LDY     #CD_Minor
                LDA     [P1],Y
                AND     #$00FF
                JSR     PutDec3R
                LDA     #DEV_COL_OPENS
                JSR     PadTo
                LDY     #CD_OpenCount
                LDA     [P1],Y
                AND     #$00FF
                JSR     PutDec3R
                LDA     #DEV_COL_TTY
                JSR     PadTo
                LDY     #CD_TtyOff
                LDA     [P1],Y
                BEQ     @dr_flags
                LDX     #sDTty
                JSR     PutS
@dr_flags       LDA     #DEV_COL_FLAGS
                JSR     PadTo
                LDY     #CD_Flags
                LDA     [P1],Y
                STA     T1
                AND     #CDF_RECORD
                BEQ     @dr_fix
                LDX     #sDRecord
                JSR     PutS
@dr_fix         LDA     T1
                AND     #CDF_FIXED
                BEQ     @dr_row
                LDX     #sDFixed
                JSR     PutS
@dr_row         JSR     BodyAdd
                LDA     DevWhy
                BEQ     @dr_done
                JSR     LineNew                 ; `device 20 /dev/cda: its ...'
                LDX     #sDDevice
                JSR     PutS
                LDA     DevI
                JSR     PutDec16
                LDA     #' '
                JSR     PutC
                JSR     DevName
                LDA     DevWhy
                CMP     #DEV_NOBANK
                BNE     @dr_noext
                LDX     #sDInBank
                JSR     PutS
                LDA     DevBank
                JSR     FmtHex2
                LDX     #sDNoMod
                JSR     PutS
                JMP     FindLine
@dr_noext       LDX     #sDAt
                JSR     PutS
                LDA     DevBank
                JSR     FmtHex2
                LDA     #':'
                JSR     PutC
                LDA     DevOps
                JSR     FmtHex4
                LDX     #sDNoExt
                JSR     PutS
                JMP     FindLine
@dr_done        RTS

; DevId -- ` nn' right-aligned, then `/dev/' and the name at DEV_COL_NAME.
DevId           MX      %00
                LDA     #' '
                JSR     PutC
                LDA     DevI
                JSR     PutDec3R
                LDA     #DEV_COL_NAME
                JSR     PadTo
; DevName -- `/dev/' and the record's name, at most CDKCNAME_MAX characters.
DevName         MX      %00
                LDX     #sDSlash
                JSR     PutS
                LDA     [P1]
                AND     #$00FF
                CMP     #CDKCNAME_MAX+1
                BCC     @dv_len
                LDA     #CDKCNAME_MAX
@dv_len         STA     T0
                LDY     #CD_Name
@dv_l           LDA     T0
                BEQ     @dv_done
                LDA     [P1],Y
                JSR     PutC
                INY
                DEC     T0
                BRA     @dv_l
@dv_done        RTS

; DevOwner -- name the bank and module that hold DevBank:DevOps; DevWhy says
; whether it could.
DevOwner        MX      %00
                STZ     DevWhy
                LDX     #sBCore                 ; the kernel's banks
                LDA     DevBank
                CMP     KBank
                BEQ     @do_put
                DEC     A
                LDX     #sBFar
                CMP     KBank
                BEQ     @do_put
                DEC     A
                LDX     #sBTty
                CMP     KBank
                BEQ     @do_put
                STZ     DevOrd                  ; a module bank's ordinal
@do_ord         LDA     #_modBankTab
                CLC
                ADC     DevOrd
                JSR     KWord
                AND     #$00FF
                BEQ     @do_ordn
                CMP     DevBank
                BEQ     @do_ext
@do_ordn        INC     DevOrd
                LDA     DevOrd
                CMP     #MOD_ORDINALS
                BNE     @do_ord
                LDA     #DEV_NOBANK
                STA     DevWhy
                LDX     #sDUnknown
@do_put         JMP     PutS
@do_ext         LDA     #_modExtCount           ; the loaded extent that holds it
                JSR     KWord
                CMP     #MOD_EXT_MAX+1
                BCC     @do_n
                LDA     #MOD_EXT_MAX
@do_n           STA     DevExtN
                STZ     DevJ
@do_e           LDA     DevJ
                CMP     DevExtN
                BCS     @do_none
                LDA     #_modExtBank
                CLC
                ADC     DevJ
                JSR     KWord
                AND     #$00FF
                CMP     DevOrd
                BNE     @do_en
                LDA     DevJ
                CLC
                ADC     #_modExtHi
                JSR     KWord
                ORA     #$FF00                  ; its last page, as that page's
                XBA                             ;   last byte
                CMP     DevOps                  ; ops <= it
                BCC     @do_en
                LDA     DevJ
                CLC
                ADC     #_modExtLo
                JSR     KWord
                AND     #$00FF                  ; its first page
                XBA
                STA     DevLo
                LDA     DevOps                  ; lo <= ops
                CMP     DevLo
                BCS     @do_name
@do_en          INC     DevJ
                BRA     @do_e
@do_none        LDA     #DEV_NOEXT
                STA     DevWhy
                LDX     #sDNotLoaded
                JMP     PutS
@do_name        LDX     #0                      ; ModPlace: this ordinal, this start
@do_p           LDA     ModPlace+4,X
                BEQ     @do_ordname
                LDA     ModPlace+2,X
                CMP     DevOrd
                BNE     @do_pn
                LDA     ModPlace,X
                CMP     DevLo
                BNE     @do_pn
                LDA     ModPlace+4,X
                TAX
                JMP     PutS
@do_pn          TXA
                CLC
                ADC     #6
                TAX
                BRA     @do_p
@do_ordname     LDA     DevOrd                  ; a chain ModPlace does not place,
                BNE     @do_own                 ;   which has one name; in the
                LDX     #sDUnknown              ;   shared bank, a module it
                JMP     PutS                    ;   does not know
@do_own         ASL     A
                TAX
                LDA     ModNames,X
                TAX
                JMP     PutS

; PutDec3R -- A (under 1000) in decimal, right-aligned in three columns.
PutDec3R        MX      %00
                CMP     #100
                BCS     @p3_put
                PHA
                LDA     #' '
                JSR     PutC
                PLA
                CMP     #10
                BCS     @p3_put
                PHA
                LDA     #' '
                JSR     PutC
                PLA
@p3_put         JMP     PutDec16

sDHDev          ASC     ' DEV',$00
sDHName         ASC     'NAME',$00
sDHOwner        ASC     'OWNER',$00
sDHMinor        ASC     'MINOR',$00
sDHOpens        ASC     'OPENS',$00
sDHTty          ASC     'TTY',$00
sDHFlags        ASC     'FLAGS',$00
sDSlash         ASC     '/dev/',$00
sDTty           ASC     'tty',$00
sDRecord        ASC     'record ',$00
sDFixed         ASC     'fixed',$00
sDUnknown       ASC     'unknown',$00
sDNotLoaded     ASC     'not loaded',$00
sDDevice        ASC     'device ',$00
sDInBank        ASC     ': its operations are in bank $',$00
sDNoMod         ASC     ', which holds no module',$00
sDAt            ASC     ': its operations at $',$00
sDNoExt         ASC     ' are in no loaded module',$00
