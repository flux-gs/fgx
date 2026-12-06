                FGX2_MODE 2
;---------------------------------------
; fcc 0.0 — generated from assign_value_type.c
;---------------------------------------

                MX      %00
                FGX2_EXPORT f
f            ENT
                PEI     _fcc_fb
                TSC
                SEC
                SBC     #f_FRAMESIZE
                DO      f_STKGUARD
                BCC     f_stkovf
                CMP     _fcc_stkfloor
                BCS     f_stkok
f_stkovf       JMP     _fcc_stkoflow
                FIN
f_stkok        TCS
                STA     _fcc_fb
                INC     _fcc_fb
                DO      8+f_FRAMESIZE/256
                TSC
                CLC
                ADC     #8+f_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     8+f_FRAMESIZE,S   ; fccstk d=0 b=8 fs
                FIN
                STA     _fcc_fpr0+2
                DO      6+f_FRAMESIZE/256
                TSC
                CLC
                ADC     #6+f_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     6+f_FRAMESIZE,S   ; fccstk d=0 b=6 fs
                FIN
                STA     _fcc_fpr0
                DO      12+f_FRAMESIZE/256
                TSC
                CLC
                ADC     #12+f_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     12+f_FRAMESIZE,S   ; fccstk d=0 b=12 fs
                FIN
                STA     _fcc_long_hi
                DO      10+f_FRAMESIZE/256
                TSC
                CLC
                ADC     #10+f_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     10+f_FRAMESIZE,S   ; fccstk d=0 b=10 fs
                FIN
                STA     [_fcc_fpr0]
                TAX
                LDA     _fcc_long_hi
                LDY     #2
                STA     [_fcc_fpr0],Y
                TXA
                LDX     #1
                STX     _fcc_long_b_lo
                LDX     #0
                STX     _fcc_long_b_hi
                CMP     _fcc_long_b_lo
                LDA     _fcc_long_hi
                SBC     _fcc_long_b_hi
                BCS     _assign_value_type_L0
                LDA     #1
                TAY
                TSC
                CLC
                ADC     #f_FRAMESIZE
                TCS
                PLA
                STA     _fcc_fb
                TYA
                RTL
_assign_value_type_L0
                LDA     #0
                TAY
                TSC
                CLC
                ADC     #f_FRAMESIZE
                TCS
                PLA
                STA     _fcc_fb
                TYA
                RTL
f_FRAMESIZE   EQU     0
f_STKGUARD    EQU     0
                FGX2_EXPORT g
g            ENT
                PEI     _fcc_fb
                TSC
                SEC
                SBC     #g_FRAMESIZE
                DO      g_STKGUARD
                BCC     g_stkovf
                CMP     _fcc_stkfloor
                BCS     g_stkok
g_stkovf       JMP     _fcc_stkoflow
                FIN
g_stkok        TCS
                STA     _fcc_fb
                INC     _fcc_fb
                DO      8+g_FRAMESIZE/256
                TSC
                CLC
                ADC     #8+g_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     8+g_FRAMESIZE,S   ; fccstk d=0 b=8 fs
                FIN
                STA     _fcc_fpr0+2
                DO      6+g_FRAMESIZE/256
                TSC
                CLC
                ADC     #6+g_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     6+g_FRAMESIZE,S   ; fccstk d=0 b=6 fs
                FIN
                STA     _fcc_fpr0
                DO      10+g_FRAMESIZE/256
                TSC
                CLC
                ADC     #10+g_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     10+g_FRAMESIZE,S   ; fccstk d=0 b=10 fs
                FIN
                LDY     #4
                STA     [_fcc_fpr0],Y
                TAX
                CMP     #1
                BCS     _assign_value_type_L1
                LDA     #1
                TAY
                TSC
                CLC
                ADC     #g_FRAMESIZE
                TCS
                PLA
                STA     _fcc_fb
                TYA
                RTL
_assign_value_type_L1
                LDA     #0
                TAY
                TSC
                CLC
                ADC     #g_FRAMESIZE
                TCS
                PLA
                STA     _fcc_fb
                TYA
                RTL
g_FRAMESIZE   EQU     0
g_STKGUARD    EQU     0
                FGX2_EXPORT h
h            ENT
                PEI     _fcc_fb
                TSC
                SEC
                SBC     #h_FRAMESIZE
                DO      h_STKGUARD
                BCC     h_stkovf
                CMP     _fcc_stkfloor
                BCS     h_stkok
h_stkovf       JMP     _fcc_stkoflow
                FIN
h_stkok        TCS
                STA     _fcc_fb
                INC     _fcc_fb
                DO      6+h_FRAMESIZE/256
                TSC
                CLC
                ADC     #6+h_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     6+h_FRAMESIZE,S   ; fccstk d=0 b=6 fs
                FIN
                ASL
                ASL
                CLC
                ADC     #ula
                STA     _fcc_fpr0
                SEP     #$20
                MX      %10
                PHB
                PLA
                STA     _fcc_fpr0+2
                REP     #$20
                MX      %00
                LDA     _fcc_fpr0
                DO      10+h_FRAMESIZE/256
                TSC
                CLC
                ADC     #10+h_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     10+h_FRAMESIZE,S   ; fccstk d=0 b=10 fs
                FIN
                STA     _fcc_long_hi
                DO      8+h_FRAMESIZE/256
                TSC
                CLC
                ADC     #8+h_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     8+h_FRAMESIZE,S   ; fccstk d=0 b=8 fs
                FIN
                STA     [_fcc_fpr0]
                TAX
                LDA     _fcc_long_hi
                LDY     #2
                STA     [_fcc_fpr0],Y
                TXA
                LDX     #1
                STX     _fcc_long_b_lo
                LDX     #0
                STX     _fcc_long_b_hi
                CMP     _fcc_long_b_lo
                LDA     _fcc_long_hi
                SBC     _fcc_long_b_hi
                BCS     _assign_value_type_L2
                LDA     #1
                TAY
                TSC
                CLC
                ADC     #h_FRAMESIZE
                TCS
                PLA
                STA     _fcc_fb
                TYA
                RTL
_assign_value_type_L2
                LDA     #0
                TAY
                TSC
                CLC
                ADC     #h_FRAMESIZE
                TCS
                PLA
                STA     _fcc_fb
                TYA
                RTL
h_FRAMESIZE   EQU     0
h_STKGUARD    EQU     0
                FGX2_EXPORT k
k            ENT
                PEI     _fcc_fb
                TSC
                SEC
                SBC     #k_FRAMESIZE
                DO      k_STKGUARD
                BCC     k_stkovf
                CMP     _fcc_stkfloor
                BCS     k_stkok
k_stkovf       JMP     _fcc_stkoflow
                FIN
k_stkok        TCS
                STA     _fcc_fb
                INC     _fcc_fb
                DO      8+k_FRAMESIZE/256
                TSC
                CLC
                ADC     #8+k_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     8+k_FRAMESIZE,S   ; fccstk d=0 b=8 fs
                FIN
                STA     _fcc_fpr0+2
                DO      6+k_FRAMESIZE/256
                TSC
                CLC
                ADC     #6+k_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     6+k_FRAMESIZE,S   ; fccstk d=0 b=6 fs
                FIN
                STA     _fcc_fpr0
                DO      12+k_FRAMESIZE/256
                TSC
                CLC
                ADC     #12+k_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     12+k_FRAMESIZE,S   ; fccstk d=0 b=12 fs
                FIN
                STA     _fcc_long_hi
                DO      10+k_FRAMESIZE/256
                TSC
                CLC
                ADC     #10+k_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     10+k_FRAMESIZE,S   ; fccstk d=0 b=10 fs
                FIN
                LDY     #6
                STA     [_fcc_fpr0],Y
                TAX
                LDA     _fcc_long_hi
                LDY     #8
                STA     [_fcc_fpr0],Y
                TXA
                LDX     #1
                STX     _fcc_long_b_lo
                LDX     #0
                STX     _fcc_long_b_hi
                CMP     _fcc_long_b_lo
                LDA     _fcc_long_hi
                SBC     _fcc_long_b_hi
                BVC     _assign_value_type_L4
                EOR     #$8000
_assign_value_type_L4
                BPL     _assign_value_type_L3
                LDA     #1
                TAY
                TSC
                CLC
                ADC     #k_FRAMESIZE
                TCS
                PLA
                STA     _fcc_fb
                TYA
                RTL
_assign_value_type_L3
                LDA     #0
                TAY
                TSC
                CLC
                ADC     #k_FRAMESIZE
                TCS
                PLA
                STA     _fcc_fb
                TYA
                RTL
k_FRAMESIZE   EQU     0
k_STKGUARD    EQU     0
                FGX2_EXPORT d
d            ENT
                PEI     _fcc_fb
                TSC
                SEC
                SBC     #d_FRAMESIZE
                DO      d_STKGUARD
                BCC     d_stkovf
                CMP     _fcc_stkfloor
                BCS     d_stkok
d_stkovf       JMP     _fcc_stkoflow
                FIN
d_stkok        TCS
                STA     _fcc_fb
                INC     _fcc_fb
                DO      6+d_FRAMESIZE/256
                TSC
                CLC
                ADC     #6+d_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     6+d_FRAMESIZE,S   ; fccstk d=0 b=6 fs
                FIN
                STA     gs+4
                TAX
                CMP     #1
                BCS     _assign_value_type_L5
                LDA     #1
                TAY
                TSC
                CLC
                ADC     #d_FRAMESIZE
                TCS
                PLA
                STA     _fcc_fb
                TYA
                RTL
_assign_value_type_L5
                LDA     #0
                TAY
                TSC
                CLC
                ADC     #d_FRAMESIZE
                TCS
                PLA
                STA     _fcc_fb
                TYA
                RTL
d_FRAMESIZE   EQU     0
d_STKGUARD    EQU     0
                FGX2_EXPORT e
e            ENT
                PEI     _fcc_fb
                TSC
                SEC
                SBC     #e_FRAMESIZE
                DO      e_STKGUARD
                BCC     e_stkovf
                CMP     _fcc_stkfloor
                BCS     e_stkok
e_stkovf       JMP     _fcc_stkoflow
                FIN
e_stkok        TCS
                STA     _fcc_fb
                INC     _fcc_fb
                DO      8+e_FRAMESIZE/256
                TSC
                CLC
                ADC     #8+e_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     8+e_FRAMESIZE,S   ; fccstk d=0 b=8 fs
                FIN
                STA     _fcc_fpr0+2
                DO      6+e_FRAMESIZE/256
                TSC
                CLC
                ADC     #6+e_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     6+e_FRAMESIZE,S   ; fccstk d=0 b=6 fs
                FIN
                STA     _fcc_fpr0
                DO      10+e_FRAMESIZE/256
                TSC
                CLC
                ADC     #10+e_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     10+e_FRAMESIZE,S   ; fccstk d=0 b=10 fs
                FIN
                STA     [_fcc_fpr0]
                TAX
                CMP     #1
                BCS     _assign_value_type_L6
                LDA     #1
                TAY
                TSC
                CLC
                ADC     #e_FRAMESIZE
                TCS
                PLA
                STA     _fcc_fb
                TYA
                RTL
_assign_value_type_L6
                LDA     #0
                TAY
                TSC
                CLC
                ADC     #e_FRAMESIZE
                TCS
                PLA
                STA     _fcc_fb
                TYA
                RTL
e_FRAMESIZE   EQU     0
e_STKGUARD    EQU     0
                FGX2_EXPORT a
a            ENT
                PEI     _fcc_fb
                TSC
                SEC
                SBC     #a_FRAMESIZE
                DO      a_STKGUARD
                BCC     a_stkovf
                CMP     _fcc_stkfloor
                BCS     a_stkok
a_stkovf       JMP     _fcc_stkoflow
                FIN
a_stkok        TCS
                STA     _fcc_fb
                INC     _fcc_fb
                DO      6+a_FRAMESIZE/256
                TSC
                CLC
                ADC     #6+a_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     6+a_FRAMESIZE,S   ; fccstk d=0 b=6 fs
                FIN
                ASL
                CLC
                ADC     #ua
                STA     _fcc_fpr0
                SEP     #$20
                MX      %10
                PHB
                PLA
                STA     _fcc_fpr0+2
                REP     #$20
                MX      %00
                LDA     _fcc_fpr0
                DO      8+a_FRAMESIZE/256
                TSC
                CLC
                ADC     #8+a_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     8+a_FRAMESIZE,S   ; fccstk d=0 b=8 fs
                FIN
                STA     [_fcc_fpr0]
                TAX
                CMP     #1
                BCS     _assign_value_type_L7
                LDA     #1
                TAY
                TSC
                CLC
                ADC     #a_FRAMESIZE
                TCS
                PLA
                STA     _fcc_fb
                TYA
                RTL
_assign_value_type_L7
                LDA     #0
                TAY
                TSC
                CLC
                ADC     #a_FRAMESIZE
                TCS
                PLA
                STA     _fcc_fb
                TYA
                RTL
a_FRAMESIZE   EQU     0
a_STKGUARD    EQU     0
                FGX2_EXPORT si
si            ENT
                PEI     _fcc_fb
                TSC
                SEC
                SBC     #si_FRAMESIZE
                DO      si_STKGUARD
                BCC     si_stkovf
                CMP     _fcc_stkfloor
                BCS     si_stkok
si_stkovf       JMP     _fcc_stkoflow
                FIN
si_stkok        TCS
                STA     _fcc_fb
                INC     _fcc_fb
                DO      8+si_FRAMESIZE/256
                TSC
                CLC
                ADC     #8+si_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     8+si_FRAMESIZE,S   ; fccstk d=0 b=8 fs
                FIN
                STA     _fcc_fpr0+2
                DO      6+si_FRAMESIZE/256
                TSC
                CLC
                ADC     #6+si_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     6+si_FRAMESIZE,S   ; fccstk d=0 b=6 fs
                FIN
                STA     _fcc_fpr0
                DO      10+si_FRAMESIZE/256
                TSC
                CLC
                ADC     #10+si_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     10+si_FRAMESIZE,S   ; fccstk d=0 b=10 fs
                FIN
                LDY     #10
                STA     [_fcc_fpr0],Y
                TAX
                SEC
                SBC     #1
                BVC     _assign_value_type_L9
                EOR     #$8000
_assign_value_type_L9
                BPL     _assign_value_type_L8
                LDA     #1
                TAY
                TSC
                CLC
                ADC     #si_FRAMESIZE
                TCS
                PLA
                STA     _fcc_fb
                TYA
                RTL
_assign_value_type_L8
                LDA     #0
                TAY
                TSC
                CLC
                ADC     #si_FRAMESIZE
                TCS
                PLA
                STA     _fcc_fb
                TYA
                RTL
si_FRAMESIZE   EQU     0
si_STKGUARD    EQU     0
                FGX2_EXPORT rd
rd            ENT
                PEI     _fcc_fb
                TSC
                SEC
                SBC     #rd_FRAMESIZE
                DO      rd_STKGUARD
                BCC     rd_stkovf
                CMP     _fcc_stkfloor
                BCS     rd_stkok
rd_stkovf       JMP     _fcc_stkoflow
                FIN
rd_stkok        TCS
                STA     _fcc_fb
                INC     _fcc_fb
                DO      6+rd_FRAMESIZE/256
                TSC
                CLC
                ADC     #6+rd_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     6+rd_FRAMESIZE,S   ; fccstk d=0 b=6 fs
                FIN
                ASL
                ASL
                TAX
                LDA:    ula+2,X
                STA     _fcc_long_hi
                LDA:    ula,X
                LDX     #1
                STX     _fcc_long_b_lo
                LDX     #0
                STX     _fcc_long_b_hi
                CMP     _fcc_long_b_lo
                LDA     _fcc_long_hi
                SBC     _fcc_long_b_hi
                BCS     _assign_value_type_L10
                LDA     #1
                TAY
                TSC
                CLC
                ADC     #rd_FRAMESIZE
                TCS
                PLA
                STA     _fcc_fb
                TYA
                RTL
_assign_value_type_L10
                LDA     #0
                TAY
                TSC
                CLC
                ADC     #rd_FRAMESIZE
                TCS
                PLA
                STA     _fcc_fb
                TYA
                RTL
rd_FRAMESIZE   EQU     0
rd_STKGUARD    EQU     0
                FGX2_EXPORT rs
rs            ENT
                PEI     _fcc_fb
                TSC
                SEC
                SBC     #rs_FRAMESIZE
                DO      rs_STKGUARD
                BCC     rs_stkovf
                CMP     _fcc_stkfloor
                BCS     rs_stkok
rs_stkovf       JMP     _fcc_stkoflow
                FIN
rs_stkok        TCS
                STA     _fcc_fb
                INC     _fcc_fb
                DO      6+rs_FRAMESIZE/256
                TSC
                CLC
                ADC     #6+rs_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     6+rs_FRAMESIZE,S   ; fccstk d=0 b=6 fs
                FIN
                ASL
                ASL
                TAX
                LDA:    sla+2,X
                STA     _fcc_long_hi
                LDA:    sla,X
                LDX     #1
                STX     _fcc_long_b_lo
                LDX     #0
                STX     _fcc_long_b_hi
                CMP     _fcc_long_b_lo
                LDA     _fcc_long_hi
                SBC     _fcc_long_b_hi
                BVC     _assign_value_type_L12
                EOR     #$8000
_assign_value_type_L12
                BPL     _assign_value_type_L11
                LDA     #1
                TAY
                TSC
                CLC
                ADC     #rs_FRAMESIZE
                TCS
                PLA
                STA     _fcc_fb
                TYA
                RTL
_assign_value_type_L11
                LDA     #0
                TAY
                TSC
                CLC
                ADC     #rs_FRAMESIZE
                TCS
                PLA
                STA     _fcc_fb
                TYA
                RTL
rs_FRAMESIZE   EQU     0
rs_STKGUARD    EQU     0
                FGX2_EXPORT rp
rp            ENT
                PEI     _fcc_fb
                TSC
                SEC
                SBC     #rp_FRAMESIZE
                DO      rp_STKGUARD
                BCC     rp_stkovf
                CMP     _fcc_stkfloor
                BCS     rp_stkok
rp_stkovf       JMP     _fcc_stkoflow
                FIN
rp_stkok        TCS
                STA     _fcc_fb
                INC     _fcc_fb
                DO      8+rp_FRAMESIZE/256
                TSC
                CLC
                ADC     #8+rp_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     8+rp_FRAMESIZE,S   ; fccstk d=0 b=8 fs
                FIN
                STA     _fcc_ptr+2
                DO      6+rp_FRAMESIZE/256
                TSC
                CLC
                ADC     #6+rp_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     6+rp_FRAMESIZE,S   ; fccstk d=0 b=6 fs
                FIN
                PHA
                DO      12+rp_FRAMESIZE/256
                TSC
                CLC
                ADC     #12+rp_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     12+rp_FRAMESIZE,S   ; fccstk d=2 b=10 fs
                FIN
                ASL
                ASL
                CLC
                ADC     1,S
                STA     _fcc_ptr
                PLA
                LDA     [_fcc_ptr]
                STA     _fcc_long_b_lo
                LDA     _fcc_ptr
                INC
                INC
                STA     _fcc_ptr
                LDA     [_fcc_ptr]
                STA     _fcc_long_hi
                LDA     _fcc_long_b_lo
                LDX     #1
                STX     _fcc_long_b_lo
                LDX     #0
                STX     _fcc_long_b_hi
                CMP     _fcc_long_b_lo
                LDA     _fcc_long_hi
                SBC     _fcc_long_b_hi
                BCS     _assign_value_type_L13
                LDA     #1
                TAY
                TSC
                CLC
                ADC     #rp_FRAMESIZE
                TCS
                PLA
                STA     _fcc_fb
                TYA
                RTL
_assign_value_type_L13
                LDA     #0
                TAY
                TSC
                CLC
                ADC     #rp_FRAMESIZE
                TCS
                PLA
                STA     _fcc_fb
                TYA
                RTL
rp_FRAMESIZE   EQU     0
rp_STKGUARD    EQU     0
                FGX2_EXPORT rl
rl            ENT
                PEI     _fcc_fb
                TSC
                SEC
                SBC     #rl_FRAMESIZE
                DO      rl_STKGUARD
                BCC     rl_stkovf
                CMP     _fcc_stkfloor
                BCS     rl_stkok
rl_stkovf       JMP     _fcc_stkoflow
                FIN
rl_stkok        TCS
                STA     _fcc_fb
                INC     _fcc_fb
                SEP     #$20
                MX      %10
                LDA     #0
                STA     _fcc_ptr+2
                REP     #$20
                MX      %00
                LDA     _fcc_fb
                CLC
                ADC     #0
                PHA
                LDA     #0
                ASL
                ASL
                CLC
                ADC     1,S
                TAY
                PLA
                TYA
                PHA
                LDA     #0
                JSR     _fcc_long_from_int
                TAY
                LDA     1,S
                STA     _fcc_ptr
                SEP     #$20
                MX      %10
                LDA     #0
                STA     _fcc_ptr+2
                REP     #$20
                MX      %00
                TYA
                STA     [_fcc_ptr]
                LDA     _fcc_ptr
                INC
                INC
                STA     _fcc_ptr
                LDA     _fcc_long_hi
                STA     [_fcc_ptr]
                PLA
                LDA     _fcc_fb
                CLC
                ADC     #0
                PHA
                LDA     #1
                ASL
                ASL
                CLC
                ADC     1,S
                TAY
                PLA
                TYA
                PHA
                LDA     #$8000
                STA     _fcc_long_hi
                LDA     #$0001
                TAY
                LDA     1,S
                STA     _fcc_ptr
                SEP     #$20
                MX      %10
                LDA     #0
                STA     _fcc_ptr+2
                REP     #$20
                MX      %00
                TYA
                STA     [_fcc_ptr]
                LDA     _fcc_ptr
                INC
                INC
                STA     _fcc_ptr
                LDA     _fcc_long_hi
                STA     [_fcc_ptr]
                PLA
                LDA     _fcc_fb
                CLC
                ADC     #0
                PHA
                DO      8+rl_FRAMESIZE/256
                TSC
                CLC
                ADC     #8+rl_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     8+rl_FRAMESIZE,S   ; fccstk d=2 b=6 fs
                FIN
                ASL
                ASL
                CLC
                ADC     1,S
                STA     _fcc_ptr
                PLA
                SEP     #$20
                MX      %10
                LDA     #0
                STA     _fcc_ptr+2
                REP     #$20
                MX      %00
                LDA     [_fcc_ptr]
                STA     _fcc_long_b_lo
                LDA     _fcc_ptr
                INC
                INC
                STA     _fcc_ptr
                LDA     [_fcc_ptr]
                STA     _fcc_long_hi
                LDA     _fcc_long_b_lo
                LDX     #1
                STX     _fcc_long_b_lo
                LDX     #0
                STX     _fcc_long_b_hi
                CMP     _fcc_long_b_lo
                LDA     _fcc_long_hi
                SBC     _fcc_long_b_hi
                BCS     _assign_value_type_L14
                LDA     #1
                TAY
                TSC
                CLC
                ADC     #rl_FRAMESIZE
                TCS
                PLA
                STA     _fcc_fb
                TYA
                RTL
_assign_value_type_L14
                LDA     #0
                TAY
                TSC
                CLC
                ADC     #rl_FRAMESIZE
                TCS
                PLA
                STA     _fcc_fb
                TYA
                RTL
rl_FRAMESIZE   EQU     12
rl_STKGUARD    EQU     0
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
                LDA     #$8000
                STA     _fcc_long_hi
                LDA     #$0000
                TAY
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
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
                PEI     _fcc_fpr0+2
                PEI     _fcc_fpr0
                FGX2_FARCALL f
                PLY
                PLY
                PLY
                PLY
                CMP     #0
                BEQ     _assign_value_type_L15
                LDA     #1
                TAY
                TSC
                CLC
                ADC     #main_FRAMESIZE
                TCS
                PLA
                STA     _fcc_fb
                TYA
                RTL
_assign_value_type_L15
                LDA     #0
                JSR     _fcc_long_from_int
                TAY
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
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
                PEI     _fcc_fpr0+2
                PEI     _fcc_fpr0
                FGX2_FARCALL f
                PLY
                PLY
                PLY
                PLY
                TAX
                CMP     #1
                BEQ     _assign_value_type_L16
                LDA     #2
                TAY
                TSC
                CLC
                ADC     #main_FRAMESIZE
                TCS
                PLA
                STA     _fcc_fb
                TYA
                RTL
_assign_value_type_L16
                LDA     #32768
                PHA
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
                PEI     _fcc_fpr0+2
                PEI     _fcc_fpr0
                FGX2_FARCALL g
                PLY
                PLY
                PLY
                CMP     #0
                BEQ     _assign_value_type_L17
                LDA     #3
                TAY
                TSC
                CLC
                ADC     #main_FRAMESIZE
                TCS
                PLA
                STA     _fcc_fb
                TYA
                RTL
_assign_value_type_L17
                LDA     #$FFFF
                STA     _fcc_long_hi
                LDA     #$FFFF
                TAY
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                LDA     #1
                PHA
                FGX2_FARCALL h
                PLY
                PLY
                PLY
                CMP     #0
                BEQ     _assign_value_type_L18
                LDA     #4
                TAY
                TSC
                CLC
                ADC     #main_FRAMESIZE
                TCS
                PLA
                STA     _fcc_fb
                TYA
                RTL
_assign_value_type_L18
                LDA     #$0000
                STA     _fcc_long_hi
                LDA     #$0005
                JSR     _fcc_long_neg
                TAY
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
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
                PEI     _fcc_fpr0+2
                PEI     _fcc_fpr0
                FGX2_FARCALL k
                PLY
                PLY
                PLY
                PLY
                TAX
                CMP     #1
                BEQ     _assign_value_type_L19
                LDA     #5
                TAY
                TSC
                CLC
                ADC     #main_FRAMESIZE
                TCS
                PLA
                STA     _fcc_fb
                TYA
                RTL
_assign_value_type_L19
                LDA     #65535
                PHA
                FGX2_FARCALL d
                PLY
                CMP     #0
                BEQ     _assign_value_type_L20
                LDA     #6
                TAY
                TSC
                CLC
                ADC     #main_FRAMESIZE
                TCS
                PLA
                STA     _fcc_fb
                TYA
                RTL
_assign_value_type_L20
                LDA     #32768
                PHA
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
                FGX2_FARCALL e
                PLY
                PLY
                PLY
                CMP     #0
                BEQ     _assign_value_type_L21
                LDA     #7
                TAY
                TSC
                CLC
                ADC     #main_FRAMESIZE
                TCS
                PLA
                STA     _fcc_fb
                TYA
                RTL
_assign_value_type_L21
                LDA     #36864
                PHA
                LDA     #2
                PHA
                FGX2_FARCALL a
                PLY
                PLY
                CMP     #0
                BEQ     _assign_value_type_L22
                LDA     #8
                TAY
                TSC
                CLC
                ADC     #main_FRAMESIZE
                TCS
                PLA
                STA     _fcc_fb
                TYA
                RTL
_assign_value_type_L22
                LDA     #$FFFD
                PHA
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
                PEI     _fcc_fpr0+2
                PEI     _fcc_fpr0
                FGX2_FARCALL si
                PLY
                PLY
                PLY
                TAX
                CMP     #1
                BEQ     _assign_value_type_L23
                LDA     #9
                TAY
                TSC
                CLC
                ADC     #main_FRAMESIZE
                TCS
                PLA
                STA     _fcc_fb
                TYA
                RTL
_assign_value_type_L23
                LDA     #ula
                PHA
                LDA     #3
                ASL
                ASL
                CLC
                ADC     1,S
                TAY
                PLA
                TYA
                PHA
                LDA     #$C000
                STA     _fcc_long_hi
                LDA     #$0000
                TAY
                LDA     1,S
                TAX
                TYA
                STA:    $0000,X
                LDA     _fcc_long_hi
                STA:    $0002,X
                PLA
                LDA     #3
                PHA
                FGX2_FARCALL rd
                PLY
                CMP     #0
                BEQ     _assign_value_type_L24
                LDA     #10
                TAY
                TSC
                CLC
                ADC     #main_FRAMESIZE
                TCS
                PLA
                STA     _fcc_fb
                TYA
                RTL
_assign_value_type_L24
                LDA     #sla
                PHA
                LDA     #3
                ASL
                ASL
                CLC
                ADC     1,S
                TAY
                PLA
                TYA
                PHA
                LDA     #$0000
                STA     _fcc_long_hi
                LDA     #$0001
                JSR     _fcc_long_neg
                TAY
                LDA     1,S
                TAX
                TYA
                STA:    $0000,X
                LDA     _fcc_long_hi
                STA:    $0002,X
                PLA
                LDA     #3
                PHA
                FGX2_FARCALL rs
                PLY
                TAX
                CMP     #1
                BEQ     _assign_value_type_L25
                LDA     #11
                TAY
                TSC
                CLC
                ADC     #main_FRAMESIZE
                TCS
                PLA
                STA     _fcc_fb
                TYA
                RTL
_assign_value_type_L25
                LDA     #3
                PHA
                PHA
                SEP     #$20
                MX      %10
                PHB
                PLA
                STA     _fcc_fpr0+2
                REP     #$20
                MX      %00
                LDA     #ula
                STA     _fcc_fpr0
                PLA
                PEI     _fcc_fpr0+2
                PEI     _fcc_fpr0
                FGX2_FARCALL rp
                PLY
                PLY
                PLY
                CMP     #0
                BEQ     _assign_value_type_L26
                LDA     #13
                TAY
                TSC
                CLC
                ADC     #main_FRAMESIZE
                TCS
                PLA
                STA     _fcc_fb
                TYA
                RTL
_assign_value_type_L26
                LDA     #1
                PHA
                FGX2_FARCALL rl
                PLY
                CMP     #0
                BEQ     _assign_value_type_L27
                LDA     #14
                TAY
                TSC
                CLC
                ADC     #main_FRAMESIZE
                TCS
                PLA
                STA     _fcc_fb
                TYA
                RTL
_assign_value_type_L27
                LDA     #0
                PHA
                FGX2_FARCALL rl
                PLY
                TAX
                CMP     #1
                BEQ     _assign_value_type_L28
                LDA     #15
                TAY
                TSC
                CLC
                ADC     #main_FRAMESIZE
                TCS
                PLA
                STA     _fcc_fb
                TYA
                RTL
_assign_value_type_L28
                LDA     5,S   ; fccstk d=0 b=5
                STA     _fcc_long_hi
                LDA     3,S   ; fccstk d=0 b=3
                LDX     #0
                STX     _fcc_long_b_lo
                LDX     #0
                STX     _fcc_long_b_hi
                CMP     _fcc_long_b_lo
                BNE     _assign_value_type_L30
                LDA     _fcc_long_hi
                CMP     _fcc_long_b_hi
                BNE     _assign_value_type_L30
                LDA     1,S   ; fccstk d=0 b=1
                TAX
                CMP     #32768
                BNE     _assign_value_type_L30
                LDA     #1
                ASL
                ASL
                TAX
                LDA:    ula+2,X
                STA     _fcc_long_hi
                LDA:    ula,X
                LDX     #65535
                STX     _fcc_long_b_lo
                LDX     #65535
                STX     _fcc_long_b_hi
                CMP     _fcc_long_b_lo
                BNE     _assign_value_type_L31
                LDA     _fcc_long_hi
                CMP     _fcc_long_b_hi
                BEQ     _assign_value_type_L29
_assign_value_type_L31
_assign_value_type_L30
                LDA     #12
                TAY
                TSC
                CLC
                ADC     #main_FRAMESIZE
                TCS
                PLA
                STA     _fcc_fb
                TYA
                RTL
_assign_value_type_L29
                LDA     #42
                TAY
                TSC
                CLC
                ADC     #main_FRAMESIZE
                TCS
                PLA
                STA     _fcc_fb
                TYA
                RTL
main_FRAMESIZE   EQU     14
main_STKGUARD    EQU     0
                FGX2_RELOC_COUNT 28
