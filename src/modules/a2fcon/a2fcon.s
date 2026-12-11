;==============================================================================
; a2fcon.s - FGXM module: the console on an A2FPGA card in slot 3.
;
; The card answers a constant signature, A2FG at $C0B0-$C0B3, while its
; register window is locked, so finding it writes nothing.  With the window
; open, its register file gives the identity block and a table of text modes;
; this module takes the 8-pixel-wide mode with the most columns whose field
; fills the 1280x720 picture at a whole-number scale, and only modes 80
; columns wide, the width the console core draws.
;
; The card's driver guide is the authority for every sequence here:
; a2fpga-ccc, boards/a2n20v2-GS/docs/GS_EXTENSIONS.md, "Operating-system
; driver guide".  Design: docs/history/plans/2026-12-10-a2fpga-console-design.md.
;
; SECOND SIGHT SHARES SLOT 3.  sscon's probe writes to $C0B0, which would
; turn this card's picture off once its window is open, so sscon loads first
; (/etc/rc.local) and this module leaves slot 3 alone when sscon has a
; console (_kVcCard).
;
; DBR DISCIPLINE.  mod_init is entered with DBR = the kernel bank and
; brackets PHB/PHK/PLB ... PLB around everything, so this bank's statics are
; read DBR-relative; a kernel static is read with the kernel bank in DBR,
; taken from the anchor.  No code byte is patched.
;==============================================================================

                MX      %11
                PUT     modplace.s
                ORG     MODP_ORG

;------------------------------------------------------------------------------
; Jump-table slots (fixed bank-0 ABI; see include/modules.s).
;------------------------------------------------------------------------------
KFGX_ANCHOR     EQU     $00032C             ; loader-written live kernel bank
MOD_JT_BASE     EQU     $00032E
SYS_KCALL       EQU     MOD_JT_BASE+$12     ; X = service number
KSVC_LOGSTRNE   EQU     2                   ; A = bank-rel string ptr, no EOL
KSVC_LOGDEC16   EQU     3                   ; A = value, decimal
KSVC_LOGEOL     EQU     5                   ; end the line

                PUT     ../../../include/a2fpga.s

A2_IDBYTES      EQU     128                 ; identity block + mode table read

;------------------------------------------------------------------------------
; Kernel statics, as bank-relative offsets read with the kernel bank in DBR.
; GENERATED from the kernel build listing every build.
;------------------------------------------------------------------------------
                PUT     kernel_exports.s

;------------------------------------------------------------------------------
; FGXM header v2 (40 bytes).
;------------------------------------------------------------------------------
a2fcon_hdr      ASC     'FGXM'                          ; +0  magic
                DFB     <MODP_ORG                       ; +4  load lo
                DFB     >MODP_ORG                       ; +5  load mid
                DFB     ^MODP_ORG                       ; +6  load hi
                DFB     $02                             ; +7  header format v2
                DA      mod_init-$050000                ; +8  entry, bank-rel
                DA      a2fcon_end-a2fcon_text          ; +10 text bytes
                DA      0                               ; +12 bss bytes
                DA      a2fcon_vtdir-a2fcon_text        ; +14 vtdir offset
a2fcon_modname  ASC     'a2fcon'                        ; +16 module name
                DS      16-*+a2fcon_modname             ;     NUL-pad to 16
                DA      $0000                           ; +32 module version
                DA      KERN_BUILD_ID                   ; +34 kernel build id
                DS      4                               ; +36 reserved

a2fcon_text     EQU     *

VT_END          EQU     $0000
a2fcon_vtdir    ASC     'VTDR'                          ; no vtables
                DA      VT_END

;==============================================================================
; mod_init - Mod_Load JSLs here with DBR = KERNEL bank and MX %00.
;
; Returns C=1 in every case.  Without the card, or with Second Sight's
; console in slot 3, it says nothing: the module ships loaded on every
; machine.
;==============================================================================
mod_init        MX      %00
                PHB
                PHK
                PLB                                     ; DBR = this bank
                SEP     #$20
                MX      %10
                LDAL    KFGX_ANCHOR                     ; the live kernel bank
                PHA
                PLB                                     ; DBR = kernel bank
                REP     #$20
                MX      %00
                LDA    |_kVcCard
                PHK
                PLB                                     ; DBR = this bank
                CMP     #0
                BNE     @mi_out                         ; Second Sight has slot 3
                JSR     _A2_Probe
                BCC     @mi_out                         ; no card
                JSR     _A2_Identify
                BCS     @mi_mode
                LDA     #_a2MsgNoMode
                LDX     #KSVC_LOGSTRNE
                JSL     SYS_KCALL
                LDX     #KSVC_LOGEOL
                JSL     SYS_KCALL
                BRA     @mi_out
@mi_mode        ; "a2fcon: 80x45 in slot 3"
                LDA     #_a2MsgUp
                LDX     #KSVC_LOGSTRNE
                JSL     SYS_KCALL
                LDA     _a2Cols
                LDX     #KSVC_LOGDEC16
                JSL     SYS_KCALL
                LDA     #_a2MsgX
                LDX     #KSVC_LOGSTRNE
                JSL     SYS_KCALL
                LDA     _a2Rows
                LDX     #KSVC_LOGDEC16
                JSL     SYS_KCALL
                LDA     #_a2MsgSlot
                LDX     #KSVC_LOGSTRNE
                JSL     SYS_KCALL
                LDX     #KSVC_LOGEOL
                JSL     SYS_KCALL
@mi_out         PLB
                SEC
                RTL

;------------------------------------------------------------------------------
; _A2_Probe - two passes of 8-bit reads at $C0B0-$C0B3 must both give A2FG.
; Reads only.  C=1 when the card answered.  DBR = this bank.
;------------------------------------------------------------------------------
_A2_Probe       MX      %00
                SEP     #$20
                MX      %10
                LDY     #2                              ; passes
@pb_pass        LDX     #0
@pb_byte        LDAL    A2F_CTL,X
                CMP     _a2Sig,X
                BNE     @pb_no
                INX
                CPX     #4
                BCC     @pb_byte
                DEY
                BNE     @pb_pass
                REP     #$20
                MX      %00
                SEC
                RTS
@pb_no          REP     #$20
                MX      %00
                CLC
                RTS

;------------------------------------------------------------------------------
; _A2_Unlock - the unlock key to A2F_GUARD.  M=1; interrupts already off,
; since the key expires about 76 microseconds after its first byte.
;------------------------------------------------------------------------------
_A2_Unlock      MX      %10
                LDA     #$00
                STAL    A2F_GUARD
                LDA     #$A2
                STAL    A2F_GUARD
                LDA     #$5A
                STAL    A2F_GUARD
                LDA     #$C3
                STAL    A2F_GUARD
                RTS

;------------------------------------------------------------------------------
; _A2_Identify - read the identity block, check it, and choose the mode.
; C=1 with _a2Mode, _a2Cols and _a2Rows set; C=0 when the card has no mode
; this module can use.  The window is closed again on return.  MX %00,
; DBR = this bank.
;
; The identity block (register file $0000): A2FG, the format version at
; $04, the mode table's offset at $05, the feature bitmap at $0D-$0E, the
; entry count at $0F and the entry size at $10.  An entry: mode number,
; columns, rows, cell width, cell height, flags.  The offsets and sizes are
; the card's, not constants, so later formats can append fields.
;------------------------------------------------------------------------------
_A2_Identify    MX      %00
                PHP
                SEI
                SEP     #$20
                MX      %10
                JSR     _A2_Unlock
                LDA     #0
                STAL    A2F_IDXLO
                STAL    A2F_IDXHI
                LDX     #0
@id_rd          LDAL    A2F_DATA                        ; auto-increments
                STA     _a2Id,X
                INX
                CPX     #A2_IDBYTES
                BCC     @id_rd
                LDA     #0
                STAL    A2F_GUARD                       ; close the window
                PLP                                     ; interrupts, MX %00
                MX      %00
                ; The block is the card's: the signature, format 1, and the
                ; features the console needs -- cell attributes, the hardware
                ; cursor, hardware scroll and single-cell writes (bits 0-3).
                SEP     #$20
                MX      %10
                LDX     #0
@id_sig         LDA     _a2Id,X
                CMP     _a2Sig,X
                BNE     @id_noSep
                INX
                CPX     #4
                BCC     @id_sig
                LDA     _a2Id+A2F_R_FORMAT
                CMP     #1
                BNE     @id_noSep
                LDA     _a2Id+$0D
                AND     #$0F
                CMP     #$0F
                BEQ     @id_known
@id_noSep       REP     #$20
                MX      %00
                CLC
                RTS
@id_known       MX      %10
                REP     #$20
                MX      %00
                STZ     _a2Cols
                STZ     _a2Rows
                LDA     _a2Id+$0F
                AND     #$00FF
                STA     _a2N                            ; entries left
                LDA     _a2Id+$05
                AND     #$00FF
                TAX                                     ; X = the entry
@id_ent         LDA     _a2N
                BNE     @id_more
                BRL     @id_done
@id_more        DEC     _a2N
                TXA
                CLC
                ADC     #6
                CMP     #A2_IDBYTES+1
                BCC     @id_inRead
                BRL     @id_done                        ; past what was read
@id_inRead      LDA     _a2Id+3,X                       ; cell width 8
                AND     #$00FF
                CMP     #8
                BNE     @id_next
                LDA     _a2Id+5,X                       ; attributes, cursor,
                AND     #$0007                          ;   hardware scroll
                CMP     #$0007
                BNE     @id_next
                LDA     _a2Id+1,X                       ; 80 columns: the
                AND     #$00FF                          ;   console core's width
                CMP     #80
                BNE     @id_next
                ; Whole-number scale: a 640x360 field doubled, or 1280x720.
                ASL
                ASL
                ASL                                     ; field width
                STA     _a2W
                JSR     _A2_FieldH                      ; A = field height
                CMP     #360
                BNE     @id_one
                LDA     _a2W
                CMP     #640
                BEQ     @id_take
                BRA     @id_next
@id_one         CMP     #720
                BNE     @id_next
                LDA     _a2W
                CMP     #1280
                BNE     @id_next
@id_take        LDA     _a2Id+1,X                       ; more columns than
                AND     #$00FF                          ;   the one taken?
                CMP     _a2Cols
                BCC     @id_next
                BEQ     @id_next
                STA     _a2Cols
                LDA     _a2Id+2,X
                AND     #$00FF
                STA     _a2Rows
                LDA     _a2Id,X
                AND     #$00FF
                STA     _a2Mode
@id_next        LDA     _a2Id+$10                       ; the entry size
                AND     #$00FF
                STA     _a2T
                TXA
                CLC
                ADC     _a2T
                TAX
                BRL     @id_ent
@id_done        LDA     _a2Cols
                BEQ     @id_no
                SEC
                RTS
@id_no          CLC
                RTS

;------------------------------------------------------------------------------
; _A2_FieldH - X = an entry's offset in _a2Id -> A = rows x cell height.
; Preserves X.  MX %00, DBR = this bank.
;------------------------------------------------------------------------------
_A2_FieldH      MX      %00
                LDA     _a2Id+4,X                       ; cell height
                AND     #$00FF
                TAY
                LDA     _a2Id+2,X                       ; rows
                AND     #$00FF
                STA     _a2T
                LDA     #0
@fh_L           CPY     #0
                BEQ     @fh_done
                CLC
                ADC     _a2T
                DEY
                BRA     @fh_L
@fh_done        RTS

;------------------------------------------------------------------------------
; Strings and statics.  Every routine reaches them under mod_init's
; PHB/PHK/PLB.
;------------------------------------------------------------------------------
_a2Sig          ASC     'A2FG'                          ; MODBANK-OK: _A2_Probe and _A2_Identify under mod_init's bracket
_a2MsgUp        ASC     'a2fcon: ',00
_a2MsgX         ASC     'x',00
_a2MsgSlot      ASC     ' in slot 3',00
_a2MsgNoMode    ASC     'a2fcon: the card in slot 3 has no usable text mode',00

_a2Id           DS      A2_IDBYTES                      ; MODBANK-OK: the identity block; _A2_Identify under mod_init's bracket
_a2Mode         DS      2                               ; MODBANK-OK: the chosen mode number; under mod_init's bracket
_a2Cols         DS      2                               ; MODBANK-OK: its columns; under mod_init's bracket
_a2Rows         DS      2                               ; MODBANK-OK: its rows; under mod_init's bracket
_a2N            DS      2                               ; MODBANK-OK: table entries left; _A2_Identify
_a2W            DS      2                               ; MODBANK-OK: a field's width; _A2_Identify
_a2T            DS      2                               ; MODBANK-OK: scratch; _A2_Identify and _A2_FieldH

a2fcon_end      EQU     *

;==============================================================================
; END a2fcon.s
;==============================================================================
