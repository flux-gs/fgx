                FGX2_MODE 2
;---------------------------------------
; fcc 0.0 — generated from u_param.c
;---------------------------------------

                MX      %00
                FGX2_EXPORT big
big            ENT
big_stkok
                LDA     4+big_FRAMESIZE,S   ; fccstk d=0 b=4 fs
                TAX
                LDA     #20000
                STA     _fcc_tmp_b
                TXA
                JSR     _fcc_gtu16
                RTL
big_FRAMESIZE   EQU     0
big_STKGUARD    EQU     0
                FGX2_EXPORT main
main            ENT
                PEI     _fcc_fb
                TSC
main_stkok
                STA     _fcc_fb
                INC     _fcc_fb
                STZ     _fcc_long_hi
                LDA     #$9C40
                PHA
                FGX2_FARCALL big
                PLY
                TAY
                PLA
                STA     _fcc_fb
                TYA
                RTL
main_FRAMESIZE   EQU     0
main_STKGUARD    EQU     0
                FGX2_RELOC_COUNT 4
