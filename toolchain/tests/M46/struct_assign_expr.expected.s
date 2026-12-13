                FGX2_MODE 2
;---------------------------------------
; fcc 0.0 — generated from struct_assign_expr.c
;---------------------------------------

                MX      %00
                FGX2_EXPORT way
way            ENT
                PEI     _fcc_fb
                TSC
                SEC
                SBC     #way_FRAMESIZE
                DO      way_STKGUARD
                BCC     way_stkovf
                CMP     _fcc_stkfloor
                BCS     way_stkok
way_stkovf       JMP     _fcc_stkoflow
                FIN
way_stkok        TCS
                STA     _fcc_fb
                INC     _fcc_fb
                DO      6+way_FRAMESIZE/256
                TSC
                CLC
                ADC     #6+way_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     6+way_FRAMESIZE,S   ; fccstk d=0 b=6 fs
                FIN
                TAX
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
                TSC
                CLC
                ADC     #way_FRAMESIZE
                TCS
                PLA
                STA     _fcc_fb
                TYA
                RTL
way_FRAMESIZE   EQU     0
way_STKGUARD    EQU     0
                FGX2_EXPORT give
give            ENT
                PEI     _fcc_fb
                TSC
                SEC
                SBC     #give_FRAMESIZE
                DO      give_STKGUARD
                BCC     give_stkovf
                CMP     _fcc_stkfloor
                BCS     give_stkok
give_stkovf       JMP     _fcc_stkoflow
                FIN
give_stkok        TCS
                STA     _fcc_fb
                INC     _fcc_fb
                DO      12+give_FRAMESIZE/256
                TSC
                CLC
                ADC     #12+give_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     12+give_FRAMESIZE,S   ; fccstk d=0 b=12 fs
                FIN
                STA     _fcc_fpr0+2
                DO      10+give_FRAMESIZE/256
                TSC
                CLC
                ADC     #10+give_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     10+give_FRAMESIZE,S   ; fccstk d=0 b=10 fs
                FIN
                STA     _fcc_fpr0
                DO      8+give_FRAMESIZE/256
                TSC
                CLC
                ADC     #8+give_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     8+give_FRAMESIZE,S   ; fccstk d=0 b=8 fs
                FIN
                STA     _fcc_fpr1+2
                DO      6+give_FRAMESIZE/256
                TSC
                CLC
                ADC     #6+give_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     6+give_FRAMESIZE,S   ; fccstk d=0 b=6 fs
                FIN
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
                TAY
                TSC
                CLC
                ADC     #give_FRAMESIZE
                TCS
                PLA
                STA     _fcc_fb
                TYA
                RTL
give_FRAMESIZE   EQU     0
give_STKGUARD    EQU     0
                FGX2_EXPORT comma
comma            ENT
                PEI     _fcc_fb
                TSC
                SEC
                SBC     #comma_FRAMESIZE
                DO      comma_STKGUARD
                BCC     comma_stkovf
                CMP     _fcc_stkfloor
                BCS     comma_stkok
comma_stkovf       JMP     _fcc_stkoflow
                FIN
comma_stkok        TCS
                STA     _fcc_fb
                INC     _fcc_fb
                DO      8+comma_FRAMESIZE/256
                TSC
                CLC
                ADC     #8+comma_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     8+comma_FRAMESIZE,S   ; fccstk d=0 b=8 fs
                FIN
                STA     _fcc_fpr1+2
                DO      6+comma_FRAMESIZE/256
                TSC
                CLC
                ADC     #6+comma_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     6+comma_FRAMESIZE,S   ; fccstk d=0 b=6 fs
                FIN
                STA     _fcc_fpr1
                PHA
                SEP     #$20
                MX      %10
                PHB
                PLA
                STA     _fcc_fpr0+2
                REP     #$20
                MX      %00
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
                TAY
                TSC
                CLC
                ADC     #comma_FRAMESIZE
                TCS
                PLA
                STA     _fcc_fb
                TYA
                RTL
comma_FRAMESIZE   EQU     0
comma_STKGUARD    EQU     0
                FGX2_EXPORT cond
cond            ENT
                PEI     _fcc_fb
                TSC
                SEC
                SBC     #cond_FRAMESIZE
                DO      cond_STKGUARD
                BCC     cond_stkovf
                CMP     _fcc_stkfloor
                BCS     cond_stkok
cond_stkovf       JMP     _fcc_stkoflow
                FIN
cond_stkok        TCS
                STA     _fcc_fb
                INC     _fcc_fb
                DO      10+cond_FRAMESIZE/256
                TSC
                CLC
                ADC     #10+cond_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     10+cond_FRAMESIZE,S   ; fccstk d=0 b=10 fs
                FIN
                CMP     #0
                BEQ     _struct_assign_expr_L5
                DO      8+cond_FRAMESIZE/256
                TSC
                CLC
                ADC     #8+cond_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     8+cond_FRAMESIZE,S   ; fccstk d=0 b=8 fs
                FIN
                STA     _fcc_fpr1+2
                DO      6+cond_FRAMESIZE/256
                TSC
                CLC
                ADC     #6+cond_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     6+cond_FRAMESIZE,S   ; fccstk d=0 b=6 fs
                FIN
                STA     _fcc_fpr1
                PHA
                SEP     #$20
                MX      %10
                PHB
                PLA
                STA     _fcc_fpr0+2
                REP     #$20
                MX      %00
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
                TSC
                CLC
                ADC     #cond_FRAMESIZE
                TCS
                PLA
                STA     _fcc_fb
                TYA
                RTL
cond_FRAMESIZE   EQU     0
cond_STKGUARD    EQU     0
                FGX2_EXPORT loop
loop            ENT
                PEI     _fcc_fb
                PEI     _fcc_img16
                TSC
                SEC
                SBC     #loop_FRAMESIZE-2
                DO      loop_STKGUARD
                BCC     loop_stkovf
                CMP     _fcc_stkfloor
                BCS     loop_stkok
loop_stkovf       JMP     _fcc_stkoflow
                FIN
loop_stkok        TCS
                STA     _fcc_fb
                INC     _fcc_fb
                DO      10+loop_FRAMESIZE/256
                TSC
                CLC
                ADC     #10+loop_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     10+loop_FRAMESIZE,S   ; fccstk d=0 b=10 fs
                FIN
                STA     _fcc_img16
                LDA     #0
                STA     1,S   ; fccstk d=0 b=1
_struct_assign_expr_L8
                LDAL    KFGX_YIELD_MIRROR
                BEQ     *+5
                JSR     _fcc_safepoint
                DO      8+loop_FRAMESIZE/256
                TSC
                CLC
                ADC     #8+loop_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     8+loop_FRAMESIZE,S   ; fccstk d=0 b=8 fs
                FIN
                STA     _fcc_fpr1+2
                DO      6+loop_FRAMESIZE/256
                TSC
                CLC
                ADC     #6+loop_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     6+loop_FRAMESIZE,S   ; fccstk d=0 b=6 fs
                FIN
                STA     _fcc_fpr1
                PHA
                SEP     #$20
                MX      %10
                PHB
                PLA
                STA     _fcc_fpr0+2
                REP     #$20
                MX      %00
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
                TAY
                TSC
                CLC
                ADC     #loop_FRAMESIZE-2
                TCS
                PLA
                STA     _fcc_img16
                PLA
                STA     _fcc_fb
                TYA
                RTL
loop_FRAMESIZE   EQU     4
loop_STKGUARD    EQU     0
                FGX2_EXPORT local
local            ENT
                PEI     _fcc_fb
                TSC
                SEC
                SBC     #local_FRAMESIZE
                DO      local_STKGUARD
                BCC     local_stkovf
                CMP     _fcc_stkfloor
                BCS     local_stkok
local_stkovf       JMP     _fcc_stkoflow
                FIN
local_stkok        TCS
                STA     _fcc_fb
                INC     _fcc_fb
                SEP     #$20
                MX      %10
                LDA     #0
                STA     _fcc_fpr0+2
                REP     #$20
                MX      %00
                LDA     _fcc_fb
                CLC
                ADC     #0
                STA     _fcc_fpr0
                DO      8+local_FRAMESIZE/256
                TSC
                CLC
                ADC     #8+local_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     8+local_FRAMESIZE,S   ; fccstk d=0 b=8 fs
                FIN
                STA     _fcc_fpr1+2
                DO      6+local_FRAMESIZE/256
                TSC
                CLC
                ADC     #6+local_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     6+local_FRAMESIZE,S   ; fccstk d=0 b=6 fs
                FIN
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
                PEI     _fcc_fb
                TSC
                SEC
                SBC     #chain_FRAMESIZE
                DO      chain_STKGUARD
                BCC     chain_stkovf
                CMP     _fcc_stkfloor
                BCS     chain_stkok
chain_stkovf       JMP     _fcc_stkoflow
                FIN
chain_stkok        TCS
                STA     _fcc_fb
                INC     _fcc_fb
                SEP     #$20
                MX      %10
                PHB
                PLA
                STA     _fcc_ptr+2
                REP     #$20
                MX      %00
                LDA     #cl
                STA     _fcc_fpr0
                JSR     _fcc_bank_from_carrier
                STA     _fcc_fpr0+2
                LDA     _fcc_fpr0
                DO      8+chain_FRAMESIZE/256
                TSC
                CLC
                ADC     #8+chain_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     8+chain_FRAMESIZE,S   ; fccstk d=0 b=8 fs
                FIN
                STA     _fcc_fpr2+2
                DO      6+chain_FRAMESIZE/256
                TSC
                CLC
                ADC     #6+chain_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     6+chain_FRAMESIZE,S   ; fccstk d=0 b=6 fs
                FIN
                STA     _fcc_fpr2
                PHA
                SEP     #$20
                MX      %10
                PHB
                PLA
                STA     _fcc_fpr1+2
                REP     #$20
                MX      %00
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
                LDA     #0
                ASL
                ASL
                ASL
                CLC
                ADC     #arr
                STA     _fcc_fpr0
                SEP     #$20
                MX      %10
                PHB
                PLA
                STA     _fcc_fpr0+2
                REP     #$20
                MX      %00
                LDY     #4
                LDA     [_fcc_fpr0],Y
                STA     _fcc_tmp_b
                PLA
                CLC
                ADC     _fcc_tmp_b
                TAY
                TSC
                CLC
                ADC     #chain_FRAMESIZE
                TCS
                PLA
                STA     _fcc_fb
                TYA
                RTL
chain_FRAMESIZE   EQU     0
chain_STKGUARD    EQU     0
                FGX2_EXPORT member
member            ENT
                PEI     _fcc_fb
                TSC
                SEC
                SBC     #member_FRAMESIZE
                DO      member_STKGUARD
                BCC     member_stkovf
                CMP     _fcc_stkfloor
                BCS     member_stkok
member_stkovf       JMP     _fcc_stkoflow
                FIN
member_stkok        TCS
                STA     _fcc_fb
                INC     _fcc_fb
                DO      8+member_FRAMESIZE/256
                TSC
                CLC
                ADC     #8+member_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     8+member_FRAMESIZE,S   ; fccstk d=0 b=8 fs
                FIN
                STA     _fcc_fpr0+2
                DO      6+member_FRAMESIZE/256
                TSC
                CLC
                ADC     #6+member_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     6+member_FRAMESIZE,S   ; fccstk d=0 b=6 fs
                FIN
                CLC
                ADC     #8
                STA     _fcc_fpr0
                DO      12+member_FRAMESIZE/256
                TSC
                CLC
                ADC     #12+member_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     12+member_FRAMESIZE,S   ; fccstk d=0 b=12 fs
                FIN
                STA     _fcc_fpr1+2
                DO      10+member_FRAMESIZE/256
                TSC
                CLC
                ADC     #10+member_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     10+member_FRAMESIZE,S   ; fccstk d=0 b=10 fs
                FIN
                STA     _fcc_fpr1
                LDY     #6
_struct_assign_expr_L17
                LDA     [_fcc_fpr1],Y
                STA     [_fcc_fpr0],Y
                DEY
                DEY
                BPL     _struct_assign_expr_L17
                DO      8+member_FRAMESIZE/256
                TSC
                CLC
                ADC     #8+member_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     8+member_FRAMESIZE,S   ; fccstk d=0 b=8 fs
                FIN
                STA     _fcc_fpr0+2
                DO      6+member_FRAMESIZE/256
                TSC
                CLC
                ADC     #6+member_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     6+member_FRAMESIZE,S   ; fccstk d=0 b=6 fs
                FIN
                CLC
                ADC     #10
                STA     _fcc_fpr0
                LDA     [_fcc_fpr0]
                TAY
                TSC
                CLC
                ADC     #member_FRAMESIZE
                TCS
                PLA
                STA     _fcc_fb
                TYA
                RTL
member_FRAMESIZE   EQU     0
member_STKGUARD    EQU     0
                FGX2_EXPORT through
through            ENT
                PEI     _fcc_fb
                TSC
                SEC
                SBC     #through_FRAMESIZE
                DO      through_STKGUARD
                BCC     through_stkovf
                CMP     _fcc_stkfloor
                BCS     through_stkok
through_stkovf       JMP     _fcc_stkoflow
                FIN
through_stkok        TCS
                STA     _fcc_fb
                INC     _fcc_fb
                DO      8+through_FRAMESIZE/256
                TSC
                CLC
                ADC     #8+through_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     8+through_FRAMESIZE,S   ; fccstk d=0 b=8 fs
                FIN
                STA     _fcc_fpr0+2
                DO      6+through_FRAMESIZE/256
                TSC
                CLC
                ADC     #6+through_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     6+through_FRAMESIZE,S   ; fccstk d=0 b=6 fs
                FIN
                STA     _fcc_fpr0
                DO      12+through_FRAMESIZE/256
                TSC
                CLC
                ADC     #12+through_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     12+through_FRAMESIZE,S   ; fccstk d=0 b=12 fs
                FIN
                STA     _fcc_fpr1+2
                DO      10+through_FRAMESIZE/256
                TSC
                CLC
                ADC     #10+through_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     10+through_FRAMESIZE,S   ; fccstk d=0 b=10 fs
                FIN
                STA     _fcc_fpr1
                LDY     #6
_struct_assign_expr_L18
                LDA     [_fcc_fpr1],Y
                STA     [_fcc_fpr0],Y
                DEY
                DEY
                BPL     _struct_assign_expr_L18
                DO      8+through_FRAMESIZE/256
                TSC
                CLC
                ADC     #8+through_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     8+through_FRAMESIZE,S   ; fccstk d=0 b=8 fs
                FIN
                STA     _fcc_fpr0+2
                DO      6+through_FRAMESIZE/256
                TSC
                CLC
                ADC     #6+through_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     6+through_FRAMESIZE,S   ; fccstk d=0 b=6 fs
                FIN
                STA     _fcc_fpr0
                LDY     #6
                LDA     [_fcc_fpr0],Y
                TAY
                TSC
                CLC
                ADC     #through_FRAMESIZE
                TCS
                PLA
                STA     _fcc_fb
                TYA
                RTL
through_FRAMESIZE   EQU     0
through_STKGUARD    EQU     0
                FGX2_EXPORT global
global            ENT
                PEI     _fcc_fb
                TSC
                SEC
                SBC     #global_FRAMESIZE
                DO      global_STKGUARD
                BCC     global_stkovf
                CMP     _fcc_stkfloor
                BCS     global_stkok
global_stkovf       JMP     _fcc_stkoflow
                FIN
global_stkok        TCS
                STA     _fcc_fb
                INC     _fcc_fb
                SEP     #$20
                MX      %10
                LDA     gp+2
                STA     _fcc_fpr1+2
                REP     #$20
                MX      %00
                LDA     gp
                STA     _fcc_fpr1
                PHA
                SEP     #$20
                MX      %10
                PHB
                PLA
                STA     _fcc_fpr0+2
                REP     #$20
                MX      %00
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
                LDA     #2
                ASL
                ASL
                ASL
                CLC
                ADC     #arr
                STA     _fcc_fpr0
                SEP     #$20
                MX      %10
                PHB
                PLA
                STA     _fcc_fpr0+2
                REP     #$20
                MX      %00
                LDY     #4
                LDA     [_fcc_fpr0],Y
                TAY
                TSC
                CLC
                ADC     #global_FRAMESIZE
                TCS
                PLA
                STA     _fcc_fb
                TYA
                RTL
global_FRAMESIZE   EQU     0
global_STKGUARD    EQU     0
                FGX2_EXPORT step
step            ENT
                PEI     _fcc_fb
                TSC
                SEC
                SBC     #step_FRAMESIZE
                DO      step_STKGUARD
                BCC     step_stkovf
                CMP     _fcc_stkfloor
                BCS     step_stkok
step_stkovf       JMP     _fcc_stkoflow
                FIN
step_stkok        TCS
                STA     _fcc_fb
                INC     _fcc_fb
                DO      8+step_FRAMESIZE/256
                TSC
                CLC
                ADC     #8+step_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     8+step_FRAMESIZE,S   ; fccstk d=0 b=8 fs
                FIN
                STA     _fcc_ptr+2
                DO      6+step_FRAMESIZE/256
                TSC
                CLC
                ADC     #6+step_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     6+step_FRAMESIZE,S   ; fccstk d=0 b=6 fs
                FIN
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
                DO      6+step_FRAMESIZE/256
                PHA
                TSC
                CLC
                ADC     #8+step_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                PLA
                STA     [_fcc_fp]
                ELSE
                STA     6+step_FRAMESIZE,S   ; fccstk d=0 b=6 fs
                FIN
                PHA
                SEP     #$20
                MX      %10
                PHB
                PLA
                STA     _fcc_fpr0+2
                REP     #$20
                MX      %00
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
                DO      8+step_FRAMESIZE/256
                TSC
                CLC
                ADC     #8+step_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     8+step_FRAMESIZE,S   ; fccstk d=0 b=8 fs
                FIN
                STA     _fcc_fpr0+2
                DO      6+step_FRAMESIZE/256
                TSC
                CLC
                ADC     #6+step_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     6+step_FRAMESIZE,S   ; fccstk d=0 b=6 fs
                FIN
                STA     _fcc_fpr0
                LDA     [_fcc_fpr0]
                PHA
                LDA     cl+0
                STA     _fcc_tmp_b
                PLA
                CLC
                ADC     _fcc_tmp_b
                TAY
                TSC
                CLC
                ADC     #step_FRAMESIZE
                TCS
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
                SEC
                SBC     #sum_FRAMESIZE
                DO      sum_STKGUARD
                BCC     sum_stkovf
                CMP     _fcc_stkfloor
                BCS     sum_stkok
sum_stkovf       JMP     _fcc_stkoflow
                FIN
sum_stkok        TCS
                STA     _fcc_fb
                INC     _fcc_fb
                DO      6+sum_FRAMESIZE/256
                TSC
                CLC
                ADC     #6+sum_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     6+sum_FRAMESIZE,S   ; fccstk d=0 b=6 fs
                FIN
                PHA
                DO      14+sum_FRAMESIZE/256
                TSC
                CLC
                ADC     #14+sum_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     14+sum_FRAMESIZE,S   ; fccstk d=2 b=12 fs
                FIN
                STA     _fcc_tmp_b
                PLA
                CLC
                ADC     _fcc_tmp_b
                TAY
                TSC
                CLC
                ADC     #sum_FRAMESIZE
                TCS
                PLA
                STA     _fcc_fb
                TYA
                RTL
sum_FRAMESIZE   EQU     0
sum_STKGUARD    EQU     0
                FGX2_EXPORT arg
arg            ENT
                PEI     _fcc_fb
                TSC
                SEC
                SBC     #arg_FRAMESIZE
                DO      arg_STKGUARD
                BCC     arg_stkovf
                CMP     _fcc_stkfloor
                BCS     arg_stkok
arg_stkovf       JMP     _fcc_stkoflow
                FIN
arg_stkok        TCS
                STA     _fcc_fb
                INC     _fcc_fb
                DO      8+arg_FRAMESIZE/256
                TSC
                CLC
                ADC     #8+arg_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     8+arg_FRAMESIZE,S   ; fccstk d=0 b=8 fs
                FIN
                STA     _fcc_ptr+2
                DO      6+arg_FRAMESIZE/256
                TSC
                CLC
                ADC     #6+arg_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     6+arg_FRAMESIZE,S   ; fccstk d=0 b=6 fs
                FIN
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
                DO      6+arg_FRAMESIZE/256
                PHA
                TSC
                CLC
                ADC     #8+arg_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                PLA
                STA     [_fcc_fp]
                ELSE
                STA     6+arg_FRAMESIZE,S   ; fccstk d=0 b=6 fs
                FIN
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
                DO      10+arg_FRAMESIZE/256
                TSC
                CLC
                ADC     #10+arg_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     10+arg_FRAMESIZE,S   ; fccstk d=2 b=8 fs
                FIN
                STA     _fcc_fpr0+2
                DO      8+arg_FRAMESIZE/256
                TSC
                CLC
                ADC     #8+arg_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     8+arg_FRAMESIZE,S   ; fccstk d=2 b=6 fs
                FIN
                STA     _fcc_fpr0
                LDA     [_fcc_fpr0]
                STA     _fcc_tmp_b
                PLA
                CLC
                ADC     _fcc_tmp_b
                TAY
                TSC
                CLC
                ADC     #arg_FRAMESIZE
                TCS
                PLA
                STA     _fcc_fb
                TYA
                RTL
arg_FRAMESIZE   EQU     2
arg_STKGUARD    EQU     0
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
                STA     9,S   ; fccstk d=0 b=9
                SEP     #$20
                MX      %10
                LDA     #0
                STA     _fcc_fpr0+2
                REP     #$20
                MX      %00
                LDA     _fcc_fb
                CLC
                ADC     #18
                STA     _fcc_fpr0
                LDA     #0
                ASL
                ASL
                ASL
                CLC
                ADC     _fcc_fpr0
                STA     _fcc_fpr0
                LDA     #1
                STA     [_fcc_fpr0]
                SEP     #$20
                MX      %10
                LDA     #0
                STA     _fcc_fpr0+2
                REP     #$20
                MX      %00
                LDA     _fcc_fb
                CLC
                ADC     #18
                STA     _fcc_fpr0
                LDA     #0
                ASL
                ASL
                ASL
                CLC
                ADC     _fcc_fpr0
                STA     _fcc_fpr0
                LDA     #2
                LDY     #2
                STA     [_fcc_fpr0],Y
                SEP     #$20
                MX      %10
                LDA     #0
                STA     _fcc_fpr0+2
                REP     #$20
                MX      %00
                LDA     _fcc_fb
                CLC
                ADC     #18
                STA     _fcc_fpr0
                LDA     #0
                ASL
                ASL
                ASL
                CLC
                ADC     _fcc_fpr0
                STA     _fcc_fpr0
                LDA     #3
                LDY     #4
                STA     [_fcc_fpr0],Y
                SEP     #$20
                MX      %10
                LDA     #0
                STA     _fcc_fpr0+2
                REP     #$20
                MX      %00
                LDA     _fcc_fb
                CLC
                ADC     #18
                STA     _fcc_fpr0
                LDA     #0
                ASL
                ASL
                ASL
                CLC
                ADC     _fcc_fpr0
                STA     _fcc_fpr0
                LDA     #4
                LDY     #6
                STA     [_fcc_fpr0],Y
                SEP     #$20
                MX      %10
                LDA     #0
                STA     _fcc_fpr0+2
                REP     #$20
                MX      %00
                LDA     _fcc_fb
                CLC
                ADC     #18
                STA     _fcc_fpr0
                LDA     #1
                ASL
                ASL
                ASL
                CLC
                ADC     _fcc_fpr0
                STA     _fcc_fpr0
                LDA     #5
                STA     [_fcc_fpr0]
                SEP     #$20
                MX      %10
                LDA     #0
                STA     _fcc_fpr0+2
                REP     #$20
                MX      %00
                LDA     _fcc_fb
                CLC
                ADC     #18
                STA     _fcc_fpr0
                LDA     #1
                ASL
                ASL
                ASL
                CLC
                ADC     _fcc_fpr0
                STA     _fcc_fpr0
                LDA     #6
                LDY     #2
                STA     [_fcc_fpr0],Y
                SEP     #$20
                MX      %10
                LDA     #0
                STA     _fcc_fpr0+2
                REP     #$20
                MX      %00
                LDA     _fcc_fb
                CLC
                ADC     #18
                STA     _fcc_fpr0
                LDA     #1
                ASL
                ASL
                ASL
                CLC
                ADC     _fcc_fpr0
                STA     _fcc_fpr0
                LDA     #7
                LDY     #4
                STA     [_fcc_fpr0],Y
                SEP     #$20
                MX      %10
                LDA     #0
                STA     _fcc_fpr0+2
                REP     #$20
                MX      %00
                LDA     _fcc_fb
                CLC
                ADC     #18
                STA     _fcc_fpr0
                LDA     #1
                ASL
                ASL
                ASL
                CLC
                ADC     _fcc_fpr0
                STA     _fcc_fpr0
                LDA     #8
                LDY     #6
                STA     [_fcc_fpr0],Y
                SEP     #$20
                MX      %10
                LDA     #0
                STA     _fcc_fpr0+2
                REP     #$20
                MX      %00
                LDA     _fcc_fb
                CLC
                ADC     #18
                CLC
                ADC     #8
                STA     gp
                LDA     _fcc_fpr0+2
                STA     gp+2
                SEP     #$20
                MX      %10
                LDA     #0
                STA     _fcc_fpr0+2
                REP     #$20
                MX      %00
                LDA     _fcc_fb
                CLC
                ADC     #18
                STA     _fcc_fpr0
                PEI     _fcc_fpr0+2
                PEI     _fcc_fpr0
                FGX2_FARCALL comma
                PLY
                PLY
                TAX
                CMP     #3
                BNE     _struct_assign_expr_L22
                LDA     9,S   ; fccstk d=0 b=9
                TAX
                CLC
                ADC     #4
                STA     9,S   ; fccstk d=0 b=9
_struct_assign_expr_L22
                LDA     #1
                PHA
                SEP     #$20
                MX      %10
                LDA     #0
                STA     _fcc_fpr0+2
                REP     #$20
                MX      %00
                LDA     _fcc_fb
                CLC
                ADC     #18
                STA     _fcc_fpr0
                LDA     #1
                ASL
                ASL
                ASL
                CLC
                ADC     _fcc_fpr0
                STA     _fcc_fpr0
                PEI     _fcc_fpr0+2
                PEI     _fcc_fpr0
                FGX2_FARCALL cond
                PLY
                PLY
                PLY
                TAX
                CMP     #8
                BNE     _struct_assign_expr_L23
                LDA     cl+0
                TAX
                CMP     #5
                BNE     _struct_assign_expr_L23
                LDA     9,S   ; fccstk d=0 b=9
                TAX
                CLC
                ADC     #4
                STA     9,S   ; fccstk d=0 b=9
_struct_assign_expr_L23
                LDA     #0
                PHA
                SEP     #$20
                MX      %10
                LDA     #0
                STA     _fcc_fpr0+2
                REP     #$20
                MX      %00
                LDA     _fcc_fb
                CLC
                ADC     #18
                STA     _fcc_fpr0
                PEI     _fcc_fpr0+2
                PEI     _fcc_fpr0
                FGX2_FARCALL loop
                PLY
                PLY
                PLY
                TAX
                CMP     #3
                BNE     _struct_assign_expr_L24
                LDA     9,S   ; fccstk d=0 b=9
                TAX
                CLC
                ADC     #4
                STA     9,S   ; fccstk d=0 b=9
_struct_assign_expr_L24
                SEP     #$20
                MX      %10
                LDA     #0
                STA     _fcc_fpr0+2
                REP     #$20
                MX      %00
                LDA     _fcc_fb
                CLC
                ADC     #18
                STA     _fcc_fpr0
                PEI     _fcc_fpr0+2
                PEI     _fcc_fpr0
                FGX2_FARCALL local
                PLY
                PLY
                TAX
                CMP     #5
                BNE     _struct_assign_expr_L25
                LDA     9,S   ; fccstk d=0 b=9
                TAX
                CLC
                ADC     #4
                STA     9,S   ; fccstk d=0 b=9
_struct_assign_expr_L25
                SEP     #$20
                MX      %10
                LDA     #0
                STA     _fcc_fpr0+2
                REP     #$20
                MX      %00
                LDA     _fcc_fb
                CLC
                ADC     #18
                STA     _fcc_fpr0
                LDA     #1
                ASL
                ASL
                ASL
                CLC
                ADC     _fcc_fpr0
                STA     _fcc_fpr0
                PEI     _fcc_fpr0+2
                PEI     _fcc_fpr0
                FGX2_FARCALL chain
                PLY
                PLY
                TAX
                CMP     #13
                BNE     _struct_assign_expr_L26
                LDA     9,S   ; fccstk d=0 b=9
                TAX
                CLC
                ADC     #4
                STA     9,S   ; fccstk d=0 b=9
_struct_assign_expr_L26
                SEP     #$20
                MX      %10
                LDA     #0
                STA     _fcc_fpr0+2
                REP     #$20
                MX      %00
                LDA     _fcc_fb
                CLC
                ADC     #18
                STA     _fcc_fpr0
                PEI     _fcc_fpr0+2
                PEI     _fcc_fpr0
                SEP     #$20
                MX      %10
                LDA     #0
                STA     _fcc_fpr0+2
                REP     #$20
                MX      %00
                LDA     _fcc_fb
                CLC
                ADC     #34
                STA     _fcc_fpr0
                PEI     _fcc_fpr0+2
                PEI     _fcc_fpr0
                FGX2_FARCALL member
                PLY
                PLY
                PLY
                PLY
                TAX
                CMP     #2
                BNE     _struct_assign_expr_L27
                LDA     49,S   ; fccstk d=0 b=49
                TAX
                CMP     #4
                BNE     _struct_assign_expr_L27
                LDA     9,S   ; fccstk d=0 b=9
                TAX
                CLC
                ADC     #4
                STA     9,S   ; fccstk d=0 b=9
_struct_assign_expr_L27
                SEP     #$20
                MX      %10
                LDA     #0
                STA     _fcc_fpr0+2
                REP     #$20
                MX      %00
                LDA     _fcc_fb
                CLC
                ADC     #18
                STA     _fcc_fpr0
                LDA     #1
                ASL
                ASL
                ASL
                CLC
                ADC     _fcc_fpr0
                STA     _fcc_fpr0
                PEI     _fcc_fpr0+2
                PEI     _fcc_fpr0
                SEP     #$20
                MX      %10
                LDA     #0
                STA     _fcc_fpr0+2
                REP     #$20
                MX      %00
                LDA     _fcc_fb
                CLC
                ADC     #0
                STA     _fcc_fpr0
                PEI     _fcc_fpr0+2
                PEI     _fcc_fpr0
                FGX2_FARCALL through
                PLY
                PLY
                PLY
                PLY
                TAX
                CMP     #8
                BNE     _struct_assign_expr_L28
                LDA     1,S   ; fccstk d=0 b=1
                TAX
                CMP     #5
                BNE     _struct_assign_expr_L28
                LDA     9,S   ; fccstk d=0 b=9
                TAX
                CLC
                ADC     #4
                STA     9,S   ; fccstk d=0 b=9
_struct_assign_expr_L28
                FGX2_FARCALL global
                TAX
                CMP     #7
                BNE     _struct_assign_expr_L29
                LDA     #2
                ASL
                ASL
                ASL
                CLC
                ADC     #arr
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
                CMP     #5
                BNE     _struct_assign_expr_L29
                LDA     9,S   ; fccstk d=0 b=9
                TAX
                CLC
                ADC     #4
                STA     9,S   ; fccstk d=0 b=9
_struct_assign_expr_L29
                SEP     #$20
                MX      %10
                LDA     #0
                STA     _fcc_fpr0+2
                REP     #$20
                MX      %00
                LDA     _fcc_fb
                CLC
                ADC     #18
                STA     _fcc_fpr0
                PEI     _fcc_fpr0+2
                PEI     _fcc_fpr0
                FGX2_FARCALL step
                PLY
                PLY
                TAX
                CMP     #6
                BNE     _struct_assign_expr_L30
                LDA     9,S   ; fccstk d=0 b=9
                TAX
                CLC
                ADC     #2
                STA     9,S   ; fccstk d=0 b=9
_struct_assign_expr_L30
                SEP     #$20
                MX      %10
                LDA     #0
                STA     _fcc_fpr0+2
                REP     #$20
                MX      %00
                LDA     _fcc_fb
                CLC
                ADC     #18
                STA     _fcc_fpr0
                PEI     _fcc_fpr0+2
                PEI     _fcc_fpr0
                FGX2_FARCALL arg
                PLY
                PLY
                TAX
                CMP     #55
                BNE     _struct_assign_expr_L31
                LDA     9,S   ; fccstk d=0 b=9
                TAX
                CLC
                ADC     #2
                STA     9,S   ; fccstk d=0 b=9
_struct_assign_expr_L31
                SEP     #$20
                MX      %10
                LDA     #0
                STA     _fcc_ptr+2
                REP     #$20
                MX      %00
                LDA     _fcc_fb
                CLC
                ADC     #0
                STA     _fcc_fpr0
                JSR     _fcc_bank_from_carrier
                STA     _fcc_fpr0+2
                LDA     _fcc_fpr0
                PEI     _fcc_fpr0+2
                PEI     _fcc_fpr0
                SEP     #$20
                MX      %10
                LDA     #0
                STA     _fcc_fpr1+2
                REP     #$20
                MX      %00
                LDA     _fcc_fb
                CLC
                ADC     #18
                STA     _fcc_fpr1
                PEI     _fcc_fpr1+2
                PEI     _fcc_fpr1
                SEP     #$20
                MX      %10
                LDA     #0
                STA     _fcc_fpr1+2
                REP     #$20
                MX      %00
                LDA     _fcc_fb
                CLC
                ADC     #10
                STA     _fcc_fpr1
                PEI     _fcc_fpr1+2
                PEI     _fcc_fpr1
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
                TAX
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
