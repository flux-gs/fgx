                FGX2_MODE 2
;---------------------------------------
; fcc 0.0 — generated from assign_value_type.c
;---------------------------------------

                MX      %00
                FGX2_EXPORT f
f            ENT
                PEI     _fcc_fb
                TSC
f_stkok
                STA     _fcc_fb
                INC     _fcc_fb
                LDA     8+f_FRAMESIZE,S   ; fccstk d=0 b=8 fs
                STA     _fcc_fpr0+2
                LDA     6+f_FRAMESIZE,S   ; fccstk d=0 b=6 fs
                STA     _fcc_fpr0
                LDA     12+f_FRAMESIZE,S   ; fccstk d=0 b=12 fs
                STA     _fcc_long_hi
                LDA     10+f_FRAMESIZE,S   ; fccstk d=0 b=10 fs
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
                PLA
                STA     _fcc_fb
                TYA
                RTL
_assign_value_type_L0
                LDA     #0
                TAY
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
g_stkok
                STA     _fcc_fb
                INC     _fcc_fb
                LDA     8+g_FRAMESIZE,S   ; fccstk d=0 b=8 fs
                STA     _fcc_fpr0+2
                LDA     6+g_FRAMESIZE,S   ; fccstk d=0 b=6 fs
                STA     _fcc_fpr0
                LDA     10+g_FRAMESIZE,S   ; fccstk d=0 b=10 fs
                LDY     #4
                STA     [_fcc_fpr0],Y
                TAX
                CMP     #1
                BCS     _assign_value_type_L1
                LDA     #1
                TAY
                PLA
                STA     _fcc_fb
                TYA
                RTL
_assign_value_type_L1
                LDA     #0
                TAY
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
h_stkok
                STA     _fcc_fb
                INC     _fcc_fb
                LDA     6+h_FRAMESIZE,S   ; fccstk d=0 b=6 fs
                ASL
                ASL
                CLC
                ADC     #ula
                STA     _fcc_fpr0
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     10+h_FRAMESIZE,S   ; fccstk d=0 b=10 fs
                STA     _fcc_long_hi
                LDA     8+h_FRAMESIZE,S   ; fccstk d=0 b=8 fs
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
                PLA
                STA     _fcc_fb
                TYA
                RTL
_assign_value_type_L2
                LDA     #0
                TAY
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
k_stkok
                STA     _fcc_fb
                INC     _fcc_fb
                LDA     8+k_FRAMESIZE,S   ; fccstk d=0 b=8 fs
                STA     _fcc_fpr0+2
                LDA     6+k_FRAMESIZE,S   ; fccstk d=0 b=6 fs
                STA     _fcc_fpr0
                LDA     12+k_FRAMESIZE,S   ; fccstk d=0 b=12 fs
                STA     _fcc_long_hi
                LDA     10+k_FRAMESIZE,S   ; fccstk d=0 b=10 fs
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
                PLA
                STA     _fcc_fb
                TYA
                RTL
_assign_value_type_L3
                LDA     #0
                TAY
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
d_stkok
                STA     _fcc_fb
                INC     _fcc_fb
                LDA     6+d_FRAMESIZE,S   ; fccstk d=0 b=6 fs
                STA     gs+4
                TAX
                CMP     #1
                BCS     _assign_value_type_L5
                LDA     #1
                TAY
                PLA
                STA     _fcc_fb
                TYA
                RTL
_assign_value_type_L5
                LDA     #0
                TAY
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
e_stkok
                STA     _fcc_fb
                INC     _fcc_fb
                LDA     8+e_FRAMESIZE,S   ; fccstk d=0 b=8 fs
                STA     _fcc_fpr0+2
                LDA     6+e_FRAMESIZE,S   ; fccstk d=0 b=6 fs
                STA     _fcc_fpr0
                LDA     10+e_FRAMESIZE,S   ; fccstk d=0 b=10 fs
                STA     [_fcc_fpr0]
                TAX
                CMP     #1
                BCS     _assign_value_type_L6
                LDA     #1
                TAY
                PLA
                STA     _fcc_fb
                TYA
                RTL
_assign_value_type_L6
                LDA     #0
                TAY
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
a_stkok
                STA     _fcc_fb
                INC     _fcc_fb
                LDA     6+a_FRAMESIZE,S   ; fccstk d=0 b=6 fs
                ASL
                CLC
                ADC     #ua
                STA     _fcc_fpr0
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     8+a_FRAMESIZE,S   ; fccstk d=0 b=8 fs
                STA     [_fcc_fpr0]
                TAX
                CMP     #1
                BCS     _assign_value_type_L7
                LDA     #1
                TAY
                PLA
                STA     _fcc_fb
                TYA
                RTL
_assign_value_type_L7
                LDA     #0
                TAY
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
si_stkok
                STA     _fcc_fb
                INC     _fcc_fb
                LDA     8+si_FRAMESIZE,S   ; fccstk d=0 b=8 fs
                STA     _fcc_fpr0+2
                LDA     6+si_FRAMESIZE,S   ; fccstk d=0 b=6 fs
                STA     _fcc_fpr0
                LDA     10+si_FRAMESIZE,S   ; fccstk d=0 b=10 fs
                LDY     #10
                STA     [_fcc_fpr0],Y
                SEC
                SBC     #1
                BVC     _assign_value_type_L9
                EOR     #$8000
_assign_value_type_L9
                BPL     _assign_value_type_L8
                LDA     #1
                TAY
                PLA
                STA     _fcc_fb
                TYA
                RTL
_assign_value_type_L8
                LDA     #0
                TAY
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
rd_stkok
                STA     _fcc_fb
                INC     _fcc_fb
                LDA     6+rd_FRAMESIZE,S   ; fccstk d=0 b=6 fs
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
                PLA
                STA     _fcc_fb
                TYA
                RTL
_assign_value_type_L10
                LDA     #0
                TAY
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
rs_stkok
                STA     _fcc_fb
                INC     _fcc_fb
                LDA     6+rs_FRAMESIZE,S   ; fccstk d=0 b=6 fs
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
                PLA
                STA     _fcc_fb
                TYA
                RTL
_assign_value_type_L11
                LDA     #0
                TAY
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
rp_stkok
                STA     _fcc_fb
                INC     _fcc_fb
                LDA     8+rp_FRAMESIZE,S   ; fccstk d=0 b=8 fs
                STA     _fcc_ptr+2
                LDA     6+rp_FRAMESIZE,S   ; fccstk d=0 b=6 fs
                PHA
                LDA     12+rp_FRAMESIZE,S   ; fccstk d=2 b=10 fs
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
                PLA
                STA     _fcc_fb
                TYA
                RTL
_assign_value_type_L13
                LDA     #0
                TAY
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
rl_stkok        TCS
                STA     _fcc_fb
                INC     _fcc_fb
                STZ     _fcc_ptr+2
                LDA     _fcc_fb
                CLC
                ADC     #0
                PHA
                LDA     #0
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
                STZ     _fcc_ptr+2
                TYA
                STA     [_fcc_ptr]
                LDA     _fcc_ptr
                INC
                INC
                STA     _fcc_ptr
                LDA     _fcc_long_hi
                STA     [_fcc_ptr]
                PLA
                STZ     _fcc_ptr+2
                LDA     _fcc_fb
                CLC
                ADC     #0
                PHA
                LDA     #4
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
                STZ     _fcc_ptr+2
                TYA
                STA     [_fcc_ptr]
                LDA     _fcc_ptr
                INC
                INC
                STA     _fcc_ptr
                LDA     _fcc_long_hi
                STA     [_fcc_ptr]
                PLA
                STZ     _fcc_ptr+2
                LDA     _fcc_fb
                CLC
                ADC     #0
                PHA
                LDA     8+rl_FRAMESIZE,S   ; fccstk d=2 b=6 fs
                ASL
                ASL
                CLC
                ADC     1,S
                STA     _fcc_ptr
                PLA
                STZ     _fcc_ptr+2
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
main_stkok        TCS
                STA     _fcc_fb
                INC     _fcc_fb
                LDA     #$8000
                STA     _fcc_long_hi
                LDA     #$0000
                PEI     _fcc_long_hi
                PHA
                STZ     _fcc_fpr0+2
                LDA     _fcc_fb
                INC
                INC
                PEI     _fcc_fpr0+2
                PHA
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
                PEI     _fcc_long_hi
                PHA
                STZ     _fcc_fpr0+2
                LDA     _fcc_fb
                INC
                INC
                PEI     _fcc_fpr0+2
                PHA
                FGX2_FARCALL f
                PLY
                PLY
                PLY
                PLY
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
                STZ     _fcc_fpr0+2
                LDA     _fcc_fb
                INC
                INC
                PEI     _fcc_fpr0+2
                PHA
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
                PEI     _fcc_long_hi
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
                STZ     _fcc_long_hi
                LDA     #$0005
                JSR     _fcc_long_neg
                PEI     _fcc_long_hi
                PHA
                STZ     _fcc_fpr0+2
                LDA     _fcc_fb
                INC
                INC
                PEI     _fcc_fpr0+2
                PHA
                FGX2_FARCALL k
                PLY
                PLY
                PLY
                PLY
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
                STZ     _fcc_fpr0+2
                LDA     _fcc_fb
                CLC
                ADC     #0
                PEI     _fcc_fpr0+2
                PHA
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
                PEA     36864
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
                STZ     _fcc_fpr0+2
                LDA     _fcc_fb
                INC
                INC
                PEI     _fcc_fpr0+2
                PHA
                FGX2_FARCALL si
                PLY
                PLY
                PLY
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
                LDA     #12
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
                LDA     #12
                CLC
                ADC     1,S
                TAY
                PLA
                TYA
                PHA
                STZ     _fcc_long_hi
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
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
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
                CMP     #32768
                BNE     _assign_value_type_L30
                LDX     #4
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
