                FGX2_MODE 2
;---------------------------------------
; fcc 0.0 — generated from blk_extern_struct.c
;---------------------------------------

                MX      %00
                FGX2_EXPORT pick
pick            ENT
                PHA
                PHA
pick_stkok
                LDA     6+pick_FRAMESIZE,S   ; fccstk d=0 b=6 fs
                ASL
                STA     _fcc_tmp_b
                ASL
                CLC
                ADC     _fcc_tmp_b
                ASL
                CLC
                ADC     #cmdtab
                STA     _fcc_fpr0
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     4+pick_FRAMESIZE,S   ; fccstk d=0 b=4 fs
                STA     _fcc_tmp_b
                ASL
                CLC
                ADC     _fcc_tmp_b
                ASL
                CLC
                ADC     _fcc_fpr0
                STA     _fcc_fpr0
                LDA     _fcc_fpr0+2
                STA     _fcc_img1
                LDA     _fcc_fpr0
                STA     _fcc_img0
                LDA     _fcc_img1
                STA     _fcc_fpr0+2
                LDA     _fcc_img0
                STA     _fcc_fpr0
                LDY     #4
                LDA     [_fcc_fpr0],Y
                PLX
                PLX
                RTL
pick_FRAMESIZE   EQU     4
pick_STKGUARD    EQU     0
                FGX2_EXPORT main
main            ENT
                PEI     _fcc_fb
                TSC
main_stkok
                STA     _fcc_fb
                INC     _fcc_fb
                PEA     1
                LDA     #0
                PHA
                FGX2_FARCALL pick
                PLY
                PLY
                PHA
                PEA     1
                LDA     #1
                PHA
                FGX2_FARCALL pick
                PLY
                PLY
                STA     _fcc_tmp_b
                PLA
                CLC
                ADC     _fcc_tmp_b
                TAY
                PLA
                STA     _fcc_fb
                TYA
                RTL
main_FRAMESIZE   EQU     0
main_STKGUARD    EQU     0
                FGX2_RELOC_COUNT 5
