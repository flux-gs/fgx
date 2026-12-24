                FGX2_MODE 2
;---------------------------------------
; fcc 0.0 — generated from comp_base_member_store.c
;---------------------------------------

                MX      %00
                FGX2_EXPORT lookup
lookup            ENT
                PEI     _fcc_fb
                TSC
lookup_stkok
                STA     _fcc_fb
                INC     _fcc_fb
                LDA     6+lookup_FRAMESIZE,S   ; fccstk d=0 b=6 fs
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
                TAY
                PLA
                STA     _fcc_fb
                TYA
                RTL
lookup_FRAMESIZE   EQU     0
lookup_STKGUARD    EQU     0
                FGX2_EXPORT main
main            ENT
                PEI     _fcc_fb
                TSC
main_stkok
                STA     _fcc_fb
                INC     _fcc_fb
                LDA     #nodes+14
                STA     _fcc_fpr0
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     #8
                LDY     #12
                STA     [_fcc_fpr0],Y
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
                TAY
                PLA
                STA     _fcc_fb
                TYA
                RTL
main_FRAMESIZE   EQU     0
main_STKGUARD    EQU     0
                FGX2_RELOC_COUNT 6
