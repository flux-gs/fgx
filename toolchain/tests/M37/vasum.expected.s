                FGX2_MODE 2
;---------------------------------------
; fcc 0.0 — generated from vasum.c
;---------------------------------------

                MX      %00
                FGX2_EXPORT vsum
vsum            ENT
                TSC
                SEC
                SBC     #vsum_FRAMESIZE
vsum_stkok        TCS
                LDA     #0
                STA     _fcc_img0
                STZ     _fcc_ptr+2
                TSC
                CLC
                ADC     #4+vsum_FRAMESIZE
                STA     _fcc_fpr0
                SEP     #$20
                MX      %10
                LDA     _fcc_ptr+2
                STA     _fcc_fpr0+2
                REP     #$20
                MX      %00
                LDA     #2
                TAX
                INC
                AND     #65534
                CLC
                ADC     _fcc_fpr0
                STA     _fcc_fpr0
                LDA     _fcc_fpr0+2
                STA     _fcc_img2
                LDA     _fcc_fpr0
                STA     _fcc_img1
_vasum_L0
                LDAL    KFGX_YIELD_MIRROR
                BEQ     *+5
                JSR     _fcc_safepoint
                LDA     4+vsum_FRAMESIZE,S   ; fccstk d=0 b=4 fs
                STA     _fcc_tmp_b
                DEC
                STA     4+vsum_FRAMESIZE,S   ; fccstk d=0 b=4 fs
                LDA     _fcc_tmp_b
                BMI     _vasum_L1
                BEQ     _vasum_L1
_vasum_L2
                LDA     _fcc_img0
                PHA
                LDA     _fcc_img2
                STA     _fcc_fpr0+2
                LDA     _fcc_img1
                STA     _fcc_fpr0
                LDA     #2
                INC
                AND     #65534
                CLC
                ADC     _fcc_fpr0
                STA     _fcc_fpr0
                LDA     _fcc_fpr0+2
                STA     _fcc_img2
                LDA     _fcc_fpr0
                STA     _fcc_img1
                LDA     #2
                TAX
                INC
                AND     #65534
                STA     _fcc_tmp_b
                LDA     _fcc_fpr0
                SEC
                SBC     _fcc_tmp_b
                STA     _fcc_fpr0
                LDA     [_fcc_fpr0]
                STA     _fcc_tmp_b
                PLA
                CLC
                ADC     _fcc_tmp_b
                STA     _fcc_img0
                BRA     _vasum_L0
_vasum_L1
                LDA     _fcc_img2
                STA     _fcc_fpr0+2
                LDA     _fcc_img1
                STA     _fcc_fpr0
                LDA     #4
                INC
                AND     #65534
                CLC
                ADC     _fcc_fpr0
                STA     _fcc_fpr0
                LDA     _fcc_fpr0+2
                STA     _fcc_img2
                LDA     _fcc_fpr0
                STA     _fcc_img1
                LDA     #4
                INC
                AND     #65534
                STA     _fcc_tmp_b
                LDA     _fcc_fpr0
                SEC
                SBC     _fcc_tmp_b
                STA     _fcc_fpr0
                LDY     #2
                LDA     [_fcc_fpr0],Y
                STA     _fcc_long_hi
                LDA     [_fcc_fpr0]
                STA     _fcc_img5
                TAY
                LDA     _fcc_long_hi
                STA     _fcc_img6
                TYA
                LDA     _fcc_img2
                STA     _fcc_fpr0+2
                LDA     _fcc_img1
                STA     _fcc_fpr0
                LDA     #4
                INC
                AND     #65534
                CLC
                ADC     _fcc_fpr0
                STA     _fcc_fpr0
                LDA     _fcc_fpr0+2
                STA     _fcc_img2
                LDA     _fcc_fpr0
                STA     _fcc_img1
                LDA     #4
                INC
                AND     #65534
                STA     _fcc_tmp_b
                LDA     _fcc_fpr0
                SEC
                SBC     _fcc_tmp_b
                STA     _fcc_fpr0
                LDA     [_fcc_fpr0]
                PHA
                LDY     #2
                LDA     [_fcc_fpr0],Y
                STA     _fcc_fpr0+2
                PLA
                STA     _fcc_fpr0
                LDA     _fcc_fpr0+2
                STA     _fcc_img4
                LDA     _fcc_fpr0
                STA     _fcc_img3
                LDA     _fcc_img0
                PHA
                LDA     _fcc_img6
                STA     _fcc_long_hi
                LDA     _fcc_long_hi
                LDX     #0
                CMP     #$8000
                BCC     _vasum_L3
                LDX     #$FFFF
_vasum_L3
                STX     _fcc_long_hi
                STA     _fcc_tmp_b
                PLA
                CLC
                ADC     _fcc_tmp_b
                STA     _fcc_img0
                LDA     _fcc_img4
                STA     _fcc_ptr+2
                LDA     _fcc_img3
                PHA
                LDA     #0
                CLC
                ADC     1,S
                STA     _fcc_ptr
                PLA
                LDA     [_fcc_ptr]
                AND     #$00FF
                CMP     #90
                BNE     _vasum_L4
                LDA     _fcc_img0
                INC
                INC
                STA     _fcc_img0
_vasum_L4
                STZ     _fcc_fpr0
                STZ     _fcc_fpr0+2
                LDA     _fcc_fpr0+2
                STA     _fcc_img2
                LDA     _fcc_fpr0
                STA     _fcc_img1
                LDA     _fcc_img0
                TAY
                TSC
                CLC
                ADC     #vsum_FRAMESIZE
                TCS
                TYA
                RTL
vsum_FRAMESIZE   EQU     14
vsum_STKGUARD    EQU     0
                FGX2_EXPORT main
main            ENT
                PEI     _fcc_fb
                TSC
main_stkok
                STA     _fcc_fb
                INC     _fcc_fb
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     #_vasum_S0
                PEI     _fcc_fpr0+2
                PHA
                LDA     #$0005
                STA     _fcc_long_hi
                LDA     #$0000
                PEI     _fcc_long_hi
                PHA
                PEA     12
                PEA     11
                PEA     12
                LDA     #3
                PHA
                FGX2_FARCALL vsum
                TAY
                TSC
                CLC
                ADC     #16
                TCS
                TYA
                TAY
                PLA
                STA     _fcc_fb
                TYA
                RTL
main_FRAMESIZE   EQU     0
main_STKGUARD    EQU     0
                FGX2_RELOC_COUNT 4
