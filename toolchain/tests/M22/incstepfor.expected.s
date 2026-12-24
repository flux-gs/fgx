                FGX2_MODE 2
;---------------------------------------
; fcc 0.0 — generated from incstepfor.c
;---------------------------------------

                MX      %00
                FGX2_EXPORT sumto
sumto            ENT
                PHA
                PHA
sumto_stkok
                LDA     4+sumto_FRAMESIZE,S   ; fccstk d=0 b=4 fs
                STA     _fcc_img2
                STZ     _fcc_img1
                LDA     #1
                STA     _fcc_img0
_incstepfor_L0
                LDAL    KFGX_YIELD_MIRROR
                BEQ     *+5
                JSR     _fcc_safepoint
                LDA     _fcc_img0
                STA     _fcc_tmp_b
                LDA     _fcc_img2
                SEC
                SBC     _fcc_tmp_b
                BVC     _incstepfor_L3
                EOR     #$8000
_incstepfor_L3
                BMI     _incstepfor_L2
                LDA     _fcc_img1
                CLC
                ADC     _fcc_img0
                STA     _fcc_img1
_incstepfor_L1
                LDA     _fcc_img0
                TAX
                CLC
                ADC     #1
                STA     _fcc_img0
                BRA     _incstepfor_L0
_incstepfor_L2
                LDA     _fcc_img1
                PLX
                PLX
                RTL
sumto_FRAMESIZE   EQU     4
sumto_STKGUARD    EQU     0
                FGX2_EXPORT main
main            ENT
                PEI     _fcc_fb
                TSC
main_stkok
                STA     _fcc_fb
                INC     _fcc_fb
                LDA     #5
                PHA
                FGX2_FARCALL sumto
                PLY
                CMP     #15
                BEQ     _incstepfor_L4
                LDA     #1
                TAY
                PLA
                STA     _fcc_fb
                TYA
                RTL
_incstepfor_L4
                LDA     #10
                PHA
                FGX2_FARCALL sumto
                PLY
                CMP     #55
                BEQ     _incstepfor_L5
                LDA     #2
                TAY
                PLA
                STA     _fcc_fb
                TYA
                RTL
_incstepfor_L5
                LDA     #42
                TAY
                PLA
                STA     _fcc_fb
                TYA
                RTL
main_FRAMESIZE   EQU     0
main_STKGUARD    EQU     0
                FGX2_RELOC_COUNT 5
