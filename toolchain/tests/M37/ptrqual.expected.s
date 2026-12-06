                FGX2_MODE 2
;---------------------------------------
; fcc 0.0 — generated from ptrqual.c
;---------------------------------------

                MX      %00
                FGX2_EXPORT _ptrqual_take
_ptrqual_take            ENT
                PEI     _fcc_fb
                TSC
                SEC
                SBC     #_ptrqual_take_FRAMESIZE
                DO      _ptrqual_take_STKGUARD
                BCC     _ptrqual_take_stkovf
                CMP     _fcc_stkfloor
                BCS     _ptrqual_take_stkok
_ptrqual_take_stkovf       JMP     _fcc_stkoflow
                FIN
_ptrqual_take_stkok        TCS
                STA     _fcc_fb
                INC     _fcc_fb
                DO      8+_ptrqual_take_FRAMESIZE/256
                TSC
                CLC
                ADC     #8+_ptrqual_take_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     8+_ptrqual_take_FRAMESIZE,S   ; fccstk d=0 b=8 fs
                FIN
                STA     _fcc_ptr+2
                DO      6+_ptrqual_take_FRAMESIZE/256
                TSC
                CLC
                ADC     #6+_ptrqual_take_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     6+_ptrqual_take_FRAMESIZE,S   ; fccstk d=0 b=6 fs
                FIN
                PHA
                LDA     #1
                CLC
                ADC     1,S
                STA     _fcc_ptr
                PLA
                LDA     [_fcc_ptr]
                AND     #$00FF
                PHA
                DO      12+_ptrqual_take_FRAMESIZE/256
                TSC
                CLC
                ADC     #12+_ptrqual_take_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     12+_ptrqual_take_FRAMESIZE,S   ; fccstk d=2 b=10 fs
                FIN
                STA     _fcc_ptr
                DO      14+_ptrqual_take_FRAMESIZE/256
                TSC
                CLC
                ADC     #14+_ptrqual_take_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     14+_ptrqual_take_FRAMESIZE,S   ; fccstk d=2 b=12 fs
                FIN
                STA     _fcc_ptr+2
                LDA     [_fcc_ptr]
                STA     _fcc_tmp_b
                PLA
                CLC
                ADC     _fcc_tmp_b
                TAY
                TSC
                CLC
                ADC     #_ptrqual_take_FRAMESIZE
                TCS
                PLA
                STA     _fcc_fb
                TYA
                RTL
_ptrqual_take_FRAMESIZE   EQU     0
_ptrqual_take_STKGUARD    EQU     0
                FGX2_EXPORT _ptrqual_deep
_ptrqual_deep            ENT
                PEI     _fcc_fb
                TSC
                SEC
                SBC     #_ptrqual_deep_FRAMESIZE
                DO      _ptrqual_deep_STKGUARD
                BCC     _ptrqual_deep_stkovf
                CMP     _fcc_stkfloor
                BCS     _ptrqual_deep_stkok
_ptrqual_deep_stkovf       JMP     _fcc_stkoflow
                FIN
_ptrqual_deep_stkok        TCS
                STA     _fcc_fb
                INC     _fcc_fb
                DO      6+_ptrqual_deep_FRAMESIZE/256
                TSC
                CLC
                ADC     #6+_ptrqual_deep_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     6+_ptrqual_deep_FRAMESIZE,S   ; fccstk d=0 b=6 fs
                FIN
                STA     _fcc_ptr
                DO      8+_ptrqual_deep_FRAMESIZE/256
                TSC
                CLC
                ADC     #8+_ptrqual_deep_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     8+_ptrqual_deep_FRAMESIZE,S   ; fccstk d=0 b=8 fs
                FIN
                STA     _fcc_ptr+2
                LDA     [_fcc_ptr]
                PHA
                SEP     #$20
                MX      %10
                LDY     #2
                LDA     [_fcc_ptr],Y
                STA     _fcc_ptr+2
                REP     #$20
                MX      %00
                PLA
                STA     _fcc_fpr0
                SEP     #$20
                MX      %10
                LDA     _fcc_ptr+2
                STA     _fcc_fpr0+2
                REP     #$20
                MX      %00
                LDA     [_fcc_fpr0]
                PHA
                LDY     #2
                LDA     [_fcc_fpr0],Y
                STA     _fcc_fpr0+2
                PLA
                STA     _fcc_fpr0
                LDA     [_fcc_fpr0]
                AND     #$00FF
                TAY
                TSC
                CLC
                ADC     #_ptrqual_deep_FRAMESIZE
                TCS
                PLA
                STA     _fcc_fb
                TYA
                RTL
_ptrqual_deep_FRAMESIZE   EQU     0
_ptrqual_deep_STKGUARD    EQU     0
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
                STA     1,S   ; fccstk d=0 b=1
                PHA
                SEP     #$20
                MX      %10
                PHB
                PLA
                STA     _fcc_fpr0+2
                REP     #$20
                MX      %00
                LDA     #buf
                STA     _fcc_fpr0
                PLA
                LDA     _fcc_fpr0+2
                STA     5,S   ; fccstk d=0 b=5
                LDA     _fcc_fpr0
                STA     3,S   ; fccstk d=0 b=3
                SEP     #$20
                MX      %10
                LDA     #0
                STA     _fcc_fpr0+2
                REP     #$20
                MX      %00
                LDA     _fcc_fb
                INC
                INC
                STA     _fcc_fpr0
                LDA     _fcc_fpr0+2
                STA     9,S   ; fccstk d=0 b=9
                LDA     _fcc_fpr0
                STA     7,S   ; fccstk d=0 b=7
                PHA
                SEP     #$20
                MX      %10
                PHB
                PLA
                STA     _fcc_fpr0+2
                REP     #$20
                MX      %00
                LDA     #buf
                STA     _fcc_fpr0
                PLA
                LDA     _fcc_fpr0+2
                STA     13,S   ; fccstk d=0 b=13
                LDA     _fcc_fpr0
                STA     11,S   ; fccstk d=0 b=11
                SEP     #$20
                MX      %10
                LDA     #0
                STA     _fcc_fpr0+2
                REP     #$20
                MX      %00
                LDA     _fcc_fb
                INC
                INC
                STA     _fcc_fpr0
                LDA     _fcc_fpr0+2
                STA     17,S   ; fccstk d=0 b=17
                LDA     _fcc_fpr0
                STA     15,S   ; fccstk d=0 b=15
                PHA
                SEP     #$20
                MX      %10
                PHB
                PLA
                STA     _fcc_fpr0+2
                REP     #$20
                MX      %00
                LDA     #buf
                STA     _fcc_fpr0
                PLA
                LDA     _fcc_fpr0+2
                STA     21,S   ; fccstk d=0 b=21
                LDA     _fcc_fpr0
                STA     19,S   ; fccstk d=0 b=19
                PHA
                SEP     #$20
                MX      %10
                PHB
                PLA
                STA     _fcc_fpr0+2
                REP     #$20
                MX      %00
                LDA     #i
                STA     _fcc_fpr0
                PLA
                LDA     _fcc_fpr0+2
                STA     25,S   ; fccstk d=0 b=25
                LDA     _fcc_fpr0
                STA     23,S   ; fccstk d=0 b=23
                SEP     #$20
                MX      %10
                LDA     cpi+2
                STA     _fcc_fpr0+2
                REP     #$20
                MX      %00
                LDA     cpi
                STA     _fcc_fpr0
                LDA     [_fcc_fpr0]
                TAX
                CMP     #7
                BNE     _ptrqual_L0
                LDA     1,S   ; fccstk d=0 b=1
                TAX
                CLC
                ADC     #6
                STA     1,S   ; fccstk d=0 b=1
_ptrqual_L0
                PHA
                SEP     #$20
                MX      %10
                PHB
                PLA
                STA     _fcc_fpr0+2
                REP     #$20
                MX      %00
                LDA     #i
                STA     _fcc_fpr0
                PLA
                PEI     _fcc_fpr0+2
                PEI     _fcc_fpr0
                PHA
                SEP     #$20
                MX      %10
                PHB
                PLA
                STA     _fcc_fpr0+2
                REP     #$20
                MX      %00
                LDA     #buf
                STA     _fcc_fpr0
                PLA
                PEI     _fcc_fpr0+2
                PEI     _fcc_fpr0
                FGX2_FARCALL _ptrqual_take
                PLY
                PLY
                PLY
                PLY
                PHA
                LDA     #98
                TAX
                CLC
                ADC     #7
                STA     _fcc_tmp_b
                PLA
                CMP     _fcc_tmp_b
                BNE     _ptrqual_L1
                LDA     1,S   ; fccstk d=0 b=1
                TAX
                CLC
                ADC     #6
                STA     1,S   ; fccstk d=0 b=1
_ptrqual_L1
                SEP     #$20
                MX      %10
                LDA     #0
                STA     _fcc_fpr0+2
                REP     #$20
                MX      %00
                LDA     _fcc_fb
                CLC
                ADC     #6
                STA     _fcc_fpr0
                PEI     _fcc_fpr0+2
                PEI     _fcc_fpr0
                FGX2_FARCALL _ptrqual_deep
                PLY
                PLY
                CMP     #97
                BNE     _ptrqual_L2
                LDA     1,S   ; fccstk d=0 b=1
                CLC
                ADC     #6
                STA     1,S   ; fccstk d=0 b=1
_ptrqual_L2
                LDA     13,S   ; fccstk d=0 b=13
                STA     _fcc_ptr+2
                LDA     11,S   ; fccstk d=0 b=11
                PHA
                LDA     #2
                CLC
                ADC     1,S
                STA     _fcc_ptr
                PLA
                LDA     [_fcc_ptr]
                AND     #$00FF
                CMP     #99
                BNE     _ptrqual_L3
                LDA     15,S   ; fccstk d=0 b=15
                STA     _fcc_ptr
                LDA     17,S   ; fccstk d=0 b=17
                STA     _fcc_ptr+2
                LDA     [_fcc_ptr]
                PHA
                SEP     #$20
                MX      %10
                LDY     #2
                LDA     [_fcc_ptr],Y
                STA     _fcc_ptr+2
                REP     #$20
                MX      %00
                PLA
                STA     _fcc_fpr0
                SEP     #$20
                MX      %10
                LDA     _fcc_ptr+2
                STA     _fcc_fpr0+2
                REP     #$20
                MX      %00
                LDA     [_fcc_fpr0]
                AND     #$00FF
                CMP     #97
                BNE     _ptrqual_L3
                LDA     1,S   ; fccstk d=0 b=1
                CLC
                ADC     #6
                STA     1,S   ; fccstk d=0 b=1
_ptrqual_L3
                LDA     #4
                CMP     #4
                BNE     _ptrqual_L4
                LDA     #8
                CMP     #8
                BNE     _ptrqual_L4
                LDA     1,S   ; fccstk d=0 b=1
                CLC
                ADC     #6
                STA     1,S   ; fccstk d=0 b=1
_ptrqual_L4
                LDA     21,S   ; fccstk d=0 b=21
                STA     _fcc_ptr+2
                LDA     19,S   ; fccstk d=0 b=19
                PHA
                LDA     #0
                CLC
                ADC     1,S
                STA     _fcc_ptr
                PLA
                LDA     [_fcc_ptr]
                AND     #$00FF
                CMP     #97
                BNE     _ptrqual_L5
                LDA     1,S   ; fccstk d=0 b=1
                CLC
                ADC     #6
                STA     1,S   ; fccstk d=0 b=1
_ptrqual_L5
                LDA     25,S   ; fccstk d=0 b=25
                STA     _fcc_fpr0+2
                LDA     23,S   ; fccstk d=0 b=23
                STA     _fcc_fpr0
                LDA     [_fcc_fpr0]
                TAX
                CMP     #7
                BNE     _ptrqual_L6
                LDA     i
                PHA
                SEP     #$20
                MX      %10
                LDA     cpi+2
                STA     _fcc_fpr0+2
                REP     #$20
                MX      %00
                LDA     cpi
                STA     _fcc_fpr0
                LDA     [_fcc_fpr0]
                STA     _fcc_tmp_b
                PLA
                JSR     _fcc_mul16
                TAX
                CMP     #49
                BNE     _ptrqual_L6
                LDA     1,S   ; fccstk d=0 b=1
                TAX
                CLC
                ADC     #6
                STA     1,S   ; fccstk d=0 b=1
_ptrqual_L6
                LDA     1,S   ; fccstk d=0 b=1
                TAY
                TSC
                CLC
                ADC     #main_FRAMESIZE
                TCS
                PLA
                STA     _fcc_fb
                TYA
                RTL
main_FRAMESIZE   EQU     26
main_STKGUARD    EQU     0
                FGX2_RELOC_COUNT 6
