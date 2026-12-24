                FGX2_MODE 2
;---------------------------------------
; fcc 0.0 — generated from bra_next.c
;---------------------------------------

                MX      %00
                FGX2_EXPORT f
f            ENT
                PEI     _fcc_fb
                TSC
f_stkok
                STA     _fcc_fb
                INC     _fcc_fb
                LDA     6+f_FRAMESIZE,S   ; fccstk d=0 b=6 fs
                SEC
                SBC     8+f_FRAMESIZE,S   ; fccstk d=0 b=8 fs
                BVC     _bra_next_L1
                EOR     #$8000
_bra_next_L1
_bra_next_L0
                LDA     g
                TAY
                PLA
                STA     _fcc_fb
                TYA
                RTL
f_FRAMESIZE   EQU     0
f_STKGUARD    EQU     0
                FGX2_EXPORT main
main            ENT
                PEI     _fcc_fb
                TSC
main_stkok
                STA     _fcc_fb
                INC     _fcc_fb
                PEA     1
                LDA     #2
                PHA
                FGX2_FARCALL f
                PLY
                PLY
                CMP     #42
                BEQ     _bra_next_L2
                LDA     #1
                TAY
                PLA
                STA     _fcc_fb
                TYA
                RTL
_bra_next_L2
                PEA     2
                LDA     #1
                PHA
                FGX2_FARCALL f
                PLY
                PLY
                TAY
                PLA
                STA     _fcc_fb
                TYA
                RTL
main_FRAMESIZE   EQU     0
main_STKGUARD    EQU     0
                FGX2_RELOC_COUNT 5
