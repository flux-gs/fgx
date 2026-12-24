                FGX2_MODE 3
;---------------------------------------
; fcc 0.0 — generated from silent_fixes2.c
;---------------------------------------

                MX      %00
                FGX2_EXPORT main
main            ENT
                PEI     _fcc_fb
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
                STA     _fcc_fb
                INC     _fcc_fb
                LDA     #0
                STA     _fcc_img0
                PHA
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     #m
                STA     _fcc_fpr0
                PLA
                LDA     _fcc_fpr0
                STA     p
                LDA     _fcc_fpr0+2
                STA     p+2
                STA     _fcc_fpr0+2
                LDA     p
                INC
                INC
                CLC
                ADC     #54
                INC
                INC
                STA     _fcc_fpr0
                LDA     _fcc_fpr0+2
                STA     _fcc_img2
                LDA     _fcc_fpr0
                STA     _fcc_img1
                LDA     _fcc_img2
                STA     _fcc_ptr+2
                LDA     _fcc_img1
                PHA
                LDA     #2
                CLC
                ADC     1,S
                TAY
                PLA
                TYA
                TAY
                LDA     _fcc_ptr+2
                PHA
                TYA
                PHA
                LDA     #9
                TAY
                LDA     1,S
                STA     _fcc_ptr
                LDA     3,S
                STA     _fcc_ptr+2
                TYA
                SEP     #$20
                MX      %10
                STA     [_fcc_ptr]
                REP     #$20
                MX      %00
                PLA
                PLA
                TYA
                LDA     m+60
                AND     #$00FF
                CMP     #9
                BNE     _silent_fixes2_L0
                LDA     _fcc_img1
                PHA
                PHB
                PHB
                PLA
                STA     _fcc_fpr1+2
                LDA     #m+58
                STA     _fcc_fpr1
                PLA
                LDA     _fcc_img1
                CMP     _fcc_fpr1
                BNE     _silent_fixes2_L0
                SEP     #$20
                MX      %10
                LDA     _fcc_img2
                CMP     _fcc_fpr1+2
                REP     #$20
                MX      %00
                BNE     _silent_fixes2_L0
                LDA     _fcc_img0
                CLC
                ADC     #10
                STA     _fcc_img0
_silent_fixes2_L0
                LDA     p+2
                STA     _fcc_fpr0+2
                LDA     p
                INC
                INC
                CLC
                ADC     #54
                INC
                INC
                STA     _fcc_fpr0
                LDA     #2
                CLC
                ADC     _fcc_fpr0
                STA     _fcc_fpr0
                PHA
                PHB
                PHB
                PLA
                STA     _fcc_fpr1+2
                LDA     #m+60
                STA     _fcc_fpr1
                PLA
                LDA     _fcc_fpr0
                CMP     _fcc_fpr1
                BNE     _silent_fixes2_L1
                SEP     #$20
                MX      %10
                LDA     _fcc_fpr0+2
                CMP     _fcc_fpr1+2
                REP     #$20
                MX      %00
                BNE     _silent_fixes2_L1
                LDA     _fcc_img0
                CLC
                ADC     #10
                STA     _fcc_img0
_silent_fixes2_L1
                LDA     #40000
                STA     _fcc_img3
                TAY
                STZ     _fcc_img4
                TYA
                LDA     _fcc_img4
                STA     _fcc_long_hi
                LDA     _fcc_img3
                LDX     #40000
                STX     _fcc_long_b_lo
                LDX     #0
                STX     _fcc_long_b_hi
                CMP     _fcc_long_b_lo
                BNE     _silent_fixes2_L2
                LDA     _fcc_long_hi
                CMP     _fcc_long_b_hi
                BNE     _silent_fixes2_L2
                LDA     _fcc_img0
                CLC
                ADC     #11
                STA     _fcc_img0
_silent_fixes2_L2
                PEA     40000
                STZ     _fcc_long_hi
                STZ     _fcc_long_b_lo
                LDX     _fcc_long_hi
                STX     _fcc_long_b_hi
                PLA
                LDX     #0
                STX     _fcc_long_hi
                PEI     _fcc_long_hi
                PHA
                LDA     _fcc_long_b_lo
                LDX     _fcc_long_b_hi
                STX     _fcc_long_hi
                STA     _fcc_long_b_lo
                LDX     _fcc_long_hi
                STX     _fcc_long_b_hi
                PLA
                TAY
                PLA
                STA     _fcc_long_hi
                TYA
                JSR     _fcc_long_add
                STA     _fcc_img3
                TAY
                LDA     _fcc_long_hi
                STA     _fcc_img4
                TYA
                LDA     _fcc_img4
                STA     _fcc_long_hi
                LDA     _fcc_img3
                LDX     #0
                STX     _fcc_long_b_lo
                LDX     #0
                STX     _fcc_long_b_hi
                STA     _fcc_long_gts_tmp_lo
                LDA     _fcc_long_b_lo
                CMP     _fcc_long_gts_tmp_lo
                LDA     _fcc_long_b_hi
                SBC     _fcc_long_hi
                BVC     _silent_fixes2_L4
                EOR     #$8000
_silent_fixes2_L4
                BPL     _silent_fixes2_L3
                LDA     _fcc_img4
                STA     _fcc_long_hi
                LDA     _fcc_img3
                LDX     #40000
                STX     _fcc_long_b_lo
                LDX     #0
                STX     _fcc_long_b_hi
                CMP     _fcc_long_b_lo
                BNE     _silent_fixes2_L3
                LDA     _fcc_long_hi
                CMP     _fcc_long_b_hi
                BNE     _silent_fixes2_L3
                LDA     _fcc_img0
                TAX
                CLC
                ADC     #11
                STA     _fcc_img0
_silent_fixes2_L3
                LDA     _fcc_img0
                TAY
                TSC
                CLC
                ADC     #main_FRAMESIZE
                TCS
                PLA
                STA     _fcc_fb
                TYA
                RTL
main_FRAMESIZE   EQU     10
main_STKGUARD    EQU     0
                FGX2_RELOC_COUNT 2
