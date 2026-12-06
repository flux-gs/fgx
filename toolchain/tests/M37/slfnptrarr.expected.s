                FGX2_MODE 2
;---------------------------------------
; fcc 0.0 — generated from slfnptrarr.c
;---------------------------------------

                MX      %00
                FGX2_EXPORT sl_ten
sl_ten            ENT
                PEI     _fcc_fb
                TSC
                SEC
                SBC     #sl_ten_FRAMESIZE
                DO      sl_ten_STKGUARD
                BCC     sl_ten_stkovf
                CMP     _fcc_stkfloor
                BCS     sl_ten_stkok
sl_ten_stkovf       JMP     _fcc_stkoflow
                FIN
sl_ten_stkok        TCS
                STA     _fcc_fb
                INC     _fcc_fb
                DO      6+sl_ten_FRAMESIZE/256
                TSC
                CLC
                ADC     #6+sl_ten_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     6+sl_ten_FRAMESIZE,S   ; fccstk d=0 b=6 fs
                FIN
                TAX
                CLC
                ADC     #10
                TAY
                TSC
                CLC
                ADC     #sl_ten_FRAMESIZE
                TCS
                PLA
                STA     _fcc_fb
                TYA
                RTL
sl_ten_FRAMESIZE   EQU     0
sl_ten_STKGUARD    EQU     0
                FGX2_EXPORT sl_twelve
sl_twelve            ENT
                PEI     _fcc_fb
                TSC
                SEC
                SBC     #sl_twelve_FRAMESIZE
                DO      sl_twelve_STKGUARD
                BCC     sl_twelve_stkovf
                CMP     _fcc_stkfloor
                BCS     sl_twelve_stkok
sl_twelve_stkovf       JMP     _fcc_stkoflow
                FIN
sl_twelve_stkok        TCS
                STA     _fcc_fb
                INC     _fcc_fb
                DO      6+sl_twelve_FRAMESIZE/256
                TSC
                CLC
                ADC     #6+sl_twelve_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     6+sl_twelve_FRAMESIZE,S   ; fccstk d=0 b=6 fs
                FIN
                TAX
                CLC
                ADC     #12
                TAY
                TSC
                CLC
                ADC     #sl_twelve_FRAMESIZE
                TCS
                PLA
                STA     _fcc_fb
                TYA
                RTL
sl_twelve_FRAMESIZE   EQU     0
sl_twelve_STKGUARD    EQU     0
                FGX2_EXPORT sl_twenty
sl_twenty            ENT
                PEI     _fcc_fb
                TSC
                SEC
                SBC     #sl_twenty_FRAMESIZE
                DO      sl_twenty_STKGUARD
                BCC     sl_twenty_stkovf
                CMP     _fcc_stkfloor
                BCS     sl_twenty_stkok
sl_twenty_stkovf       JMP     _fcc_stkoflow
                FIN
sl_twenty_stkok        TCS
                STA     _fcc_fb
                INC     _fcc_fb
                DO      6+sl_twenty_FRAMESIZE/256
                TSC
                CLC
                ADC     #6+sl_twenty_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     6+sl_twenty_FRAMESIZE,S   ; fccstk d=0 b=6 fs
                FIN
                TAX
                CLC
                ADC     #20
                TAY
                TSC
                CLC
                ADC     #sl_twenty_FRAMESIZE
                TCS
                PLA
                STA     _fcc_fb
                TYA
                RTL
sl_twenty_FRAMESIZE   EQU     0
sl_twenty_STKGUARD    EQU     0
                FGX2_EXPORT sl_run
sl_run            ENT
                PEI     _fcc_fb
                TSC
                SEC
                SBC     #sl_run_FRAMESIZE
                DO      sl_run_STKGUARD
                BCC     sl_run_stkovf
                CMP     _fcc_stkfloor
                BCS     sl_run_stkok
sl_run_stkovf       JMP     _fcc_stkoflow
                FIN
sl_run_stkok        TCS
                STA     _fcc_fb
                INC     _fcc_fb
                DO      6+sl_run_FRAMESIZE/256
                TSC
                CLC
                ADC     #6+sl_run_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     6+sl_run_FRAMESIZE,S   ; fccstk d=0 b=6 fs
                FIN
                CMP     #3
                BNE     _slfnptrarr_L0
                LDA     #1
                ASL
                ASL
                TAX
                SEP     #$20
                MX      %10
                LDA:    sl_run_sl_two+2,X
                STA     _fcc_fpr0+2
                STZ     _fcc_fpr0+3
                REP     #$20
                MX      %00
                LDA:    sl_run_sl_two,X
                STA     _fcc_fpr0
                LDA     _fcc_fpr0+2
                AND     #$00FF
                ORA     _fcc_fpr0
                BNE     _slfnptrarr_L1
                LDA     #0
                ASL
                ASL
                TAX
                SEP     #$20
                MX      %10
                LDA:    sl_run_sl_two+2,X
                STA     _fcc_fpr0+2
                STZ     _fcc_fpr0+3
                REP     #$20
                MX      %00
                LDA:    sl_run_sl_two,X
                STA     _fcc_fpr0
                PEI     _fcc_fpr0+2
                PEI     _fcc_fpr0
                LDA     #0
                PHA
                LDA     3,S
                STA     _fcc_fpr0
                LDA     5,S
                STA     _fcc_fpr0+2
                PHK
                PEA     _slfnptrarr_L3-1
                SEP     #$20
                MX      %10
                LDA     _fcc_fpr0+2
                PHA
                REP     #$20
                MX      %00
                LDA     _fcc_fpr0
                DEC
                PHA
                RTL
_slfnptrarr_L3
                TAY
                TSC
                CLC
                ADC     #6
                TCS
                TYA
                BRA     _slfnptrarr_L2
_slfnptrarr_L1
                LDA     #$FFFF
_slfnptrarr_L2
                TAY
                TSC
                CLC
                ADC     #sl_run_FRAMESIZE
                TCS
                PLA
                STA     _fcc_fb
                TYA
                RTL
_slfnptrarr_L0
                DO      6+sl_run_FRAMESIZE/256
                TSC
                CLC
                ADC     #6+sl_run_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     6+sl_run_FRAMESIZE,S   ; fccstk d=0 b=6 fs
                FIN
                ASL
                ASL
                TAX
                SEP     #$20
                MX      %10
                LDA:    sl_run_sl_func+2,X
                STA     _fcc_fpr0+2
                STZ     _fcc_fpr0+3
                REP     #$20
                MX      %00
                LDA:    sl_run_sl_func,X
                STA     _fcc_fpr0
                PEI     _fcc_fpr0+2
                PEI     _fcc_fpr0
                LDA     #0
                PHA
                LDA     3,S
                STA     _fcc_fpr0
                LDA     5,S
                STA     _fcc_fpr0+2
                PHK
                PEA     _slfnptrarr_L4-1
                SEP     #$20
                MX      %10
                LDA     _fcc_fpr0+2
                PHA
                REP     #$20
                MX      %00
                LDA     _fcc_fpr0
                DEC
                PHA
                RTL
_slfnptrarr_L4
                TAY
                TSC
                CLC
                ADC     #6
                TCS
                TYA
                TAY
                TSC
                CLC
                ADC     #sl_run_FRAMESIZE
                TCS
                PLA
                STA     _fcc_fb
                TYA
                RTL
sl_run_FRAMESIZE   EQU     0
sl_run_STKGUARD    EQU     1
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
                PHA
                FGX2_FARCALL sl_run
                PLY
                PHA
                LDA     #2
                PHA
                FGX2_FARCALL sl_run
                PLY
                STA     _fcc_tmp_b
                PLA
                CLC
                ADC     _fcc_tmp_b
                STA     1,S   ; fccstk d=0 b=1
                LDA     #3
                PHA
                FGX2_FARCALL sl_run
                PLY
                TAX
                CMP     #12
                BNE     _slfnptrarr_L5
                LDA     1,S   ; fccstk d=0 b=1
                PHA
                LDA     #1
                PHA
                FGX2_FARCALL sl_run
                PLY
                STA     _fcc_tmp_b
                PLA
                CLC
                ADC     _fcc_tmp_b
                STA     1,S   ; fccstk d=0 b=1
_slfnptrarr_L5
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
                FGX2_RELOC_COUNT 10
