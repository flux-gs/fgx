                FGX2_MODE 2
;---------------------------------------
; fcc 0.0 — generated from cond_mul.c
;---------------------------------------

                MX      %00
                FGX2_EXPORT main
main            ENT
                TSC
                SEC
                SBC     #main_FRAMESIZE
                DO      main_STKGUARD
                BCC     main_stkovf
                CMP     _fcc_stkfloor
                BCS     main_stkok
main_stkovf       JMP     _fcc_stkoflow
                FIN
main_stkok        TCS
                LDA     #6
                STA     _fcc_img0
                LDA     #7
                STA     _fcc_img1
                LDX     _fcc_img0
                LDA     _fcc_img1
                STA     _fcc_tmp_b
                TXA
                SEC
                SBC     _fcc_tmp_b
                BVC     _cond_mul_L1
                EOR     #$8000
_cond_mul_L1
                BPL     _cond_mul_L0
                LDX     _fcc_img0
                LDA     _fcc_img1
                STA     _fcc_tmp_b
                TXA
                JSR     _fcc_mul16
                STA     _fcc_img2
                BRA     _cond_mul_L2
_cond_mul_L0
                LDA     #0
                STA     _fcc_img2
_cond_mul_L2
                LDA     _fcc_img2
                TAY
                TSC
                CLC
                ADC     #main_FRAMESIZE
                TCS
                TYA
                RTL
main_FRAMESIZE   EQU     6
main_STKGUARD    EQU     0
                FGX2_RELOC_COUNT 2
