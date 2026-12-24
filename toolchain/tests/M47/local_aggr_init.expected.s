                FGX2_MODE 3
;---------------------------------------
; fcc 0.0 — generated from local_aggr_init.c
;---------------------------------------

                MX      %00
                FGX2_EXPORT table
table            ENT
                PEI     _fcc_fb
                TSC
                SEC
                SBC     #table_FRAMESIZE
                DO      table_STKGUARD
                BCC     table_stkovf
                CMP     _fcc_stkfloor
                BCS     table_stkok
table_stkovf       JMP     _fcc_stkoflow
                FIN
table_stkok        TCS
                STA     _fcc_fb
                INC     _fcc_fb
                STZ     _fcc_fpr0+2
                LDA     _fcc_fb
                CLC
                ADC     #0
                STA     _fcc_fpr0
                PHA
                PHB
                PHB
                PLA
                STA     _fcc_fpr1+2
                LDA     #table_li0
                STA     _fcc_fpr1
                PLA
                LDY     #10
_local_aggr_init_L0
                LDA     [_fcc_fpr1],Y
                STA     [_fcc_fpr0],Y
                DEY
                DEY
                BPL     _local_aggr_init_L0
                STZ     _fcc_ptr+2
                LDA     _fcc_fb
                CLC
                ADC     #0
                PHA
                DO      8+table_FRAMESIZE/256
                TSC
                CLC
                ADC     #8+table_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     8+table_FRAMESIZE,S   ; fccstk d=2 b=6 fs
                FIN
                ASL
                ASL
                PHA
                LDA     #0
                ASL
                CLC
                ADC     1,S
                STA     1,S
                PLA
                CLC
                ADC     1,S
                STA     _fcc_ptr
                PLA
                LDA     [_fcc_ptr]
                PHA
                STZ     _fcc_ptr+2
                LDA     _fcc_fb
                CLC
                ADC     #0
                PHA
                DO      10+table_FRAMESIZE/256
                TSC
                CLC
                ADC     #10+table_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     10+table_FRAMESIZE,S   ; fccstk d=4 b=6 fs
                FIN
                ASL
                ASL
                PHA
                LDA     #1
                ASL
                CLC
                ADC     1,S
                STA     1,S
                PLA
                CLC
                ADC     1,S
                STA     _fcc_ptr
                PLA
                LDA     [_fcc_ptr]
                STA     _fcc_tmp_b
                PLA
                CLC
                ADC     _fcc_tmp_b
                TAY
                TSC
                CLC
                ADC     #table_FRAMESIZE
                TCS
                PLA
                STA     _fcc_fb
                TYA
                RTL
table_FRAMESIZE   EQU     12
table_STKGUARD    EQU     0
                FGX2_EXPORT structs
structs            ENT
                PEI     _fcc_fb
                TSC
                SEC
                SBC     #structs_FRAMESIZE
                DO      structs_STKGUARD
                BCC     structs_stkovf
                CMP     _fcc_stkfloor
                BCS     structs_stkok
structs_stkovf       JMP     _fcc_stkoflow
                FIN
structs_stkok        TCS
                STA     _fcc_fb
                INC     _fcc_fb
                STZ     _fcc_fpr0+2
                LDA     _fcc_fb
                CLC
                ADC     #0
                STA     _fcc_fpr0
                PHA
                PHB
                PHB
                PLA
                STA     _fcc_fpr1+2
                LDA     #structs_li1
                STA     _fcc_fpr1
                PLA
                LDY     #10
_local_aggr_init_L1
                LDA     [_fcc_fpr1],Y
                STA     [_fcc_fpr0],Y
                DEY
                DEY
                BPL     _local_aggr_init_L1
                STZ     _fcc_fpr0+2
                LDA     _fcc_fb
                CLC
                ADC     #0
                STA     _fcc_fpr0
                DO      6+structs_FRAMESIZE/256
                TSC
                CLC
                ADC     #6+structs_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     6+structs_FRAMESIZE,S   ; fccstk d=0 b=6 fs
                FIN
                ASL
                ASL
                CLC
                ADC     _fcc_fpr0
                STA     _fcc_fpr0
                LDY     #2
                LDA     [_fcc_fpr0],Y
                AND     #$00FF
                TAY
                TSC
                CLC
                ADC     #structs_FRAMESIZE
                TCS
                PLA
                STA     _fcc_fb
                TYA
                RTL
structs_FRAMESIZE   EQU     12
structs_STKGUARD    EQU     0
                FGX2_EXPORT fresh
fresh            ENT
                PEI     _fcc_fb
                TSC
                SEC
                SBC     #fresh_FRAMESIZE
                DO      fresh_STKGUARD
                BCC     fresh_stkovf
                CMP     _fcc_stkfloor
                BCS     fresh_stkok
fresh_stkovf       JMP     _fcc_stkoflow
                FIN
fresh_stkok        TCS
                STA     _fcc_fb
                INC     _fcc_fb
                STZ     _fcc_fpr0+2
                LDA     _fcc_fb
                CLC
                ADC     #2
                STA     _fcc_fpr0
                PHA
                PHB
                PHB
                PLA
                STA     _fcc_fpr1+2
                LDA     #fresh_li2
                STA     _fcc_fpr1
                PLA
                LDY     #138
_local_aggr_init_L2
                LDA     [_fcc_fpr1],Y
                STA     [_fcc_fpr0],Y
                DEY
                DEY
                BPL     _local_aggr_init_L2
                STZ     _fcc_ptr+2
                LDA     _fcc_fb
                INC
                INC
                PHA
                LDA     #0
                ASL
                CLC
                ADC     1,S
                STA     _fcc_ptr
                PLA
                LDA     [_fcc_ptr]
                PHA
                STZ     _fcc_ptr+2
                LDA     _fcc_fb
                INC
                INC
                PHA
                LDA     #69
                ASL
                CLC
                ADC     1,S
                STA     _fcc_ptr
                PLA
                LDA     [_fcc_ptr]
                STA     _fcc_tmp_b
                PLA
                CLC
                ADC     _fcc_tmp_b
                STA     1,S   ; fccstk d=0 b=1
                STZ     _fcc_ptr+2
                LDA     _fcc_fb
                INC
                INC
                PHA
                LDA     #0
                ASL
                CLC
                ADC     1,S
                TAY
                PLA
                TYA
                PHA
                STA     _fcc_ptr
                LDA     [_fcc_ptr]
                PHA
                DO      10+fresh_FRAMESIZE/256
                TSC
                CLC
                ADC     #10+fresh_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     10+fresh_FRAMESIZE,S   ; fccstk d=4 b=6 fs
                FIN
                STA     _fcc_tmp_b
                PLA
                CLC
                ADC     _fcc_tmp_b
                TAY
                LDA     1,S
                STA     _fcc_ptr
                STZ     _fcc_ptr+2
                TYA
                STA     [_fcc_ptr]
                PLA
                STZ     _fcc_ptr+2
                LDA     _fcc_fb
                INC
                INC
                PHA
                LDA     #69
                ASL
                CLC
                ADC     1,S
                TAY
                PLA
                TYA
                PHA
                LDA     #100
                TAY
                LDA     1,S
                STA     _fcc_ptr
                STZ     _fcc_ptr+2
                TYA
                STA     [_fcc_ptr]
                PLA
                LDA     1,S   ; fccstk d=0 b=1
                TAY
                TSC
                CLC
                ADC     #fresh_FRAMESIZE
                TCS
                PLA
                STA     _fcc_fb
                TYA
                RTL
fresh_FRAMESIZE   EQU     142
fresh_STKGUARD    EQU     1
                FGX2_EXPORT pair
pair            ENT
                PEI     _fcc_fb
                TSC
                SEC
                SBC     #pair_FRAMESIZE
                DO      pair_STKGUARD
                BCC     pair_stkovf
                CMP     _fcc_stkfloor
                BCS     pair_stkok
pair_stkovf       JMP     _fcc_stkoflow
                FIN
pair_stkok        TCS
                STA     _fcc_fb
                INC     _fcc_fb
                STZ     _fcc_fpr0+2
                LDA     _fcc_fb
                CLC
                ADC     #0
                STA     _fcc_fpr0
                PHA
                PHB
                PHB
                PLA
                STA     _fcc_fpr1+2
                LDA     #pair_li3
                STA     _fcc_fpr1
                PLA
                LDY     #6
_local_aggr_init_L3
                LDA     [_fcc_fpr1],Y
                STA     [_fcc_fpr0],Y
                DEY
                DEY
                BPL     _local_aggr_init_L3
                STZ     _fcc_fpr0+2
                LDA     _fcc_fb
                CLC
                ADC     #8
                STA     _fcc_fpr0
                PHA
                PHB
                PHB
                PLA
                STA     _fcc_fpr1+2
                LDA     #pair_li4
                STA     _fcc_fpr1
                PLA
                LDY     #6
_local_aggr_init_L4
                LDA     [_fcc_fpr1],Y
                STA     [_fcc_fpr0],Y
                DEY
                DEY
                BPL     _local_aggr_init_L4
                STZ     _fcc_ptr+2
                LDA     _fcc_fb
                CLC
                ADC     #0
                PHA
                DO      8+pair_FRAMESIZE/256
                TSC
                CLC
                ADC     #8+pair_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     8+pair_FRAMESIZE,S   ; fccstk d=2 b=6 fs
                FIN
                ASL
                ASL
                PHA
                LDA     #1
                ASL
                CLC
                ADC     1,S
                STA     1,S
                PLA
                CLC
                ADC     1,S
                STA     _fcc_ptr
                PLA
                LDA     [_fcc_ptr]
                PHA
                STZ     _fcc_ptr+2
                LDA     _fcc_fb
                CLC
                ADC     #8
                PHA
                DO      10+pair_FRAMESIZE/256
                TSC
                CLC
                ADC     #10+pair_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     10+pair_FRAMESIZE,S   ; fccstk d=4 b=6 fs
                FIN
                ASL
                ASL
                PHA
                LDA     #0
                ASL
                CLC
                ADC     1,S
                STA     1,S
                PLA
                CLC
                ADC     1,S
                STA     _fcc_ptr
                PLA
                LDA     [_fcc_ptr]
                STA     _fcc_tmp_b
                PLA
                CLC
                ADC     _fcc_tmp_b
                TAY
                TSC
                CLC
                ADC     #pair_FRAMESIZE
                TCS
                PLA
                STA     _fcc_fb
                TYA
                RTL
pair_FRAMESIZE   EQU     16
pair_STKGUARD    EQU     0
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
                LDA     #0
                PHA
                FGX2_FARCALL table
                PLY
                TAX
                CMP     #151
                BNE     _local_aggr_init_L5
                LDA     #2
                PHA
                FGX2_FARCALL table
                PLY
                TAX
                CMP     #202
                BNE     _local_aggr_init_L5
                LDA     1,S   ; fccstk d=0 b=1
                TAX
                CLC
                ADC     #10
                STA     1,S   ; fccstk d=0 b=1
_local_aggr_init_L5
                LDA     #1
                PHA
                FGX2_FARCALL structs
                PLY
                TAX
                CMP     #12
                BNE     _local_aggr_init_L6
                LDA     #2
                PHA
                FGX2_FARCALL structs
                PLY
                TAX
                CMP     #13
                BNE     _local_aggr_init_L6
                LDA     1,S   ; fccstk d=0 b=1
                TAX
                CLC
                ADC     #10
                STA     1,S   ; fccstk d=0 b=1
_local_aggr_init_L6
                LDA     #9
                PHA
                FGX2_FARCALL fresh
                PLY
                TAX
                CMP     #5
                BNE     _local_aggr_init_L7
                LDA     #9
                PHA
                FGX2_FARCALL fresh
                PLY
                TAX
                CMP     #5
                BNE     _local_aggr_init_L7
                LDA     1,S   ; fccstk d=0 b=1
                TAX
                CLC
                ADC     #10
                STA     1,S   ; fccstk d=0 b=1
_local_aggr_init_L7
                LDA     #0
                PHA
                FGX2_FARCALL pair
                PLY
                TAX
                CMP     #7
                BNE     _local_aggr_init_L8
                LDA     #1
                PHA
                FGX2_FARCALL pair
                PLY
                TAX
                CMP     #11
                BNE     _local_aggr_init_L8
                LDA     1,S   ; fccstk d=0 b=1
                TAX
                CLC
                ADC     #12
                STA     1,S   ; fccstk d=0 b=1
_local_aggr_init_L8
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
                FGX2_RELOC_COUNT 14
