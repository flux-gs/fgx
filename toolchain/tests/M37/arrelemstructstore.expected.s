                FGX2_MODE 2
;---------------------------------------
; fcc 0.0 — generated from arrelemstructstore.c
;---------------------------------------

                MX      %00
                FGX2_EXPORT _arrelemstructstore_seed
_arrelemstructstore_seed            ENT
                PHA
                DO      _arrelemstructstore_seed_STKGUARD
                BCC     _arrelemstructstore_seed_stkovf
                CMP     _fcc_stkfloor
                BCS     _arrelemstructstore_seed_stkok
_arrelemstructstore_seed_stkovf       JMP     _fcc_stkoflow
                FIN
_arrelemstructstore_seed_stkok
                LDA     #4369
                STA     g_src+0
                LDA     #$2222
                STA     _fcc_long_hi
                LDA     #$3333
                STA     g_src+2
                TAY
                LDA     _fcc_long_hi
                STA     g_src+4
                TYA
                LDA     #17476
                STA     g_src+6
                STZ     g_zero+0
                STZ     _fcc_long_hi
                LDA     #$0000
                STA     g_zero+2
                TAY
                LDA     _fcc_long_hi
                STA     g_zero+4
                TYA
                STZ     g_zero+6
                LDA     #0
                STA     _fcc_img0
_arrelemstructstore_L0
                LDAL    KFGX_YIELD_MIRROR
                BEQ     *+5
                JSR     _fcc_safepoint
                LDA     _fcc_img0
                TAX
                SEC
                SBC     #3
                BVC     _arrelemstructstore_L3
                EOR     #$8000
_arrelemstructstore_L3
                BMI     *+5
                BRL     _arrelemstructstore_L2
                LDA     _fcc_img0
                STA     _fcc_tmp_b
                ASL
                CLC
                ADC     _fcc_tmp_b
                ASL
                ASL
                CLC
                ADC     #gt
                STA     _fcc_fpr0
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     #49374
                STA     [_fcc_fpr0]
                LDA     _fcc_fpr0
                CLC
                ADC     #10
                STA     _fcc_fpr0
                LDA     #48879
                STA     [_fcc_fpr0]
                LDA     _fcc_img0
                STA     _fcc_tmp_b
                ASL
                CLC
                ADC     _fcc_tmp_b
                ASL
                ASL
                CLC
                ADC     #gt
                STA     _fcc_fpr0
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     _fcc_fpr0
                INC
                INC
                STA     _fcc_fpr0
                LDA     #36864
                CLC
                ADC     _fcc_img0
                STA     [_fcc_fpr0]
                LDA     _fcc_img0
                STA     _fcc_tmp_b
                ASL
                CLC
                ADC     _fcc_tmp_b
                ASL
                ASL
                CLC
                ADC     #gt
                STA     _fcc_fpr0
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     _fcc_fpr0
                CLC
                ADC     #4
                STA     _fcc_fpr0
                LDA     #$000A
                STA     _fcc_long_hi
                LDA     #$0000
                TAY
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                LDA     _fcc_img0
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
                STA     [_fcc_fpr0]
                TAX
                LDA     _fcc_long_hi
                LDY     #2
                STA     [_fcc_fpr0],Y
                TXA
                LDA     _fcc_img0
                STA     _fcc_tmp_b
                ASL
                CLC
                ADC     _fcc_tmp_b
                ASL
                ASL
                CLC
                ADC     #gt
                STA     _fcc_fpr0
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     _fcc_fpr0
                CLC
                ADC     #8
                STA     _fcc_fpr0
                LDA     #45056
                CLC
                ADC     _fcc_img0
                STA     [_fcc_fpr0]
_arrelemstructstore_L1
                INC     _fcc_img0
                BRL     _arrelemstructstore_L0
_arrelemstructstore_L2
                LDA     #61453
                STA     gt+36
                LDA     #65261
                STA     gt+46
                LDA     #30583
                STA     gt+38
                LDA     #$8888
                STA     _fcc_long_hi
                LDA     #$9999
                STA     gt+40
                TAY
                LDA     _fcc_long_hi
                STA     gt+42
                TYA
                LDA     #26214
                STA     gt+44
                STZ     g_dst+0
                STZ     _fcc_long_hi
                LDA     #$0000
                STA     g_dst+2
                TAY
                LDA     _fcc_long_hi
                STA     g_dst+4
                TYA
                LDA     #0
                STA     g_dst+6
                PLX
                RTL
_arrelemstructstore_seed_FRAMESIZE   EQU     2
_arrelemstructstore_seed_STKGUARD    EQU     0
                FGX2_EXPORT _arrelemstructstore_landed
_arrelemstructstore_landed            ENT
                DO      _arrelemstructstore_landed_STKGUARD
                BCC     _arrelemstructstore_landed_stkovf
                CMP     _fcc_stkfloor
                BCS     _arrelemstructstore_landed_stkok
_arrelemstructstore_landed_stkovf       JMP     _fcc_stkoflow
                FIN
_arrelemstructstore_landed_stkok
                DO      4+_arrelemstructstore_landed_FRAMESIZE/256
                TSC
                CLC
                ADC     #4+_arrelemstructstore_landed_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     4+_arrelemstructstore_landed_FRAMESIZE,S   ; fccstk d=0 b=4 fs
                FIN
                STA     _fcc_img0
                DO      6+_arrelemstructstore_landed_FRAMESIZE/256
                TSC
                CLC
                ADC     #6+_arrelemstructstore_landed_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     6+_arrelemstructstore_landed_FRAMESIZE,S   ; fccstk d=0 b=6 fs
                FIN
                STA     _fcc_img1
                STA     _fcc_fpr0+2
                LDA     _fcc_img0
                STA     _fcc_fpr0
                LDA     [_fcc_fpr0]
                TAX
                CMP     #4369
                BEQ     _arrelemstructstore_L4
                LDA     #1
                RTL
_arrelemstructstore_L4
                LDA     _fcc_img1
                STA     _fcc_fpr0+2
                LDA     _fcc_img0
                STA     _fcc_fpr0
                LDY     #4
                LDA     [_fcc_fpr0],Y
                STA     _fcc_long_hi
                LDY     #2
                LDA     [_fcc_fpr0],Y
                LDX     #13107
                STX     _fcc_long_b_lo
                LDX     #8738
                STX     _fcc_long_b_hi
                CMP     _fcc_long_b_lo
                BNE     _arrelemstructstore_L6
                LDA     _fcc_long_hi
                CMP     _fcc_long_b_hi
                BEQ     _arrelemstructstore_L5
_arrelemstructstore_L6
                LDA     #2
                RTL
_arrelemstructstore_L5
                LDA     _fcc_img1
                STA     _fcc_fpr0+2
                LDA     _fcc_img0
                STA     _fcc_fpr0
                LDY     #6
                LDA     [_fcc_fpr0],Y
                TAX
                CMP     #17476
                BEQ     _arrelemstructstore_L7
                LDA     #3
                RTL
_arrelemstructstore_L7
                LDA     #0
                RTL
_arrelemstructstore_landed_FRAMESIZE   EQU     0
_arrelemstructstore_landed_STKGUARD    EQU     0
                FGX2_EXPORT main
main            ENT
                PHA
                DO      main_STKGUARD
                BCC     main_stkovf
                CMP     _fcc_stkfloor
                BCS     main_stkok
main_stkovf       JMP     _fcc_stkoflow
                FIN
main_stkok
                PHA
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     #gt
                STA     _fcc_fpr0
                PLA
                LDA     _fcc_fpr0
                STA     gp
                LDA     _fcc_fpr0+2
                STA     gp+2
                FGX2_FARCALL _arrelemstructstore_seed
                LDA     #1
                STA     1,S   ; fccstk d=0 b=1
                STA     _fcc_tmp_b
                ASL
                CLC
                ADC     _fcc_tmp_b
                ASL
                ASL
                CLC
                ADC     #gt
                STA     _fcc_fpr0
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     _fcc_fpr0
                CLC
                ADC     #2
                STA     _fcc_fpr0
                PHB
                PHB
                PLA
                STA     _fcc_ptr+2
                LDA     #g_src
                STA     _fcc_fpr1
                JSR     _fcc_bank_from_carrier
                STA     _fcc_fpr1+2
                LDA     _fcc_fpr1
                LDY     #6
_arrelemstructstore_L8
                LDA     [_fcc_fpr1],Y
                STA     [_fcc_fpr0],Y
                DEY
                DEY
                BPL     _arrelemstructstore_L8
                PHA
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     #gt+14
                STA     _fcc_fpr0
                PLA
                PEI     _fcc_fpr0+2
                PEI     _fcc_fpr0
                FGX2_FARCALL _arrelemstructstore_landed
                PLY
                PLY
                CMP     #0
                BEQ     _arrelemstructstore_L9
                LDA     #1
                PHA
                PHA
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     #gt+14
                STA     _fcc_fpr0
                PLA
                PEI     _fcc_fpr0+2
                PEI     _fcc_fpr0
                FGX2_FARCALL _arrelemstructstore_landed
                PLY
                PLY
                STA     _fcc_tmp_b
                PLA
                CLC
                ADC     _fcc_tmp_b
                PLX
                RTL
_arrelemstructstore_L9
                LDA     gt+12
                CMP     #49374
                BEQ     _arrelemstructstore_L10
                LDA     #5
                PLX
                RTL
_arrelemstructstore_L10
                LDA     gt+22
                CMP     #48879
                BEQ     _arrelemstructstore_L11
                LDA     #6
                PLX
                RTL
_arrelemstructstore_L11
                LDA     gt+2
                CMP     #36864
                BEQ     _arrelemstructstore_L12
                LDA     #7
                PLX
                RTL
_arrelemstructstore_L12
                LDA     gt+26
                TAX
                CMP     #36866
                BEQ     _arrelemstructstore_L13
                LDA     #8
                PLX
                RTL
_arrelemstructstore_L13
                FGX2_FARCALL _arrelemstructstore_seed
                LDA     #2
                STA     1,S   ; fccstk d=0 b=1
                LDA     gp+2
                STA     _fcc_fpr0+2
                LDA     gp
                STA     _fcc_fpr0
                LDA     1,S   ; fccstk d=0 b=1
                STA     _fcc_tmp_b
                ASL
                CLC
                ADC     _fcc_tmp_b
                ASL
                ASL
                CLC
                ADC     _fcc_fpr0
                CLC
                ADC     #2
                STA     _fcc_fpr0
                PHB
                PHB
                PLA
                STA     _fcc_ptr+2
                LDA     #g_src
                STA     _fcc_fpr1
                JSR     _fcc_bank_from_carrier
                STA     _fcc_fpr1+2
                LDA     _fcc_fpr1
                LDY     #6
_arrelemstructstore_L14
                LDA     [_fcc_fpr1],Y
                STA     [_fcc_fpr0],Y
                DEY
                DEY
                BPL     _arrelemstructstore_L14
                PHA
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     #gt+26
                STA     _fcc_fpr0
                PLA
                PEI     _fcc_fpr0+2
                PEI     _fcc_fpr0
                FGX2_FARCALL _arrelemstructstore_landed
                PLY
                PLY
                CMP     #0
                BEQ     _arrelemstructstore_L15
                LDA     #10
                PHA
                PHA
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     #gt+26
                STA     _fcc_fpr0
                PLA
                PEI     _fcc_fpr0+2
                PEI     _fcc_fpr0
                FGX2_FARCALL _arrelemstructstore_landed
                PLY
                PLY
                STA     _fcc_tmp_b
                PLA
                CLC
                ADC     _fcc_tmp_b
                PLX
                RTL
_arrelemstructstore_L15
                LDA     gt+24
                CMP     #49374
                BEQ     _arrelemstructstore_L16
                LDA     #15
                PLX
                RTL
_arrelemstructstore_L16
                LDA     gt+34
                CMP     #48879
                BEQ     _arrelemstructstore_L17
                LDA     #16
                PLX
                RTL
_arrelemstructstore_L17
                LDA     gt+14
                TAX
                CMP     #36865
                BEQ     _arrelemstructstore_L18
                LDA     #17
                PLX
                RTL
_arrelemstructstore_L18
                FGX2_FARCALL _arrelemstructstore_seed
                LDA     #0
                STA     1,S   ; fccstk d=0 b=1
                PHB
                PHB
                PLA
                STA     _fcc_ptr+2
                LDA     #g_dst
                STA     _fcc_fpr0
                JSR     _fcc_bank_from_carrier
                STA     _fcc_fpr0+2
                LDA     1,S   ; fccstk d=0 b=1
                STA     _fcc_tmp_b
                ASL
                CLC
                ADC     _fcc_tmp_b
                ASL
                ASL
                CLC
                ADC     #gt
                STA     _fcc_fpr1
                PHB
                PHB
                PLA
                STA     _fcc_fpr1+2
                LDA     _fcc_fpr1
                CLC
                ADC     #2
                STA     _fcc_fpr1
                LDY     #6
_arrelemstructstore_L19
                LDA     [_fcc_fpr1],Y
                STA     [_fcc_fpr0],Y
                DEY
                DEY
                BPL     _arrelemstructstore_L19
                LDA     g_dst+0
                CMP     #36864
                BEQ     _arrelemstructstore_L20
                LDA     #20
                PLX
                RTL
_arrelemstructstore_L20
                LDA     g_dst+4
                STA     _fcc_long_hi
                LDA     g_dst+2
                LDX     #0
                STX     _fcc_long_b_lo
                LDX     #10
                STX     _fcc_long_b_hi
                CMP     _fcc_long_b_lo
                BNE     _arrelemstructstore_L22
                LDA     _fcc_long_hi
                CMP     _fcc_long_b_hi
                BEQ     _arrelemstructstore_L21
_arrelemstructstore_L22
                LDA     #21
                PLX
                RTL
_arrelemstructstore_L21
                LDA     g_dst+6
                CMP     #45056
                BEQ     _arrelemstructstore_L23
                LDA     #22
                PLX
                RTL
_arrelemstructstore_L23
                LDA     gt+2
                TAX
                CMP     #36864
                BEQ     _arrelemstructstore_L24
                LDA     #23
                PLX
                RTL
_arrelemstructstore_L24
                FGX2_FARCALL _arrelemstructstore_seed
                LDA     #2
                STA     1,S   ; fccstk d=0 b=1
                STA     _fcc_tmp_b
                ASL
                CLC
                ADC     _fcc_tmp_b
                ASL
                ASL
                CLC
                ADC     #gt
                STA     _fcc_fpr0
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     _fcc_fpr0
                CLC
                ADC     #2
                STA     _fcc_fpr0
                PHA
                PHB
                PHB
                PLA
                STA     _fcc_fpr1+2
                LDA     #gt+2
                STA     _fcc_fpr1
                PLA
                LDY     #6
_arrelemstructstore_L25
                LDA     [_fcc_fpr1],Y
                STA     [_fcc_fpr0],Y
                DEY
                DEY
                BPL     _arrelemstructstore_L25
                LDA     gt+26
                CMP     #36864
                BEQ     _arrelemstructstore_L26
                LDA     #30
                PLX
                RTL
_arrelemstructstore_L26
                LDA     gt+30
                STA     _fcc_long_hi
                LDA     gt+28
                LDX     #0
                STX     _fcc_long_b_lo
                LDX     #10
                STX     _fcc_long_b_hi
                CMP     _fcc_long_b_lo
                BNE     _arrelemstructstore_L28
                LDA     _fcc_long_hi
                CMP     _fcc_long_b_hi
                BEQ     _arrelemstructstore_L27
_arrelemstructstore_L28
                LDA     #31
                PLX
                RTL
_arrelemstructstore_L27
                LDA     gt+32
                CMP     #45056
                BEQ     _arrelemstructstore_L29
                LDA     #32
                PLX
                RTL
_arrelemstructstore_L29
                LDA     gt+24
                CMP     #49374
                BEQ     _arrelemstructstore_L30
                LDA     #33
                PLX
                RTL
_arrelemstructstore_L30
                LDA     gt+34
                CMP     #48879
                BEQ     _arrelemstructstore_L31
                LDA     #34
                PLX
                RTL
_arrelemstructstore_L31
                LDA     gt+2
                CMP     #36864
                BEQ     _arrelemstructstore_L32
                LDA     #35
                PLX
                RTL
_arrelemstructstore_L32
                LDA     gt+14
                TAX
                CMP     #36865
                BEQ     _arrelemstructstore_L33
                LDA     #36
                PLX
                RTL
_arrelemstructstore_L33
                FGX2_FARCALL _arrelemstructstore_seed
                LDA     #1
                STA     1,S   ; fccstk d=0 b=1
                STA     _fcc_tmp_b
                ASL
                CLC
                ADC     _fcc_tmp_b
                ASL
                ASL
                CLC
                ADC     #gt
                STA     _fcc_fpr0
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     _fcc_fpr0
                CLC
                ADC     #2
                STA     _fcc_fpr0
                PHB
                PHB
                PLA
                STA     _fcc_ptr+2
                LDA     #g_zero
                STA     _fcc_fpr1
                JSR     _fcc_bank_from_carrier
                STA     _fcc_fpr1+2
                LDA     _fcc_fpr1
                LDY     #6
_arrelemstructstore_L34
                LDA     [_fcc_fpr1],Y
                STA     [_fcc_fpr0],Y
                DEY
                DEY
                BPL     _arrelemstructstore_L34
                LDA     gt+14
                BEQ     _arrelemstructstore_L35
                LDA     #40
                PLX
                RTL
_arrelemstructstore_L35
                LDA     gt+18
                STA     _fcc_long_hi
                LDA     gt+16
                LDX     #0
                STX     _fcc_long_b_lo
                LDX     #0
                STX     _fcc_long_b_hi
                CMP     _fcc_long_b_lo
                BNE     _arrelemstructstore_L37
                LDA     _fcc_long_hi
                CMP     _fcc_long_b_hi
                BEQ     _arrelemstructstore_L36
_arrelemstructstore_L37
                LDA     #41
                PLX
                RTL
_arrelemstructstore_L36
                LDA     gt+20
                BEQ     _arrelemstructstore_L38
                LDA     #42
                CLC
                ADC     #100
                PLX
                RTL
_arrelemstructstore_L38
                LDA     gt+12
                CMP     #49374
                BEQ     _arrelemstructstore_L39
                LDA     #44
                PLX
                RTL
_arrelemstructstore_L39
                LDA     gt+22
                CMP     #48879
                BEQ     _arrelemstructstore_L40
                LDA     #45
                PLX
                RTL
_arrelemstructstore_L40
                LDA     gt+8
                CMP     #45056
                BEQ     _arrelemstructstore_L41
                LDA     #46
                PLX
                RTL
_arrelemstructstore_L41
                LDA     gt+26
                CMP     #36866
                BEQ     _arrelemstructstore_L42
                LDA     #47
                PLX
                RTL
_arrelemstructstore_L42
                LDA     #42
                PLX
                RTL
main_FRAMESIZE   EQU     2
main_STKGUARD    EQU     0
                FGX2_RELOC_COUNT 13
