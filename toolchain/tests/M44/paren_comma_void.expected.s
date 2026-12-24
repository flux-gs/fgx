                FGX2_MODE 3
;---------------------------------------
; fcc 0.0 — generated from paren_comma_void.c
;---------------------------------------

                MX      %00
                FGX2_EXPORT set
set            ENT
set_stkok
                LDA     4+set_FRAMESIZE,S   ; fccstk d=0 b=4 fs
                STA     g
                RTL
set_FRAMESIZE   EQU     0
set_STKGUARD    EQU     0
                FGX2_EXPORT main
main            ENT
                PHA
main_stkok
                LDA     #1
                STA     1,S   ; fccstk d=0 b=1
                LDA     #42
                PHA
                FGX2_FARCALL set
                PLY
                LDA     g
                PLX
                RTL
main_FRAMESIZE   EQU     2
main_STKGUARD    EQU     0
                FGX2_RELOC_COUNT 4
