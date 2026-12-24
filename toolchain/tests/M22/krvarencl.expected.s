                FGX2_MODE 2
;---------------------------------------
; fcc 0.0 — generated from krvarencl.c
;---------------------------------------

                MX      %00
                FGX2_EXPORT main
main            ENT
main_stkok
                PEA     3
                LDA     #2
                PHA
                FGX2_FARCALL relay
                PLY
                PLY
                CMP     #235
                BNE     _krvarencl_L0
                LDA     #42
                RTL
_krvarencl_L0
                LDA     #1
                RTL
main_FRAMESIZE   EQU     0
main_STKGUARD    EQU     0
                FGX2_EXPORT relay
relay            ENT
relay_stkok
                PEA     5
                LDA     8+relay_FRAMESIZE,S   ; fccstk d=2 b=6 fs
                PHA
                LDA     8+relay_FRAMESIZE,S   ; fccstk d=4 b=4 fs
                PHA
                FGX2_FARCALL mix3
                PLY
                PLY
                PLY
                RTL
relay_FRAMESIZE   EQU     0
relay_STKGUARD    EQU     0
                FGX2_EXPORT mix3
mix3            ENT
mix3_stkok
                LDA     4+mix3_FRAMESIZE,S   ; fccstk d=0 b=4 fs
                STA     _fcc_tmp_b
                ASL
                CLC
                ADC     _fcc_tmp_b
                ASL
                ASL
                ASL
                CLC
                ADC     _fcc_tmp_b
                ASL
                ASL
                TAX
                LDA     6+mix3_FRAMESIZE,S   ; fccstk d=0 b=6 fs
                STA     _fcc_tmp_b
                ASL
                ASL
                CLC
                ADC     _fcc_tmp_b
                ASL
                STA     _fcc_tmp_b
                TXA
                CLC
                ADC     _fcc_tmp_b
                CLC
                ADC     8+mix3_FRAMESIZE,S   ; fccstk d=0 b=8 fs
                RTL
mix3_FRAMESIZE   EQU     0
mix3_STKGUARD    EQU     0
                FGX2_RELOC_COUNT 6
