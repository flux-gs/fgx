                FGX2_MODE 3
;---------------------------------------
; fcc 0.0 — generated from swap_one.c
;---------------------------------------

                MX      %00
                FGX2_EXPORT swap
swap            ENT
                PHA
swap_stkok
                LDA     4+swap_FRAMESIZE,S   ; fccstk d=0 b=4 fs
                STA     _fcc_ptr
                LDA     6+swap_FRAMESIZE,S   ; fccstk d=0 b=6 fs
                STA     _fcc_ptr+2
                LDA     [_fcc_ptr]
                STA     1,S   ; fccstk d=0 b=1
                LDA     6+swap_FRAMESIZE,S   ; fccstk d=0 b=6 fs
                STA     _fcc_fpr0+2
                LDA     4+swap_FRAMESIZE,S   ; fccstk d=0 b=4 fs
                STA     _fcc_fpr0
                LDA     8+swap_FRAMESIZE,S   ; fccstk d=0 b=8 fs
                STA     _fcc_ptr
                LDA     10+swap_FRAMESIZE,S   ; fccstk d=0 b=10 fs
                STA     _fcc_ptr+2
                LDA     [_fcc_ptr]
                STA     [_fcc_fpr0]
                LDA     10+swap_FRAMESIZE,S   ; fccstk d=0 b=10 fs
                STA     _fcc_fpr0+2
                LDA     8+swap_FRAMESIZE,S   ; fccstk d=0 b=8 fs
                STA     _fcc_fpr0
                LDA     1,S   ; fccstk d=0 b=1
                STA     [_fcc_fpr0]
                LDA     #0
                PLX
                RTL
swap_FRAMESIZE   EQU     2
swap_STKGUARD    EQU     0
                FGX2_EXPORT main
main            ENT
                PEI     _fcc_fb
                TSC
                SEC
                SBC     #main_FRAMESIZE
main_stkok        TCS
                STA     _fcc_fb
                INC     _fcc_fb
                LDA     #7
                STA     1,S   ; fccstk d=0 b=1
                LDA     #42
                STA     3,S   ; fccstk d=0 b=3
                STZ     _fcc_fpr0+2
                LDA     _fcc_fb
                INC
                INC
                PEI     _fcc_fpr0+2
                PHA
                STZ     _fcc_fpr0+2
                LDA     _fcc_fb
                CLC
                ADC     #0
                PEI     _fcc_fpr0+2
                PHA
                FGX2_FARCALL swap
                PLY
                PLY
                PLY
                PLY
                LDA     1,S   ; fccstk d=0 b=1
                TAY
                TSC
                CLC
                ADC     #main_FRAMESIZE
                TCS
                PLA
                STA     _fcc_fb
                TYA
                RTL
main_FRAMESIZE   EQU     4
main_STKGUARD    EQU     0
                FGX2_RELOC_COUNT 4
