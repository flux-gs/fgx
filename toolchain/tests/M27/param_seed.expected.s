                FGX2_MODE 2
;---------------------------------------
; fcc 0.0 — generated from param_seed.c
;---------------------------------------

                MX      %00
                FGX2_EXPORT p_sum
p_sum            ENT
                PHA
                PHA
p_sum_stkok
                LDA     4+p_sum_FRAMESIZE,S   ; fccstk d=0 b=4 fs
                STA     _fcc_img2
                STZ     _fcc_img1
                LDA     #0
                STA     _fcc_img0
_param_seed_L0
                LDAL    KFGX_YIELD_MIRROR
                BEQ     *+5
                JSR     _fcc_safepoint
                LDX     _fcc_img0
                LDA     _fcc_img2
                STA     _fcc_tmp_b
                TXA
                SEC
                SBC     _fcc_tmp_b
                BVC     _param_seed_L3
                EOR     #$8000
_param_seed_L3
                BPL     _param_seed_L2
                LDA     _fcc_img1
                CLC
                ADC     _fcc_img2
                STA     _fcc_img1
_param_seed_L1
                INC     _fcc_img0
                BRA     _param_seed_L0
_param_seed_L2
                LDA     _fcc_img1
                CLC
                ADC     _fcc_img2
                PLX
                PLX
                RTL
p_sum_FRAMESIZE   EQU     4
p_sum_STKGUARD    EQU     0
                FGX2_EXPORT main
main            ENT
                PEI     _fcc_fb
                TSC
main_stkok
                STA     _fcc_fb
                INC     _fcc_fb
                LDA     #6
                PHA
                FGX2_FARCALL p_sum
                PLY
                TAY
                PLA
                STA     _fcc_fb
                TYA
                RTL
main_FRAMESIZE   EQU     0
main_STKGUARD    EQU     0
                FGX2_RELOC_COUNT 4
