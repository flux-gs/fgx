                FGX2_MODE 2
;---------------------------------------
; fcc 0.0 — generated from nullcastq.c
;---------------------------------------

                MX      %00
                FGX2_EXPORT _nullcastq_count
_nullcastq_count            ENT
                PEI     _fcc_fb
                TSC
                SEC
                SBC     #_nullcastq_count_FRAMESIZE
                DO      _nullcastq_count_STKGUARD
                BCC     _nullcastq_count_stkovf
                CMP     _fcc_stkfloor
                BCS     _nullcastq_count_stkok
_nullcastq_count_stkovf       JMP     _fcc_stkoflow
                FIN
_nullcastq_count_stkok        TCS
                STA     _fcc_fb
                INC     _fcc_fb
                LDA     #0
                STA     _fcc_img0
_nullcastq_L0
                LDAL    KFGX_YIELD_MIRROR
                BEQ     *+5
                JSR     _fcc_safepoint
                DO      8+_nullcastq_count_FRAMESIZE/256
                TSC
                CLC
                ADC     #8+_nullcastq_count_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     8+_nullcastq_count_FRAMESIZE,S   ; fccstk d=0 b=8 fs
                FIN
                STA     _fcc_ptr+2
                DO      6+_nullcastq_count_FRAMESIZE/256
                TSC
                CLC
                ADC     #6+_nullcastq_count_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     6+_nullcastq_count_FRAMESIZE,S   ; fccstk d=0 b=6 fs
                FIN
                PHA
                LDA     _fcc_img0
                ASL
                ASL
                CLC
                ADC     1,S
                STA     _fcc_ptr
                PLA
                LDY     #2
                LDA     [_fcc_ptr],Y
                AND     #$00FF
                STA     _fcc_fpr0+2
                LDA     [_fcc_ptr]
                STA     _fcc_fpr0
                LDA     _fcc_fpr0+2
                AND     #$00FF
                ORA     _fcc_fpr0
                BEQ     _nullcastq_L1
                INC     _fcc_img0
                BRA     _nullcastq_L0
_nullcastq_L1
                LDA     _fcc_img0
                TAY
                TSC
                CLC
                ADC     #_nullcastq_count_FRAMESIZE
                TCS
                PLA
                STA     _fcc_fb
                TYA
                RTL
_nullcastq_count_FRAMESIZE   EQU     2
_nullcastq_count_STKGUARD    EQU     0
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
                LDA     #12
                CMP     #12
                BNE     _nullcastq_L2
                LDA     1,S   ; fccstk d=0 b=1
                CLC
                ADC     #6
                STA     1,S   ; fccstk d=0 b=1
_nullcastq_L2
                LDA     #2
                ASL
                ASL
                TAX
                SEP     #$20
                MX      %10
                LDA:    _nullcastq_args+2,X
                STA     _fcc_fpr0+2
                STZ     _fcc_fpr0+3
                REP     #$20
                MX      %00
                LDA:    _nullcastq_args,X
                STA     _fcc_fpr0
                LDA     _fcc_fpr0+2
                AND     #$00FF
                ORA     _fcc_fpr0
                BNE     _nullcastq_L3
                LDA     #1
                ASL
                ASL
                TAX
                SEP     #$20
                MX      %10
                LDA:    _nullcastq_args+2,X
                STA     _fcc_fpr0+2
                STZ     _fcc_fpr0+3
                REP     #$20
                MX      %00
                LDA:    _nullcastq_args,X
                STA     _fcc_fpr0
                LDA     #1
                CLC
                ADC     _fcc_fpr0
                STA     _fcc_fpr0
                LDA     [_fcc_fpr0]
                AND     #$00FF
                TAX
                CMP     #116
                BNE     _nullcastq_L3
                LDA     1,S   ; fccstk d=0 b=1
                TAX
                CLC
                ADC     #6
                STA     1,S   ; fccstk d=0 b=1
_nullcastq_L3
                PHA
                SEP     #$20
                MX      %10
                PHB
                PLA
                STA     _fcc_fpr0+2
                REP     #$20
                MX      %00
                LDA     #_nullcastq_args
                STA     _fcc_fpr0
                PLA
                PEI     _fcc_fpr0+2
                PEI     _fcc_fpr0
                FGX2_FARCALL _nullcastq_count
                PLY
                PLY
                CMP     #2
                BNE     _nullcastq_L4
                LDA     1,S   ; fccstk d=0 b=1
                CLC
                ADC     #6
                STA     1,S   ; fccstk d=0 b=1
_nullcastq_L4
                LDA     #0
                ASL
                ASL
                TAX
                SEP     #$20
                MX      %10
                LDA:    mixed+2,X
                STA     _fcc_fpr0+2
                STZ     _fcc_fpr0+3
                REP     #$20
                MX      %00
                LDA:    mixed,X
                STA     _fcc_fpr0
                LDA     _fcc_fpr0+2
                AND     #$00FF
                ORA     _fcc_fpr0
                BNE     _nullcastq_L5
                LDA     #2
                ASL
                ASL
                TAX
                SEP     #$20
                MX      %10
                LDA:    mixed+2,X
                STA     _fcc_fpr0+2
                STZ     _fcc_fpr0+3
                REP     #$20
                MX      %00
                LDA:    mixed,X
                STA     _fcc_fpr0
                LDA     _fcc_fpr0+2
                AND     #$00FF
                ORA     _fcc_fpr0
                BNE     _nullcastq_L5
                LDA     #1
                ASL
                ASL
                TAX
                SEP     #$20
                MX      %10
                LDA:    mixed+2,X
                STA     _fcc_fpr0+2
                STZ     _fcc_fpr0+3
                REP     #$20
                MX      %00
                LDA:    mixed,X
                STA     _fcc_fpr0
                LDA     #0
                CLC
                ADC     _fcc_fpr0
                STA     _fcc_fpr0
                LDA     [_fcc_fpr0]
                AND     #$00FF
                TAX
                CMP     #121
                BNE     _nullcastq_L5
                LDA     1,S   ; fccstk d=0 b=1
                TAX
                CLC
                ADC     #6
                STA     1,S   ; fccstk d=0 b=1
_nullcastq_L5
                LDA     pr+6
                STA     _fcc_fpr0+2
                LDA     pr+4
                STA     _fcc_fpr0
                LDA     _fcc_fpr0+2
                AND     #$00FF
                ORA     _fcc_fpr0
                BNE     _nullcastq_L6
                LDA     pr+2
                STA     _fcc_fpr0+2
                LDA     pr
                STA     _fcc_fpr0
                LDA     [_fcc_fpr0]
                AND     #$00FF
                TAX
                CMP     #120
                BNE     _nullcastq_L6
                LDA     1,S   ; fccstk d=0 b=1
                TAX
                CLC
                ADC     #6
                STA     1,S   ; fccstk d=0 b=1
_nullcastq_L6
                PHA
                SEP     #$20
                MX      %10
                PHB
                PLA
                STA     _fcc_fpr0+2
                REP     #$20
                MX      %00
                LDA     #main_sl_local
                STA     _fcc_fpr0
                PLA
                PEI     _fcc_fpr0+2
                PEI     _fcc_fpr0
                FGX2_FARCALL _nullcastq_count
                PLY
                PLY
                CMP     #3
                BNE     _nullcastq_L7
                LDA     1,S   ; fccstk d=0 b=1
                CLC
                ADC     #6
                STA     1,S   ; fccstk d=0 b=1
_nullcastq_L7
                LDA     #3
                ASL
                ASL
                TAX
                SEP     #$20
                MX      %10
                LDA:    main_sl_local+2,X
                STA     _fcc_fpr0+2
                STZ     _fcc_fpr0+3
                REP     #$20
                MX      %00
                LDA:    main_sl_local,X
                STA     _fcc_fpr0
                LDA     _fcc_fpr0+2
                AND     #$00FF
                ORA     _fcc_fpr0
                BNE     _nullcastq_L8
                LDA     #2
                ASL
                ASL
                TAX
                SEP     #$20
                MX      %10
                LDA:    main_sl_local+2,X
                STA     _fcc_fpr0+2
                STZ     _fcc_fpr0+3
                REP     #$20
                MX      %00
                LDA:    main_sl_local,X
                STA     _fcc_fpr0
                LDA     #0
                CLC
                ADC     _fcc_fpr0
                STA     _fcc_fpr0
                LDA     [_fcc_fpr0]
                AND     #$00FF
                TAX
                CMP     #99
                BNE     _nullcastq_L8
                LDA     1,S   ; fccstk d=0 b=1
                TAX
                CLC
                ADC     #6
                STA     1,S   ; fccstk d=0 b=1
_nullcastq_L8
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
main_FRAMESIZE   EQU     2
main_STKGUARD    EQU     0
                FGX2_RELOC_COUNT 5
