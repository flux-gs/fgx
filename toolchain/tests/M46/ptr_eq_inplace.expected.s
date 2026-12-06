                FGX2_MODE 2
;---------------------------------------
; fcc 0.0 — generated from ptr_eq_inplace.c
;---------------------------------------

                MX      %00
                FGX2_EXPORT eq
eq            ENT
                PEI     _fcc_fb
                TSC
                SEC
                SBC     #eq_FRAMESIZE
                DO      eq_STKGUARD
                BCC     eq_stkovf
                CMP     _fcc_stkfloor
                BCS     eq_stkok
eq_stkovf       JMP     _fcc_stkoflow
                FIN
eq_stkok        TCS
                STA     _fcc_fb
                INC     _fcc_fb
                LDA     #0
                STA     _fcc_img0
                DO      8+eq_FRAMESIZE/256
                TSC
                CLC
                ADC     #8+eq_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     8+eq_FRAMESIZE,S   ; fccstk d=0 b=8 fs
                FIN
                STA     _fcc_fpr0+2
                DO      6+eq_FRAMESIZE/256
                TSC
                CLC
                ADC     #6+eq_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     6+eq_FRAMESIZE,S   ; fccstk d=0 b=6 fs
                FIN
                STA     _fcc_fpr0
                DO      12+eq_FRAMESIZE/256
                TSC
                CLC
                ADC     #12+eq_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     12+eq_FRAMESIZE,S   ; fccstk d=0 b=12 fs
                FIN
                STA     _fcc_fpr1+2
                DO      10+eq_FRAMESIZE/256
                TSC
                CLC
                ADC     #10+eq_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     10+eq_FRAMESIZE,S   ; fccstk d=0 b=10 fs
                FIN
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
                TAX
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
                TAX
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
                TAX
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
                TAX
                ORA     #8
                STA     _fcc_img0
_ptr_eq_inplace_L4
                SEP     #$20
                MX      %10
                LDA     gp+2
                STA     _fcc_fpr0+2
                REP     #$20
                MX      %00
                LDA     gp
                STA     _fcc_fpr0
                DO      12+eq_FRAMESIZE/256
                TSC
                CLC
                ADC     #12+eq_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     12+eq_FRAMESIZE,S   ; fccstk d=0 b=12 fs
                FIN
                STA     _fcc_fpr1+2
                DO      10+eq_FRAMESIZE/256
                TSC
                CLC
                ADC     #10+eq_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     10+eq_FRAMESIZE,S   ; fccstk d=0 b=10 fs
                FIN
                STA     _fcc_fpr1
                LDA     _fcc_fpr0
                CMP     _fcc_fpr1
                BNE     _ptr_eq_inplace_L6
                SEP     #$20
                MX      %10
                LDA     _fcc_fpr0+2
                CMP     _fcc_fpr1+2
                REP     #$20
                MX      %00
                BNE     _ptr_eq_inplace_L6
                LDA     _fcc_img0
                TAX
                ORA     #16
                STA     _fcc_img0
_ptr_eq_inplace_L6
                LDA     _fcc_img0
                TAY
                TSC
                CLC
                ADC     #eq_FRAMESIZE
                TCS
                PLA
                STA     _fcc_fb
                TYA
                RTL
eq_FRAMESIZE   EQU     2
eq_STKGUARD    EQU     0
                FGX2_EXPORT nul
nul            ENT
                PEI     _fcc_fb
                TSC
                SEC
                SBC     #nul_FRAMESIZE
                DO      nul_STKGUARD
                BCC     nul_stkovf
                CMP     _fcc_stkfloor
                BCS     nul_stkok
nul_stkovf       JMP     _fcc_stkoflow
                FIN
nul_stkok        TCS
                STA     _fcc_fb
                INC     _fcc_fb
                LDA     #0
                STA     _fcc_img0
                DO      8+nul_FRAMESIZE/256
                TSC
                CLC
                ADC     #8+nul_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     8+nul_FRAMESIZE,S   ; fccstk d=0 b=8 fs
                FIN
                STA     _fcc_fpr0+2
                DO      6+nul_FRAMESIZE/256
                TSC
                CLC
                ADC     #6+nul_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     6+nul_FRAMESIZE,S   ; fccstk d=0 b=6 fs
                FIN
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
                TAX
                ORA     #4
                STA     _fcc_img0
_ptr_eq_inplace_L9
                LDA     _fcc_fpr0+2
                AND     #$00FF
                ORA     _fcc_fpr0
                BEQ     _ptr_eq_inplace_L10
                LDA     _fcc_img0
                TAX
                ORA     #8
                STA     _fcc_img0
_ptr_eq_inplace_L10
                LDA     gp+2
                AND     #$00FF
                ORA     gp
                BNE     _ptr_eq_inplace_L11
                LDA     _fcc_img0
                TAX
                ORA     #16
                STA     _fcc_img0
_ptr_eq_inplace_L11
                LDA     gp+2
                AND     #$00FF
                ORA     gp
                BEQ     _ptr_eq_inplace_L12
                LDA     _fcc_img0
                TAX
                ORA     #32
                STA     _fcc_img0
_ptr_eq_inplace_L12
                DO      8+nul_FRAMESIZE/256
                TSC
                CLC
                ADC     #8+nul_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     8+nul_FRAMESIZE,S   ; fccstk d=0 b=8 fs
                FIN
                STA     _fcc_fpr0+2
                DO      6+nul_FRAMESIZE/256
                TSC
                CLC
                ADC     #6+nul_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     6+nul_FRAMESIZE,S   ; fccstk d=0 b=6 fs
                FIN
                STA     _fcc_fpr0
                LDA     _fcc_fpr0+2
                AND     #$00FF
                ORA     _fcc_fpr0
                BNE     _ptr_eq_inplace_L13
                LDA     _fcc_img0
                TAX
                ORA     #64
                STA     _fcc_img0
_ptr_eq_inplace_L13
                LDA     _fcc_img0
                TAY
                TSC
                CLC
                ADC     #nul_FRAMESIZE
                TCS
                PLA
                STA     _fcc_fb
                TYA
                RTL
nul_FRAMESIZE   EQU     2
nul_STKGUARD    EQU     0
                FGX2_EXPORT walk
walk            ENT
                PEI     _fcc_fb
                TSC
                SEC
                SBC     #walk_FRAMESIZE
                DO      walk_STKGUARD
                BCC     walk_stkovf
                CMP     _fcc_stkfloor
                BCS     walk_stkok
walk_stkovf       JMP     _fcc_stkoflow
                FIN
walk_stkok        TCS
                STA     _fcc_fb
                INC     _fcc_fb
                DO      6+walk_FRAMESIZE/256
                TSC
                CLC
                ADC     #6+walk_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     6+walk_FRAMESIZE,S   ; fccstk d=0 b=6 fs
                FIN
                STA     _fcc_img1
                DO      8+walk_FRAMESIZE/256
                TSC
                CLC
                ADC     #8+walk_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     8+walk_FRAMESIZE,S   ; fccstk d=0 b=8 fs
                FIN
                STA     _fcc_img2
                LDA     #0
                STA     _fcc_img0
_ptr_eq_inplace_L14
                LDAL    KFGX_YIELD_MIRROR
                BEQ     *+5
                JSR     _fcc_safepoint
                LDA     _fcc_img1
                DO      12+walk_FRAMESIZE/256
                TSC
                CLC
                ADC     #12+walk_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     12+walk_FRAMESIZE,S   ; fccstk d=0 b=12 fs
                FIN
                STA     _fcc_fpr1+2
                DO      10+walk_FRAMESIZE/256
                TSC
                CLC
                ADC     #10+walk_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     10+walk_FRAMESIZE,S   ; fccstk d=0 b=10 fs
                FIN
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
                TAY
                TSC
                CLC
                ADC     #walk_FRAMESIZE
                TCS
                PLA
                STA     _fcc_fb
                TYA
                RTL
walk_FRAMESIZE   EQU     2
walk_STKGUARD    EQU     0
                FGX2_EXPORT scan
scan            ENT
                PEI     _fcc_fb
                TSC
                SEC
                SBC     #scan_FRAMESIZE
                DO      scan_STKGUARD
                BCC     scan_stkovf
                CMP     _fcc_stkfloor
                BCS     scan_stkok
scan_stkovf       JMP     _fcc_stkoflow
                FIN
scan_stkok        TCS
                STA     _fcc_fb
                INC     _fcc_fb
                LDA     #0
                STA     _fcc_img0
                PHA
                SEP     #$20
                MX      %10
                PHB
                PLA
                STA     _fcc_fpr0+2
                REP     #$20
                MX      %00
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
                SEP     #$20
                MX      %10
                LDA     gp+2
                STA     _fcc_ptr+2
                REP     #$20
                MX      %00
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
                TAY
                TSC
                CLC
                ADC     #scan_FRAMESIZE
                TCS
                PLA
                STA     _fcc_fb
                TYA
                RTL
scan_FRAMESIZE   EQU     2
scan_STKGUARD    EQU     0
                FGX2_EXPORT held
held            ENT
                PEI     _fcc_fb
                TSC
                SEC
                SBC     #held_FRAMESIZE
                DO      held_STKGUARD
                BCC     held_stkovf
                CMP     _fcc_stkfloor
                BCS     held_stkok
held_stkovf       JMP     _fcc_stkoflow
                FIN
held_stkok        TCS
                STA     _fcc_fb
                INC     _fcc_fb
                DO      6+held_FRAMESIZE/256
                TSC
                CLC
                ADC     #6+held_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     6+held_FRAMESIZE,S   ; fccstk d=0 b=6 fs
                FIN
                STA     _fcc_img14
                DO      8+held_FRAMESIZE/256
                TSC
                CLC
                ADC     #8+held_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     8+held_FRAMESIZE,S   ; fccstk d=0 b=8 fs
                FIN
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
                LDA     _fcc_img14
                DO      12+held_FRAMESIZE/256
                TSC
                CLC
                ADC     #12+held_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     12+held_FRAMESIZE,S   ; fccstk d=0 b=12 fs
                FIN
                STA     _fcc_fpr1+2
                DO      10+held_FRAMESIZE/256
                TSC
                CLC
                ADC     #10+held_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     10+held_FRAMESIZE,S   ; fccstk d=0 b=10 fs
                FIN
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
                LDA     _fcc_img14
                INC
                STA     _fcc_img14
                LDA     _fcc_img0
                INC
                STA     _fcc_img0
                LDA     _fcc_img12
                INC
                STA     _fcc_img12
                LDA     _fcc_img10
                INC
                STA     _fcc_img10
                LDA     _fcc_img8
                INC
                STA     _fcc_img8
                LDA     _fcc_img6
                INC
                STA     _fcc_img6
                LDA     _fcc_img4
                INC
                STA     _fcc_img4
                LDA     _fcc_img2
                INC
                STA     _fcc_img2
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
                LDA     _fcc_img0
                INC
                STA     _fcc_img0
                LDA     _fcc_img12
                INC
                STA     _fcc_img12
                LDA     _fcc_img10
                INC
                STA     _fcc_img10
                LDA     _fcc_img8
                INC
                STA     _fcc_img8
                LDA     _fcc_img6
                INC
                STA     _fcc_img6
                LDA     _fcc_img4
                INC
                STA     _fcc_img4
                LDA     _fcc_img3
                STA     _fcc_ptr+2
                LDA     _fcc_img2
                CLC
                ADC     #1
                STA     _fcc_img2
                BRA     _ptr_eq_inplace_L24
_ptr_eq_inplace_L25
                SEP     #$20
                MX      %10
                LDA     gp+2
                STA     _fcc_fpr0+2
                REP     #$20
                MX      %00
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
                PLA
                STA     _fcc_fb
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
                PLA
                STA     _fcc_fb
                TYA
                RTL
held_FRAMESIZE   EQU     36
held_STKGUARD    EQU     0
                FGX2_EXPORT held_rel
held_rel            ENT
                PEI     _fcc_fb
                TSC
                SEC
                SBC     #held_rel_FRAMESIZE
                DO      held_rel_STKGUARD
                BCC     held_rel_stkovf
                CMP     _fcc_stkfloor
                BCS     held_rel_stkok
held_rel_stkovf       JMP     _fcc_stkoflow
                FIN
held_rel_stkok        TCS
                STA     _fcc_fb
                INC     _fcc_fb
                DO      6+held_rel_FRAMESIZE/256
                TSC
                CLC
                ADC     #6+held_rel_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     6+held_rel_FRAMESIZE,S   ; fccstk d=0 b=6 fs
                FIN
                STA     _fcc_img14
                DO      8+held_rel_FRAMESIZE/256
                TSC
                CLC
                ADC     #8+held_rel_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     8+held_rel_FRAMESIZE,S   ; fccstk d=0 b=8 fs
                FIN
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
                LDA     _fcc_img14
                DO      12+held_rel_FRAMESIZE/256
                TSC
                CLC
                ADC     #12+held_rel_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     12+held_rel_FRAMESIZE,S   ; fccstk d=0 b=12 fs
                FIN
                STA     _fcc_fpr1+2
                DO      10+held_rel_FRAMESIZE/256
                TSC
                CLC
                ADC     #10+held_rel_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     10+held_rel_FRAMESIZE,S   ; fccstk d=0 b=10 fs
                FIN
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
                LDA     _fcc_img14
                INC
                STA     _fcc_img14
                LDA     _fcc_img0
                INC
                STA     _fcc_img0
                LDA     _fcc_img12
                INC
                STA     _fcc_img12
                LDA     _fcc_img10
                INC
                STA     _fcc_img10
                LDA     _fcc_img8
                INC
                STA     _fcc_img8
                LDA     _fcc_img6
                INC
                STA     _fcc_img6
                LDA     _fcc_img4
                INC
                STA     _fcc_img4
                LDA     _fcc_img2
                INC
                STA     _fcc_img2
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
                LDA     _fcc_img0
                INC
                STA     _fcc_img0
                LDA     _fcc_img12
                INC
                STA     _fcc_img12
                LDA     _fcc_img10
                INC
                STA     _fcc_img10
                LDA     _fcc_img8
                INC
                STA     _fcc_img8
                LDA     _fcc_img6
                INC
                STA     _fcc_img6
                LDA     _fcc_img4
                INC
                STA     _fcc_img4
                LDA     _fcc_img3
                STA     _fcc_ptr+2
                LDA     _fcc_img2
                CLC
                ADC     #1
                STA     _fcc_img2
                BRA     _ptr_eq_inplace_L31
_ptr_eq_inplace_L32
                SEP     #$20
                MX      %10
                LDA     gp+2
                STA     _fcc_fpr0+2
                REP     #$20
                MX      %00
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
                PLA
                STA     _fcc_fb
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
                PLA
                STA     _fcc_fb
                TYA
                RTL
held_rel_FRAMESIZE   EQU     36
held_rel_STKGUARD    EQU     0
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
                PHA
                SEP     #$20
                MX      %10
                PHB
                PLA
                STA     _fcc_fpr0+2
                REP     #$20
                MX      %00
                LDA     #buf+1
                STA     _fcc_fpr0
                PLA
                LDA     _fcc_fpr0
                STA     gp
                LDA     _fcc_fpr0+2
                STA     gp+2
                PHA
                SEP     #$20
                MX      %10
                PHB
                PLA
                STA     _fcc_fpr0+2
                REP     #$20
                MX      %00
                LDA     #buf+1
                STA     _fcc_fpr0
                PLA
                LDA     _fcc_fpr0
                STA     gq
                LDA     _fcc_fpr0+2
                STA     gq+2
                PHA
                SEP     #$20
                MX      %10
                PHB
                PLA
                STA     _fcc_fpr0+2
                REP     #$20
                MX      %00
                LDA     #buf+1
                STA     _fcc_fpr0
                PLA
                PEI     _fcc_fpr0+2
                PEI     _fcc_fpr0
                PHA
                SEP     #$20
                MX      %10
                PHB
                PLA
                STA     _fcc_fpr0+2
                REP     #$20
                MX      %00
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
                TAX
                CLC
                ADC     #16
                STA     _fcc_tmp_b
                PLA
                CMP     _fcc_tmp_b
                BEQ     _ptr_eq_inplace_L35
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
_ptr_eq_inplace_L35
                PHA
                SEP     #$20
                MX      %10
                PHB
                PLA
                STA     _fcc_fpr0+2
                REP     #$20
                MX      %00
                LDA     #buf+2
                STA     _fcc_fpr0
                PLA
                PEI     _fcc_fpr0+2
                PEI     _fcc_fpr0
                PHA
                SEP     #$20
                MX      %10
                PHB
                PLA
                STA     _fcc_fpr0+2
                REP     #$20
                MX      %00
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
                TAX
                CLC
                ADC     #4
                STA     _fcc_tmp_b
                PLA
                CMP     _fcc_tmp_b
                BEQ     _ptr_eq_inplace_L36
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
_ptr_eq_inplace_L36
                PHA
                SEP     #$20
                MX      %10
                PHB
                PLA
                STA     _fcc_fpr0+2
                REP     #$20
                MX      %00
                LDA     #buf+3
                STA     _fcc_fpr0
                PLA
                LDA     _fcc_fpr0
                STA     gq
                LDA     _fcc_fpr0+2
                STA     gq+2
                PHA
                SEP     #$20
                MX      %10
                PHB
                PLA
                STA     _fcc_fpr0+2
                REP     #$20
                MX      %00
                LDA     #buf+3
                STA     _fcc_fpr0
                PLA
                PEI     _fcc_fpr0+2
                PEI     _fcc_fpr0
                PHA
                SEP     #$20
                MX      %10
                PHB
                PLA
                STA     _fcc_fpr0+2
                REP     #$20
                MX      %00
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
                TAX
                CLC
                ADC     #8
                STA     _fcc_tmp_b
                PLA
                CMP     _fcc_tmp_b
                BEQ     _ptr_eq_inplace_L37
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
                TAX
                CLC
                ADC     #8
                STA     _fcc_tmp_b
                PLA
                CMP     _fcc_tmp_b
                BEQ     _ptr_eq_inplace_L38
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
                TAX
                CLC
                ADC     #16
                STA     _fcc_tmp_b
                PLA
                CMP     _fcc_tmp_b
                BEQ     _ptr_eq_inplace_L39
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
_ptr_eq_inplace_L39
                SEP     #$20
                MX      %10
                LDA     gp+2
                STA     _fcc_fpr0+2
                REP     #$20
                MX      %00
                LDA     gp
                STA     _fcc_fpr0
                PEI     _fcc_fpr0+2
                PEI     _fcc_fpr0
                SEP     #$20
                MX      %10
                LDA     gp+2
                STA     _fcc_fpr0+2
                REP     #$20
                MX      %00
                LDA     gp
                STA     _fcc_fpr0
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
                ADC     #8
                TAX
                CLC
                ADC     #16
                STA     _fcc_tmp_b
                PLA
                CMP     _fcc_tmp_b
                BEQ     _ptr_eq_inplace_L40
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
_ptr_eq_inplace_L40
                LDA     #0
                STA     _fcc_fpr0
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
                TAX
                CLC
                ADC     #64
                STA     _fcc_tmp_b
                PLA
                CMP     _fcc_tmp_b
                BEQ     _ptr_eq_inplace_L41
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
_ptr_eq_inplace_L41
                PHA
                SEP     #$20
                MX      %10
                PHB
                PLA
                STA     _fcc_fpr0+2
                REP     #$20
                MX      %00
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
                TAX
                CLC
                ADC     #16
                STA     _fcc_tmp_b
                PLA
                CMP     _fcc_tmp_b
                BEQ     _ptr_eq_inplace_L42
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
_ptr_eq_inplace_L42
                LDA     #$0009
                STA     _fcc_long_hi
                LDA     #$0000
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
                LDA     #$0009
                STA     _fcc_long_hi
                LDA     #$0000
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
                TAX
                CLC
                ADC     #32
                STA     _fcc_tmp_b
                PLA
                CMP     _fcc_tmp_b
                BEQ     _ptr_eq_inplace_L43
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
_ptr_eq_inplace_L43
                LDA     #$0000
                STA     _fcc_long_hi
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
                TAX
                CLC
                ADC     #32
                STA     _fcc_tmp_b
                PLA
                CMP     _fcc_tmp_b
                BEQ     _ptr_eq_inplace_L44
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
_ptr_eq_inplace_L44
                PHA
                SEP     #$20
                MX      %10
                PHB
                PLA
                STA     _fcc_fpr0+2
                REP     #$20
                MX      %00
                LDA     #buf+5
                STA     _fcc_fpr0
                PLA
                PEI     _fcc_fpr0+2
                PEI     _fcc_fpr0
                PHA
                SEP     #$20
                MX      %10
                PHB
                PLA
                STA     _fcc_fpr0+2
                REP     #$20
                MX      %00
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
                TAX
                CMP     #5
                BEQ     _ptr_eq_inplace_L45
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
_ptr_eq_inplace_L45
                PHA
                SEP     #$20
                MX      %10
                PHB
                PLA
                STA     _fcc_fpr0+2
                REP     #$20
                MX      %00
                LDA     #buf+5
                STA     _fcc_fpr0
                PLA
                PEI     _fcc_fpr0+2
                PEI     _fcc_fpr0
                PHA
                SEP     #$20
                MX      %10
                PHB
                PLA
                STA     _fcc_fpr0+2
                REP     #$20
                MX      %00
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
                TSC
                CLC
                ADC     #main_FRAMESIZE
                TCS
                PLA
                STA     _fcc_fb
                TYA
                RTL
_ptr_eq_inplace_L46
                PHA
                SEP     #$20
                MX      %10
                PHB
                PLA
                STA     _fcc_fpr0+2
                REP     #$20
                MX      %00
                LDA     #buf+6
                STA     _fcc_fpr0
                PLA
                LDA     _fcc_fpr0
                STA     gq
                LDA     _fcc_fpr0+2
                STA     gq+2
                FGX2_FARCALL scan
                TAX
                CMP     #6
                BEQ     _ptr_eq_inplace_L47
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
_ptr_eq_inplace_L47
                LDA     #buf
                PHA
                LDA     #2
                CLC
                ADC     1,S
                TAY
                PLA
                TYA
                PHA
                LDA     #7
                TAY
                LDA     1,S
                TAX
                TYA
                SEP     #$20
                MX      %10
                STA:    $0000,X
                REP     #$20
                MX      %00
                PLA
                PHA
                SEP     #$20
                MX      %10
                PHB
                PLA
                STA     _fcc_fpr0+2
                REP     #$20
                MX      %00
                LDA     #buf+2
                STA     _fcc_fpr0
                PLA
                LDA     _fcc_fpr0
                STA     gp
                LDA     _fcc_fpr0+2
                STA     gp+2
                PHA
                SEP     #$20
                MX      %10
                PHB
                PLA
                STA     _fcc_fpr0+2
                REP     #$20
                MX      %00
                LDA     #buf+6
                STA     _fcc_fpr0
                PLA
                LDA     _fcc_fpr0
                STA     gq
                LDA     _fcc_fpr0+2
                STA     gq+2
                PHA
                SEP     #$20
                MX      %10
                PHB
                PLA
                STA     _fcc_fpr0+2
                REP     #$20
                MX      %00
                LDA     #buf+1
                STA     _fcc_fpr0
                PLA
                PEI     _fcc_fpr0+2
                PEI     _fcc_fpr0
                PHA
                SEP     #$20
                MX      %10
                PHB
                PLA
                STA     _fcc_fpr0+2
                REP     #$20
                MX      %00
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
                TAX
                CMP     #7
                BEQ     _ptr_eq_inplace_L48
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
_ptr_eq_inplace_L48
                PHA
                SEP     #$20
                MX      %10
                PHB
                PLA
                STA     _fcc_fpr0+2
                REP     #$20
                MX      %00
                LDA     #buf+1
                STA     _fcc_fpr0
                PLA
                PEI     _fcc_fpr0+2
                PEI     _fcc_fpr0
                PHA
                SEP     #$20
                MX      %10
                PHB
                PLA
                STA     _fcc_fpr0+2
                REP     #$20
                MX      %00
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
                TAX
                CMP     #7
                BEQ     _ptr_eq_inplace_L49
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
_ptr_eq_inplace_L49
                LDA     #0
                STA     _fcc_fpr0
                STZ     _fcc_fpr0+2
                LDA     _fcc_fpr0
                STA     gp
                LDA     _fcc_fpr0+2
                STA     gp+2
                PHA
                SEP     #$20
                MX      %10
                PHB
                PLA
                STA     _fcc_fpr0+2
                REP     #$20
                MX      %00
                LDA     #buf+1
                STA     _fcc_fpr0
                PLA
                PEI     _fcc_fpr0+2
                PEI     _fcc_fpr0
                PHA
                SEP     #$20
                MX      %10
                PHB
                PLA
                STA     _fcc_fpr0+2
                REP     #$20
                MX      %00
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
                TSC
                CLC
                ADC     #main_FRAMESIZE
                TCS
                PLA
                STA     _fcc_fb
                TYA
                RTL
_ptr_eq_inplace_L50
                PHA
                SEP     #$20
                MX      %10
                PHB
                PLA
                STA     _fcc_fpr0+2
                REP     #$20
                MX      %00
                LDA     #buf+6
                STA     _fcc_fpr0
                PLA
                LDA     _fcc_fpr0
                STA     gp
                LDA     _fcc_fpr0+2
                STA     gp+2
                PHA
                SEP     #$20
                MX      %10
                PHB
                PLA
                STA     _fcc_fpr0+2
                REP     #$20
                MX      %00
                LDA     #buf+1
                STA     _fcc_fpr0
                PLA
                PEI     _fcc_fpr0+2
                PEI     _fcc_fpr0
                PHA
                SEP     #$20
                MX      %10
                PHB
                PLA
                STA     _fcc_fpr0+2
                REP     #$20
                MX      %00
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
                TSC
                CLC
                ADC     #main_FRAMESIZE
                TCS
                PLA
                STA     _fcc_fb
                TYA
                RTL
_ptr_eq_inplace_L51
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
main_FRAMESIZE   EQU     0
main_STKGUARD    EQU     0
                FGX2_RELOC_COUNT 25
