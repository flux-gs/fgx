                FGX2_MODE 2
;---------------------------------------
; fcc 0.0 — generated from explicit_schar.c
;---------------------------------------

                MX      %00
                FGX2_EXPORT _explicit_schar_brightness_test
_explicit_schar_brightness_test            ENT
                PEI     _fcc_fb
                TSC
                DO      _explicit_schar_brightness_test_STKGUARD
                BCC     _explicit_schar_brightness_test_stkovf
                CMP     _fcc_stkfloor
                BCS     _explicit_schar_brightness_test_stkok
_explicit_schar_brightness_test_stkovf       JMP     _fcc_stkoflow
                FIN
_explicit_schar_brightness_test_stkok
                STA     _fcc_fb
                INC     _fcc_fb
                DO      6+_explicit_schar_brightness_test_FRAMESIZE/256
                TSC
                CLC
                ADC     #6+_explicit_schar_brightness_test_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     6+_explicit_schar_brightness_test_FRAMESIZE,S   ; fccstk d=0 b=6 fs
                FIN
                AND     #$00FF
                JSR     _fcc_sx8
                PHA
                LDA     #$FF9D
                STA     _fcc_tmp_b
                PLA
                JSR     _fcc_ne16
                PHA
                DO      10+_explicit_schar_brightness_test_FRAMESIZE/256
                TSC
                CLC
                ADC     #10+_explicit_schar_brightness_test_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     10+_explicit_schar_brightness_test_FRAMESIZE,S   ; fccstk d=2 b=8 fs
                FIN
                AND     #$00FF
                JSR     _fcc_sx8
                PHA
                LDA     #$FF9D
                STA     _fcc_tmp_b
                PLA
                JSR     _fcc_ne16
                ASL
                STA     _fcc_tmp_b
                PLA
                CLC
                ADC     _fcc_tmp_b
                TAY
                PLA
                STA     _fcc_fb
                TYA
                RTL
_explicit_schar_brightness_test_FRAMESIZE   EQU     0
_explicit_schar_brightness_test_STKGUARD    EQU     0
                FGX2_EXPORT main
main            ENT
                PEI     _fcc_fb
                PEI     _fcc_img16
                TSC
                SEC
                SBC     #main_FRAMESIZE-2
                DO      main_STKGUARD
                BCC     main_stkovf
                CMP     _fcc_stkfloor
                BCS     main_stkok
main_stkovf       JMP     _fcc_stkoflow
                FIN
main_stkok        TCS
                STA     _fcc_fb
                INC     _fcc_fb
                PHA
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     #sc
                STA     _fcc_fpr0
                PLA
                LDA     _fcc_fpr0+2
                STA     7,S   ; fccstk d=0 b=7
                LDA     _fcc_fpr0
                STA     5,S   ; fccstk d=0 b=5
                LDA     lb
                AND     #$00FF
                JSR     _fcc_sx8
                CMP     #$FF9D
                BEQ     _explicit_schar_L0
                LDA     #1
                TAY
                TSC
                CLC
                ADC     #main_FRAMESIZE-2
                TCS
                BRL     main_bandx
_explicit_schar_L0
                LDA     lb
                AND     #$00FF
                JSR     _fcc_sx8
                PHA
                LDA     #$FF9D
                PHA
                FGX2_FARCALL _explicit_schar_brightness_test
                PLY
                PLY
                CMP     #0
                BEQ     _explicit_schar_L1
                LDA     #2
                TAY
                TSC
                CLC
                ADC     #main_FRAMESIZE-2
                TCS
                BRL     main_bandx
_explicit_schar_L1
                SEP     #$20
                MX      %10
                STZ     lb
                REP     #$20
                MX      %00
                LDA     #$FFFF
                SEP     #$20
                MX      %10
                STA     chg
                REP     #$20
                MX      %00
                LDA     lb
                AND     #$00FF
                PHA
                LDA     chg
                AND     #$00FF
                JSR     _fcc_sx8
                STA     _fcc_tmp_b
                PLA
                CLC
                ADC     _fcc_tmp_b
                SEP     #$20
                MX      %10
                STA     lb
                REP     #$20
                MX      %00
                LDA     lb
                AND     #$00FF
                JSR     _fcc_sx8
                CMP     #$FFFF
                BEQ     _explicit_schar_L2
                LDA     #3
                TAY
                TSC
                CLC
                ADC     #main_FRAMESIZE-2
                TCS
                BRL     main_bandx
_explicit_schar_L2
                LDA     #$FFF1
                SEP     #$20
                MX      %10
                STA     lb
                REP     #$20
                MX      %00
                LDA     lb
                AND     #$00FF
                JSR     _fcc_sx8
                SEC
                SBC     #$FFF2
                BVC     _explicit_schar_L4
                EOR     #$8000
_explicit_schar_L4
                BMI     _explicit_schar_L3
                LDA     #4
                TAY
                TSC
                CLC
                ADC     #main_FRAMESIZE-2
                TCS
                BRL     main_bandx
_explicit_schar_L3
                LDX     #0
                LDA:    sc,X
                AND     #$00FF
                JSR     _fcc_sx8
                CMP     #$FFFF
                BNE     _explicit_schar_L6
                LDX     #2
                LDA:    sc,X
                AND     #$00FF
                JSR     _fcc_sx8
                CMP     #$FF80
                BNE     _explicit_schar_L6
                LDX     #1
                LDA:    sc,X
                AND     #$00FF
                JSR     _fcc_sx8
                TAX
                CMP     #127
                BEQ     _explicit_schar_L5
_explicit_schar_L6
                LDA     #5
                TAY
                TSC
                CLC
                ADC     #main_FRAMESIZE-2
                TCS
                BRL     main_bandx
_explicit_schar_L5
                LDA     5,S   ; fccstk d=0 b=5
                STA     _fcc_ptr
                LDA     7,S   ; fccstk d=0 b=7
                STA     _fcc_ptr+2
                LDA     [_fcc_ptr]
                AND     #$00FF
                JSR     _fcc_sx8
                CMP     #0
                BMI     _explicit_schar_L7
                LDA     #6
                TAY
                TSC
                CLC
                ADC     #main_FRAMESIZE-2
                TCS
                BRL     main_bandx
_explicit_schar_L7
                LDA     s+0
                AND     #$00FF
                JSR     _fcc_sx8
                CMP     #$FFFD
                BEQ     _explicit_schar_L8
                LDA     #7
                TAY
                TSC
                CLC
                ADC     #main_FRAMESIZE-2
                TCS
                BRL     main_bandx
_explicit_schar_L8
                LDA     #255
                STA     1,S   ; fccstk d=0 b=1
                AND     #$00FF
                JSR     _fcc_sx8
                CMP     #$FFFF
                BEQ     _explicit_schar_L9
                LDA     #8
                TAY
                TSC
                CLC
                ADC     #main_FRAMESIZE-2
                TCS
                BRL     main_bandx
_explicit_schar_L9
                LDA     #200
                AND     #$00FF
                JSR     _fcc_sx8
                CMP     #$FFC8
                BEQ     _explicit_schar_L10
                LDA     #9
                TAY
                TSC
                CLC
                ADC     #main_FRAMESIZE-2
                TCS
                BRL     main_bandx
_explicit_schar_L10
                LDA     plain
                AND     #$00FF
                TAX
                CMP     #240
                BNE     _explicit_schar_L12
                LDA     plain
                AND     #$00FF
                BPL     _explicit_schar_L11
_explicit_schar_L12
                LDA     #10
                TAY
                TSC
                CLC
                ADC     #main_FRAMESIZE-2
                TCS
                BRL     main_bandx
_explicit_schar_L11
                LDX     #0
                LDA:    str,X
                AND     #$00FF
                TAX
                CMP     #128
                BEQ     _explicit_schar_L13
                LDA     #11
                TAY
                TSC
                CLC
                ADC     #main_FRAMESIZE-2
                TCS
                BRL     main_bandx
_explicit_schar_L13
                LDA     #255
                STA     3,S   ; fccstk d=0 b=3
                AND     #$00FF
                TAX
                CMP     #255
                BEQ     _explicit_schar_L14
                LDA     #12
                TAY
                TSC
                CLC
                ADC     #main_FRAMESIZE-2
                TCS
                BRL     main_bandx
_explicit_schar_L14
                LDA     #200
                AND     #$00FF
                TAX
                CMP     #200
                BEQ     _explicit_schar_L15
                LDA     #13
                TAY
                TSC
                CLC
                ADC     #main_FRAMESIZE-2
                TCS
                BRA     main_bandx
_explicit_schar_L15
                LDA     s+1
                AND     #$00FF
                TAX
                CMP     #224
                BEQ     _explicit_schar_L16
                LDA     #14
                TAY
                TSC
                CLC
                ADC     #main_FRAMESIZE-2
                TCS
                BRA     main_bandx
_explicit_schar_L16
                LDA     u
                AND     #$00FF
                TAX
                CMP     #240
                BEQ     _explicit_schar_L17
                LDA     #15
                TAY
                TSC
                CLC
                ADC     #main_FRAMESIZE-2
                TCS
                BRA     main_bandx
_explicit_schar_L17
                LDA     #250
                AND     #$00FF
                STA     _fcc_img16
_explicit_schar_L18
                LDAL    KFGX_YIELD_MIRROR
                BEQ     *+5
                JSR     _fcc_safepoint
                LDA     _fcc_img16
                AND     #$00FF
                PHA
                LDA     #252
                AND     #$00FF
                STA     _fcc_tmp_b
                PLA
                CMP     _fcc_tmp_b
                BEQ     _explicit_schar_L20
                LDA     _fcc_img16
                AND     #$00FF
                CMP     #0
                BPL     _explicit_schar_L21
                LDA     #16
                TAY
                TSC
                CLC
                ADC     #main_FRAMESIZE-2
                TCS
                BRA     main_bandx
_explicit_schar_L21
_explicit_schar_L19
                INC     _fcc_img16
                BRA     _explicit_schar_L18
_explicit_schar_L20
                LDA     #42
                TAY
                TSC
                CLC
                ADC     #main_FRAMESIZE-2
                TCS
main_bandx
                PLA
                STA     _fcc_img16
                PLA
                STA     _fcc_fb
                TYA
                RTL
main_FRAMESIZE   EQU     12
main_STKGUARD    EQU     0
                FGX2_RELOC_COUNT 4
