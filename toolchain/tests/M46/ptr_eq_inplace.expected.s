                FGX2_MODE 2
;---------------------------------------
; fcc 0.0 — generated from ptr_eq_inplace.c
;---------------------------------------

                MX      %00
                FGX2_EXPORT eq
eq            ENT
                PHA
eq_stkok
                STZ     _fcc_img0
                LDA     6+eq_FRAMESIZE,S   ; fccstk d=0 b=6 fs
                STA     _fcc_fpr0+2
                LDA     4+eq_FRAMESIZE,S   ; fccstk d=0 b=4 fs
                STA     _fcc_fpr0
                LDA     10+eq_FRAMESIZE,S   ; fccstk d=0 b=10 fs
                STA     _fcc_fpr1+2
                LDA     8+eq_FRAMESIZE,S   ; fccstk d=0 b=8 fs
                STA     _fcc_fpr1
                LDA     _fcc_fpr0
                CMP     _fcc_fpr1
                BNE     _ptr_eq_inplace_L0
                SEP     #$20
                MX      %10
                LDA     _fcc_fpr0+2
                CMP     _fcc_fpr1+2
                REP     #$20
                MX      %00
                BNE     _ptr_eq_inplace_L0
                LDA     _fcc_img0
                ORA     #1
                STA     _fcc_img0
_ptr_eq_inplace_L0
                LDA     _fcc_fpr0
                CMP     _fcc_fpr1
                BNE     _ptr_eq_inplace_L2
                SEP     #$20
                MX      %10
                LDA     _fcc_fpr0+2
                CMP     _fcc_fpr1+2
                REP     #$20
                MX      %00
                BEQ     _ptr_eq_inplace_L1
_ptr_eq_inplace_L2
                LDA     _fcc_img0
                ORA     #2
                STA     _fcc_img0
_ptr_eq_inplace_L1
                LDA     _fcc_fpr0
                CMP     gq
                BNE     _ptr_eq_inplace_L3
                SEP     #$20
                MX      %10
                LDA     _fcc_fpr0+2
                CMP     gq+2
                REP     #$20
                MX      %00
                BNE     _ptr_eq_inplace_L3
                LDA     _fcc_img0
                ORA     #4
                STA     _fcc_img0
_ptr_eq_inplace_L3
                LDA     gp
                CMP     gq
                BNE     _ptr_eq_inplace_L5
                SEP     #$20
                MX      %10
                LDA     gp+2
                CMP     gq+2
                REP     #$20
                MX      %00
                BEQ     _ptr_eq_inplace_L4
_ptr_eq_inplace_L5
                LDA     _fcc_img0
                ORA     #8
                STA     _fcc_img0
_ptr_eq_inplace_L4
                LDA     10+eq_FRAMESIZE,S   ; fccstk d=0 b=10 fs
                STA     _fcc_fpr1+2
                LDA     8+eq_FRAMESIZE,S   ; fccstk d=0 b=8 fs
                STA     _fcc_fpr1
                LDA     gp
                CMP     _fcc_fpr1
                BNE     _ptr_eq_inplace_L6
                SEP     #$20
                MX      %10
                LDA     gp+2
                CMP     _fcc_fpr1+2
                REP     #$20
                MX      %00
                BNE     _ptr_eq_inplace_L6
                LDA     _fcc_img0
                ORA     #16
                STA     _fcc_img0
_ptr_eq_inplace_L6
                LDA     _fcc_img0
                PLX
                RTL
eq_FRAMESIZE   EQU     2
eq_STKGUARD    EQU     0
                FGX2_EXPORT nul
nul            ENT
                PHA
nul_stkok
                STZ     _fcc_img0
                LDA     6+nul_FRAMESIZE,S   ; fccstk d=0 b=6 fs
                STA     _fcc_fpr0+2
                LDA     4+nul_FRAMESIZE,S   ; fccstk d=0 b=4 fs
                STA     _fcc_fpr0
                LDA     _fcc_fpr0+2
                AND     #$00FF
                ORA     _fcc_fpr0
                BNE     _ptr_eq_inplace_L7
                LDA     _fcc_img0
                TAX
                ORA     #1
                STA     _fcc_img0
_ptr_eq_inplace_L7
                LDA     _fcc_fpr0+2
                AND     #$00FF
                ORA     _fcc_fpr0
                BEQ     _ptr_eq_inplace_L8
                LDA     _fcc_img0
                TAX
                ORA     #2
                STA     _fcc_img0
_ptr_eq_inplace_L8
                LDA     _fcc_fpr0+2
                AND     #$00FF
                ORA     _fcc_fpr0
                BNE     _ptr_eq_inplace_L9
                LDA     _fcc_img0
                ORA     #4
                STA     _fcc_img0
_ptr_eq_inplace_L9
                LDA     _fcc_fpr0+2
                AND     #$00FF
                ORA     _fcc_fpr0
                BEQ     _ptr_eq_inplace_L10
                LDA     _fcc_img0
                ORA     #8
                STA     _fcc_img0
_ptr_eq_inplace_L10
                LDA     gp+2
                AND     #$00FF
                ORA     gp
                BNE     _ptr_eq_inplace_L11
                LDA     _fcc_img0
                ORA     #16
                STA     _fcc_img0
_ptr_eq_inplace_L11
                LDA     gp+2
                AND     #$00FF
                ORA     gp
                BEQ     _ptr_eq_inplace_L12
                LDA     _fcc_img0
                ORA     #32
                STA     _fcc_img0
_ptr_eq_inplace_L12
                LDA     6+nul_FRAMESIZE,S   ; fccstk d=0 b=6 fs
                STA     _fcc_fpr0+2
                LDA     4+nul_FRAMESIZE,S   ; fccstk d=0 b=4 fs
                STA     _fcc_fpr0
                LDA     _fcc_fpr0+2
                AND     #$00FF
                ORA     _fcc_fpr0
                BNE     _ptr_eq_inplace_L13
                LDA     _fcc_img0
                ORA     #64
                STA     _fcc_img0
_ptr_eq_inplace_L13
                LDA     _fcc_img0
                PLX
                RTL
nul_FRAMESIZE   EQU     2
nul_STKGUARD    EQU     0
                FGX2_EXPORT walk
walk            ENT
                PHA
walk_stkok
                LDA     4+walk_FRAMESIZE,S   ; fccstk d=0 b=4 fs
                STA     _fcc_img1
                LDA     6+walk_FRAMESIZE,S   ; fccstk d=0 b=6 fs
                STA     _fcc_img2
                LDA     #0
                STA     _fcc_img0
_ptr_eq_inplace_L14
                LDAL    KFGX_YIELD_MIRROR
                BEQ     *+5
                JSR     _fcc_safepoint
                LDA     10+walk_FRAMESIZE,S   ; fccstk d=0 b=10 fs
                STA     _fcc_fpr1+2
                LDA     8+walk_FRAMESIZE,S   ; fccstk d=0 b=8 fs
                STA     _fcc_fpr1
                LDA     _fcc_img1
                CMP     _fcc_fpr1
                BNE     _ptr_eq_inplace_L16
                SEP     #$20
                MX      %10
                LDA     _fcc_img2
                CMP     _fcc_fpr1+2
                REP     #$20
                MX      %00
                BEQ     _ptr_eq_inplace_L15
_ptr_eq_inplace_L16
                LDA     _fcc_img2
                STA     _fcc_ptr+2
                LDA     _fcc_img1
                CLC
                ADC     #1
                STA     _fcc_img1
                INC     _fcc_img0
                BRA     _ptr_eq_inplace_L14
_ptr_eq_inplace_L15
                LDA     _fcc_img0
                PLX
                RTL
walk_FRAMESIZE   EQU     2
walk_STKGUARD    EQU     0
                FGX2_EXPORT scan
scan            ENT
                PHA
scan_stkok
                LDA     #0
                STA     _fcc_img0
                PHA
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     #buf
                STA     _fcc_fpr0
                PLA
                LDA     _fcc_fpr0
                STA     gp
                LDA     _fcc_fpr0+2
                STA     gp+2
_ptr_eq_inplace_L17
                LDAL    KFGX_YIELD_MIRROR
                BEQ     *+5
                JSR     _fcc_safepoint
                LDA     gp
                CMP     gq
                BNE     _ptr_eq_inplace_L20
                SEP     #$20
                MX      %10
                LDA     gp+2
                CMP     gq+2
                REP     #$20
                MX      %00
                BEQ     _ptr_eq_inplace_L19
_ptr_eq_inplace_L20
                INC     _fcc_img0
_ptr_eq_inplace_L18
                LDA     gp+2
                STA     _fcc_ptr+2
                LDA     gp
                CLC
                ADC     #1
                STA     gp
                TAY
                LDA     _fcc_ptr+2
                STA     gp+2
                TYA
                BRA     _ptr_eq_inplace_L17
_ptr_eq_inplace_L19
                LDA     _fcc_img0
                PLX
                RTL
scan_FRAMESIZE   EQU     2
scan_STKGUARD    EQU     0
                FGX2_EXPORT held
held            ENT
                TSC
                SEC
                SBC     #held_FRAMESIZE
held_stkok        TCS
                LDA     4+held_FRAMESIZE,S   ; fccstk d=0 b=4 fs
                STA     _fcc_img14
                LDA     6+held_FRAMESIZE,S   ; fccstk d=0 b=6 fs
                STA     _fcc_img15
                STA     _fcc_fpr0+2
                LDA     _fcc_img14
                STA     _fcc_fpr0
                LDA     _fcc_fpr0+2
                STA     31,S   ; fccstk d=0 b=31
                LDA     _fcc_fpr0
                STA     29,S   ; fccstk d=0 b=29
                LDA     _fcc_fpr0+2
                STA     _fcc_img3
                LDA     _fcc_fpr0
                STA     _fcc_img2
                LDA     _fcc_fpr0+2
                STA     _fcc_img5
                LDA     _fcc_fpr0
                STA     _fcc_img4
                LDA     _fcc_fpr0+2
                STA     _fcc_img7
                LDA     _fcc_fpr0
                STA     _fcc_img6
                LDA     _fcc_fpr0+2
                STA     _fcc_img9
                LDA     _fcc_fpr0
                STA     _fcc_img8
                LDA     _fcc_fpr0+2
                STA     _fcc_img11
                LDA     _fcc_fpr0
                STA     _fcc_img10
                LDA     _fcc_fpr0+2
                STA     _fcc_img13
                LDA     _fcc_fpr0
                STA     _fcc_img12
                LDA     _fcc_fpr0+2
                STA     _fcc_img1
                LDA     _fcc_fpr0
                STA     _fcc_img0
_ptr_eq_inplace_L21
                LDAL    KFGX_YIELD_MIRROR
                BEQ     *+5
                JSR     _fcc_safepoint
                LDA     10+held_FRAMESIZE,S   ; fccstk d=0 b=10 fs
                STA     _fcc_fpr1+2
                LDA     8+held_FRAMESIZE,S   ; fccstk d=0 b=8 fs
                STA     _fcc_fpr1
                LDA     _fcc_img14
                CMP     _fcc_fpr1
                BNE     _ptr_eq_inplace_L23
                SEP     #$20
                MX      %10
                LDA     _fcc_img15
                CMP     _fcc_fpr1+2
                REP     #$20
                MX      %00
                BEQ     _ptr_eq_inplace_L22
_ptr_eq_inplace_L23
                INC     _fcc_img14
                INC     _fcc_img0
                INC     _fcc_img12
                INC     _fcc_img10
                INC     _fcc_img8
                INC     _fcc_img6
                INC     _fcc_img4
                INC     _fcc_img2
                LDA     31,S   ; fccstk d=0 b=31
                STA     _fcc_ptr+2
                LDA     29,S   ; fccstk d=0 b=29
                CLC
                ADC     #1
                STA     29,S   ; fccstk d=0 b=29
                BRA     _ptr_eq_inplace_L21
_ptr_eq_inplace_L22
_ptr_eq_inplace_L24
                LDAL    KFGX_YIELD_MIRROR
                BEQ     *+5
                JSR     _fcc_safepoint
                LDA     31,S   ; fccstk d=0 b=31
                STA     _fcc_fpr1+2
                LDA     29,S   ; fccstk d=0 b=29
                STA     _fcc_fpr1
                LDA     _fcc_img0
                CMP     _fcc_fpr1
                BNE     _ptr_eq_inplace_L26
                SEP     #$20
                MX      %10
                LDA     _fcc_img1
                CMP     _fcc_fpr1+2
                REP     #$20
                MX      %00
                BEQ     _ptr_eq_inplace_L25
_ptr_eq_inplace_L26
                INC     _fcc_img0
                INC     _fcc_img12
                INC     _fcc_img10
                INC     _fcc_img8
                INC     _fcc_img6
                INC     _fcc_img4
                LDA     _fcc_img3
                STA     _fcc_ptr+2
                LDA     _fcc_img2
                CLC
                ADC     #1
                STA     _fcc_img2
                BRA     _ptr_eq_inplace_L24
_ptr_eq_inplace_L25
                LDA     gp+2
                STA     _fcc_fpr0+2
                LDA     gp
                STA     _fcc_fpr0
                LDA     _fcc_fpr0+2
                STA     35,S   ; fccstk d=0 b=35
                LDA     _fcc_fpr0
                STA     33,S   ; fccstk d=0 b=33
                LDA     _fcc_fpr0+2
                AND     #$00FF
                ORA     _fcc_fpr0
                BNE     _ptr_eq_inplace_L27
                LDA     #$FFFF
                TAY
                TSC
                CLC
                ADC     #held_FRAMESIZE
                TCS
                TYA
                RTL
_ptr_eq_inplace_L27
                LDA     33,S   ; fccstk d=0 b=33
                STA     _fcc_ptr
                LDA     35,S   ; fccstk d=0 b=35
                STA     _fcc_ptr+2
                LDA     [_fcc_ptr]
                AND     #$00FF
                TAY
                TSC
                CLC
                ADC     #held_FRAMESIZE
                TCS
                TYA
                RTL
held_FRAMESIZE   EQU     36
held_STKGUARD    EQU     0
                FGX2_EXPORT held_rel
held_rel            ENT
                TSC
                SEC
                SBC     #held_rel_FRAMESIZE
held_rel_stkok        TCS
                LDA     4+held_rel_FRAMESIZE,S   ; fccstk d=0 b=4 fs
                STA     _fcc_img14
                LDA     6+held_rel_FRAMESIZE,S   ; fccstk d=0 b=6 fs
                STA     _fcc_img15
                STA     _fcc_fpr0+2
                LDA     _fcc_img14
                STA     _fcc_fpr0
                LDA     _fcc_fpr0+2
                STA     31,S   ; fccstk d=0 b=31
                LDA     _fcc_fpr0
                STA     29,S   ; fccstk d=0 b=29
                LDA     _fcc_fpr0+2
                STA     _fcc_img3
                LDA     _fcc_fpr0
                STA     _fcc_img2
                LDA     _fcc_fpr0+2
                STA     _fcc_img5
                LDA     _fcc_fpr0
                STA     _fcc_img4
                LDA     _fcc_fpr0+2
                STA     _fcc_img7
                LDA     _fcc_fpr0
                STA     _fcc_img6
                LDA     _fcc_fpr0+2
                STA     _fcc_img9
                LDA     _fcc_fpr0
                STA     _fcc_img8
                LDA     _fcc_fpr0+2
                STA     _fcc_img11
                LDA     _fcc_fpr0
                STA     _fcc_img10
                LDA     _fcc_fpr0+2
                STA     _fcc_img13
                LDA     _fcc_fpr0
                STA     _fcc_img12
                LDA     _fcc_fpr0+2
                STA     _fcc_img1
                LDA     _fcc_fpr0
                STA     _fcc_img0
_ptr_eq_inplace_L28
                LDAL    KFGX_YIELD_MIRROR
                BEQ     *+5
                JSR     _fcc_safepoint
                LDA     10+held_rel_FRAMESIZE,S   ; fccstk d=0 b=10 fs
                STA     _fcc_fpr1+2
                LDA     8+held_rel_FRAMESIZE,S   ; fccstk d=0 b=8 fs
                STA     _fcc_fpr1
                LDA     _fcc_img14
                CMP     _fcc_fpr1
                BNE     _ptr_eq_inplace_L30
                SEP     #$20
                MX      %10
                LDA     _fcc_img15
                CMP     _fcc_fpr1+2
                REP     #$20
                MX      %00
                BEQ     _ptr_eq_inplace_L29
_ptr_eq_inplace_L30
                INC     _fcc_img14
                INC     _fcc_img0
                INC     _fcc_img12
                INC     _fcc_img10
                INC     _fcc_img8
                INC     _fcc_img6
                INC     _fcc_img4
                INC     _fcc_img2
                LDA     31,S   ; fccstk d=0 b=31
                STA     _fcc_ptr+2
                LDA     29,S   ; fccstk d=0 b=29
                CLC
                ADC     #1
                STA     29,S   ; fccstk d=0 b=29
                BRA     _ptr_eq_inplace_L28
_ptr_eq_inplace_L29
_ptr_eq_inplace_L31
                LDAL    KFGX_YIELD_MIRROR
                BEQ     *+5
                JSR     _fcc_safepoint
                LDA     31,S   ; fccstk d=0 b=31
                STA     _fcc_fpr1+2
                LDA     29,S   ; fccstk d=0 b=29
                STA     _fcc_fpr1
                LDA     _fcc_img0
                CMP     _fcc_fpr1
                BNE     _ptr_eq_inplace_L33
                SEP     #$20
                MX      %10
                LDA     _fcc_img1
                CMP     _fcc_fpr1+2
                REP     #$20
                MX      %00
                BEQ     _ptr_eq_inplace_L32
_ptr_eq_inplace_L33
                INC     _fcc_img0
                INC     _fcc_img12
                INC     _fcc_img10
                INC     _fcc_img8
                INC     _fcc_img6
                INC     _fcc_img4
                LDA     _fcc_img3
                STA     _fcc_ptr+2
                LDA     _fcc_img2
                CLC
                ADC     #1
                STA     _fcc_img2
                BRA     _ptr_eq_inplace_L31
_ptr_eq_inplace_L32
                LDA     gp+2
                STA     _fcc_fpr0+2
                LDA     gp
                STA     _fcc_fpr0
                LDA     _fcc_fpr0+2
                STA     35,S   ; fccstk d=0 b=35
                LDA     _fcc_fpr0
                STA     33,S   ; fccstk d=0 b=33
                LDA     _fcc_fpr0
                CMP     gq
                SEP     #$20
                MX      %10
                LDA     _fcc_fpr0+2
                SBC     gq+2
                REP     #$20
                MX      %00
                BCC     _ptr_eq_inplace_L34
                LDA     #$FFFF
                TAY
                TSC
                CLC
                ADC     #held_rel_FRAMESIZE
                TCS
                TYA
                RTL
_ptr_eq_inplace_L34
                LDA     33,S   ; fccstk d=0 b=33
                STA     _fcc_ptr
                LDA     35,S   ; fccstk d=0 b=35
                STA     _fcc_ptr+2
                LDA     [_fcc_ptr]
                AND     #$00FF
                TAY
                TSC
                CLC
                ADC     #held_rel_FRAMESIZE
                TCS
                TYA
                RTL
held_rel_FRAMESIZE   EQU     36
held_rel_STKGUARD    EQU     0
                FGX2_EXPORT main
main            ENT
                PEI     _fcc_fb
                TSC
main_stkok
                STA     _fcc_fb
                INC     _fcc_fb
                PHA
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     #buf+1
                STA     _fcc_fpr0
                PLA
                LDA     _fcc_fpr0
                STA     gp
                LDA     _fcc_fpr0+2
                STA     gp+2
                PHA
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     #buf+1
                STA     _fcc_fpr0
                PLA
                LDA     _fcc_fpr0
                STA     gq
                LDA     _fcc_fpr0+2
                STA     gq+2
                PHA
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     #buf+1
                STA     _fcc_fpr0
                PLA
                PEI     _fcc_fpr0+2
                PEI     _fcc_fpr0
                PHA
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     #buf+1
                STA     _fcc_fpr0
                PLA
                PEI     _fcc_fpr0+2
                PEI     _fcc_fpr0
                FGX2_FARCALL eq
                PLY
                PLY
                PLY
                PLY
                PHA
                LDA     #1
                CLC
                ADC     #4
                CLC
                ADC     #16
                STA     _fcc_tmp_b
                PLA
                CMP     _fcc_tmp_b
                BEQ     _ptr_eq_inplace_L35
                LDA     #1
                TAY
                PLA
                STA     _fcc_fb
                TYA
                RTL
_ptr_eq_inplace_L35
                PHA
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     #buf+2
                STA     _fcc_fpr0
                PLA
                PEI     _fcc_fpr0+2
                PEI     _fcc_fpr0
                PHA
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     #buf+1
                STA     _fcc_fpr0
                PLA
                PEI     _fcc_fpr0+2
                PEI     _fcc_fpr0
                FGX2_FARCALL eq
                PLY
                PLY
                PLY
                PLY
                PHA
                LDA     #2
                CLC
                ADC     #4
                STA     _fcc_tmp_b
                PLA
                CMP     _fcc_tmp_b
                BEQ     _ptr_eq_inplace_L36
                LDA     #2
                TAY
                PLA
                STA     _fcc_fb
                TYA
                RTL
_ptr_eq_inplace_L36
                PHA
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     #buf+3
                STA     _fcc_fpr0
                PLA
                LDA     _fcc_fpr0
                STA     gq
                LDA     _fcc_fpr0+2
                STA     gq+2
                PHA
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     #buf+3
                STA     _fcc_fpr0
                PLA
                PEI     _fcc_fpr0+2
                PEI     _fcc_fpr0
                PHA
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     #buf+3
                STA     _fcc_fpr0
                PLA
                PEI     _fcc_fpr0+2
                PEI     _fcc_fpr0
                FGX2_FARCALL eq
                PLY
                PLY
                PLY
                PLY
                PHA
                LDA     #1
                CLC
                ADC     #4
                CLC
                ADC     #8
                STA     _fcc_tmp_b
                PLA
                CMP     _fcc_tmp_b
                BEQ     _ptr_eq_inplace_L37
                LDA     #3
                TAY
                PLA
                STA     _fcc_fb
                TYA
                RTL
_ptr_eq_inplace_L37
                LDA     #$0009
                STA     _fcc_long_hi
                LDA     #$0010
                STA     _fcc_fpr0
                STZ     _fcc_fpr0+2
                LDA     _fcc_long_hi
                SEP     #$20
                MX      %10
                STA     _fcc_fpr0+2
                REP     #$20
                MX      %00
                LDA     _fcc_fpr0
                STA     gp
                LDA     _fcc_fpr0+2
                STA     gp+2
                LDA     #$0008
                STA     _fcc_long_hi
                LDA     #$0010
                STA     _fcc_fpr0
                STZ     _fcc_fpr0+2
                LDA     _fcc_long_hi
                SEP     #$20
                MX      %10
                STA     _fcc_fpr0+2
                REP     #$20
                MX      %00
                LDA     _fcc_fpr0
                STA     gq
                LDA     _fcc_fpr0+2
                STA     gq+2
                LDA     #$0008
                STA     _fcc_long_hi
                LDA     #$0010
                STA     _fcc_fpr0
                STZ     _fcc_fpr0+2
                LDA     _fcc_long_hi
                SEP     #$20
                MX      %10
                STA     _fcc_fpr0+2
                REP     #$20
                MX      %00
                PEI     _fcc_fpr0+2
                PEI     _fcc_fpr0
                LDA     #$0009
                STA     _fcc_long_hi
                LDA     #$0010
                STA     _fcc_fpr0
                STZ     _fcc_fpr0+2
                LDA     _fcc_long_hi
                SEP     #$20
                MX      %10
                STA     _fcc_fpr0+2
                REP     #$20
                MX      %00
                PEI     _fcc_fpr0+2
                PEI     _fcc_fpr0
                FGX2_FARCALL eq
                PLY
                PLY
                PLY
                PLY
                PHA
                LDA     #2
                CLC
                ADC     #8
                STA     _fcc_tmp_b
                PLA
                CMP     _fcc_tmp_b
                BEQ     _ptr_eq_inplace_L38
                LDA     #4
                TAY
                PLA
                STA     _fcc_fb
                TYA
                RTL
_ptr_eq_inplace_L38
                LDA     #$0009
                STA     _fcc_long_hi
                LDA     #$0010
                STA     _fcc_fpr0
                STZ     _fcc_fpr0+2
                LDA     _fcc_long_hi
                SEP     #$20
                MX      %10
                STA     _fcc_fpr0+2
                REP     #$20
                MX      %00
                PEI     _fcc_fpr0+2
                PEI     _fcc_fpr0
                LDA     #$0008
                STA     _fcc_long_hi
                LDA     #$0010
                STA     _fcc_fpr0
                STZ     _fcc_fpr0+2
                LDA     _fcc_long_hi
                SEP     #$20
                MX      %10
                STA     _fcc_fpr0+2
                REP     #$20
                MX      %00
                PEI     _fcc_fpr0+2
                PEI     _fcc_fpr0
                FGX2_FARCALL eq
                PLY
                PLY
                PLY
                PLY
                PHA
                LDA     #2
                CLC
                ADC     #4
                CLC
                ADC     #8
                CLC
                ADC     #16
                STA     _fcc_tmp_b
                PLA
                CMP     _fcc_tmp_b
                BEQ     _ptr_eq_inplace_L39
                LDA     #5
                TAY
                PLA
                STA     _fcc_fb
                TYA
                RTL
_ptr_eq_inplace_L39
                LDA     gp+2
                STA     _fcc_fpr0+2
                LDA     gp
                PEI     _fcc_fpr0+2
                PHA
                LDA     gp+2
                STA     _fcc_fpr0+2
                LDA     gp
                PEI     _fcc_fpr0+2
                PHA
                FGX2_FARCALL eq
                PLY
                PLY
                PLY
                PLY
                PHA
                LDA     #1
                CLC
                ADC     #8
                CLC
                ADC     #16
                STA     _fcc_tmp_b
                PLA
                CMP     _fcc_tmp_b
                BEQ     _ptr_eq_inplace_L40
                LDA     #6
                TAY
                PLA
                STA     _fcc_fb
                TYA
                RTL
_ptr_eq_inplace_L40
                STZ     _fcc_fpr0
                STZ     _fcc_fpr0+2
                LDA     _fcc_fpr0
                STA     gp
                LDA     _fcc_fpr0+2
                STA     gp+2
                LDA     #0
                STA     _fcc_fpr0
                STZ     _fcc_fpr0+2
                PEI     _fcc_fpr0+2
                PEI     _fcc_fpr0
                FGX2_FARCALL nul
                PLY
                PLY
                PHA
                LDA     #1
                CLC
                ADC     #4
                CLC
                ADC     #16
                CLC
                ADC     #64
                STA     _fcc_tmp_b
                PLA
                CMP     _fcc_tmp_b
                BEQ     _ptr_eq_inplace_L41
                LDA     #7
                TAY
                PLA
                STA     _fcc_fb
                TYA
                RTL
_ptr_eq_inplace_L41
                PHA
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     #buf
                STA     _fcc_fpr0
                PLA
                PEI     _fcc_fpr0+2
                PEI     _fcc_fpr0
                FGX2_FARCALL nul
                PLY
                PLY
                PHA
                LDA     #2
                CLC
                ADC     #8
                CLC
                ADC     #16
                STA     _fcc_tmp_b
                PLA
                CMP     _fcc_tmp_b
                BEQ     _ptr_eq_inplace_L42
                LDA     #8
                TAY
                PLA
                STA     _fcc_fb
                TYA
                RTL
_ptr_eq_inplace_L42
                LDA     #$0009
                STA     _fcc_long_hi
                STZ     _fcc_fpr0
                STZ     _fcc_fpr0+2
                LDA     _fcc_long_hi
                SEP     #$20
                MX      %10
                STA     _fcc_fpr0+2
                REP     #$20
                MX      %00
                LDA     _fcc_fpr0
                STA     gp
                LDA     _fcc_fpr0+2
                STA     gp+2
                LDA     #$0009
                STA     _fcc_long_hi
                STZ     _fcc_fpr0
                STZ     _fcc_fpr0+2
                LDA     _fcc_long_hi
                SEP     #$20
                MX      %10
                STA     _fcc_fpr0+2
                REP     #$20
                MX      %00
                PEI     _fcc_fpr0+2
                PEI     _fcc_fpr0
                FGX2_FARCALL nul
                PLY
                PLY
                PHA
                LDA     #2
                CLC
                ADC     #8
                CLC
                ADC     #32
                STA     _fcc_tmp_b
                PLA
                CMP     _fcc_tmp_b
                BEQ     _ptr_eq_inplace_L43
                LDA     #9
                TAY
                PLA
                STA     _fcc_fb
                TYA
                RTL
_ptr_eq_inplace_L43
                STZ     _fcc_long_hi
                LDA     #$0001
                STA     _fcc_fpr0
                STZ     _fcc_fpr0+2
                LDA     _fcc_long_hi
                SEP     #$20
                MX      %10
                STA     _fcc_fpr0+2
                REP     #$20
                MX      %00
                PEI     _fcc_fpr0+2
                PEI     _fcc_fpr0
                FGX2_FARCALL nul
                PLY
                PLY
                PHA
                LDA     #2
                CLC
                ADC     #8
                CLC
                ADC     #32
                STA     _fcc_tmp_b
                PLA
                CMP     _fcc_tmp_b
                BEQ     _ptr_eq_inplace_L44
                LDA     #10
                TAY
                PLA
                STA     _fcc_fb
                TYA
                RTL
_ptr_eq_inplace_L44
                PHA
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     #buf+5
                STA     _fcc_fpr0
                PLA
                PEI     _fcc_fpr0+2
                PEI     _fcc_fpr0
                PHA
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     #buf
                STA     _fcc_fpr0
                PLA
                PEI     _fcc_fpr0+2
                PEI     _fcc_fpr0
                FGX2_FARCALL walk
                PLY
                PLY
                PLY
                PLY
                CMP     #5
                BEQ     _ptr_eq_inplace_L45
                LDA     #11
                TAY
                PLA
                STA     _fcc_fb
                TYA
                RTL
_ptr_eq_inplace_L45
                PHA
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     #buf+5
                STA     _fcc_fpr0
                PLA
                PEI     _fcc_fpr0+2
                PEI     _fcc_fpr0
                PHA
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     #buf+5
                STA     _fcc_fpr0
                PLA
                PEI     _fcc_fpr0+2
                PEI     _fcc_fpr0
                FGX2_FARCALL walk
                PLY
                PLY
                PLY
                PLY
                CMP     #0
                BEQ     _ptr_eq_inplace_L46
                LDA     #12
                TAY
                PLA
                STA     _fcc_fb
                TYA
                RTL
_ptr_eq_inplace_L46
                PHA
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     #buf+6
                STA     _fcc_fpr0
                PLA
                LDA     _fcc_fpr0
                STA     gq
                LDA     _fcc_fpr0+2
                STA     gq+2
                FGX2_FARCALL scan
                CMP     #6
                BEQ     _ptr_eq_inplace_L47
                LDA     #13
                TAY
                PLA
                STA     _fcc_fb
                TYA
                RTL
_ptr_eq_inplace_L47
                LDA     #7
                SEP     #$20
                MX      %10
                STA     buf+2
                REP     #$20
                MX      %00
                PHA
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     #buf+2
                STA     _fcc_fpr0
                PLA
                LDA     _fcc_fpr0
                STA     gp
                LDA     _fcc_fpr0+2
                STA     gp+2
                PHA
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     #buf+6
                STA     _fcc_fpr0
                PLA
                LDA     _fcc_fpr0
                STA     gq
                LDA     _fcc_fpr0+2
                STA     gq+2
                PHA
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     #buf+1
                STA     _fcc_fpr0
                PLA
                PEI     _fcc_fpr0+2
                PEI     _fcc_fpr0
                PHA
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     #buf
                STA     _fcc_fpr0
                PLA
                PEI     _fcc_fpr0+2
                PEI     _fcc_fpr0
                FGX2_FARCALL held
                PLY
                PLY
                PLY
                PLY
                CMP     #7
                BEQ     _ptr_eq_inplace_L48
                LDA     #14
                TAY
                PLA
                STA     _fcc_fb
                TYA
                RTL
_ptr_eq_inplace_L48
                PHA
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     #buf+1
                STA     _fcc_fpr0
                PLA
                PEI     _fcc_fpr0+2
                PEI     _fcc_fpr0
                PHA
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     #buf
                STA     _fcc_fpr0
                PLA
                PEI     _fcc_fpr0+2
                PEI     _fcc_fpr0
                FGX2_FARCALL held_rel
                PLY
                PLY
                PLY
                PLY
                CMP     #7
                BEQ     _ptr_eq_inplace_L49
                LDA     #15
                TAY
                PLA
                STA     _fcc_fb
                TYA
                RTL
_ptr_eq_inplace_L49
                STZ     _fcc_fpr0
                STZ     _fcc_fpr0+2
                LDA     _fcc_fpr0
                STA     gp
                LDA     _fcc_fpr0+2
                STA     gp+2
                PHA
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     #buf+1
                STA     _fcc_fpr0
                PLA
                PEI     _fcc_fpr0+2
                PEI     _fcc_fpr0
                PHA
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     #buf
                STA     _fcc_fpr0
                PLA
                PEI     _fcc_fpr0+2
                PEI     _fcc_fpr0
                FGX2_FARCALL held
                PLY
                PLY
                PLY
                PLY
                CMP     #$FFFF
                BEQ     _ptr_eq_inplace_L50
                LDA     #16
                TAY
                PLA
                STA     _fcc_fb
                TYA
                RTL
_ptr_eq_inplace_L50
                PHA
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     #buf+6
                STA     _fcc_fpr0
                PLA
                LDA     _fcc_fpr0
                STA     gp
                LDA     _fcc_fpr0+2
                STA     gp+2
                PHA
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     #buf+1
                STA     _fcc_fpr0
                PLA
                PEI     _fcc_fpr0+2
                PEI     _fcc_fpr0
                PHA
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     #buf
                STA     _fcc_fpr0
                PLA
                PEI     _fcc_fpr0+2
                PEI     _fcc_fpr0
                FGX2_FARCALL held_rel
                PLY
                PLY
                PLY
                PLY
                CMP     #$FFFF
                BEQ     _ptr_eq_inplace_L51
                LDA     #17
                TAY
                PLA
                STA     _fcc_fb
                TYA
                RTL
_ptr_eq_inplace_L51
                LDA     #42
                TAY
                PLA
                STA     _fcc_fb
                TYA
                RTL
main_FRAMESIZE   EQU     0
main_STKGUARD    EQU     0
                FGX2_RELOC_COUNT 25
