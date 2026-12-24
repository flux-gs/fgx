                FGX2_MODE 2
;---------------------------------------
; fcc 0.0 — generated from krvararg.c
;---------------------------------------

                MX      %00
                FGX2_EXPORT main
main            ENT
                PEI     _fcc_fb
                TSC
main_stkok
                STA     _fcc_fb
                INC     _fcc_fb
                PEA     99
                LDA     #42
                PHA
                FGX2_FARCALL knr
                PLY
                PLY
                TAY
                PLA
                STA     _fcc_fb
                TYA
                RTL
main_FRAMESIZE   EQU     0
main_STKGUARD    EQU     0
                FGX2_EXPORT knr
knr            ENT
                PEI     _fcc_fb
                TSC
knr_stkok
                STA     _fcc_fb
                INC     _fcc_fb
                LDA     6+knr_FRAMESIZE,S   ; fccstk d=0 b=6 fs
                CMP     #42
                BNE     _krvararg_L0
                LDA     8+knr_FRAMESIZE,S   ; fccstk d=0 b=8 fs
                CMP     #99
                BNE     _krvararg_L0
                LDA     #42
                TAY
                PLA
                STA     _fcc_fb
                TYA
                RTL
_krvararg_L0
                LDA     #1
                TAY
                PLA
                STA     _fcc_fb
                TYA
                RTL
knr_FRAMESIZE   EQU     0
knr_STKGUARD    EQU     0
                FGX2_RELOC_COUNT 4
