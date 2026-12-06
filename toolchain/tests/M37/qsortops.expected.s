                FGX2_MODE 2
;---------------------------------------
; fcc 0.0 — generated from qsortops.c
;---------------------------------------

                MX      %00
                FGX2_EXPORT icmp
icmp            ENT
                PEI     _fcc_fb
                TSC
                SEC
                SBC     #icmp_FRAMESIZE
                DO      icmp_STKGUARD
                BCC     icmp_stkovf
                CMP     _fcc_stkfloor
                BCS     icmp_stkok
icmp_stkovf       JMP     _fcc_stkoflow
                FIN
icmp_stkok        TCS
                STA     _fcc_fb
                INC     _fcc_fb
                DO      8+icmp_FRAMESIZE/256
                TSC
                CLC
                ADC     #8+icmp_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     8+icmp_FRAMESIZE,S   ; fccstk d=0 b=8 fs
                FIN
                STA     _fcc_fpr0+2
                DO      6+icmp_FRAMESIZE/256
                TSC
                CLC
                ADC     #6+icmp_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     6+icmp_FRAMESIZE,S   ; fccstk d=0 b=6 fs
                FIN
                STA     _fcc_fpr0
                LDA     [_fcc_fpr0]
                PHA
                DO      14+icmp_FRAMESIZE/256
                TSC
                CLC
                ADC     #14+icmp_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     14+icmp_FRAMESIZE,S   ; fccstk d=2 b=12 fs
                FIN
                STA     _fcc_fpr0+2
                DO      12+icmp_FRAMESIZE/256
                TSC
                CLC
                ADC     #12+icmp_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     12+icmp_FRAMESIZE,S   ; fccstk d=2 b=10 fs
                FIN
                STA     _fcc_fpr0
                LDA     [_fcc_fpr0]
                STA     _fcc_tmp_b
                PLA
                SEC
                SBC     _fcc_tmp_b
                TAY
                TSC
                CLC
                ADC     #icmp_FRAMESIZE
                TCS
                PLA
                STA     _fcc_fb
                TYA
                RTL
icmp_FRAMESIZE   EQU     0
icmp_STKGUARD    EQU     0
                FGX2_EXPORT rcmp
rcmp            ENT
                PEI     _fcc_fb
                TSC
                SEC
                SBC     #rcmp_FRAMESIZE
                DO      rcmp_STKGUARD
                BCC     rcmp_stkovf
                CMP     _fcc_stkfloor
                BCS     rcmp_stkok
rcmp_stkovf       JMP     _fcc_stkoflow
                FIN
rcmp_stkok        TCS
                STA     _fcc_fb
                INC     _fcc_fb
                DO      12+rcmp_FRAMESIZE/256
                TSC
                CLC
                ADC     #12+rcmp_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     12+rcmp_FRAMESIZE,S   ; fccstk d=0 b=12 fs
                FIN
                STA     _fcc_fpr0+2
                DO      10+rcmp_FRAMESIZE/256
                TSC
                CLC
                ADC     #10+rcmp_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     10+rcmp_FRAMESIZE,S   ; fccstk d=0 b=10 fs
                FIN
                STA     _fcc_fpr0
                LDA     [_fcc_fpr0]
                PHA
                DO      10+rcmp_FRAMESIZE/256
                TSC
                CLC
                ADC     #10+rcmp_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     10+rcmp_FRAMESIZE,S   ; fccstk d=2 b=8 fs
                FIN
                STA     _fcc_fpr0+2
                DO      8+rcmp_FRAMESIZE/256
                TSC
                CLC
                ADC     #8+rcmp_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     8+rcmp_FRAMESIZE,S   ; fccstk d=2 b=6 fs
                FIN
                STA     _fcc_fpr0
                LDA     [_fcc_fpr0]
                STA     _fcc_tmp_b
                PLA
                SEC
                SBC     _fcc_tmp_b
                TAY
                TSC
                CLC
                ADC     #rcmp_FRAMESIZE
                TCS
                PLA
                STA     _fcc_fb
                TYA
                RTL
rcmp_FRAMESIZE   EQU     0
rcmp_STKGUARD    EQU     0
                FGX2_EXPORT scmp
scmp            ENT
                PEI     _fcc_fb
                TSC
                SEC
                SBC     #scmp_FRAMESIZE
                DO      scmp_STKGUARD
                BCC     scmp_stkovf
                CMP     _fcc_stkfloor
                BCS     scmp_stkok
scmp_stkovf       JMP     _fcc_stkoflow
                FIN
scmp_stkok        TCS
                STA     _fcc_fb
                INC     _fcc_fb
                DO      8+scmp_FRAMESIZE/256
                TSC
                CLC
                ADC     #8+scmp_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     8+scmp_FRAMESIZE,S   ; fccstk d=0 b=8 fs
                FIN
                STA     _fcc_fpr0+2
                DO      6+scmp_FRAMESIZE/256
                TSC
                CLC
                ADC     #6+scmp_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     6+scmp_FRAMESIZE,S   ; fccstk d=0 b=6 fs
                FIN
                STA     _fcc_fpr0
                LDA     [_fcc_fpr0]
                PHA
                DO      14+scmp_FRAMESIZE/256
                TSC
                CLC
                ADC     #14+scmp_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     14+scmp_FRAMESIZE,S   ; fccstk d=2 b=12 fs
                FIN
                STA     _fcc_fpr0+2
                DO      12+scmp_FRAMESIZE/256
                TSC
                CLC
                ADC     #12+scmp_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     12+scmp_FRAMESIZE,S   ; fccstk d=2 b=10 fs
                FIN
                STA     _fcc_fpr0
                LDA     [_fcc_fpr0]
                STA     _fcc_tmp_b
                PLA
                SEC
                SBC     _fcc_tmp_b
                TAY
                TSC
                CLC
                ADC     #scmp_FRAMESIZE
                TCS
                PLA
                STA     _fcc_fb
                TYA
                RTL
scmp_FRAMESIZE   EQU     0
scmp_STKGUARD    EQU     0
                FGX2_EXPORT bcmp_
bcmp_            ENT
                PEI     _fcc_fb
                TSC
                SEC
                SBC     #bcmp__FRAMESIZE
                DO      bcmp__STKGUARD
                BCC     bcmp__stkovf
                CMP     _fcc_stkfloor
                BCS     bcmp__stkok
bcmp__stkovf       JMP     _fcc_stkoflow
                FIN
bcmp__stkok        TCS
                STA     _fcc_fb
                INC     _fcc_fb
                DO      8+bcmp__FRAMESIZE/256
                TSC
                CLC
                ADC     #8+bcmp__FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     8+bcmp__FRAMESIZE,S   ; fccstk d=0 b=8 fs
                FIN
                STA     _fcc_fpr0+2
                DO      6+bcmp__FRAMESIZE/256
                TSC
                CLC
                ADC     #6+bcmp__FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     6+bcmp__FRAMESIZE,S   ; fccstk d=0 b=6 fs
                FIN
                STA     _fcc_fpr0
                LDA     [_fcc_fpr0]
                PHA
                DO      14+bcmp__FRAMESIZE/256
                TSC
                CLC
                ADC     #14+bcmp__FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     14+bcmp__FRAMESIZE,S   ; fccstk d=2 b=12 fs
                FIN
                STA     _fcc_fpr0+2
                DO      12+bcmp__FRAMESIZE/256
                TSC
                CLC
                ADC     #12+bcmp__FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     12+bcmp__FRAMESIZE,S   ; fccstk d=2 b=10 fs
                FIN
                STA     _fcc_fpr0
                LDA     [_fcc_fpr0]
                STA     _fcc_tmp_b
                PLA
                SEC
                SBC     _fcc_tmp_b
                TAY
                TSC
                CLC
                ADC     #bcmp__FRAMESIZE
                TCS
                PLA
                STA     _fcc_fb
                TYA
                RTL
bcmp__FRAMESIZE   EQU     0
bcmp__STKGUARD    EQU     0
                FGX2_EXPORT main
main            ENT
                PEI     _fcc_fb
                PEI     _fcc_img16
                PEI     _fcc_img17
                PEI     _fcc_img18
                PEI     _fcc_img19
                PEI     _fcc_img20
                PEI     _fcc_img21
                PEI     _fcc_img22
                PEI     _fcc_img23
                TSC
                SEC
                SBC     #main_FRAMESIZE-16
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
                LDA     #iv
                PHA
                LDA     #0
                ASL
                CLC
                ADC     1,S
                TAY
                PLA
                TYA
                PHA
                LDA     #9
                TAY
                LDA     1,S
                TAX
                TYA
                STA:    $0000,X
                PLA
                LDA     #iv
                PHA
                LDA     #1
                ASL
                CLC
                ADC     1,S
                TAY
                PLA
                TYA
                PHA
                LDA     #1
                TAY
                LDA     1,S
                TAX
                TYA
                STA:    $0000,X
                PLA
                LDA     #iv
                PHA
                LDA     #2
                ASL
                CLC
                ADC     1,S
                TAY
                PLA
                TYA
                PHA
                LDA     #8
                TAY
                LDA     1,S
                TAX
                TYA
                STA:    $0000,X
                PLA
                LDA     #iv
                PHA
                LDA     #3
                ASL
                CLC
                ADC     1,S
                TAY
                PLA
                TYA
                PHA
                LDA     #0
                TAY
                LDA     1,S
                TAX
                TYA
                STA:    $0000,X
                PLA
                LDA     #iv
                PHA
                LDA     #4
                ASL
                CLC
                ADC     1,S
                TAY
                PLA
                TYA
                PHA
                LDA     #5
                TAY
                LDA     1,S
                TAX
                TYA
                STA:    $0000,X
                PLA
                LDA     #iv
                PHA
                LDA     #5
                ASL
                CLC
                ADC     1,S
                TAY
                PLA
                TYA
                PHA
                LDA     #3
                TAY
                LDA     1,S
                TAX
                TYA
                STA:    $0000,X
                PLA
                LDA     #iv
                PHA
                LDA     #6
                ASL
                CLC
                ADC     1,S
                TAY
                PLA
                TYA
                PHA
                LDA     #7
                TAY
                LDA     1,S
                TAX
                TYA
                STA:    $0000,X
                PLA
                SEP     #$20
                MX      %10
                LDA     _qsortops_FA0+2
                STA     _fcc_fpr0+2
                REP     #$20
                MX      %00
                LDA     _qsortops_FA0
                STA     _fcc_fpr0
                PEI     _fcc_fpr0+2
                PEI     _fcc_fpr0
                LDA     #2
                PHA
                LDA     #7
                PHA
                PHA
                SEP     #$20
                MX      %10
                PHB
                PLA
                STA     _fcc_fpr0+2
                REP     #$20
                MX      %00
                LDA     #iv
                STA     _fcc_fpr0
                PLA
                PEI     _fcc_fpr0+2
                PEI     _fcc_fpr0
                FGX2_FARCALL qsort
                TSC
                CLC
                ADC     #12
                TCS
                LDA     #1
                STA     _fcc_img22
                LDA     #1
                STA     _fcc_img20
_qsortops_L1
                LDAL    KFGX_YIELD_MIRROR
                BEQ     *+5
                JSR     _fcc_safepoint
                LDA     _fcc_img20
                TAX
                SEC
                SBC     #7
                BVC     _qsortops_L4
                EOR     #$8000
_qsortops_L4
                BPL     _qsortops_L3
                LDA     _fcc_img20
                DEC
                ASL
                TAX
                LDA:    iv,X
                PHA
                LDA     _fcc_img20
                ASL
                TAX
                LDA:    iv,X
                STA     _fcc_tmp_b
                PLA
                LDX     _fcc_tmp_b
                STA     _fcc_tmp_b
                TXA
                SEC
                SBC     _fcc_tmp_b
                BVC     _qsortops_L6
                EOR     #$8000
_qsortops_L6
                BPL     _qsortops_L5
                LDA     #0
                STA     _fcc_img22
_qsortops_L5
_qsortops_L2
                INC     _fcc_img20
                BRA     _qsortops_L1
_qsortops_L3
                LDA     _fcc_img22
                BEQ     _qsortops_L7
                LDA     #0
                ASL
                TAX
                LDA:    iv,X
                CMP     #0
                BNE     _qsortops_L7
                LDA     #6
                ASL
                TAX
                LDA:    iv,X
                TAX
                CMP     #9
                BNE     _qsortops_L7
                LDA     1,S   ; fccstk d=0 b=1
                TAX
                CLC
                ADC     #14
                STA     1,S   ; fccstk d=0 b=1
_qsortops_L7
                LDA     #0
                ASL
                ASL
                CLC
                ADC     #rv
                STA     _fcc_fpr0
                SEP     #$20
                MX      %10
                PHB
                PLA
                STA     _fcc_fpr0+2
                REP     #$20
                MX      %00
                LDA     #3
                STA     [_fcc_fpr0]
                LDA     #0
                ASL
                ASL
                CLC
                ADC     #rv
                STA     _fcc_fpr0
                SEP     #$20
                MX      %10
                PHB
                PLA
                STA     _fcc_fpr0+2
                REP     #$20
                MX      %00
                LDA     #30
                LDY     #2
                STA     [_fcc_fpr0],Y
                LDA     #1
                ASL
                ASL
                CLC
                ADC     #rv
                STA     _fcc_fpr0
                SEP     #$20
                MX      %10
                PHB
                PLA
                STA     _fcc_fpr0+2
                REP     #$20
                MX      %00
                LDA     #1
                STA     [_fcc_fpr0]
                LDA     #1
                ASL
                ASL
                CLC
                ADC     #rv
                STA     _fcc_fpr0
                SEP     #$20
                MX      %10
                PHB
                PLA
                STA     _fcc_fpr0+2
                REP     #$20
                MX      %00
                LDA     #10
                LDY     #2
                STA     [_fcc_fpr0],Y
                LDA     #2
                ASL
                ASL
                CLC
                ADC     #rv
                STA     _fcc_fpr0
                SEP     #$20
                MX      %10
                PHB
                PLA
                STA     _fcc_fpr0+2
                REP     #$20
                MX      %00
                LDA     #2
                STA     [_fcc_fpr0]
                LDA     #2
                ASL
                ASL
                CLC
                ADC     #rv
                STA     _fcc_fpr0
                SEP     #$20
                MX      %10
                PHB
                PLA
                STA     _fcc_fpr0+2
                REP     #$20
                MX      %00
                LDA     #20
                LDY     #2
                STA     [_fcc_fpr0],Y
                LDA     #3
                ASL
                ASL
                CLC
                ADC     #rv
                STA     _fcc_fpr0
                SEP     #$20
                MX      %10
                PHB
                PLA
                STA     _fcc_fpr0+2
                REP     #$20
                MX      %00
                LDA     #0
                STA     [_fcc_fpr0]
                LDA     #3
                ASL
                ASL
                CLC
                ADC     #rv
                STA     _fcc_fpr0
                SEP     #$20
                MX      %10
                PHB
                PLA
                STA     _fcc_fpr0+2
                REP     #$20
                MX      %00
                LDA     #0
                LDY     #2
                STA     [_fcc_fpr0],Y
                SEP     #$20
                MX      %10
                LDA     _qsortops_FA8+2
                STA     _fcc_fpr0+2
                REP     #$20
                MX      %00
                LDA     _qsortops_FA8
                STA     _fcc_fpr0
                PEI     _fcc_fpr0+2
                PEI     _fcc_fpr0
                LDA     #4
                PHA
                LDA     #4
                PHA
                PHA
                SEP     #$20
                MX      %10
                PHB
                PLA
                STA     _fcc_fpr0+2
                REP     #$20
                MX      %00
                LDA     #rv
                STA     _fcc_fpr0
                PLA
                PEI     _fcc_fpr0+2
                PEI     _fcc_fpr0
                FGX2_FARCALL qsort
                TSC
                CLC
                ADC     #12
                TCS
                LDA     #0
                ASL
                ASL
                CLC
                ADC     #rv
                STA     _fcc_fpr0
                SEP     #$20
                MX      %10
                PHB
                PLA
                STA     _fcc_fpr0+2
                REP     #$20
                MX      %00
                LDY     #2
                LDA     [_fcc_fpr0],Y
                BNE     _qsortops_L9
                LDA     #1
                ASL
                ASL
                CLC
                ADC     #rv
                STA     _fcc_fpr0
                SEP     #$20
                MX      %10
                PHB
                PLA
                STA     _fcc_fpr0+2
                REP     #$20
                MX      %00
                LDY     #2
                LDA     [_fcc_fpr0],Y
                TAX
                CMP     #10
                BNE     _qsortops_L9
                LDA     #2
                ASL
                ASL
                CLC
                ADC     #rv
                STA     _fcc_fpr0
                SEP     #$20
                MX      %10
                PHB
                PLA
                STA     _fcc_fpr0+2
                REP     #$20
                MX      %00
                LDY     #2
                LDA     [_fcc_fpr0],Y
                TAX
                CMP     #20
                BNE     _qsortops_L9
                LDA     #3
                ASL
                ASL
                CLC
                ADC     #rv
                STA     _fcc_fpr0
                SEP     #$20
                MX      %10
                PHB
                PLA
                STA     _fcc_fpr0+2
                REP     #$20
                MX      %00
                LDY     #2
                LDA     [_fcc_fpr0],Y
                TAX
                CMP     #30
                BNE     _qsortops_L9
                LDA     1,S   ; fccstk d=0 b=1
                TAX
                CLC
                ADC     #14
                STA     1,S   ; fccstk d=0 b=1
_qsortops_L9
                SEP     #$20
                MX      %10
                LDA     _qsortops_FA10+2
                STA     _fcc_fpr0+2
                REP     #$20
                MX      %00
                LDA     _qsortops_FA10
                STA     _fcc_fpr0
                PEI     _fcc_fpr0+2
                PEI     _fcc_fpr0
                LDA     #2
                PHA
                LDA     #7
                PHA
                PHA
                SEP     #$20
                MX      %10
                PHB
                PLA
                STA     _fcc_fpr0+2
                REP     #$20
                MX      %00
                LDA     #iv
                STA     _fcc_fpr0
                PLA
                PEI     _fcc_fpr0+2
                PEI     _fcc_fpr0
                FGX2_FARCALL qsort
                TSC
                CLC
                ADC     #12
                TCS
                LDA     #0
                ASL
                TAX
                LDA:    iv,X
                TAX
                CMP     #9
                BNE     _qsortops_L11
                LDA     #6
                ASL
                TAX
                LDA:    iv,X
                CMP     #0
                BNE     _qsortops_L11
                LDA     1,S   ; fccstk d=0 b=1
                TAX
                CLC
                ADC     #14
                STA     1,S   ; fccstk d=0 b=1
_qsortops_L11
                LDA     #12345
                STA     _fcc_img23
                LDA     #0
                STA     _fcc_img16
                TAY
                JSR     _fcc_long_from_int
                LDA     _fcc_long_hi
                STA     _fcc_img17
                TYA
                LDA     #0
                STA     _fcc_img18
                TAY
                JSR     _fcc_long_from_int
                LDA     _fcc_long_hi
                STA     _fcc_img19
                TYA
                LDA     #0
                STA     _fcc_img20
_qsortops_L12
                LDAL    KFGX_YIELD_MIRROR
                BEQ     *+5
                JSR     _fcc_safepoint
                LDA     _fcc_img20
                TAX
                SEC
                SBC     #200
                BVC     _qsortops_L15
                EOR     #$8000
_qsortops_L15
                BPL     _qsortops_L14
                LDA     _fcc_img23
                LDX     #25173
                STX     _fcc_tmp_b
                JSR     _fcc_mul16
                CLC
                ADC     #13849
                STA     _fcc_img23
                LDA     #lv
                PHA
                LDA     _fcc_img20
                ASL
                CLC
                ADC     1,S
                TAY
                PLA
                TYA
                PHA
                LDA     _fcc_img23
                LSR
                LSR
                LSR
                LSR
                AND     #1023
                TAY
                LDA     1,S
                TAX
                TYA
                STA:    $0000,X
                PLA
                LDA     _fcc_img17
                STA     _fcc_long_hi
                LDA     _fcc_img16
                TAY
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                LDA     _fcc_img20
                ASL
                TAX
                LDA:    lv,X
                JSR     _fcc_long_from_int
                STA     _fcc_long_b_lo
                LDX     _fcc_long_hi
                STX     _fcc_long_b_hi
                PLA
                TAY
                PLA
                STA     _fcc_long_hi
                TYA
                JSR     _fcc_long_add
                STA     _fcc_img16
                TAY
                LDA     _fcc_long_hi
                STA     _fcc_img17
                TYA
_qsortops_L13
                INC     _fcc_img20
                BRA     _qsortops_L12
_qsortops_L14
                SEP     #$20
                MX      %10
                LDA     _qsortops_FA16+2
                STA     _fcc_fpr0+2
                REP     #$20
                MX      %00
                LDA     _qsortops_FA16
                STA     _fcc_fpr0
                PEI     _fcc_fpr0+2
                PEI     _fcc_fpr0
                LDA     #2
                PHA
                LDA     #200
                PHA
                PHA
                SEP     #$20
                MX      %10
                PHB
                PLA
                STA     _fcc_fpr0+2
                REP     #$20
                MX      %00
                LDA     #lv
                STA     _fcc_fpr0
                PLA
                PEI     _fcc_fpr0+2
                PEI     _fcc_fpr0
                FGX2_FARCALL qsort
                TSC
                CLC
                ADC     #12
                TCS
                LDA     #1
                STA     _fcc_img22
                LDA     #0
                STA     _fcc_img20
_qsortops_L17
                LDAL    KFGX_YIELD_MIRROR
                BEQ     *+5
                JSR     _fcc_safepoint
                LDA     _fcc_img20
                TAX
                SEC
                SBC     #200
                BVC     _qsortops_L20
                EOR     #$8000
_qsortops_L20
                BPL     _qsortops_L19
                LDA     _fcc_img19
                STA     _fcc_long_hi
                LDA     _fcc_img18
                TAY
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                LDA     _fcc_img20
                ASL
                TAX
                LDA:    lv,X
                JSR     _fcc_long_from_int
                STA     _fcc_long_b_lo
                LDX     _fcc_long_hi
                STX     _fcc_long_b_hi
                PLA
                TAY
                PLA
                STA     _fcc_long_hi
                TYA
                JSR     _fcc_long_add
                STA     _fcc_img18
                TAY
                LDA     _fcc_long_hi
                STA     _fcc_img19
                TYA
                LDA     _fcc_img20
                LDX     #0
                STA     _fcc_tmp_b
                TXA
                SEC
                SBC     _fcc_tmp_b
                BVC     _qsortops_L22
                EOR     #$8000
_qsortops_L22
                BPL     _qsortops_L21
                LDA     _fcc_img20
                DEC
                ASL
                TAX
                LDA:    lv,X
                PHA
                LDA     _fcc_img20
                ASL
                TAX
                LDA:    lv,X
                STA     _fcc_tmp_b
                PLA
                LDX     _fcc_tmp_b
                STA     _fcc_tmp_b
                TXA
                SEC
                SBC     _fcc_tmp_b
                BVC     _qsortops_L23
                EOR     #$8000
_qsortops_L23
                BPL     _qsortops_L21
                LDA     #0
                STA     _fcc_img22
_qsortops_L21
_qsortops_L18
                INC     _fcc_img20
                BRL     _qsortops_L17
_qsortops_L19
                LDA     _fcc_img22
                CMP     #0
                BEQ     _qsortops_L24
                LDA     _fcc_img17
                STA     _fcc_long_hi
                LDA     _fcc_img16
                TAY
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                LDA     _fcc_img19
                STA     _fcc_long_hi
                LDA     _fcc_img18
                STA     _fcc_long_b_lo
                LDX     _fcc_long_hi
                STX     _fcc_long_b_hi
                PLA
                TAY
                PLA
                STA     _fcc_long_hi
                TYA
                CMP     _fcc_long_b_lo
                BNE     _qsortops_L24
                LDA     _fcc_long_hi
                CMP     _fcc_long_b_hi
                BNE     _qsortops_L24
                LDA     1,S   ; fccstk d=0 b=1
                TAX
                CLC
                ADC     #14
                STA     1,S   ; fccstk d=0 b=1
_qsortops_L24
                LDA     #0
                STA     _fcc_img20
_qsortops_L25
                LDAL    KFGX_YIELD_MIRROR
                BEQ     *+5
                JSR     _fcc_safepoint
                LDA     _fcc_img20
                TAX
                SEC
                SBC     #30
                BVC     _qsortops_L28
                EOR     #$8000
_qsortops_L28
                BMI     *+5
                BRL     _qsortops_L27
                LDA     _fcc_img20
                STA     _fcc_tmp_b
                ASL
                ASL
                ASL
                ASL
                CLC
                ADC     _fcc_tmp_b
                ASL
                CLC
                ADC     _fcc_tmp_b
                ASL
                CLC
                ADC     #bv
                STA     _fcc_fpr0
                SEP     #$20
                MX      %10
                PHB
                PLA
                STA     _fcc_fpr0+2
                REP     #$20
                MX      %00
                LDA     _fcc_img20
                STA     _fcc_tmp_b
                ASL
                CLC
                ADC     _fcc_tmp_b
                ASL
                CLC
                ADC     _fcc_tmp_b
                LDX     #30
                STX     _fcc_tmp_b
                JSR     _fcc_mods16
                STA     [_fcc_fpr0]
                LDA     #0
                STA     _fcc_img21
_qsortops_L29
                LDAL    KFGX_YIELD_MIRROR
                BEQ     *+5
                JSR     _fcc_safepoint
                LDA     _fcc_img21
                TAX
                SEC
                SBC     #68
                BVC     _qsortops_L32
                EOR     #$8000
_qsortops_L32
                BPL     _qsortops_L31
                LDA     _fcc_img20
                STA     _fcc_tmp_b
                ASL
                ASL
                ASL
                ASL
                CLC
                ADC     _fcc_tmp_b
                ASL
                CLC
                ADC     _fcc_tmp_b
                ASL
                CLC
                ADC     #bv
                STA     _fcc_fpr0
                SEP     #$20
                MX      %10
                PHB
                PLA
                STA     _fcc_fpr0+2
                REP     #$20
                MX      %00
                LDA     _fcc_fpr0
                INC
                INC
                STA     _fcc_fpr0
                LDA     _fcc_img21
                CLC
                ADC     _fcc_fpr0
                STA     _fcc_fpr0
                LDA     _fcc_img20
                STA     _fcc_tmp_b
                ASL
                ASL
                ASL
                ASL
                CLC
                ADC     _fcc_tmp_b
                ASL
                CLC
                ADC     _fcc_tmp_b
                ASL
                CLC
                ADC     #bv
                STA     _fcc_fpr1
                SEP     #$20
                MX      %10
                PHB
                PLA
                STA     _fcc_fpr1+2
                REP     #$20
                MX      %00
                LDA     [_fcc_fpr1]
                CLC
                ADC     _fcc_img21
                AND     #$00FF
                SEP     #$20
                MX      %10
                STA     [_fcc_fpr0]
                REP     #$20
                MX      %00
_qsortops_L30
                INC     _fcc_img21
                BRA     _qsortops_L29
_qsortops_L31
_qsortops_L26
                INC     _fcc_img20
                BRL     _qsortops_L25
_qsortops_L27
                SEP     #$20
                MX      %10
                LDA     _qsortops_FA33+2
                STA     _fcc_fpr0+2
                REP     #$20
                MX      %00
                LDA     _qsortops_FA33
                STA     _fcc_fpr0
                PEI     _fcc_fpr0+2
                PEI     _fcc_fpr0
                LDA     #70
                PHA
                LDA     #30
                PHA
                PHA
                SEP     #$20
                MX      %10
                PHB
                PLA
                STA     _fcc_fpr0+2
                REP     #$20
                MX      %00
                LDA     #bv
                STA     _fcc_fpr0
                PLA
                PEI     _fcc_fpr0+2
                PEI     _fcc_fpr0
                FGX2_FARCALL qsort
                TSC
                CLC
                ADC     #12
                TCS
                LDA     #1
                STA     _fcc_img22
                LDA     #0
                STA     _fcc_img20
_qsortops_L34
                LDAL    KFGX_YIELD_MIRROR
                BEQ     *+5
                JSR     _fcc_safepoint
                LDA     _fcc_img20
                TAX
                SEC
                SBC     #30
                BVC     _qsortops_L37
                EOR     #$8000
_qsortops_L37
                BMI     *+5
                BRL     _qsortops_L36
                LDA     _fcc_img20
                STA     _fcc_tmp_b
                ASL
                ASL
                ASL
                ASL
                CLC
                ADC     _fcc_tmp_b
                ASL
                CLC
                ADC     _fcc_tmp_b
                ASL
                CLC
                ADC     #bv
                STA     _fcc_fpr0
                SEP     #$20
                MX      %10
                PHB
                PLA
                STA     _fcc_fpr0+2
                REP     #$20
                MX      %00
                LDA     [_fcc_fpr0]
                TAX
                LDA     _fcc_img20
                STA     _fcc_tmp_b
                TXA
                CMP     _fcc_tmp_b
                BEQ     _qsortops_L38
                LDA     #0
                STA     _fcc_img22
_qsortops_L38
                LDA     #0
                STA     _fcc_img21
_qsortops_L39
                LDAL    KFGX_YIELD_MIRROR
                BEQ     *+5
                JSR     _fcc_safepoint
                LDA     _fcc_img21
                TAX
                SEC
                SBC     #68
                BVC     _qsortops_L42
                EOR     #$8000
_qsortops_L42
                BPL     _qsortops_L41
                LDA     _fcc_img20
                STA     _fcc_tmp_b
                ASL
                ASL
                ASL
                ASL
                CLC
                ADC     _fcc_tmp_b
                ASL
                CLC
                ADC     _fcc_tmp_b
                ASL
                CLC
                ADC     #bv
                STA     _fcc_fpr0
                SEP     #$20
                MX      %10
                PHB
                PLA
                STA     _fcc_fpr0+2
                REP     #$20
                MX      %00
                LDA     _fcc_fpr0
                INC
                INC
                STA     _fcc_fpr0
                LDA     _fcc_img21
                CLC
                ADC     _fcc_fpr0
                STA     _fcc_fpr0
                LDA     [_fcc_fpr0]
                AND     #$00FF
                PHA
                LDA     _fcc_img20
                CLC
                ADC     _fcc_img21
                AND     #$00FF
                STA     _fcc_tmp_b
                PLA
                CMP     _fcc_tmp_b
                BEQ     _qsortops_L43
                LDA     #0
                STA     _fcc_img22
_qsortops_L43
_qsortops_L40
                INC     _fcc_img21
                BRA     _qsortops_L39
_qsortops_L41
_qsortops_L35
                INC     _fcc_img20
                BRL     _qsortops_L34
_qsortops_L36
                LDA     _fcc_img22
                CMP     #0
                BEQ     _qsortops_L44
                LDA     1,S   ; fccstk d=0 b=1
                TAX
                CLC
                ADC     #14
                STA     1,S   ; fccstk d=0 b=1
_qsortops_L44
                LDA     #1
                STA     _fcc_img22
                LDA     #0
                STA     _fcc_img20
_qsortops_L45
                LDAL    KFGX_YIELD_MIRROR
                BEQ     *+5
                JSR     _fcc_safepoint
                LDA     _fcc_img20
                TAX
                SEC
                SBC     #200
                BVC     _qsortops_L48
                EOR     #$8000
_qsortops_L48
                BPL     _qsortops_L47
                LDA     #lv
                PHA
                LDA     _fcc_img20
                ASL
                CLC
                ADC     1,S
                TAY
                PLA
                TYA
                PHA
                LDA     _fcc_img20
                TAY
                LDA     1,S
                TAX
                TYA
                STA:    $0000,X
                PLA
_qsortops_L46
                INC     _fcc_img20
                BRA     _qsortops_L45
_qsortops_L47
                SEP     #$20
                MX      %10
                LDA     _qsortops_FA49+2
                STA     _fcc_fpr0+2
                REP     #$20
                MX      %00
                LDA     _qsortops_FA49
                STA     _fcc_fpr0
                PEI     _fcc_fpr0+2
                PEI     _fcc_fpr0
                LDA     #2
                PHA
                LDA     #200
                PHA
                PHA
                SEP     #$20
                MX      %10
                PHB
                PLA
                STA     _fcc_fpr0+2
                REP     #$20
                MX      %00
                LDA     #lv
                STA     _fcc_fpr0
                PLA
                PEI     _fcc_fpr0+2
                PEI     _fcc_fpr0
                FGX2_FARCALL qsort
                TSC
                CLC
                ADC     #12
                TCS
                LDA     #0
                STA     _fcc_img20
_qsortops_L50
                LDAL    KFGX_YIELD_MIRROR
                BEQ     *+5
                JSR     _fcc_safepoint
                LDA     _fcc_img20
                TAX
                SEC
                SBC     #200
                BVC     _qsortops_L53
                EOR     #$8000
_qsortops_L53
                BPL     _qsortops_L52
                LDA     _fcc_img20
                ASL
                TAX
                LDA:    lv,X
                TAX
                LDA     _fcc_img20
                STA     _fcc_tmp_b
                TXA
                CMP     _fcc_tmp_b
                BEQ     _qsortops_L54
                LDA     #0
                STA     _fcc_img22
_qsortops_L54
_qsortops_L51
                INC     _fcc_img20
                BRA     _qsortops_L50
_qsortops_L52
                LDA     #0
                STA     _fcc_img20
_qsortops_L55
                LDAL    KFGX_YIELD_MIRROR
                BEQ     *+5
                JSR     _fcc_safepoint
                LDA     _fcc_img20
                TAX
                SEC
                SBC     #200
                BVC     _qsortops_L58
                EOR     #$8000
_qsortops_L58
                BPL     _qsortops_L57
                LDA     #lv
                PHA
                LDA     _fcc_img20
                ASL
                CLC
                ADC     1,S
                TAY
                PLA
                TYA
                PHA
                LDA     #199
                SEC
                SBC     _fcc_img20
                TAY
                LDA     1,S
                TAX
                TYA
                STA:    $0000,X
                PLA
_qsortops_L56
                INC     _fcc_img20
                BRA     _qsortops_L55
_qsortops_L57
                SEP     #$20
                MX      %10
                LDA     _qsortops_FA59+2
                STA     _fcc_fpr0+2
                REP     #$20
                MX      %00
                LDA     _qsortops_FA59
                STA     _fcc_fpr0
                PEI     _fcc_fpr0+2
                PEI     _fcc_fpr0
                LDA     #2
                PHA
                LDA     #200
                PHA
                PHA
                SEP     #$20
                MX      %10
                PHB
                PLA
                STA     _fcc_fpr0+2
                REP     #$20
                MX      %00
                LDA     #lv
                STA     _fcc_fpr0
                PLA
                PEI     _fcc_fpr0+2
                PEI     _fcc_fpr0
                FGX2_FARCALL qsort
                TSC
                CLC
                ADC     #12
                TCS
                LDA     #0
                STA     _fcc_img20
_qsortops_L60
                LDAL    KFGX_YIELD_MIRROR
                BEQ     *+5
                JSR     _fcc_safepoint
                LDA     _fcc_img20
                TAX
                SEC
                SBC     #200
                BVC     _qsortops_L63
                EOR     #$8000
_qsortops_L63
                BPL     _qsortops_L62
                LDA     _fcc_img20
                ASL
                TAX
                LDA:    lv,X
                TAX
                LDA     _fcc_img20
                STA     _fcc_tmp_b
                TXA
                CMP     _fcc_tmp_b
                BEQ     _qsortops_L64
                LDA     #0
                STA     _fcc_img22
_qsortops_L64
_qsortops_L61
                INC     _fcc_img20
                BRA     _qsortops_L60
_qsortops_L62
                LDA     #0
                STA     _fcc_img20
_qsortops_L65
                LDAL    KFGX_YIELD_MIRROR
                BEQ     *+5
                JSR     _fcc_safepoint
                LDA     _fcc_img20
                TAX
                SEC
                SBC     #200
                BVC     _qsortops_L68
                EOR     #$8000
_qsortops_L68
                BPL     _qsortops_L67
                LDA     #lv
                PHA
                LDA     _fcc_img20
                ASL
                CLC
                ADC     1,S
                TAY
                PLA
                TYA
                PHA
                LDA     #5
                TAY
                LDA     1,S
                TAX
                TYA
                STA:    $0000,X
                PLA
_qsortops_L66
                INC     _fcc_img20
                BRA     _qsortops_L65
_qsortops_L67
                SEP     #$20
                MX      %10
                LDA     _qsortops_FA69+2
                STA     _fcc_fpr0+2
                REP     #$20
                MX      %00
                LDA     _qsortops_FA69
                STA     _fcc_fpr0
                PEI     _fcc_fpr0+2
                PEI     _fcc_fpr0
                LDA     #2
                PHA
                LDA     #200
                PHA
                PHA
                SEP     #$20
                MX      %10
                PHB
                PLA
                STA     _fcc_fpr0+2
                REP     #$20
                MX      %00
                LDA     #lv
                STA     _fcc_fpr0
                PLA
                PEI     _fcc_fpr0+2
                PEI     _fcc_fpr0
                FGX2_FARCALL qsort
                TSC
                CLC
                ADC     #12
                TCS
                LDA     #0
                STA     _fcc_img20
_qsortops_L70
                LDAL    KFGX_YIELD_MIRROR
                BEQ     *+5
                JSR     _fcc_safepoint
                LDA     _fcc_img20
                TAX
                SEC
                SBC     #200
                BVC     _qsortops_L73
                EOR     #$8000
_qsortops_L73
                BPL     _qsortops_L72
                LDA     _fcc_img20
                ASL
                TAX
                LDA:    lv,X
                TAX
                CMP     #5
                BEQ     _qsortops_L74
                LDA     #0
                STA     _fcc_img22
_qsortops_L74
_qsortops_L71
                INC     _fcc_img20
                BRA     _qsortops_L70
_qsortops_L72
                LDA     _fcc_img22
                BEQ     _qsortops_L75
                LDA     1,S   ; fccstk d=0 b=1
                TAX
                CLC
                ADC     #14
                STA     1,S   ; fccstk d=0 b=1
_qsortops_L75
                LDA     1,S   ; fccstk d=0 b=1
                TAY
                TSC
                CLC
                ADC     #main_FRAMESIZE-16
                TCS
                PLA
                STA     _fcc_img23
                PLA
                STA     _fcc_img22
                PLA
                STA     _fcc_img21
                PLA
                STA     _fcc_img20
                PLA
                STA     _fcc_img19
                PLA
                STA     _fcc_img18
                PLA
                STA     _fcc_img17
                PLA
                STA     _fcc_img16
                PLA
                STA     _fcc_fb
                TYA
                RTL
main_FRAMESIZE   EQU     34
main_STKGUARD    EQU     0
                FGX2_RELOC_COUNT 14
