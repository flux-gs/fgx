                FGX2_MODE 2
;---------------------------------------
; fcc 0.0 — generated from ptr_arg_read.c
;---------------------------------------

                MX      %00
                FGX2_EXPORT deref
deref            ENT
                PEI     _fcc_fb
                TSC
deref_stkok
                STA     _fcc_fb
                INC     _fcc_fb
                LDA     6+deref_FRAMESIZE,S   ; fccstk d=0 b=6 fs
                STA     _fcc_ptr
                LDA     8+deref_FRAMESIZE,S   ; fccstk d=0 b=8 fs
                STA     _fcc_ptr+2
                LDA     [_fcc_ptr]
                TAY
                PLA
                STA     _fcc_fb
                TYA
                RTL
deref_FRAMESIZE   EQU     0
deref_STKGUARD    EQU     0
                FGX2_EXPORT main
main            ENT
                PEI     _fcc_fb
                TSC
                SEC
                SBC     #main_FRAMESIZE
main_stkok        TCS
                STA     _fcc_fb
                INC     _fcc_fb
                LDA     #42
                STA     1,S   ; fccstk d=0 b=1
                STZ     _fcc_fpr0+2
                LDA     _fcc_fb
                CLC
                ADC     #0
                PEI     _fcc_fpr0+2
                PHA
                FGX2_FARCALL deref
                PLY
                PLY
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
