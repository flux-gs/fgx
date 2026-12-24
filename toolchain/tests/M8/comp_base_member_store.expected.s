                FGX2_MODE 3
;---------------------------------------
; fcc 0.0 — generated from comp_base_member_store.c
;---------------------------------------

                MX      %00
                FGX2_EXPORT lookup
lookup            ENT
lookup_stkok
                LDA     4+lookup_FRAMESIZE,S   ; fccstk d=0 b=4 fs
                STA     _fcc_tmp_b
                ASL
                CLC
                ADC     _fcc_tmp_b
                ASL
                CLC
                ADC     _fcc_tmp_b
                ASL
                CLC
                ADC     #nodes
                STA     _fcc_fpr0
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     _fcc_fpr0
                RTL
lookup_FRAMESIZE   EQU     0
lookup_STKGUARD    EQU     0
                FGX2_EXPORT main
main            ENT
main_stkok
                LDA     #8
                STA     nodes+26
                LDA     #1
                PHA
                FGX2_FARCALL lookup
                PLY
                LDA     _fcc_fpr0
                CLC
                ADC     #12
                STA     _fcc_fpr0
                LDA     [_fcc_fpr0]
                ORA     #32
                STA     [_fcc_fpr0]
                LDA     #1
                PHA
                FGX2_FARCALL lookup
                PLY
                LDA     _fcc_fpr0
                CLC
                ADC     #12
                STA     _fcc_fpr0
                LDA     [_fcc_fpr0]
                INC
                INC
                STA     [_fcc_fpr0]
                LDA     #1
                PHA
                FGX2_FARCALL lookup
                PLY
                LDY     #12
                LDA     [_fcc_fpr0],Y
                RTL
main_FRAMESIZE   EQU     0
main_STKGUARD    EQU     0
                FGX2_RELOC_COUNT 6
