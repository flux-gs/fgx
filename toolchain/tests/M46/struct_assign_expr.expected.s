                FGX2_MODE 2
;---------------------------------------
; fcc 0.0 — generated from struct_assign_expr.c
;---------------------------------------

                MX      %00
                FGX2_EXPORT way
way            ENT
                PEI     _fcc_fb
                TSC
way_stkok
                STA     _fcc_fb
                INC     _fcc_fb
                LDA     6+way_FRAMESIZE,S   ; fccstk d=0 b=6 fs
                SEC
                SBC     #3
                BVC     _struct_assign_expr_L2
                EOR     #$8000
_struct_assign_expr_L2
                BPL     _struct_assign_expr_L0
                LDA     cl+0
                BRA     _struct_assign_expr_L1
_struct_assign_expr_L0
                LDA     #0
_struct_assign_expr_L1
                TAY
                PLA
                STA     _fcc_fb
                TYA
                RTL
way_FRAMESIZE   EQU     0
way_STKGUARD    EQU     0
                FGX2_EXPORT give
give            ENT
give_stkok
                LDA     10+give_FRAMESIZE,S   ; fccstk d=0 b=10 fs
                STA     _fcc_fpr0+2
                LDA     8+give_FRAMESIZE,S   ; fccstk d=0 b=8 fs
                STA     _fcc_fpr0
                LDA     6+give_FRAMESIZE,S   ; fccstk d=0 b=6 fs
                STA     _fcc_fpr1+2
                LDA     4+give_FRAMESIZE,S   ; fccstk d=0 b=4 fs
                STA     _fcc_fpr1
                LDY     #6
_struct_assign_expr_L3
                LDA     [_fcc_fpr0],Y
                STA     [_fcc_fpr1],Y
                DEY
                DEY
                BPL     _struct_assign_expr_L3
                LDA     _fcc_fpr1
                STA     _fcc_fpr0
                LDA     _fcc_fpr1+2
                STA     _fcc_fpr0+2
                RTL
give_FRAMESIZE   EQU     0
give_STKGUARD    EQU     0
                FGX2_EXPORT comma
comma            ENT
comma_stkok
                LDA     6+comma_FRAMESIZE,S   ; fccstk d=0 b=6 fs
                STA     _fcc_fpr1+2
                LDA     4+comma_FRAMESIZE,S   ; fccstk d=0 b=4 fs
                STA     _fcc_fpr1
                PHA
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     #cl
                STA     _fcc_fpr0
                PLA
                LDY     #6
_struct_assign_expr_L4
                LDA     [_fcc_fpr1],Y
                STA     [_fcc_fpr0],Y
                DEY
                DEY
                BPL     _struct_assign_expr_L4
                LDA     cl+4
                RTL
comma_FRAMESIZE   EQU     0
comma_STKGUARD    EQU     0
                FGX2_EXPORT cond
cond            ENT
                PEI     _fcc_fb
                TSC
cond_stkok
                STA     _fcc_fb
                INC     _fcc_fb
                LDA     10+cond_FRAMESIZE,S   ; fccstk d=0 b=10 fs
                CMP     #0
                BEQ     _struct_assign_expr_L5
                LDA     8+cond_FRAMESIZE,S   ; fccstk d=0 b=8 fs
                STA     _fcc_fpr1+2
                LDA     6+cond_FRAMESIZE,S   ; fccstk d=0 b=6 fs
                STA     _fcc_fpr1
                PHA
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     #cl
                STA     _fcc_fpr0
                PLA
                LDY     #6
_struct_assign_expr_L7
                LDA     [_fcc_fpr1],Y
                STA     [_fcc_fpr0],Y
                DEY
                DEY
                BPL     _struct_assign_expr_L7
                LDA     cl+6
                BRA     _struct_assign_expr_L6
_struct_assign_expr_L5
                LDA     #7
_struct_assign_expr_L6
                TAY
                PLA
                STA     _fcc_fb
                TYA
                RTL
cond_FRAMESIZE   EQU     0
cond_STKGUARD    EQU     0
                FGX2_EXPORT loop
loop            ENT
                PEI     _fcc_img16
                PHA
loop_stkok
                LDA     8+loop_FRAMESIZE,S   ; fccstk d=0 b=8 fs
                STA     _fcc_img16
                LDA     #0
                STA     1,S   ; fccstk d=0 b=1
_struct_assign_expr_L8
                LDAL    KFGX_YIELD_MIRROR
                BEQ     *+5
                JSR     _fcc_safepoint
                LDA     6+loop_FRAMESIZE,S   ; fccstk d=0 b=6 fs
                STA     _fcc_fpr1+2
                LDA     4+loop_FRAMESIZE,S   ; fccstk d=0 b=4 fs
                STA     _fcc_fpr1
                PHA
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     #cl
                STA     _fcc_fpr0
                PLA
                LDY     #6
_struct_assign_expr_L11
                LDA     [_fcc_fpr1],Y
                STA     [_fcc_fpr0],Y
                DEY
                DEY
                BPL     _struct_assign_expr_L11
                LDA     _fcc_img16
                TAX
                CMP     #9
                BNE     _struct_assign_expr_L12
                LDA     #0
                BRA     _struct_assign_expr_L13
_struct_assign_expr_L12
                LDA     _fcc_img16
                PHA
                FGX2_FARCALL way
                PLY
_struct_assign_expr_L13
                CMP     #0
                BEQ     _struct_assign_expr_L10
                LDA     1,S   ; fccstk d=0 b=1
                CLC
                ADC     #1
                STA     1,S   ; fccstk d=0 b=1
                LDA     #0
                STA     cl+0
_struct_assign_expr_L9
                INC     _fcc_img16
                BRA     _struct_assign_expr_L8
_struct_assign_expr_L10
                LDA     1,S   ; fccstk d=0 b=1
                PLX
                PLX
                STX     _fcc_img16
                RTL
loop_FRAMESIZE   EQU     4
loop_STKGUARD    EQU     0
                FGX2_EXPORT local
local            ENT
                PEI     _fcc_fb
                TSC
                SEC
                SBC     #local_FRAMESIZE
local_stkok        TCS
                STA     _fcc_fb
                INC     _fcc_fb
                STZ     _fcc_fpr0+2
                LDA     _fcc_fb
                CLC
                ADC     #0
                STA     _fcc_fpr0
                LDA     8+local_FRAMESIZE,S   ; fccstk d=0 b=8 fs
                STA     _fcc_fpr1+2
                LDA     6+local_FRAMESIZE,S   ; fccstk d=0 b=6 fs
                STA     _fcc_fpr1
                LDY     #6
_struct_assign_expr_L14
                LDA     [_fcc_fpr1],Y
                STA     [_fcc_fpr0],Y
                DEY
                DEY
                BPL     _struct_assign_expr_L14
                LDA     1,S   ; fccstk d=0 b=1
                PHA
                LDA     9,S   ; fccstk d=2 b=7
                STA     _fcc_tmp_b
                PLA
                CLC
                ADC     _fcc_tmp_b
                TAY
                TSC
                CLC
                ADC     #local_FRAMESIZE
                TCS
                PLA
                STA     _fcc_fb
                TYA
                RTL
local_FRAMESIZE   EQU     8
local_STKGUARD    EQU     0
                FGX2_EXPORT chain
chain            ENT
chain_stkok
                PHB
                PHB
                PLA
                STA     _fcc_ptr+2
                LDA     #cl
                STA     _fcc_fpr0
                JSR     _fcc_bank_from_carrier
                STA     _fcc_fpr0+2
                LDA     6+chain_FRAMESIZE,S   ; fccstk d=0 b=6 fs
                STA     _fcc_fpr2+2
                LDA     4+chain_FRAMESIZE,S   ; fccstk d=0 b=4 fs
                STA     _fcc_fpr2
                PHA
                PHB
                PHB
                PLA
                STA     _fcc_fpr1+2
                LDA     #arr
                STA     _fcc_fpr1
                PLA
                LDY     #6
_struct_assign_expr_L15
                LDA     [_fcc_fpr2],Y
                STA     [_fcc_fpr1],Y
                DEY
                DEY
                BPL     _struct_assign_expr_L15
                LDY     #6
_struct_assign_expr_L16
                LDA     [_fcc_fpr1],Y
                STA     [_fcc_fpr0],Y
                DEY
                DEY
                BPL     _struct_assign_expr_L16
                LDA     cl+2
                PHA
                LDA     #arr
                STA     _fcc_fpr0
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDY     #4
                LDA     [_fcc_fpr0],Y
                STA     _fcc_tmp_b
                PLA
                CLC
                ADC     _fcc_tmp_b
                RTL
chain_FRAMESIZE   EQU     0
chain_STKGUARD    EQU     0
                FGX2_EXPORT member
member            ENT
                PEI     _fcc_fb
                TSC
member_stkok
                STA     _fcc_fb
                INC     _fcc_fb
                LDA     8+member_FRAMESIZE,S   ; fccstk d=0 b=8 fs
                STA     _fcc_fpr0+2
                LDA     6+member_FRAMESIZE,S   ; fccstk d=0 b=6 fs
                CLC
                ADC     #8
                STA     _fcc_fpr0
                LDA     12+member_FRAMESIZE,S   ; fccstk d=0 b=12 fs
                STA     _fcc_fpr1+2
                LDA     10+member_FRAMESIZE,S   ; fccstk d=0 b=10 fs
                STA     _fcc_fpr1
                LDY     #6
_struct_assign_expr_L17
                LDA     [_fcc_fpr1],Y
                STA     [_fcc_fpr0],Y
                DEY
                DEY
                BPL     _struct_assign_expr_L17
                LDA     8+member_FRAMESIZE,S   ; fccstk d=0 b=8 fs
                STA     _fcc_fpr0+2
                LDA     6+member_FRAMESIZE,S   ; fccstk d=0 b=6 fs
                CLC
                ADC     #10
                STA     _fcc_fpr0
                LDA     [_fcc_fpr0]
                TAY
                PLA
                STA     _fcc_fb
                TYA
                RTL
member_FRAMESIZE   EQU     0
member_STKGUARD    EQU     0
                FGX2_EXPORT through
through            ENT
through_stkok
                LDA     6+through_FRAMESIZE,S   ; fccstk d=0 b=6 fs
                STA     _fcc_fpr0+2
                LDA     4+through_FRAMESIZE,S   ; fccstk d=0 b=4 fs
                STA     _fcc_fpr0
                LDA     10+through_FRAMESIZE,S   ; fccstk d=0 b=10 fs
                STA     _fcc_fpr1+2
                LDA     8+through_FRAMESIZE,S   ; fccstk d=0 b=8 fs
                STA     _fcc_fpr1
                LDY     #6
_struct_assign_expr_L18
                LDA     [_fcc_fpr1],Y
                STA     [_fcc_fpr0],Y
                DEY
                DEY
                BPL     _struct_assign_expr_L18
                LDA     6+through_FRAMESIZE,S   ; fccstk d=0 b=6 fs
                STA     _fcc_fpr0+2
                LDA     4+through_FRAMESIZE,S   ; fccstk d=0 b=4 fs
                STA     _fcc_fpr0
                LDY     #6
                LDA     [_fcc_fpr0],Y
                RTL
through_FRAMESIZE   EQU     0
through_STKGUARD    EQU     0
                FGX2_EXPORT global
global            ENT
global_stkok
                LDA     gp+2
                STA     _fcc_fpr1+2
                LDA     gp
                STA     _fcc_fpr1
                PHA
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     #arr+16
                STA     _fcc_fpr0
                PLA
                LDY     #6
_struct_assign_expr_L19
                LDA     [_fcc_fpr1],Y
                STA     [_fcc_fpr0],Y
                DEY
                DEY
                BPL     _struct_assign_expr_L19
                LDA     #arr+16
                STA     _fcc_fpr0
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDY     #4
                LDA     [_fcc_fpr0],Y
                RTL
global_FRAMESIZE   EQU     0
global_STKGUARD    EQU     0
                FGX2_EXPORT step
step            ENT
                PEI     _fcc_fb
                TSC
step_stkok
                STA     _fcc_fb
                INC     _fcc_fb
                LDA     8+step_FRAMESIZE,S   ; fccstk d=0 b=8 fs
                STA     _fcc_ptr+2
                LDA     6+step_FRAMESIZE,S   ; fccstk d=0 b=6 fs
                STA     _fcc_fpr1
                SEP     #$20
                MX      %10
                LDA     _fcc_ptr+2
                STA     _fcc_fpr1+2
                REP     #$20
                MX      %00
                LDA     _fcc_fpr1
                CLC
                ADC     #8
                STA     6+step_FRAMESIZE,S   ; fccstk d=0 b=6 fs
                PHA
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     #cl
                STA     _fcc_fpr0
                PLA
                LDY     #6
_struct_assign_expr_L20
                LDA     [_fcc_fpr1],Y
                STA     [_fcc_fpr0],Y
                DEY
                DEY
                BPL     _struct_assign_expr_L20
                LDA     8+step_FRAMESIZE,S   ; fccstk d=0 b=8 fs
                STA     _fcc_fpr0+2
                LDA     6+step_FRAMESIZE,S   ; fccstk d=0 b=6 fs
                STA     _fcc_fpr0
                LDA     [_fcc_fpr0]
                PHA
                LDA     cl+0
                STA     _fcc_tmp_b
                PLA
                CLC
                ADC     _fcc_tmp_b
                TAY
                PLA
                STA     _fcc_fb
                TYA
                RTL
step_FRAMESIZE   EQU     0
step_STKGUARD    EQU     0
                FGX2_EXPORT sum
sum            ENT
                PEI     _fcc_fb
                TSC
sum_stkok
                STA     _fcc_fb
                INC     _fcc_fb
                LDA     6+sum_FRAMESIZE,S   ; fccstk d=0 b=6 fs
                PHA
                LDA     14+sum_FRAMESIZE,S   ; fccstk d=2 b=12 fs
                STA     _fcc_tmp_b
                PLA
                CLC
                ADC     _fcc_tmp_b
                TAY
                PLA
                STA     _fcc_fb
                TYA
                RTL
sum_FRAMESIZE   EQU     0
sum_STKGUARD    EQU     0
                FGX2_EXPORT arg
arg            ENT
                PHA
arg_stkok
                LDA     6+arg_FRAMESIZE,S   ; fccstk d=0 b=6 fs
                STA     _fcc_ptr+2
                LDA     4+arg_FRAMESIZE,S   ; fccstk d=0 b=4 fs
                STA     _fcc_fpr0
                SEP     #$20
                MX      %10
                LDA     _fcc_ptr+2
                STA     _fcc_fpr0+2
                REP     #$20
                MX      %00
                LDA     _fcc_fpr0
                CLC
                ADC     #8
                STA     4+arg_FRAMESIZE,S   ; fccstk d=0 b=4 fs
                TSC
                SEC
                SBC     #8
                TCS
                TSC
                INC
                STA     _fcc_fpr1
                STZ     _fcc_fpr1+2
                LDY     #6
_struct_assign_expr_L21
                LDA     [_fcc_fpr0],Y
                STA     [_fcc_fpr1],Y
                DEY
                DEY
                BPL     _struct_assign_expr_L21
                FGX2_FARCALL sum
                PLY
                PLY
                PLY
                PLY
                STA     1,S   ; fccstk d=0 b=1
                STA     _fcc_tmp_b
                ASL
                ASL
                CLC
                ADC     _fcc_tmp_b
                ASL
                PHA
                LDA     8+arg_FRAMESIZE,S   ; fccstk d=2 b=6 fs
                STA     _fcc_fpr0+2
                LDA     6+arg_FRAMESIZE,S   ; fccstk d=2 b=4 fs
                STA     _fcc_fpr0
                LDA     [_fcc_fpr0]
                STA     _fcc_tmp_b
                PLA
                CLC
                ADC     _fcc_tmp_b
                PLX
                RTL
arg_FRAMESIZE   EQU     2
arg_STKGUARD    EQU     0
                FGX2_EXPORT main
main            ENT
                PEI     _fcc_fb
                TSC
                SEC
                SBC     #main_FRAMESIZE
main_stkok        TCS
                STA     _fcc_fb
                INC     _fcc_fb
                LDA     #0
                STA     9,S   ; fccstk d=0 b=9
                STZ     _fcc_fpr0+2
                LDA     _fcc_fb
                CLC
                ADC     #18
                STA     _fcc_fpr0
                LDA     #1
                STA     [_fcc_fpr0]
                STZ     _fcc_fpr0+2
                LDA     _fcc_fb
                CLC
                ADC     #18
                STA     _fcc_fpr0
                LDA     #2
                LDY     #2
                STA     [_fcc_fpr0],Y
                STZ     _fcc_fpr0+2
                LDA     _fcc_fb
                CLC
                ADC     #18
                STA     _fcc_fpr0
                LDA     #3
                LDY     #4
                STA     [_fcc_fpr0],Y
                STZ     _fcc_fpr0+2
                LDA     _fcc_fb
                CLC
                ADC     #18
                STA     _fcc_fpr0
                LDA     #4
                LDY     #6
                STA     [_fcc_fpr0],Y
                STZ     _fcc_fpr0+2
                LDA     _fcc_fb
                CLC
                ADC     #18
                CLC
                ADC     #8
                STA     _fcc_fpr0
                LDA     #5
                STA     [_fcc_fpr0]
                STZ     _fcc_fpr0+2
                LDA     _fcc_fb
                CLC
                ADC     #18
                CLC
                ADC     #8
                STA     _fcc_fpr0
                LDA     #6
                LDY     #2
                STA     [_fcc_fpr0],Y
                STZ     _fcc_fpr0+2
                LDA     _fcc_fb
                CLC
                ADC     #18
                CLC
                ADC     #8
                STA     _fcc_fpr0
                LDA     #7
                LDY     #4
                STA     [_fcc_fpr0],Y
                STZ     _fcc_fpr0+2
                LDA     _fcc_fb
                CLC
                ADC     #18
                CLC
                ADC     #8
                STA     _fcc_fpr0
                LDA     #8
                LDY     #6
                STA     [_fcc_fpr0],Y
                STZ     _fcc_fpr0+2
                LDA     _fcc_fb
                CLC
                ADC     #18
                CLC
                ADC     #8
                STA     _fcc_fpr0
                STA     gp
                LDA     _fcc_fpr0+2
                STA     gp+2
                STZ     _fcc_fpr0+2
                LDA     _fcc_fb
                CLC
                ADC     #18
                PEI     _fcc_fpr0+2
                PHA
                FGX2_FARCALL comma
                PLY
                PLY
                CMP     #3
                BNE     _struct_assign_expr_L22
                LDA     9,S   ; fccstk d=0 b=9
                CLC
                ADC     #4
                STA     9,S   ; fccstk d=0 b=9
_struct_assign_expr_L22
                LDA     #1
                PHA
                STZ     _fcc_fpr0+2
                LDA     _fcc_fb
                CLC
                ADC     #18
                STA     _fcc_fpr0
                CLC
                ADC     #8
                PEI     _fcc_fpr0+2
                PHA
                FGX2_FARCALL cond
                PLY
                PLY
                PLY
                CMP     #8
                BNE     _struct_assign_expr_L23
                LDA     cl+0
                CMP     #5
                BNE     _struct_assign_expr_L23
                LDA     9,S   ; fccstk d=0 b=9
                CLC
                ADC     #4
                STA     9,S   ; fccstk d=0 b=9
_struct_assign_expr_L23
                LDA     #0
                PHA
                STZ     _fcc_fpr0+2
                LDA     _fcc_fb
                CLC
                ADC     #18
                PEI     _fcc_fpr0+2
                PHA
                FGX2_FARCALL loop
                PLY
                PLY
                PLY
                CMP     #3
                BNE     _struct_assign_expr_L24
                LDA     9,S   ; fccstk d=0 b=9
                CLC
                ADC     #4
                STA     9,S   ; fccstk d=0 b=9
_struct_assign_expr_L24
                STZ     _fcc_fpr0+2
                LDA     _fcc_fb
                CLC
                ADC     #18
                PEI     _fcc_fpr0+2
                PHA
                FGX2_FARCALL local
                PLY
                PLY
                CMP     #5
                BNE     _struct_assign_expr_L25
                LDA     9,S   ; fccstk d=0 b=9
                CLC
                ADC     #4
                STA     9,S   ; fccstk d=0 b=9
_struct_assign_expr_L25
                STZ     _fcc_fpr0+2
                LDA     _fcc_fb
                CLC
                ADC     #18
                STA     _fcc_fpr0
                CLC
                ADC     #8
                PEI     _fcc_fpr0+2
                PHA
                FGX2_FARCALL chain
                PLY
                PLY
                CMP     #13
                BNE     _struct_assign_expr_L26
                LDA     9,S   ; fccstk d=0 b=9
                CLC
                ADC     #4
                STA     9,S   ; fccstk d=0 b=9
_struct_assign_expr_L26
                STZ     _fcc_fpr0+2
                LDA     _fcc_fb
                CLC
                ADC     #18
                PEI     _fcc_fpr0+2
                PHA
                STZ     _fcc_fpr0+2
                LDA     _fcc_fb
                CLC
                ADC     #34
                PEI     _fcc_fpr0+2
                PHA
                FGX2_FARCALL member
                PLY
                PLY
                PLY
                PLY
                CMP     #2
                BNE     _struct_assign_expr_L27
                LDA     49,S   ; fccstk d=0 b=49
                CMP     #4
                BNE     _struct_assign_expr_L27
                LDA     9,S   ; fccstk d=0 b=9
                CLC
                ADC     #4
                STA     9,S   ; fccstk d=0 b=9
_struct_assign_expr_L27
                STZ     _fcc_fpr0+2
                LDA     _fcc_fb
                CLC
                ADC     #18
                STA     _fcc_fpr0
                CLC
                ADC     #8
                PEI     _fcc_fpr0+2
                PHA
                STZ     _fcc_fpr0+2
                LDA     _fcc_fb
                CLC
                ADC     #0
                PEI     _fcc_fpr0+2
                PHA
                FGX2_FARCALL through
                PLY
                PLY
                PLY
                PLY
                CMP     #8
                BNE     _struct_assign_expr_L28
                LDA     1,S   ; fccstk d=0 b=1
                CMP     #5
                BNE     _struct_assign_expr_L28
                LDA     9,S   ; fccstk d=0 b=9
                CLC
                ADC     #4
                STA     9,S   ; fccstk d=0 b=9
_struct_assign_expr_L28
                FGX2_FARCALL global
                CMP     #7
                BNE     _struct_assign_expr_L29
                LDA     #arr+16
                STA     _fcc_fpr0
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     [_fcc_fpr0]
                CMP     #5
                BNE     _struct_assign_expr_L29
                LDA     9,S   ; fccstk d=0 b=9
                CLC
                ADC     #4
                STA     9,S   ; fccstk d=0 b=9
_struct_assign_expr_L29
                STZ     _fcc_fpr0+2
                LDA     _fcc_fb
                CLC
                ADC     #18
                PEI     _fcc_fpr0+2
                PHA
                FGX2_FARCALL step
                PLY
                PLY
                CMP     #6
                BNE     _struct_assign_expr_L30
                LDA     9,S   ; fccstk d=0 b=9
                INC
                INC
                STA     9,S   ; fccstk d=0 b=9
_struct_assign_expr_L30
                STZ     _fcc_fpr0+2
                LDA     _fcc_fb
                CLC
                ADC     #18
                PEI     _fcc_fpr0+2
                PHA
                FGX2_FARCALL arg
                PLY
                PLY
                TAX
                CMP     #55
                BNE     _struct_assign_expr_L31
                LDA     9,S   ; fccstk d=0 b=9
                TAX
                INC
                INC
                STA     9,S   ; fccstk d=0 b=9
_struct_assign_expr_L31
                STZ     _fcc_ptr+2
                LDA     _fcc_fb
                CLC
                ADC     #0
                STA     _fcc_fpr0
                JSR     _fcc_bank_from_carrier
                STA     _fcc_fpr0+2
                LDA     _fcc_fpr0
                PEI     _fcc_fpr0+2
                PEI     _fcc_fpr0
                STZ     _fcc_fpr1+2
                LDA     _fcc_fb
                CLC
                ADC     #18
                PEI     _fcc_fpr1+2
                PHA
                STZ     _fcc_fpr1+2
                LDA     _fcc_fb
                CLC
                ADC     #10
                PEI     _fcc_fpr1+2
                PHA
                FGX2_FARCALL give
                PLY
                PLY
                PLY
                PLY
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
_struct_assign_expr_L32
                LDA     [_fcc_fpr1],Y
                STA     [_fcc_fpr0],Y
                DEY
                DEY
                BPL     _struct_assign_expr_L32
                LDA     1,S   ; fccstk d=0 b=1
                CMP     #1
                BNE     _struct_assign_expr_L33
                LDA     7,S   ; fccstk d=0 b=7
                CMP     #4
                BNE     _struct_assign_expr_L33
                LDA     9,S   ; fccstk d=0 b=9
                CLC
                ADC     #4
                STA     9,S   ; fccstk d=0 b=9
_struct_assign_expr_L33
                LDA     9,S   ; fccstk d=0 b=9
                INC
                INC
                TAY
                TSC
                CLC
                ADC     #main_FRAMESIZE
                TCS
                PLA
                STA     _fcc_fb
                TYA
                RTL
main_FRAMESIZE   EQU     50
main_STKGUARD    EQU     0
                FGX2_RELOC_COUNT 28
