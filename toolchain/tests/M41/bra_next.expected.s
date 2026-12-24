                FGX2_MODE 3
;---------------------------------------
; fcc 0.0 — generated from bra_next.c
;---------------------------------------

                MX      %00
                FGX2_EXPORT f
f            ENT
f_stkok
                LDA     4+f_FRAMESIZE,S   ; fccstk d=0 b=4 fs
                SEC
                SBC     6+f_FRAMESIZE,S   ; fccstk d=0 b=6 fs
                BVC     _bra_next_L1
                EOR     #$8000
_bra_next_L1
_bra_next_L0
                LDA     g
                RTL
f_FRAMESIZE   EQU     0
f_STKGUARD    EQU     0
                FGX2_EXPORT main
main            ENT
main_stkok
                PEA     1
                LDA     #2
                PHA
                FGX2_FARCALL f
                PLY
                PLY
                CMP     #42
                BEQ     _bra_next_L2
                LDA     #1
                RTL
_bra_next_L2
                PEA     2
                LDA     #1
                PHA
                FGX2_FARCALL f
                PLY
                PLY
                RTL
main_FRAMESIZE   EQU     0
main_STKGUARD    EQU     0
                FGX2_RELOC_COUNT 5
