                FGX2_MODE 3
;---------------------------------------
; fcc 0.0 — generated from pp_macro_call.c
;---------------------------------------

                MX      %00
                FGX2_EXPORT add
add            ENT
add_stkok
                LDA     g_acc
                CLC
                ADC     4+add_FRAMESIZE,S   ; fccstk d=0 b=4 fs
                STA     g_acc
                RTL
add_FRAMESIZE   EQU     0
add_STKGUARD    EQU     0
                FGX2_EXPORT main
main            ENT
main_stkok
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
                RTL
main_FRAMESIZE   EQU     0
main_STKGUARD    EQU     0
                FGX2_RELOC_COUNT 6
