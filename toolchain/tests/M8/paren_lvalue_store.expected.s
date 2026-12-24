                FGX2_MODE 2
;---------------------------------------
; fcc 0.0 — generated from paren_lvalue_store.c
;---------------------------------------

                MX      %00
                FGX2_EXPORT rhs_val
rhs_val            ENT
rhs_val_stkok
                LDA     #42
                RTL
rhs_val_FRAMESIZE   EQU     0
rhs_val_STKGUARD    EQU     0
                FGX2_EXPORT main
main            ENT
                PHA
main_stkok
                PHA
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     #box
                STA     _fcc_fpr0
                PLA
                LDA     _fcc_fpr0
                STA     standin
                LDA     _fcc_fpr0+2
                STA     standin+2
                STA     _fcc_fpr0+2
                LDA     standin
                PEI     _fcc_fpr0+2
                PHA
                FGX2_FARCALL rhs_val
                TAY
                PLA
                STA     _fcc_fpr0
                PLA
                STA     _fcc_fpr0+2
                TYA
                STA     [_fcc_fpr0]
                STA     1,S   ; fccstk d=0 b=1
                PLX
                RTL
main_FRAMESIZE   EQU     2
main_STKGUARD    EQU     0
                FGX2_RELOC_COUNT 4
