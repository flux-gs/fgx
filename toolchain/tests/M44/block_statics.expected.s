                FGX2_MODE 3
;---------------------------------------
; fcc 0.0 — generated from block_statics.c
;---------------------------------------

                MX      %00
                FGX2_EXPORT c1
c1            ENT
                PHA
c1_stkok
                LDA     4+c1_FRAMESIZE,S   ; fccstk d=0 b=4 fs
                BEQ     _block_statics_L0
                LDA     c1_sl_v
                STA     _fcc_tmp_b
                INC
                STA     c1_sl_v
                LDA     _fcc_tmp_b
                STA     _fcc_img0
                BRA     _block_statics_L1
_block_statics_L0
                LDA     c1_sl0
                STA     _fcc_tmp_b
                INC
                STA     c1_sl0
                LDA     _fcc_tmp_b
                STA     _fcc_img0
_block_statics_L1
                LDA     _fcc_img0
                PLX
                RTL
c1_FRAMESIZE   EQU     2
c1_STKGUARD    EQU     0
                FGX2_EXPORT c2
c2            ENT
                PHA
c2_stkok
                LDA     c2_sl_v
                STA     _fcc_tmp_b
                ASL
                ASL
                CLC
                ADC     _fcc_tmp_b
                ASL
                CLC
                ADC     c2_sl1
                STA     _fcc_img0
                STA     _fcc_tmp_b
                ASL
                ASL
                CLC
                ADC     _fcc_tmp_b
                ASL
                CLC
                ADC     c2_sl_v
                PLX
                RTL
c2_FRAMESIZE   EQU     2
c2_STKGUARD    EQU     0
                FGX2_EXPORT c3
c3            ENT
                PHA
                PHA
c3_stkok
                LDA     #3
                STA     1,S   ; fccstk d=0 b=1
                LDA     c3_sl_v
                STA     3,S   ; fccstk d=0 b=3
                LDA     #9
                STA     c3_sl_v
                LDA     3,S   ; fccstk d=0 b=3
                STA     _fcc_tmp_b
                ASL
                ASL
                CLC
                ADC     _fcc_tmp_b
                ASL
                CLC
                ADC     1,S   ; fccstk d=0 b=1
                PLX
                PLX
                RTL
c3_FRAMESIZE   EQU     4
c3_STKGUARD    EQU     0
                FGX2_EXPORT c4
c4            ENT
                PHA
                PHA
c4_stkok
                LDA     #6
                STA     3,S   ; fccstk d=0 b=3
                STA     1,S   ; fccstk d=0 b=1
                STA     _fcc_tmp_b
                ASL
                ASL
                CLC
                ADC     _fcc_tmp_b
                ASL
                CLC
                ADC     c4_sl_v
                PLX
                PLX
                RTL
c4_FRAMESIZE   EQU     4
c4_STKGUARD    EQU     0
                FGX2_EXPORT c5
c5            ENT
                PHA
c5_stkok
                LDA     c5_sl_v
                STA     1,S   ; fccstk d=0 b=1
                STA     _fcc_tmp_b
                ASL
                ASL
                CLC
                ADC     _fcc_tmp_b
                ASL
                CLC
                ADC     4+c5_FRAMESIZE,S   ; fccstk d=0 b=4 fs
                PLX
                RTL
c5_FRAMESIZE   EQU     2
c5_STKGUARD    EQU     0
                FGX2_EXPORT c6
c6            ENT
                PHA
c6_stkok
                LDA     c6_sl_s
                STA     1,S   ; fccstk d=0 b=1
                STA     _fcc_tmp_b
                ASL
                ASL
                CLC
                ADC     _fcc_tmp_b
                ASL
                PHA
                LDX     s
                LDA     #100
                STA     _fcc_tmp_b
                TXA
                JSR     _fcc_eq16
                STA     _fcc_tmp_b
                PLA
                CLC
                ADC     _fcc_tmp_b
                PLX
                RTL
c6_FRAMESIZE   EQU     2
c6_STKGUARD    EQU     0
                FGX2_EXPORT c7
c7            ENT
                PHA
c7_stkok
                LDA     c7_sl_v+2
                STA     _fcc_long_hi
                LDA     c7_sl_v
                LDX     #4464
                STX     _fcc_long_b_lo
                LDX     #1
                STX     _fcc_long_b_hi
                JSR     _fcc_long_eq
                STA     _fcc_tmp_b
                ASL
                ASL
                CLC
                ADC     _fcc_tmp_b
                ASL
                PHA
                LDA     c7_sl2
                AND     #$00FF
                STA     _fcc_tmp_b
                PLA
                CLC
                ADC     _fcc_tmp_b
                STA     _fcc_tmp_b
                ASL
                ASL
                CLC
                ADC     _fcc_tmp_b
                ASL
                PHA
                LDX     #2
                LDA:    c7_sl3,X
                STA     _fcc_tmp_b
                PLA
                CLC
                ADC     _fcc_tmp_b
                STA     _fcc_img0
                PLX
                RTL
c7_FRAMESIZE   EQU     2
c7_STKGUARD    EQU     0
                FGX2_EXPORT c8
c8            ENT
                PHA
                PHA
c8_stkok
                LDA     #2
                STA     1,S   ; fccstk d=0 b=1
                LDX     s
                LDA     #100
                STA     _fcc_tmp_b
                TXA
                JSR     _fcc_eq16
                STA     3,S   ; fccstk d=0 b=3
                STA     _fcc_tmp_b
                ASL
                ASL
                CLC
                ADC     _fcc_tmp_b
                ASL
                CLC
                ADC     1,S   ; fccstk d=0 b=1
                PLX
                PLX
                RTL
c8_FRAMESIZE   EQU     4
c8_STKGUARD    EQU     0
                FGX2_EXPORT c9
c9            ENT
                PHA
c9_stkok
                LDX     s
                LDA     #100
                STA     _fcc_tmp_b
                TXA
                JSR     _fcc_eq16
                STA     1,S   ; fccstk d=0 b=1
                STA     _fcc_tmp_b
                ASL
                ASL
                CLC
                ADC     _fcc_tmp_b
                ASL
                CLC
                ADC     c9_sl_s
                PLX
                RTL
c9_FRAMESIZE   EQU     2
c9_STKGUARD    EQU     0
                FGX2_EXPORT c10
c10            ENT
                PHA
                PHA
c10_stkok
                STZ     _fcc_img0
                LDA     #0
                STA     _fcc_img1
_block_statics_L2
                LDAL    KFGX_YIELD_MIRROR
                BEQ     *+5
                JSR     _fcc_safepoint
                LDA     _fcc_img1
                SEC
                SBC     #3
                BVC     _block_statics_L5
                EOR     #$8000
_block_statics_L5
                BPL     _block_statics_L4
                INC     c10_sl_v
                LDA     c10_sl4
                INC
                INC
                STA     c10_sl4
                STA     _fcc_tmp_b
                ASL
                ASL
                CLC
                ADC     _fcc_tmp_b
                ASL
                CLC
                ADC     c10_sl_v
                STA     _fcc_img0
_block_statics_L3
                INC     _fcc_img1
                BRA     _block_statics_L2
_block_statics_L4
                LDA     _fcc_img0
                PLX
                PLX
                RTL
c10_FRAMESIZE   EQU     4
c10_STKGUARD    EQU     0
                FGX2_EXPORT c11
c11            ENT
                TSC
                SEC
                SBC     #c11_FRAMESIZE
c11_stkok        TCS
                LDA     #1
                STA     1,S   ; fccstk d=0 b=1
                LDA     #3
                STA     5,S   ; fccstk d=0 b=5
                STA     _fcc_tmp_b
                ASL
                ASL
                CLC
                ADC     _fcc_tmp_b
                ASL
                CLC
                ADC     c11_sl_v
                STA     _fcc_img0
                STA     _fcc_tmp_b
                ASL
                ASL
                CLC
                ADC     _fcc_tmp_b
                ASL
                CLC
                ADC     1,S   ; fccstk d=0 b=1
                TAY
                TSC
                CLC
                ADC     #c11_FRAMESIZE
                TCS
                TYA
                RTL
c11_FRAMESIZE   EQU     6
c11_STKGUARD    EQU     0
                FGX2_EXPORT c12
c12            ENT
c12_stkok
                LDA     c12_sl_p+2
                STA     _fcc_fpr0+2
                LDA     c12_sl_p
                STA     _fcc_fpr0
                LDA     [_fcc_fpr0]
                PHA
                LDY     #2
                LDA     [_fcc_fpr0],Y
                STA     _fcc_fpr0+2
                PLA
                STA     _fcc_fpr0
                LDA     c12_sl_p+2
                STA     _fcc_fpr1+2
                LDA     c12_sl_p
                STA     _fcc_fpr1
                LDA     _fcc_fpr0
                CMP     _fcc_fpr1
                BNE     _block_statics_L6
                SEP     #$20
                MX      %10
                LDA     _fcc_fpr0+2
                CMP     _fcc_fpr1+2
                REP     #$20
                MX      %00
                BNE     _block_statics_L6
                LDA     #1
                BRA     _block_statics_L7
_block_statics_L6
                LDA     #0
_block_statics_L7
                RTL
c12_FRAMESIZE   EQU     0
c12_STKGUARD    EQU     0
                FGX2_EXPORT c13
c13            ENT
c13_stkok
                LDA     c13_sl_w
                RTL
c13_FRAMESIZE   EQU     0
c13_STKGUARD    EQU     0
                FGX2_EXPORT c14
c14            ENT
c14_stkok
                LDA     w
                RTL
c14_FRAMESIZE   EQU     0
c14_STKGUARD    EQU     0
                FGX2_EXPORT c15
c15            ENT
                PEI     _fcc_fb
                TSC
                SEC
                SBC     #c15_FRAMESIZE
c15_stkok        TCS
                STA     _fcc_fb
                INC     _fcc_fb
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
                LDA     #1
                TAY
                LDA     1,S
                STA     _fcc_ptr
                STZ     _fcc_ptr+2
                TYA
                SEP     #$20
                MX      %10
                STA     [_fcc_ptr]
                REP     #$20
                MX      %00
                PLA
                STZ     _fcc_ptr+2
                LDA     _fcc_fb
                CLC
                ADC     #0
                PHA
                LDA     #0
                CLC
                ADC     1,S
                STA     _fcc_ptr
                PLA
                LDA     [_fcc_ptr]
                AND     #$00FF
                CLC
                ADC     #3
                TAY
                TSC
                CLC
                ADC     #c15_FRAMESIZE
                TCS
                PLA
                STA     _fcc_fb
                TYA
                RTL
c15_FRAMESIZE   EQU     4
c15_STKGUARD    EQU     0
                FGX2_EXPORT main
main            ENT
main_stkok
                PEA     1
                FGX2_FARCALL c1
                PLY
                CMP     #10
                BNE     _block_statics_L9
                PEA     0
                FGX2_FARCALL c1
                PLY
                CMP     #20
                BNE     _block_statics_L9
                PEA     1
                FGX2_FARCALL c1
                PLY
                CMP     #11
                BNE     _block_statics_L9
                PEA     0
                FGX2_FARCALL c1
                PLY
                CMP     #21
                BEQ     _block_statics_L8
_block_statics_L9
                LDA     #1
                RTL
_block_statics_L8
                FGX2_FARCALL c2
                CMP     #121
                BEQ     _block_statics_L10
                LDA     #2
                RTL
_block_statics_L10
                FGX2_FARCALL c3
                CMP     #43
                BNE     _block_statics_L12
                FGX2_FARCALL c3
                CMP     #93
                BEQ     _block_statics_L11
_block_statics_L12
                LDA     #3
                RTL
_block_statics_L11
                FGX2_FARCALL c4
                CMP     #65
                BEQ     _block_statics_L13
                LDA     #4
                RTL
_block_statics_L13
                PEA     3
                FGX2_FARCALL c5
                PLY
                CMP     #73
                BEQ     _block_statics_L14
                LDA     #5
                RTL
_block_statics_L14
                FGX2_FARCALL c6
                CMP     #81
                BEQ     _block_statics_L15
                LDA     #6
                RTL
_block_statics_L15
                FGX2_FARCALL c7
                CMP     #135
                BEQ     _block_statics_L16
                LDA     #7
                RTL
_block_statics_L16
                FGX2_FARCALL c8
                CMP     #12
                BEQ     _block_statics_L17
                LDA     #8
                RTL
_block_statics_L17
                FGX2_FARCALL c9
                CMP     #12
                BEQ     _block_statics_L18
                LDA     #9
                RTL
_block_statics_L18
                FGX2_FARCALL c10
                CMP     #563
                BEQ     _block_statics_L19
                LDA     #10
                RTL
_block_statics_L19
                FGX2_FARCALL c11
                CMP     #321
                BEQ     _block_statics_L20
                LDA     #11
                RTL
_block_statics_L20
                FGX2_FARCALL c12
                CMP     #0
                BNE     _block_statics_L21
                LDA     #12
                RTL
_block_statics_L21
                FGX2_FARCALL c13
                CMP     #1
                BNE     _block_statics_L23
                FGX2_FARCALL c14
                CMP     #50
                BEQ     _block_statics_L22
_block_statics_L23
                LDA     #13
                RTL
_block_statics_L22
                FGX2_FARCALL c15
                CMP     #4
                BNE     _block_statics_L25
                LDA     nq
                CMP     #2
                BEQ     _block_statics_L24
_block_statics_L25
                LDA     #15
                RTL
_block_statics_L24
                LDA     #42
                RTL
main_FRAMESIZE   EQU     0
main_STKGUARD    EQU     0
                FGX2_RELOC_COUNT 36
