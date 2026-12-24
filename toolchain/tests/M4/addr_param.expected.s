                FGX2_MODE 2
;---------------------------------------
; fcc 0.0 — generated from addr_param.c
;---------------------------------------

                MX      %00
                FGX2_EXPORT f
f            ENT
                PHA
                PHA
f_stkok
                STZ     _fcc_ptr+2
                TSC
                CLC
                ADC     #4+f_FRAMESIZE
                STA     _fcc_fpr0
                SEP     #$20
                MX      %10
                LDA     _fcc_ptr+2
                STA     _fcc_fpr0+2
                REP     #$20
                MX      %00
                LDA     _fcc_fpr0+2
                STA     _fcc_img1
                LDA     _fcc_fpr0
                STA     _fcc_img0
                LDA     [_fcc_img0]
                PLX
                PLX
                RTL
f_FRAMESIZE   EQU     4
f_STKGUARD    EQU     0
                FGX2_EXPORT main
main            ENT
                PEI     _fcc_fb
                TSC
main_stkok
                STA     _fcc_fb
                INC     _fcc_fb
                LDA     #42
                PHA
                FGX2_FARCALL f
                PLY
                TAY
                PLA
                STA     _fcc_fb
                TYA
                RTL
main_FRAMESIZE   EQU     0
main_STKGUARD    EQU     0
                FGX2_RELOC_COUNT 4
