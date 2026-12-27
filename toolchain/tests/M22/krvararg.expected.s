                FGX2_MODE 3
;---------------------------------------
; fcc 0.0 — generated from krvararg.c
;---------------------------------------

                MX      %00
                FGX2_EXPORT main
main            ENT
main_stkok
                PEA     99
                LDA     #42
                PHA
                FGX2_FARCALL knr
                PLY
                PLY
                RTL
main_FRAMESIZE   EQU     0
main_STKGUARD    EQU     0
                FGX2_EXPORT knr
knr            ENT
knr_stkok
                LDA     4+knr_FRAMESIZE,S   ; fccstk d=0 b=4 fs
                CMP     #42
                BNE     _krvararg_L0
                LDA     6+knr_FRAMESIZE,S   ; fccstk d=0 b=6 fs
                CMP     #99
                BNE     _krvararg_L0
                LDA     #42
                RTL
_krvararg_L0
                LDA     #1
                RTL
knr_FRAMESIZE   EQU     0
knr_STKGUARD    EQU     0
                FGX2_RELOC_COUNT 4
