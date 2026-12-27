                FGX2_MODE 3
;---------------------------------------
; fcc 0.0 — generated from gstarinc.c
;---------------------------------------

                MX      %00
                FGX2_EXPORT test
test            ENT
test_stkok
                LDA     6+test_FRAMESIZE,S   ; fccstk d=0 b=6 fs
                STA     _fcc_ptr+2
                LDA     4+test_FRAMESIZE,S   ; fccstk d=0 b=4 fs
                STA     _fcc_tmp_b
                INC
                STA     4+test_FRAMESIZE,S   ; fccstk d=0 b=4 fs
                LDA     _fcc_tmp_b
                STA     _fcc_ptr
                LDA     [_fcc_ptr]
                AND     #$00FF
                RTL
test_FRAMESIZE   EQU     0
test_STKGUARD    EQU     0
                FGX2_EXPORT main
main            ENT
main_stkok
                LDA     g_msg+2
                STA     _fcc_fpr0+2
                LDA     g_msg
                PEI     _fcc_fpr0+2
                PHA
                FGX2_FARCALL test
                PLY
                PLY
                RTL
main_FRAMESIZE   EQU     0
main_STKGUARD    EQU     0
                FGX2_RELOC_COUNT 4
