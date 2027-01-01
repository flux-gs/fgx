*==============================================================================
* pbank.s -- the banks panel: what FGX has put in which bank, and the user
* pool's free space.
*
* The kernel's three banks are the anchor's bank and the two above it (core,
* far, tty).  A module group's bank is _modBankTab[ordinal], 0 when it is not
* loaded (src/kernel/modload.s), named from modnames.s, which
* tools/gen_modplace.py writes at build time from the placement tables.  fgxmon's
* own bank is its program bank.  Free space is FGX's own record of it: the
* user pool's coremap, 2.11BSD's resource map (h/map.h's struct mapent, and
* src/kernel/bank.s): {size, addr} pieces in 256-byte pages, an address being
* bank << 8 | page, ended by a zero size.  _rmMap says where it is and
* _rmMapLen how many bytes it has (src/kernel/tty/rmap.s).  The
* Memory Manager's own free space and other desk accessories' blocks are
* recorded only in the Memory Manager's structures, and are not shown.
*==============================================================================

BANK_COL_WHAT   EQU     5

; BankFill -- the panel.
BankFill        MX      %00
                JSR     LineNew
                LDX     #sBHBank
                JSR     PutS
                LDA     #BANK_COL_WHAT
                LDX     #sBHWhat
                JSR     PadPutS
                JSR     LineInv
                JSR     BodyAdd
                LDA     KBank                   ; the kernel
                LDX     #sBCore
                JSR     BankRow
                LDA     KBank
                INC     A
                LDX     #sBFar
                JSR     BankRow
                LDA     KBank
                INC     A
                INC     A
                LDX     #sBTty
                JSR     BankRow
                STZ     WI                      ; the module groups
@bf_mod         LDA     #_modBankTab
                CLC
                ADC     WI
                JSR     KWord
                AND     #$00FF
                BEQ     @bf_next
                STA     WV
                JSR     LineNew
                LDA     #'$'
                JSR     PutC
                LDA     WV
                JSR     FmtHex2
                LDA     #BANK_COL_WHAT
                JSR     PadTo
                LDX     #sBMods
                JSR     PutS
                LDA     WI
                ASL     A
                TAX
                LDA     ModNames,X
                TAX
                LDA:    $0000,X
                AND     #$00FF
                BNE     @bf_named
                LDX     #sBOrd
                JSR     PutS
                LDA     WI
                JSR     PutDec16
                BRA     @bf_row
@bf_named       JSR     PutS
@bf_row         JSR     BodyAdd
@bf_next        INC     WI
                LDA     WI
                CMP     #MOD_ORDINALS
                BNE     @bf_mod
                LDA     OwnBank                 ; this accessory
                LDX     #sBMe
                JSR     BankRow
                JSR     LineNew                 ; the user pool
                JSR     BodyAdd
                JSR     PoolSum
                JSR     LineNew
                LDX     #sBPool
                JSR     PutS
                LDA     #_rmPool
                JSR     KWord
                JSR     PutDec16
                LDX     #sBBanksFrom
                JSR     PutS
                LDA     #_kUserFirstBank
                JSR     KWord
                JSR     FmtHex2
                JSR     BodyAdd
                JSR     LineNew
                LDX     #sBFree
                JSR     PutS
                SEP     #$20                    ; pages * 256 = bytes
                MX      %10
                STZ     Num
                LDA     PoolPages
                STA     Num+1
                LDA     PoolPages+1
                STA     Num+2
                LDA     PoolPages+2
                STA     Num+3
                REP     #$20
                MX      %00
                JSR     FmtBytes
                LDX     #sBIn
                JSR     PutS
                LDA     PoolPieces
                JSR     PutDec16
                LDX     #sBPieces
                JSR     PutS
                JSR     BodyAdd
                STZ     WI                      ; each free piece
@bf_piece       LDA     WI
                CMP     PoolPieces
                BCS     @bf_done
                JSR     PieceRow
                INC     WI
                BRA     @bf_piece
@bf_done        LDA     PoolNoEnd               ; NMAP slots, the end's included
                BEQ     @bf_ret
                JSR     LineNew
                LDX     #sBNoEnd
                JSR     PutS
                JSR     MapSlots
                JSR     PutDec16
                LDX     #sBSlots
                JSR     PutS
                JMP     FindLine
@bf_ret         RTS

; BankRow -- `$BB  <X's text>' for bank A.
BankRow         MX      %00
                PHX
                PHA
                JSR     LineNew
                LDA     #'$'
                JSR     PutC
                PLA
                JSR     FmtHex2
                LDA     #BANK_COL_WHAT
                JSR     PadTo
                PLX
                JSR     PutS
                JMP     BodyAdd

; CoreMapEnt -- the coremap's entry WJ: A = size, X = address; Z when it ends.
CoreMapEnt      MX      %00
                LDA     WJ
                ASL     A
                ASL     A
                PHA
                LDA     #_rmMap+2
                JSR     KWord
                PHA
                LDA     #_rmMap
                JSR     KWord
                CLC
                ADC     3,S
                STA     P0
                PLA
                STA     P0+2
                PLA
                LDY     #2
                LDA     [P0],Y
                TAX
                LDA     [P0]
                RTS

; MapSlots -- A = the entries the coremap has room for.
MapSlots        MX      %00
                LDA     #_rmMapLen
                JSR     KWord
                LSR     A
                LSR     A
                RTS

; PoolSum -- PoolPages (pages) and PoolPieces, over at most the map's entries;
; PoolNoEnd when none of them has a zero size.
PoolSum         MX      %00
                STZ     PoolPages
                STZ     PoolPages+2
                STZ     PoolPieces
                STZ     PoolNoEnd
                STZ     WJ
@ps_l           JSR     MapSlots
                CMP     WJ
                BEQ     @ps_full
                BCS     @ps_more
@ps_full
                INC     PoolNoEnd
                RTS
@ps_more
                JSR     CoreMapEnt
                BEQ     @ps_done
                CLC
                ADC     PoolPages
                STA     PoolPages
                BCC     @ps_nc
                INC     PoolPages+2
@ps_nc          INC     PoolPieces
                INC     WJ
                BRA     @ps_l
@ps_done        RTS

; PieceRow -- free piece WI: `  $BB:PP00  n pages'.
PieceRow        MX      %00
                LDA     WI
                STA     WJ
                JSR     CoreMapEnt
                STA     WV
                STX     WN
                JSR     LineNew
                LDX     #sBPfx
                JSR     PutS
                LDA     WN
                XBA
                JSR     FmtHex2                 ; the bank
                LDA     #':'
                JSR     PutC
                LDA     WN
                JSR     FmtHex2                 ; the page
                LDA     #'0'
                JSR     PutC
                LDA     #'0'
                JSR     PutC
                LDA     #2
                JSR     PutSpaces
                LDA     WV
                JSR     PutDec16
                LDX     #sBPages
                LDA     WV
                CMP     #1
                BNE     @pr_pl
                LDX     #sBPage
@pr_pl          JSR     PutS
                JMP     BodyAdd

sBHBank         ASC     'BANK',$00
sBHWhat         ASC     'WHAT',$00
sBCore          ASC     'kernel (core)',$00
sBFar           ASC     'kernel (far)',$00
sBTty           ASC     'kernel (tty)',$00
sBMods          ASC     'modules: ',$00
sBOrd           ASC     'ordinal ',$00
sBMe            ASC     'FGXmon (desk accessory)',$00
sBPool          ASC     'user pool: ',$00
sBBanksFrom     ASC     ' banks from $',$00
sBFree          ASC     'free: ',$00
sBIn            ASC     ' in ',$00
sBPieces        ASC     ' pieces',$00
sBPfx           ASC     '  $',$00
sBPages         ASC     ' pages',$00
sBPage          ASC     ' page',$00
sBNoEnd         ASC     'the coremap has no zero-size end in its ',$00
sBSlots         ASC     ' slots',$00
