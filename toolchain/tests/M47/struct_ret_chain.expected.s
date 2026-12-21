                FGX2_MODE 2
;---------------------------------------
; fcc 0.0 — generated from struct_ret_chain.c
;---------------------------------------

                MX      %00
                FGX2_EXPORT _struct_ret_chain_inner
_struct_ret_chain_inner            ENT
                PEI     _fcc_fb
                TSC
                SEC
                SBC     #_struct_ret_chain_inner_FRAMESIZE
                DO      _struct_ret_chain_inner_STKGUARD
                BCC     _struct_ret_chain_inner_stkovf
                CMP     _fcc_stkfloor
                BCS     _struct_ret_chain_inner_stkok
_struct_ret_chain_inner_stkovf       JMP     _fcc_stkoflow
                FIN
_struct_ret_chain_inner_stkok        TCS
                STA     _fcc_fb
                INC     _fcc_fb
                STZ     _fcc_fpr0
                STZ     _fcc_fpr0+2
                LDA     _fcc_fpr0
                STA     1,S   ; fccstk d=0 b=1
                LDA     _fcc_fpr0+2
                STA     3,S   ; fccstk d=0 b=3
                LDA     #0
                STA     5,S   ; fccstk d=0 b=5
                LDA     #0
                SEP     #$20
                MX      %10
                STA     7,S   ; fccstk d=0 b=7
                REP     #$20
                MX      %00
                DO      12+_struct_ret_chain_inner_FRAMESIZE/256
                TSC
                CLC
                ADC     #12+_struct_ret_chain_inner_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     12+_struct_ret_chain_inner_FRAMESIZE,S   ; fccstk d=0 b=12 fs
                FIN
                DO      10+_struct_ret_chain_inner_FRAMESIZE/256
                TSC
                CLC
                ADC     #10+_struct_ret_chain_inner_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     10+_struct_ret_chain_inner_FRAMESIZE,S   ; fccstk d=0 b=10 fs
                FIN
                DO      16+_struct_ret_chain_inner_FRAMESIZE/256
                TSC
                CLC
                ADC     #16+_struct_ret_chain_inner_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     16+_struct_ret_chain_inner_FRAMESIZE,S   ; fccstk d=0 b=16 fs
                FIN
                DO      14+_struct_ret_chain_inner_FRAMESIZE/256
                TSC
                CLC
                ADC     #14+_struct_ret_chain_inner_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     14+_struct_ret_chain_inner_FRAMESIZE,S   ; fccstk d=0 b=14 fs
                FIN
                LDA     g_err
                STA     5,S   ; fccstk d=0 b=5
                LDA     3,S   ; fccstk d=0 b=3
                STA     _fcc_fpr0+2
                LDA     1,S   ; fccstk d=0 b=1
                STA     _fcc_fpr0
                STZ     _fcc_fpr1
                STZ     _fcc_fpr1+2
                LDA     _fcc_fpr0
                CMP     _fcc_fpr1
                BNE     _struct_ret_chain_L0
                SEP     #$20
                MX      %10
                LDA     _fcc_fpr0+2
                CMP     _fcc_fpr1+2
                REP     #$20
                MX      %00
                BNE     _struct_ret_chain_L0
                LDA     #1
                BRA     _struct_ret_chain_L1
_struct_ret_chain_L0
                LDA     #0
_struct_ret_chain_L1
                SEP     #$20
                MX      %10
                STA     7,S   ; fccstk d=0 b=7
                REP     #$20
                MX      %00
                STZ     _fcc_ptr+2
                LDA     _fcc_fb
                CLC
                ADC     #0
                STA     _fcc_fpr0
                JSR     _fcc_bank_from_carrier
                STA     _fcc_fpr0+2
                LDA     _fcc_fpr0
                DO      8+_struct_ret_chain_inner_FRAMESIZE/256
                TSC
                CLC
                ADC     #8+_struct_ret_chain_inner_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     8+_struct_ret_chain_inner_FRAMESIZE,S   ; fccstk d=0 b=8 fs
                FIN
                STA     _fcc_fpr1+2
                DO      6+_struct_ret_chain_inner_FRAMESIZE/256
                TSC
                CLC
                ADC     #6+_struct_ret_chain_inner_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     6+_struct_ret_chain_inner_FRAMESIZE,S   ; fccstk d=0 b=6 fs
                FIN
                STA     _fcc_fpr1
                LDY     #6
_struct_ret_chain_L2
                LDA     [_fcc_fpr0],Y
                STA     [_fcc_fpr1],Y
                DEY
                DEY
                BPL     _struct_ret_chain_L2
                LDA     _fcc_fpr1
                STA     _fcc_fpr0
                LDA     _fcc_fpr1+2
                STA     _fcc_fpr0+2
                TAY
                TSC
                CLC
                ADC     #_struct_ret_chain_inner_FRAMESIZE
                TCS
                PLA
                STA     _fcc_fb
                TYA
                RTL
_struct_ret_chain_inner_FRAMESIZE   EQU     8
_struct_ret_chain_inner_STKGUARD    EQU     0
                FGX2_EXPORT _struct_ret_chain_middle
_struct_ret_chain_middle            ENT
                PEI     _fcc_fb
                TSC
                SEC
                SBC     #_struct_ret_chain_middle_FRAMESIZE
                DO      _struct_ret_chain_middle_STKGUARD
                BCC     _struct_ret_chain_middle_stkovf
                CMP     _fcc_stkfloor
                BCS     _struct_ret_chain_middle_stkok
_struct_ret_chain_middle_stkovf       JMP     _fcc_stkoflow
                FIN
_struct_ret_chain_middle_stkok        TCS
                STA     _fcc_fb
                INC     _fcc_fb
                DO      18+_struct_ret_chain_middle_FRAMESIZE/256
                TSC
                CLC
                ADC     #18+_struct_ret_chain_middle_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     18+_struct_ret_chain_middle_FRAMESIZE,S   ; fccstk d=0 b=18 fs
                FIN
                CMP     #0
                BNE     *+5
                BRL     _struct_ret_chain_L3
                DO      16+_struct_ret_chain_middle_FRAMESIZE/256
                TSC
                CLC
                ADC     #16+_struct_ret_chain_middle_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     16+_struct_ret_chain_middle_FRAMESIZE,S   ; fccstk d=0 b=16 fs
                FIN
                STA     _fcc_fpr0+2
                DO      14+_struct_ret_chain_middle_FRAMESIZE/256
                TSC
                CLC
                ADC     #14+_struct_ret_chain_middle_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     14+_struct_ret_chain_middle_FRAMESIZE,S   ; fccstk d=0 b=14 fs
                FIN
                PEI     _fcc_fpr0+2
                PHA
                DO      16+_struct_ret_chain_middle_FRAMESIZE/256
                TSC
                CLC
                ADC     #16+_struct_ret_chain_middle_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     16+_struct_ret_chain_middle_FRAMESIZE,S   ; fccstk d=4 b=12 fs
                FIN
                STA     _fcc_fpr0+2
                DO      14+_struct_ret_chain_middle_FRAMESIZE/256
                TSC
                CLC
                ADC     #14+_struct_ret_chain_middle_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     14+_struct_ret_chain_middle_FRAMESIZE,S   ; fccstk d=4 b=10 fs
                FIN
                PEI     _fcc_fpr0+2
                PHA
                STZ     _fcc_fpr0+2
                LDA     _fcc_fb
                CLC
                ADC     #0
                PEI     _fcc_fpr0+2
                PHA
                FGX2_FARCALL _struct_ret_chain_inner
                TAY
                TSC
                CLC
                ADC     #12
                TCS
                TYA
                DO      8+_struct_ret_chain_middle_FRAMESIZE/256
                TSC
                CLC
                ADC     #8+_struct_ret_chain_middle_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     8+_struct_ret_chain_middle_FRAMESIZE,S   ; fccstk d=0 b=8 fs
                FIN
                STA     _fcc_fpr1+2
                DO      6+_struct_ret_chain_middle_FRAMESIZE/256
                TSC
                CLC
                ADC     #6+_struct_ret_chain_middle_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     6+_struct_ret_chain_middle_FRAMESIZE,S   ; fccstk d=0 b=6 fs
                FIN
                STA     _fcc_fpr1
                LDY     #6
_struct_ret_chain_L4
                LDA     [_fcc_fpr0],Y
                STA     [_fcc_fpr1],Y
                DEY
                DEY
                BPL     _struct_ret_chain_L4
                LDA     _fcc_fpr1
                STA     _fcc_fpr0
                LDA     _fcc_fpr1+2
                STA     _fcc_fpr0+2
                TAY
                TSC
                CLC
                ADC     #_struct_ret_chain_middle_FRAMESIZE
                TCS
                PLA
                STA     _fcc_fb
                TYA
                RTL
_struct_ret_chain_L3
                STZ     _fcc_fpr0+2
                LDA     _fcc_fb
                CLC
                ADC     #8
                PEI     _fcc_fpr0+2
                PHA
                DO      20+_struct_ret_chain_middle_FRAMESIZE/256
                TSC
                CLC
                ADC     #20+_struct_ret_chain_middle_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     20+_struct_ret_chain_middle_FRAMESIZE,S   ; fccstk d=4 b=16 fs
                FIN
                STA     _fcc_fpr1+2
                DO      18+_struct_ret_chain_middle_FRAMESIZE/256
                TSC
                CLC
                ADC     #18+_struct_ret_chain_middle_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     18+_struct_ret_chain_middle_FRAMESIZE,S   ; fccstk d=4 b=14 fs
                FIN
                PEI     _fcc_fpr1+2
                PHA
                DO      20+_struct_ret_chain_middle_FRAMESIZE/256
                TSC
                CLC
                ADC     #20+_struct_ret_chain_middle_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     20+_struct_ret_chain_middle_FRAMESIZE,S   ; fccstk d=8 b=12 fs
                FIN
                STA     _fcc_fpr1+2
                DO      18+_struct_ret_chain_middle_FRAMESIZE/256
                TSC
                CLC
                ADC     #18+_struct_ret_chain_middle_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     18+_struct_ret_chain_middle_FRAMESIZE,S   ; fccstk d=8 b=10 fs
                FIN
                PEI     _fcc_fpr1+2
                PHA
                STZ     _fcc_fpr1+2
                LDA     _fcc_fb
                CLC
                ADC     #16
                PEI     _fcc_fpr1+2
                PHA
                FGX2_FARCALL _struct_ret_chain_inner
                TAY
                TSC
                CLC
                ADC     #12
                TCS
                TYA
                LDA     _fcc_fpr0
                STA     _fcc_fpr1
                LDA     _fcc_fpr0+2
                STA     _fcc_fpr1+2
                TAY
                PLA
                STA     _fcc_fpr0
                PLA
                STA     _fcc_fpr0+2
                TYA
                LDY     #6
_struct_ret_chain_L5
                LDA     [_fcc_fpr1],Y
                STA     [_fcc_fpr0],Y
                DEY
                DEY
                BPL     _struct_ret_chain_L5
                LDA     13,S   ; fccstk d=0 b=13
                TAX
                INC
                STA     13,S   ; fccstk d=0 b=13
                STZ     _fcc_ptr+2
                LDA     _fcc_fb
                CLC
                ADC     #8
                STA     _fcc_fpr0
                JSR     _fcc_bank_from_carrier
                STA     _fcc_fpr0+2
                LDA     _fcc_fpr0
                DO      8+_struct_ret_chain_middle_FRAMESIZE/256
                TSC
                CLC
                ADC     #8+_struct_ret_chain_middle_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     8+_struct_ret_chain_middle_FRAMESIZE,S   ; fccstk d=0 b=8 fs
                FIN
                STA     _fcc_fpr1+2
                DO      6+_struct_ret_chain_middle_FRAMESIZE/256
                TSC
                CLC
                ADC     #6+_struct_ret_chain_middle_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     6+_struct_ret_chain_middle_FRAMESIZE,S   ; fccstk d=0 b=6 fs
                FIN
                STA     _fcc_fpr1
                LDY     #6
_struct_ret_chain_L6
                LDA     [_fcc_fpr0],Y
                STA     [_fcc_fpr1],Y
                DEY
                DEY
                BPL     _struct_ret_chain_L6
                LDA     _fcc_fpr1
                STA     _fcc_fpr0
                LDA     _fcc_fpr1+2
                STA     _fcc_fpr0+2
                TAY
                TSC
                CLC
                ADC     #_struct_ret_chain_middle_FRAMESIZE
                TCS
                PLA
                STA     _fcc_fb
                TYA
                RTL
_struct_ret_chain_middle_FRAMESIZE   EQU     24
_struct_ret_chain_middle_STKGUARD    EQU     0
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
                STZ     _fcc_fpr0+2
                LDA     _fcc_fb
                CLC
                ADC     #0
                PEI     _fcc_fpr0+2
                PHA
                LDA     #1
                PHA
                PHB
                PHB
                PLA
                STA     _fcc_fpr1+2
                LDA     #_struct_ret_chain_S1
                PEI     _fcc_fpr1+2
                PHA
                PHB
                PHB
                PLA
                STA     _fcc_fpr1+2
                LDA     #_struct_ret_chain_S0
                PEI     _fcc_fpr1+2
                PHA
                STZ     _fcc_fpr1+2
                LDA     _fcc_fb
                CLC
                ADC     #8
                PEI     _fcc_fpr1+2
                PHA
                FGX2_FARCALL _struct_ret_chain_middle
                TAY
                TSC
                CLC
                ADC     #14
                TCS
                TYA
                LDA     _fcc_fpr0
                STA     _fcc_fpr1
                LDA     _fcc_fpr0+2
                STA     _fcc_fpr1+2
                TAY
                PLA
                STA     _fcc_fpr0
                PLA
                STA     _fcc_fpr0+2
                TYA
                LDY     #6
_struct_ret_chain_L7
                LDA     [_fcc_fpr1],Y
                STA     [_fcc_fpr0],Y
                DEY
                DEY
                BPL     _struct_ret_chain_L7
                STZ     _fcc_fpr0+2
                LDA     _fcc_fb
                CLC
                ADC     #16
                PEI     _fcc_fpr0+2
                PHA
                LDA     #0
                PHA
                PHB
                PHB
                PLA
                STA     _fcc_fpr1+2
                LDA     #_struct_ret_chain_S1
                PEI     _fcc_fpr1+2
                PHA
                PHB
                PHB
                PLA
                STA     _fcc_fpr1+2
                LDA     #_struct_ret_chain_S2
                PEI     _fcc_fpr1+2
                PHA
                STZ     _fcc_fpr1+2
                LDA     _fcc_fb
                CLC
                ADC     #24
                PEI     _fcc_fpr1+2
                PHA
                FGX2_FARCALL _struct_ret_chain_middle
                TAY
                TSC
                CLC
                ADC     #14
                TCS
                TYA
                LDA     _fcc_fpr0
                STA     _fcc_fpr1
                LDA     _fcc_fpr0+2
                STA     _fcc_fpr1+2
                TAY
                PLA
                STA     _fcc_fpr0
                PLA
                STA     _fcc_fpr0+2
                TYA
                LDY     #6
_struct_ret_chain_L8
                LDA     [_fcc_fpr1],Y
                STA     [_fcc_fpr0],Y
                DEY
                DEY
                BPL     _struct_ret_chain_L8
                LDA     7,S   ; fccstk d=0 b=7
                AND     #$00FF
                BEQ     _struct_ret_chain_L10
                LDA     5,S   ; fccstk d=0 b=5
                TAX
                CMP     #2
                BNE     _struct_ret_chain_L10
                LDA     3,S   ; fccstk d=0 b=3
                STA     _fcc_fpr0+2
                LDA     1,S   ; fccstk d=0 b=1
                STA     _fcc_fpr0
                LDA     _fcc_fpr0+2
                AND     #$00FF
                ORA     _fcc_fpr0
                BEQ     _struct_ret_chain_L9
_struct_ret_chain_L10
                LDA     #1
                TAY
                TSC
                CLC
                ADC     #main_FRAMESIZE-2
                TCS
                BRL     main_bandx
_struct_ret_chain_L9
                LDA     23,S   ; fccstk d=0 b=23
                AND     #$00FF
                BEQ     _struct_ret_chain_L12
                LDA     21,S   ; fccstk d=0 b=21
                TAX
                CMP     #3
                BNE     _struct_ret_chain_L12
                LDA     19,S   ; fccstk d=0 b=19
                STA     _fcc_fpr0+2
                LDA     17,S   ; fccstk d=0 b=17
                STA     _fcc_fpr0
                LDA     _fcc_fpr0+2
                AND     #$00FF
                ORA     _fcc_fpr0
                BEQ     _struct_ret_chain_L11
_struct_ret_chain_L12
                LDA     #2
                TAY
                TSC
                CLC
                ADC     #main_FRAMESIZE-2
                TCS
                BRL     main_bandx
_struct_ret_chain_L11
                STZ     _fcc_fpr0+2
                LDA     _fcc_fb
                CLC
                ADC     #32
                STA     _fcc_fpr0
                STZ     _fcc_ptr+2
                LDA     _fcc_fb
                CLC
                ADC     #16
                STA     _fcc_fpr1
                JSR     _fcc_bank_from_carrier
                STA     _fcc_fpr1+2
                LDA     _fcc_fpr1
                LDY     #6
_struct_ret_chain_L13
                LDA     [_fcc_fpr1],Y
                STA     [_fcc_fpr0],Y
                DEY
                DEY
                BPL     _struct_ret_chain_L13
                LDA     39,S   ; fccstk d=0 b=39
                AND     #$00FF
                BEQ     _struct_ret_chain_L15
                LDA     37,S   ; fccstk d=0 b=37
                TAX
                CMP     #3
                BNE     _struct_ret_chain_L15
                LDA     35,S   ; fccstk d=0 b=35
                STA     _fcc_fpr0+2
                LDA     33,S   ; fccstk d=0 b=33
                STA     _fcc_fpr0
                LDA     _fcc_fpr0+2
                AND     #$00FF
                ORA     _fcc_fpr0
                BEQ     _struct_ret_chain_L14
_struct_ret_chain_L15
                LDA     #3
                TAY
                TSC
                CLC
                ADC     #main_FRAMESIZE-2
                TCS
                BRL     main_bandx
_struct_ret_chain_L14
                LDA     #0
                STA     _fcc_img16
                STZ     _fcc_fpr0+2
                LDA     _fcc_fb
                CLC
                ADC     #42
                PEI     _fcc_fpr0+2
                PHA
                PHB
                PHB
                PLA
                STA     _fcc_fpr1+2
                LDA     #_struct_ret_chain_S1
                PEI     _fcc_fpr1+2
                PHA
                PHB
                PHB
                PLA
                STA     _fcc_fpr1+2
                LDA     #_struct_ret_chain_S3
                PEI     _fcc_fpr1+2
                PHA
                STZ     _fcc_fpr1+2
                LDA     _fcc_fb
                CLC
                ADC     #50
                PEI     _fcc_fpr1+2
                PHA
                FGX2_FARCALL _struct_ret_chain_inner
                TAY
                TSC
                CLC
                ADC     #12
                TCS
                TYA
                LDA     _fcc_fpr0
                STA     _fcc_fpr1
                LDA     _fcc_fpr0+2
                STA     _fcc_fpr1+2
                TAY
                PLA
                STA     _fcc_fpr0
                PLA
                STA     _fcc_fpr0+2
                TYA
                LDY     #6
_struct_ret_chain_L16
                LDA     [_fcc_fpr1],Y
                STA     [_fcc_fpr0],Y
                DEY
                DEY
                BPL     _struct_ret_chain_L16
_struct_ret_chain_L17
                LDAL    KFGX_YIELD_MIRROR
                BEQ     *+5
                JSR     _fcc_safepoint
                LDA     _fcc_img16
                TAX
                SEC
                SBC     #1
                BVC     _struct_ret_chain_L20
                EOR     #$8000
_struct_ret_chain_L20
                BPL     _struct_ret_chain_L19
                LDA     49,S   ; fccstk d=0 b=49
                AND     #$00FF
                BEQ     _struct_ret_chain_L22
                LDA     47,S   ; fccstk d=0 b=47
                TAX
                CMP     #2
                BNE     _struct_ret_chain_L22
                LDA     45,S   ; fccstk d=0 b=45
                STA     _fcc_fpr0+2
                LDA     43,S   ; fccstk d=0 b=43
                STA     _fcc_fpr0
                LDA     _fcc_fpr0+2
                AND     #$00FF
                ORA     _fcc_fpr0
                BEQ     _struct_ret_chain_L21
_struct_ret_chain_L22
                LDA     #4
                TAY
                TSC
                CLC
                ADC     #main_FRAMESIZE-2
                TCS
                BRA     main_bandx
_struct_ret_chain_L21
_struct_ret_chain_L18
                INC     _fcc_img16
                BRA     _struct_ret_chain_L17
_struct_ret_chain_L19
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
main_FRAMESIZE   EQU     60
main_STKGUARD    EQU     0
                FGX2_RELOC_COUNT 9
