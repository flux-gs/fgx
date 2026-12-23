                FGX2_MODE 2
;---------------------------------------
; fcc 0.0 — generated from derefstore.c
;---------------------------------------

                MX      %00
                FGX2_EXPORT bump
bump            ENT
                PHA
                DO      bump_STKGUARD
                BCC     bump_stkovf
                CMP     _fcc_stkfloor
                BCS     bump_stkok
bump_stkovf       JMP     _fcc_stkoflow
                FIN
bump_stkok
                DO      6+bump_FRAMESIZE/256
                TSC
                CLC
                ADC     #6+bump_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     6+bump_FRAMESIZE,S   ; fccstk d=0 b=6 fs
                FIN
                STA     _fcc_fpr0+2
                DO      4+bump_FRAMESIZE/256
                TSC
                CLC
                ADC     #4+bump_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     4+bump_FRAMESIZE,S   ; fccstk d=0 b=4 fs
                FIN
                STA     _fcc_fpr0
                LDA     #10
                STA     [_fcc_fpr0]
                LDA     _fcc_fpr0
                DO      6+bump_FRAMESIZE/256
                TSC
                CLC
                ADC     #6+bump_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     6+bump_FRAMESIZE,S   ; fccstk d=0 b=6 fs
                FIN
                STA     _fcc_fpr1+2
                DO      4+bump_FRAMESIZE/256
                TSC
                CLC
                ADC     #4+bump_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     4+bump_FRAMESIZE,S   ; fccstk d=0 b=4 fs
                FIN
                STA     _fcc_fpr1
                LDA     [_fcc_fpr1]
                CLC
                ADC     #5
                STA     [_fcc_fpr0]
                DO      4+bump_FRAMESIZE/256
                TSC
                CLC
                ADC     #4+bump_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     4+bump_FRAMESIZE,S   ; fccstk d=0 b=4 fs
                FIN
                STA     _fcc_ptr
                DO      6+bump_FRAMESIZE/256
                TSC
                CLC
                ADC     #6+bump_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     6+bump_FRAMESIZE,S   ; fccstk d=0 b=6 fs
                FIN
                STA     _fcc_ptr+2
                LDA     [_fcc_ptr]
                STA     1,S   ; fccstk d=0 b=1
                PLX
                RTL
bump_FRAMESIZE   EQU     2
bump_STKGUARD    EQU     0
                FGX2_EXPORT main
main            ENT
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
                PHA
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     #hdr+2
                STA     _fcc_fpr0
                PLA
                LDA     _fcc_fpr0+2
                STA     3,S   ; fccstk d=0 b=3
                LDA     _fcc_fpr0
                STA     1,S   ; fccstk d=0 b=1
                LDA     #0
                STA     5,S   ; fccstk d=0 b=5
                PHA
                LDA     _fcc_fpr0
                PEI     _fcc_fpr0+2
                PEI     _fcc_fpr0
                FGX2_FARCALL bump
                PLY
                PLY
                STA     _fcc_tmp_b
                PLA
                CLC
                ADC     _fcc_tmp_b
                STA     5,S   ; fccstk d=0 b=5
                LDA     #1
                ASL
                TAX
                LDA:    hdr,X
                CMP     #15
                BNE     _derefstore_L0
                LDA     5,S   ; fccstk d=0 b=5
                CLC
                ADC     #15
                STA     5,S   ; fccstk d=0 b=5
_derefstore_L0
                LDA     #1
                ASL
                CLC
                ADC     #hdr
                STA     _fcc_fpr0
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     [_fcc_fpr0]
                INC
                INC
                STA     [_fcc_fpr0]
                LDA     #1
                ASL
                TAX
                LDA:    hdr,X
                TAX
                CMP     #17
                BNE     _derefstore_L1
                LDA     5,S   ; fccstk d=0 b=5
                TAX
                CLC
                ADC     #12
                STA     5,S   ; fccstk d=0 b=5
_derefstore_L1
                LDA     5,S   ; fccstk d=0 b=5
                TAY
                TSC
                CLC
                ADC     #main_FRAMESIZE
                TCS
                TYA
                RTL
main_FRAMESIZE   EQU     6
main_STKGUARD    EQU     0
                FGX2_RELOC_COUNT 4
