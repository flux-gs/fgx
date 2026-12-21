                FGX2_MODE 2
;---------------------------------------
; fcc 0.0 — generated from elem_addr_cse.c
;---------------------------------------

                MX      %00
                FGX2_EXPORT touch
touch            ENT
                PEI     _fcc_fb
                TSC
                DO      touch_STKGUARD
                BCC     touch_stkovf
                CMP     _fcc_stkfloor
                BCS     touch_stkok
touch_stkovf       JMP     _fcc_stkoflow
                FIN
touch_stkok
                STA     _fcc_fb
                INC     _fcc_fb
                INC     _elem_addr_cse_calls
                DO      6+touch_FRAMESIZE/256
                TSC
                CLC
                ADC     #6+touch_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     6+touch_FRAMESIZE,S   ; fccstk d=0 b=6 fs
                FIN
                STA     _fcc_tmp_b
                ASL
                ASL
                CLC
                ADC     _fcc_tmp_b
                ASL
                CLC
                ADC     _fcc_tmp_b
                ASL
                ASL
                CLC
                ADC     _fcc_tmp_b
                ASL
                CLC
                ADC     #arr
                STA     _fcc_fpr0
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     #900
                TAX
                DO      6+touch_FRAMESIZE/256
                TSC
                CLC
                ADC     #6+touch_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     6+touch_FRAMESIZE,S   ; fccstk d=0 b=6 fs
                FIN
                STA     _fcc_tmp_b
                TXA
                CLC
                ADC     _fcc_tmp_b
                LDY     #86
                STA     [_fcc_fpr0],Y
                DO      6+touch_FRAMESIZE/256
                TSC
                CLC
                ADC     #6+touch_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     6+touch_FRAMESIZE,S   ; fccstk d=0 b=6 fs
                FIN
                TAY
                PLA
                STA     _fcc_fb
                TYA
                RTL
touch_FRAMESIZE   EQU     0
touch_STKGUARD    EQU     0
                FGX2_EXPORT main
main            ENT
                PEI     _fcc_fb
                PEI     _fcc_img16
                PEI     _fcc_img17
                TSC
                SEC
                SBC     #main_FRAMESIZE-4
                DO      main_STKGUARD
                BCC     main_stkovf
                CMP     _fcc_stkfloor
                BCS     main_stkok
main_stkovf       JMP     _fcc_stkoflow
                FIN
main_stkok        TCS
                STA     _fcc_fb
                INC     _fcc_fb
                STZ     _fcc_img17
                LDA     #0
                STA     _fcc_img16
_elem_addr_cse_L0
                LDAL    KFGX_YIELD_MIRROR
                BEQ     *+5
                JSR     _fcc_safepoint
                LDA     _fcc_img16
                SEC
                SBC     #8
                BVC     _elem_addr_cse_L3
                EOR     #$8000
_elem_addr_cse_L3
                BPL     _elem_addr_cse_L2
                LDA     _fcc_img16
                STA     _fcc_tmp_b
                ASL
                ASL
                CLC
                ADC     _fcc_tmp_b
                ASL
                CLC
                ADC     _fcc_tmp_b
                ASL
                ASL
                CLC
                ADC     _fcc_tmp_b
                ASL
                CLC
                ADC     #arr
                STA     _fcc_fpr0
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     _fcc_img16
                STA     [_fcc_fpr0]
                LDA     _fcc_img16
                STA     _fcc_tmp_b
                ASL
                ASL
                CLC
                ADC     _fcc_tmp_b
                ASL
                LDY     #2
                STA     [_fcc_fpr0],Y
                LDA     _fcc_img16
                TAX
                AND     #1
                AND     #$00FF
                SEP     #$20
                MX      %10
                LDY     #4
                STA     [_fcc_fpr0],Y
                REP     #$20
                MX      %00
                LDA     #100
                CLC
                ADC     _fcc_img16
                LDY     #86
                STA     [_fcc_fpr0],Y
                LDA     #1000
                CLC
                ADC     _fcc_img16
                LDY     #88
                STA     [_fcc_fpr0],Y
_elem_addr_cse_L1
                INC     _fcc_img16
                BRA     _elem_addr_cse_L0
_elem_addr_cse_L2
                LDA     #2
                STA     _fcc_img16
                STA     _fcc_tmp_b
                ASL
                ASL
                CLC
                ADC     _fcc_tmp_b
                ASL
                CLC
                ADC     _fcc_tmp_b
                ASL
                ASL
                CLC
                ADC     _fcc_tmp_b
                ASL
                CLC
                ADC     #arr
                STA     _fcc_fpr0
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     [_fcc_fpr0]
                STA     _fcc_img17
                CMP     #2
                BNE     _elem_addr_cse_L4
                LDA     #5
                STA     _fcc_img16
_elem_addr_cse_L4
                LDA     _fcc_img17
                PHA
                LDA     _fcc_img16
                STA     _fcc_tmp_b
                ASL
                ASL
                CLC
                ADC     _fcc_tmp_b
                ASL
                CLC
                ADC     _fcc_tmp_b
                ASL
                ASL
                CLC
                ADC     _fcc_tmp_b
                ASL
                CLC
                ADC     #arr
                STA     _fcc_fpr0
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     [_fcc_fpr0]
                STA     _fcc_tmp_b
                PLA
                CLC
                ADC     _fcc_tmp_b
                STA     _fcc_img17
                TAX
                CMP     #7
                BEQ     _elem_addr_cse_L5
                LDA     #1
                TAY
                TSC
                CLC
                ADC     #main_FRAMESIZE-4
                TCS
                BRL     main_bandx
_elem_addr_cse_L5
                LDA     #3
                STA     _fcc_img16
                LDA     #6
                STA     3,S   ; fccstk d=0 b=3
                LDA     _fcc_img16
                STA     _fcc_tmp_b
                ASL
                ASL
                CLC
                ADC     _fcc_tmp_b
                ASL
                CLC
                ADC     _fcc_tmp_b
                ASL
                ASL
                CLC
                ADC     _fcc_tmp_b
                ASL
                CLC
                ADC     #arr
                STA     _fcc_fpr0
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDY     #2
                LDA     [_fcc_fpr0],Y
                STA     _fcc_img17
                LDY     #4
                LDA     [_fcc_fpr0],Y
                AND     #$00FF
                BEQ     _elem_addr_cse_L6
                LDA     _fcc_img17
                PHA
                LDA     5,S   ; fccstk d=2 b=3
                STA     _fcc_tmp_b
                ASL
                ASL
                CLC
                ADC     _fcc_tmp_b
                ASL
                CLC
                ADC     _fcc_tmp_b
                ASL
                ASL
                CLC
                ADC     _fcc_tmp_b
                ASL
                CLC
                ADC     #arr
                STA     _fcc_fpr0
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDY     #2
                LDA     [_fcc_fpr0],Y
                STA     _fcc_tmp_b
                PLA
                CLC
                ADC     _fcc_tmp_b
                STA     _fcc_img17
_elem_addr_cse_L6
                LDA     _fcc_img17
                PHA
                LDA     _fcc_img16
                STA     _fcc_tmp_b
                ASL
                ASL
                CLC
                ADC     _fcc_tmp_b
                ASL
                CLC
                ADC     _fcc_tmp_b
                ASL
                ASL
                CLC
                ADC     _fcc_tmp_b
                ASL
                CLC
                ADC     #arr
                STA     _fcc_fpr0
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDY     #2
                LDA     [_fcc_fpr0],Y
                STA     _fcc_tmp_b
                PLA
                CLC
                ADC     _fcc_tmp_b
                STA     _fcc_img17
                TAX
                CMP     #120
                BEQ     _elem_addr_cse_L7
                LDA     #2
                TAY
                TSC
                CLC
                ADC     #main_FRAMESIZE-4
                TCS
                BRL     main_bandx
_elem_addr_cse_L7
                LDA     #4
                STA     _fcc_img16
                STA     _fcc_tmp_b
                ASL
                ASL
                CLC
                ADC     _fcc_tmp_b
                ASL
                CLC
                ADC     _fcc_tmp_b
                ASL
                ASL
                CLC
                ADC     _fcc_tmp_b
                ASL
                CLC
                ADC     #arr
                STA     _fcc_fpr0
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDY     #86
                LDA     [_fcc_fpr0],Y
                STA     _fcc_img17
                TAX
                CMP     #104
                BNE     _elem_addr_cse_L8
                LDA     _fcc_img16
                PHA
                FGX2_FARCALL touch
                PLY
_elem_addr_cse_L8
                LDA     _fcc_img17
                PHA
                LDA     _fcc_img16
                STA     _fcc_tmp_b
                ASL
                ASL
                CLC
                ADC     _fcc_tmp_b
                ASL
                CLC
                ADC     _fcc_tmp_b
                ASL
                ASL
                CLC
                ADC     _fcc_tmp_b
                ASL
                CLC
                ADC     #arr
                STA     _fcc_fpr0
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDY     #86
                LDA     [_fcc_fpr0],Y
                STA     _fcc_tmp_b
                PLA
                CLC
                ADC     _fcc_tmp_b
                STA     _fcc_img17
                TAX
                CMP     #1008
                BEQ     _elem_addr_cse_L9
                LDA     #3
                TAY
                TSC
                CLC
                ADC     #main_FRAMESIZE-4
                TCS
                BRL     main_bandx
_elem_addr_cse_L9
                STZ     _fcc_img17
                LDA     #0
                STA     _fcc_img16
_elem_addr_cse_L10
                LDAL    KFGX_YIELD_MIRROR
                BEQ     *+5
                JSR     _fcc_safepoint
                LDA     _fcc_img16
                TAX
                SEC
                SBC     #8
                BVC     _elem_addr_cse_L13
                EOR     #$8000
_elem_addr_cse_L13
                BPL     _elem_addr_cse_L12
                LDA     _fcc_img17
                PHA
                LDA     _fcc_img16
                STA     _fcc_tmp_b
                ASL
                ASL
                CLC
                ADC     _fcc_tmp_b
                ASL
                CLC
                ADC     _fcc_tmp_b
                ASL
                ASL
                CLC
                ADC     _fcc_tmp_b
                ASL
                CLC
                ADC     #arr
                STA     _fcc_fpr0
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     [_fcc_fpr0]
                STA     _fcc_tmp_b
                PLA
                CLC
                ADC     _fcc_tmp_b
                STA     _fcc_img17
                LDA     _fcc_fpr0
                STA     _fcc_fpr1
                LDA     _fcc_fpr0+2
                STA     _fcc_fpr1+2
                LDA     [_fcc_fpr1]
                PHA
                LDY     #2
                LDA     [_fcc_fpr1],Y
                STA     _fcc_tmp_b
                PLA
                CLC
                ADC     _fcc_tmp_b
                LDY     #88
                STA     [_fcc_fpr0],Y
_elem_addr_cse_L11
                INC     _fcc_img16
                BRA     _elem_addr_cse_L10
_elem_addr_cse_L12
                LDA     _fcc_img17
                TAX
                CMP     #28
                BEQ     _elem_addr_cse_L14
                LDA     #4
                TAY
                TSC
                CLC
                ADC     #main_FRAMESIZE-4
                TCS
                BRL     main_bandx
_elem_addr_cse_L14
                STZ     _fcc_img16
                LDA     #0
                STA     _fcc_img17
_elem_addr_cse_L15
                LDAL    KFGX_YIELD_MIRROR
                BEQ     *+5
                JSR     _fcc_safepoint
                LDA     _fcc_img16
                TAX
                SEC
                SBC     #8
                BVC     _elem_addr_cse_L18
                EOR     #$8000
_elem_addr_cse_L18
                BPL     _elem_addr_cse_L17
                LDA     _fcc_img17
                PHA
                LDA     _fcc_img16
                STA     _fcc_tmp_b
                ASL
                ASL
                CLC
                ADC     _fcc_tmp_b
                ASL
                CLC
                ADC     _fcc_tmp_b
                ASL
                ASL
                CLC
                ADC     _fcc_tmp_b
                ASL
                CLC
                ADC     #arr
                STA     _fcc_fpr0
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDY     #88
                LDA     [_fcc_fpr0],Y
                STA     _fcc_tmp_b
                PLA
                CLC
                ADC     _fcc_tmp_b
                STA     _fcc_img17
_elem_addr_cse_L16
                INC     _fcc_img16
                BRA     _elem_addr_cse_L15
_elem_addr_cse_L17
                LDA     _fcc_img17
                TAX
                CMP     #308
                BEQ     _elem_addr_cse_L19
                LDA     #5
                TAY
                TSC
                CLC
                ADC     #main_FRAMESIZE-4
                TCS
                BRL     main_bandx
_elem_addr_cse_L19
                STZ     _fcc_img16
                STZ     _fcc_img17
                LDA     #0
                STA     7,S   ; fccstk d=0 b=7
                LDA     7,S   ; fccstk d=0 b=7
                STA     _fcc_img0
_elem_addr_cse_L20
                LDAL    KFGX_YIELD_MIRROR
                BEQ     *+5
                JSR     _fcc_safepoint
                LDA     _fcc_img16
                TAX
                SEC
                SBC     #7
                BVC     _elem_addr_cse_L22
                EOR     #$8000
_elem_addr_cse_L22
                BPL     _elem_addr_cse_L21
                LDA     _fcc_img17
                PHA
                LDA     _fcc_img16
                STA     _fcc_tmp_b
                ASL
                ASL
                CLC
                ADC     _fcc_tmp_b
                ASL
                CLC
                ADC     _fcc_tmp_b
                ASL
                ASL
                CLC
                ADC     _fcc_tmp_b
                ASL
                CLC
                ADC     #arr
                STA     _fcc_fpr0
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     [_fcc_fpr0]
                STA     _fcc_tmp_b
                PLA
                CLC
                ADC     _fcc_tmp_b
                STA     _fcc_img17
                INC     _fcc_img16
                LDA     _fcc_img17
                PHA
                LDA     _fcc_img16
                STA     _fcc_tmp_b
                ASL
                ASL
                CLC
                ADC     _fcc_tmp_b
                ASL
                CLC
                ADC     _fcc_tmp_b
                ASL
                ASL
                CLC
                ADC     _fcc_tmp_b
                ASL
                CLC
                ADC     #arr
                STA     _fcc_fpr0
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     [_fcc_fpr0]
                STA     _fcc_tmp_b
                PLA
                CLC
                ADC     _fcc_tmp_b
                STA     _fcc_img17
                INC     _fcc_img0
                BRL     _elem_addr_cse_L20
_elem_addr_cse_L21
                LDA     _fcc_img0
                STA     7,S   ; fccstk d=0 b=7
                LDA     _fcc_img17
                TAX
                CMP     #49
                BNE     _elem_addr_cse_L24
                LDA     7,S   ; fccstk d=0 b=7
                TAX
                CMP     #7
                BEQ     _elem_addr_cse_L23
_elem_addr_cse_L24
                LDA     #6
                TAY
                TSC
                CLC
                ADC     #main_FRAMESIZE-4
                TCS
                BRL     main_bandx
_elem_addr_cse_L23
                LDA     #1
                STA     _fcc_img16
                LDA     #0
                STA     _fcc_img17
main_uL_again
                LDA     _fcc_img17
                PHA
                LDA     _fcc_img16
                STA     _fcc_tmp_b
                ASL
                ASL
                CLC
                ADC     _fcc_tmp_b
                ASL
                CLC
                ADC     _fcc_tmp_b
                ASL
                ASL
                CLC
                ADC     _fcc_tmp_b
                ASL
                CLC
                ADC     #arr
                STA     _fcc_fpr0
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDY     #2
                LDA     [_fcc_fpr0],Y
                STA     _fcc_tmp_b
                PLA
                CLC
                ADC     _fcc_tmp_b
                STA     _fcc_img17
                LDA     _fcc_img16
                TAX
                SEC
                SBC     #3
                BVC     _elem_addr_cse_L26
                EOR     #$8000
_elem_addr_cse_L26
                BPL     _elem_addr_cse_L25
                INC     _fcc_img16
                LDAL    KFGX_YIELD_MIRROR
                BEQ     *+5
                JSR     _fcc_safepoint
                BRA     main_uL_again
_elem_addr_cse_L25
                LDA     _fcc_img17
                TAX
                CMP     #60
                BEQ     _elem_addr_cse_L27
                LDA     #7
                TAY
                TSC
                CLC
                ADC     #main_FRAMESIZE-4
                TCS
                BRA     main_bandx
_elem_addr_cse_L27
                LDA     _elem_addr_cse_calls
                TAX
                CMP     #1
                BEQ     _elem_addr_cse_L28
                LDA     #8
                TAY
                TSC
                CLC
                ADC     #main_FRAMESIZE-4
                TCS
                BRA     main_bandx
_elem_addr_cse_L28
                LDA     #42
                TAY
                TSC
                CLC
                ADC     #main_FRAMESIZE-4
                TCS
main_bandx
                PLA
                STA     _fcc_img17
                PLA
                STA     _fcc_img16
                PLA
                STA     _fcc_fb
                TYA
                RTL
main_FRAMESIZE   EQU     12
main_STKGUARD    EQU     0
                FGX2_RELOC_COUNT 4
