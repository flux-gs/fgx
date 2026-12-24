                FGX2_MODE 2
;---------------------------------------
; fcc 0.0 — generated from divmod_const.c
;---------------------------------------

                MX      %00
                FGX2_EXPORT p2
p2            ENT
                PEI     _fcc_fb
                TSC
p2_stkok
                STA     _fcc_fb
                INC     _fcc_fb
                LDA     6+p2_FRAMESIZE,S   ; fccstk d=0 b=6 fs
                LSR
                LSR
                PHA
                LDA     8+p2_FRAMESIZE,S   ; fccstk d=2 b=6 fs
                AND     #7
                STA     _fcc_tmp_b
                PLA
                CLC
                ADC     _fcc_tmp_b
                TAY
                PLA
                STA     _fcc_fb
                TYA
                RTL
p2_FRAMESIZE   EQU     0
p2_STKGUARD    EQU     0
                FGX2_EXPORT np
np            ENT
np_stkok
                LDA     4+np_FRAMESIZE,S   ; fccstk d=0 b=4 fs
                LDX     #3
                STX     _fcc_tmp_b
                JSR     _fcc_divu16
                PHA
                LDA     6+np_FRAMESIZE,S   ; fccstk d=2 b=4 fs
                LDX     #5
                STX     _fcc_tmp_b
                JSR     _fcc_modu16
                STA     _fcc_tmp_b
                PLA
                CLC
                ADC     _fcc_tmp_b
                RTL
np_FRAMESIZE   EQU     0
np_STKGUARD    EQU     0
                FGX2_EXPORT main
main            ENT
                PEI     _fcc_fb
                TSC
main_stkok
                STA     _fcc_fb
                INC     _fcc_fb
                LDA     #37
                PHA
                FGX2_FARCALL p2
                PLY
                PHA
                LDA     #37
                PHA
                FGX2_FARCALL np
                PLY
                STA     _fcc_tmp_b
                PLA
                CLC
                ADC     _fcc_tmp_b
                TAY
                PLA
                STA     _fcc_fb
                TYA
                RTL
main_FRAMESIZE   EQU     0
main_STKGUARD    EQU     0
                FGX2_RELOC_COUNT 6
