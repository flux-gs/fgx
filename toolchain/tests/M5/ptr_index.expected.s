                FGX2_MODE 2
;---------------------------------------
; fcc 0.0 — generated from ptr_index.c
;---------------------------------------

                MX      %00
                FGX2_EXPORT peek
peek            ENT
                PEI     _fcc_fb
                TSC
peek_stkok
                STA     _fcc_fb
                INC     _fcc_fb
                LDA     8+peek_FRAMESIZE,S   ; fccstk d=0 b=8 fs
                STA     _fcc_ptr+2
                LDA     6+peek_FRAMESIZE,S   ; fccstk d=0 b=6 fs
                PHA
                LDA     #0
                CLC
                ADC     1,S
                STA     _fcc_ptr
                PLA
                LDA     [_fcc_ptr]
                TAY
                PLA
                STA     _fcc_fb
                TYA
                RTL
peek_FRAMESIZE   EQU     0
peek_STKGUARD    EQU     0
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
                FGX2_FARCALL peek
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
