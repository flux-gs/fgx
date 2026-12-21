                FGX2_MODE 2
;---------------------------------------
; fcc 0.0 — generated from paren_lvalue_store.c
;---------------------------------------

                MX      %00
                FGX2_EXPORT rhs_val
rhs_val            ENT
                PEI     _fcc_fb
                TSC
                DO      rhs_val_STKGUARD
                BCC     rhs_val_stkovf
                CMP     _fcc_stkfloor
                BCS     rhs_val_stkok
rhs_val_stkovf       JMP     _fcc_stkoflow
                FIN
rhs_val_stkok
                STA     _fcc_fb
                INC     _fcc_fb
                LDA     #42
                TAY
                PLA
                STA     _fcc_fb
                TYA
                RTL
rhs_val_FRAMESIZE   EQU     0
rhs_val_STKGUARD    EQU     0
                FGX2_EXPORT main
main            ENT
                PEI     _fcc_fb
                TSC
                SEC
                SBC     #main_FRAMESIZE
                DO      main_STKGUARD
                BCC     main_stkovf
                CMP     _fcc_stkfloor
                BCS     main_stkok
main_stkovf       JMP     _fcc_stkoflow
                FIN
main_stkok        TCS
                STA     _fcc_fb
                INC     _fcc_fb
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
                TAY
                TSC
                CLC
                ADC     #main_FRAMESIZE
                TCS
                PLA
                STA     _fcc_fb
                TYA
                RTL
main_FRAMESIZE   EQU     2
main_STKGUARD    EQU     0
                FGX2_RELOC_COUNT 4
