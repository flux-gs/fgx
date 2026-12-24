                FGX2_MODE 2
;---------------------------------------
; fcc 0.0 — generated from pp_macro_call.c
;---------------------------------------

                MX      %00
                FGX2_EXPORT add
add            ENT
                PEI     _fcc_fb
                TSC
add_stkok
                STA     _fcc_fb
                INC     _fcc_fb
                LDA     g_acc
                CLC
                ADC     6+add_FRAMESIZE,S   ; fccstk d=0 b=6 fs
                STA     g_acc
                TAY
                PLA
                STA     _fcc_fb
                TYA
                RTL
add_FRAMESIZE   EQU     0
add_STKGUARD    EQU     0
                FGX2_EXPORT main
main            ENT
                PEI     _fcc_fb
                TSC
main_stkok
                STA     _fcc_fb
                INC     _fcc_fb
                STZ     g_acc
                LDA     #40
                PHA
                FGX2_FARCALL add
                PLY
                LDA     #1
                PHA
                FGX2_FARCALL add
                PLY
                LDA     #1
                PHA
                FGX2_FARCALL add
                PLY
                LDA     g_acc
                TAY
                PLA
                STA     _fcc_fb
                TYA
                RTL
main_FRAMESIZE   EQU     0
main_STKGUARD    EQU     0
                FGX2_RELOC_COUNT 6
