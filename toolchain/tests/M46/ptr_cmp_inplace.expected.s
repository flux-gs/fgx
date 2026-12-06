                FGX2_MODE 2
;---------------------------------------
; fcc 0.0 — generated from ptr_cmp_inplace.c
;---------------------------------------

                MX      %00
                FGX2_EXPORT lg
lg            ENT
                PEI     _fcc_fb
                TSC
                SEC
                SBC     #lg_FRAMESIZE
                DO      lg_STKGUARD
                BCC     lg_stkovf
                CMP     _fcc_stkfloor
                BCS     lg_stkok
lg_stkovf       JMP     _fcc_stkoflow
                FIN
lg_stkok        TCS
                STA     _fcc_fb
                INC     _fcc_fb
                DO      8+lg_FRAMESIZE/256
                TSC
                CLC
                ADC     #8+lg_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     8+lg_FRAMESIZE,S   ; fccstk d=0 b=8 fs
                FIN
                STA     _fcc_fpr0+2
                DO      6+lg_FRAMESIZE/256
                TSC
                CLC
                ADC     #6+lg_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     6+lg_FRAMESIZE,S   ; fccstk d=0 b=6 fs
                FIN
                STA     _fcc_fpr0
                LDA     _fcc_fpr0+2
                STA     _fcc_img2
                LDA     _fcc_fpr0
                STA     _fcc_img1
                LDA     #0
                STA     _fcc_img0
                LDA     _fcc_img1
                CMP     gq
                SEP     #$20
                MX      %10
                LDA     _fcc_img2
                SBC     gq+2
                REP     #$20
                MX      %00
                BCS     _ptr_cmp_inplace_L0
                LDA     _fcc_img0
                TAX
                ORA     #1
                STA     _fcc_img0
_ptr_cmp_inplace_L0
                LDA     gq
                CMP     _fcc_img1
                SEP     #$20
                MX      %10
                LDA     gq+2
                SBC     _fcc_img2
                REP     #$20
                MX      %00
                BCC     _ptr_cmp_inplace_L1
                LDA     _fcc_img0
                TAX
                ORA     #2
                STA     _fcc_img0
_ptr_cmp_inplace_L1
                LDA     gq
                CMP     _fcc_img1
                SEP     #$20
                MX      %10
                LDA     gq+2
                SBC     _fcc_img2
                REP     #$20
                MX      %00
                BCS     _ptr_cmp_inplace_L2
                LDA     _fcc_img0
                TAX
                ORA     #4
                STA     _fcc_img0
_ptr_cmp_inplace_L2
                LDA     _fcc_img1
                CMP     gq
                SEP     #$20
                MX      %10
                LDA     _fcc_img2
                SBC     gq+2
                REP     #$20
                MX      %00
                BCC     _ptr_cmp_inplace_L3
                LDA     _fcc_img0
                TAX
                ORA     #8
                STA     _fcc_img0
_ptr_cmp_inplace_L3
                LDA     _fcc_img0
                TAY
                TSC
                CLC
                ADC     #lg_FRAMESIZE
                TCS
                PLA
                STA     _fcc_fb
                TYA
                RTL
lg_FRAMESIZE   EQU     6
lg_STKGUARD    EQU     0
                FGX2_EXPORT gl
gl            ENT
                PEI     _fcc_fb
                TSC
                SEC
                SBC     #gl_FRAMESIZE
                DO      gl_STKGUARD
                BCC     gl_stkovf
                CMP     _fcc_stkfloor
                BCS     gl_stkok
gl_stkovf       JMP     _fcc_stkoflow
                FIN
gl_stkok        TCS
                STA     _fcc_fb
                INC     _fcc_fb
                DO      8+gl_FRAMESIZE/256
                TSC
                CLC
                ADC     #8+gl_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     8+gl_FRAMESIZE,S   ; fccstk d=0 b=8 fs
                FIN
                STA     _fcc_fpr0+2
                DO      6+gl_FRAMESIZE/256
                TSC
                CLC
                ADC     #6+gl_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     6+gl_FRAMESIZE,S   ; fccstk d=0 b=6 fs
                FIN
                STA     _fcc_fpr0
                LDA     _fcc_fpr0+2
                STA     _fcc_img2
                LDA     _fcc_fpr0
                STA     _fcc_img1
                LDA     #0
                STA     _fcc_img0
                LDA     gp
                CMP     _fcc_img1
                SEP     #$20
                MX      %10
                LDA     gp+2
                SBC     _fcc_img2
                REP     #$20
                MX      %00
                BCS     _ptr_cmp_inplace_L4
                LDA     _fcc_img0
                TAX
                ORA     #1
                STA     _fcc_img0
_ptr_cmp_inplace_L4
                LDA     _fcc_img1
                CMP     gp
                SEP     #$20
                MX      %10
                LDA     _fcc_img2
                SBC     gp+2
                REP     #$20
                MX      %00
                BCC     _ptr_cmp_inplace_L5
                LDA     _fcc_img0
                TAX
                ORA     #2
                STA     _fcc_img0
_ptr_cmp_inplace_L5
                LDA     _fcc_img1
                CMP     gp
                SEP     #$20
                MX      %10
                LDA     _fcc_img2
                SBC     gp+2
                REP     #$20
                MX      %00
                BCS     _ptr_cmp_inplace_L6
                LDA     _fcc_img0
                TAX
                ORA     #4
                STA     _fcc_img0
_ptr_cmp_inplace_L6
                LDA     gp
                CMP     _fcc_img1
                SEP     #$20
                MX      %10
                LDA     gp+2
                SBC     _fcc_img2
                REP     #$20
                MX      %00
                BCC     _ptr_cmp_inplace_L7
                LDA     _fcc_img0
                TAX
                ORA     #8
                STA     _fcc_img0
_ptr_cmp_inplace_L7
                LDA     _fcc_img0
                TAY
                TSC
                CLC
                ADC     #gl_FRAMESIZE
                TCS
                PLA
                STA     _fcc_fb
                TYA
                RTL
gl_FRAMESIZE   EQU     6
gl_STKGUARD    EQU     0
                FGX2_EXPORT gg
gg            ENT
                PEI     _fcc_fb
                TSC
                SEC
                SBC     #gg_FRAMESIZE
                DO      gg_STKGUARD
                BCC     gg_stkovf
                CMP     _fcc_stkfloor
                BCS     gg_stkok
gg_stkovf       JMP     _fcc_stkoflow
                FIN
gg_stkok        TCS
                STA     _fcc_fb
                INC     _fcc_fb
                LDA     #0
                STA     _fcc_img0
                LDA     gp
                CMP     gq
                SEP     #$20
                MX      %10
                LDA     gp+2
                SBC     gq+2
                REP     #$20
                MX      %00
                BCS     _ptr_cmp_inplace_L8
                LDA     _fcc_img0
                TAX
                ORA     #1
                STA     _fcc_img0
_ptr_cmp_inplace_L8
                LDA     gq
                CMP     gp
                SEP     #$20
                MX      %10
                LDA     gq+2
                SBC     gp+2
                REP     #$20
                MX      %00
                BCC     _ptr_cmp_inplace_L9
                LDA     _fcc_img0
                TAX
                ORA     #2
                STA     _fcc_img0
_ptr_cmp_inplace_L9
                LDA     gq
                CMP     gp
                SEP     #$20
                MX      %10
                LDA     gq+2
                SBC     gp+2
                REP     #$20
                MX      %00
                BCS     _ptr_cmp_inplace_L10
                LDA     _fcc_img0
                TAX
                ORA     #4
                STA     _fcc_img0
_ptr_cmp_inplace_L10
                LDA     gp
                CMP     gq
                SEP     #$20
                MX      %10
                LDA     gp+2
                SBC     gq+2
                REP     #$20
                MX      %00
                BCC     _ptr_cmp_inplace_L11
                LDA     _fcc_img0
                TAX
                ORA     #8
                STA     _fcc_img0
_ptr_cmp_inplace_L11
                LDA     _fcc_img0
                TAY
                TSC
                CLC
                ADC     #gg_FRAMESIZE
                TCS
                PLA
                STA     _fcc_fb
                TYA
                RTL
gg_FRAMESIZE   EQU     2
gg_STKGUARD    EQU     0
                FGX2_EXPORT ll
ll            ENT
                PEI     _fcc_fb
                TSC
                SEC
                SBC     #ll_FRAMESIZE
                DO      ll_STKGUARD
                BCC     ll_stkovf
                CMP     _fcc_stkfloor
                BCS     ll_stkok
ll_stkovf       JMP     _fcc_stkoflow
                FIN
ll_stkok        TCS
                STA     _fcc_fb
                INC     _fcc_fb
                DO      8+ll_FRAMESIZE/256
                TSC
                CLC
                ADC     #8+ll_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     8+ll_FRAMESIZE,S   ; fccstk d=0 b=8 fs
                FIN
                STA     _fcc_fpr0+2
                DO      6+ll_FRAMESIZE/256
                TSC
                CLC
                ADC     #6+ll_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     6+ll_FRAMESIZE,S   ; fccstk d=0 b=6 fs
                FIN
                STA     _fcc_fpr0
                LDA     _fcc_fpr0+2
                STA     _fcc_img2
                LDA     _fcc_fpr0
                STA     _fcc_img1
                DO      12+ll_FRAMESIZE/256
                TSC
                CLC
                ADC     #12+ll_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     12+ll_FRAMESIZE,S   ; fccstk d=0 b=12 fs
                FIN
                STA     _fcc_fpr0+2
                DO      10+ll_FRAMESIZE/256
                TSC
                CLC
                ADC     #10+ll_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     10+ll_FRAMESIZE,S   ; fccstk d=0 b=10 fs
                FIN
                STA     _fcc_fpr0
                LDA     _fcc_fpr0+2
                STA     _fcc_img4
                LDA     _fcc_fpr0
                STA     _fcc_img3
                LDA     #0
                STA     _fcc_img0
                LDA     _fcc_img1
                CMP     _fcc_img3
                SEP     #$20
                MX      %10
                LDA     _fcc_img2
                SBC     _fcc_img4
                REP     #$20
                MX      %00
                BCS     _ptr_cmp_inplace_L12
                LDA     _fcc_img0
                TAX
                ORA     #1
                STA     _fcc_img0
_ptr_cmp_inplace_L12
                LDA     _fcc_img3
                CMP     _fcc_img1
                SEP     #$20
                MX      %10
                LDA     _fcc_img4
                SBC     _fcc_img2
                REP     #$20
                MX      %00
                BCC     _ptr_cmp_inplace_L13
                LDA     _fcc_img0
                TAX
                ORA     #2
                STA     _fcc_img0
_ptr_cmp_inplace_L13
                LDA     _fcc_img3
                CMP     _fcc_img1
                SEP     #$20
                MX      %10
                LDA     _fcc_img4
                SBC     _fcc_img2
                REP     #$20
                MX      %00
                BCS     _ptr_cmp_inplace_L14
                LDA     _fcc_img0
                TAX
                ORA     #4
                STA     _fcc_img0
_ptr_cmp_inplace_L14
                LDA     _fcc_img1
                CMP     _fcc_img3
                SEP     #$20
                MX      %10
                LDA     _fcc_img2
                SBC     _fcc_img4
                REP     #$20
                MX      %00
                BCC     _ptr_cmp_inplace_L15
                LDA     _fcc_img0
                TAX
                ORA     #8
                STA     _fcc_img0
_ptr_cmp_inplace_L15
                LDA     _fcc_img0
                TAY
                TSC
                CLC
                ADC     #ll_FRAMESIZE
                TCS
                PLA
                STA     _fcc_fb
                TYA
                RTL
ll_FRAMESIZE   EQU     10
ll_STKGUARD    EQU     0
                FGX2_EXPORT fill
fill            ENT
                PEI     _fcc_fb
                TSC
                SEC
                SBC     #fill_FRAMESIZE
                DO      fill_STKGUARD
                BCC     fill_stkovf
                CMP     _fcc_stkfloor
                BCS     fill_stkok
fill_stkovf       JMP     _fcc_stkoflow
                FIN
fill_stkok        TCS
                STA     _fcc_fb
                INC     _fcc_fb
                DO      6+fill_FRAMESIZE/256
                TSC
                CLC
                ADC     #6+fill_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     6+fill_FRAMESIZE,S   ; fccstk d=0 b=6 fs
                FIN
                STA     _fcc_img1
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
                LDA     _fcc_fpr0+2
                STA     _fcc_img3
                LDA     _fcc_fpr0
                STA     _fcc_img2
_ptr_cmp_inplace_L16
                LDAL    KFGX_YIELD_MIRROR
                BEQ     *+5
                JSR     _fcc_safepoint
                LDA     _fcc_img2
                CMP     gend
                SEP     #$20
                MX      %10
                LDA     _fcc_img3
                SBC     gend+2
                REP     #$20
                MX      %00
                BCS     _ptr_cmp_inplace_L18
                LDA     _fcc_img3
                STA     _fcc_fpr0+2
                LDA     _fcc_img2
                STA     _fcc_fpr0
                LDA     _fcc_img1
                SEP     #$20
                MX      %10
                STA     [_fcc_fpr0]
                REP     #$20
                MX      %00
                INC     _fcc_img0
_ptr_cmp_inplace_L17
                LDA     _fcc_img3
                STA     _fcc_ptr+2
                LDA     _fcc_img2
                CLC
                ADC     #1
                STA     _fcc_img2
                BRA     _ptr_cmp_inplace_L16
_ptr_cmp_inplace_L18
                LDA     _fcc_img0
                TAY
                TSC
                CLC
                ADC     #fill_FRAMESIZE
                TCS
                PLA
                STA     _fcc_fb
                TYA
                RTL
fill_FRAMESIZE   EQU     6
fill_STKGUARD    EQU     0
                FGX2_EXPORT bump
bump            ENT
                PEI     _fcc_fb
                TSC
                SEC
                SBC     #bump_FRAMESIZE
                DO      bump_STKGUARD
                BCC     bump_stkovf
                CMP     _fcc_stkfloor
                BCS     bump_stkok
bump_stkovf       JMP     _fcc_stkoflow
                FIN
bump_stkok        TCS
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
                LDA     #buf+9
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
                LDA     #buf+4
                STA     _fcc_fpr0
                PLA
                TAY
                TSC
                CLC
                ADC     #bump_FRAMESIZE
                TCS
                PLA
                STA     _fcc_fb
                TYA
                RTL
bump_FRAMESIZE   EQU     0
bump_STKGUARD    EQU     0
                FGX2_EXPORT drop
drop            ENT
                PEI     _fcc_fb
                TSC
                SEC
                SBC     #drop_FRAMESIZE
                DO      drop_STKGUARD
                BCC     drop_stkovf
                CMP     _fcc_stkfloor
                BCS     drop_stkok
drop_stkovf       JMP     _fcc_stkoflow
                FIN
drop_stkok        TCS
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
                LDA     #buf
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
                LDA     #buf+4
                STA     _fcc_fpr0
                PLA
                TAY
                TSC
                CLC
                ADC     #drop_FRAMESIZE
                TCS
                PLA
                STA     _fcc_fb
                TYA
                RTL
drop_FRAMESIZE   EQU     0
drop_STKGUARD    EQU     0
                FGX2_EXPORT after
after            ENT
                PEI     _fcc_fb
                TSC
                SEC
                SBC     #after_FRAMESIZE
                DO      after_STKGUARD
                BCC     after_stkovf
                CMP     _fcc_stkfloor
                BCS     after_stkok
after_stkovf       JMP     _fcc_stkoflow
                FIN
after_stkok        TCS
                STA     _fcc_fb
                INC     _fcc_fb
                DO      8+after_FRAMESIZE/256
                TSC
                CLC
                ADC     #8+after_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     8+after_FRAMESIZE,S   ; fccstk d=0 b=8 fs
                FIN
                STA     _fcc_fpr0+2
                DO      6+after_FRAMESIZE/256
                TSC
                CLC
                ADC     #6+after_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     6+after_FRAMESIZE,S   ; fccstk d=0 b=6 fs
                FIN
                STA     _fcc_fpr0
                LDA     _fcc_fpr0+2
                STA     _fcc_img1
                LDA     _fcc_fpr0
                STA     _fcc_img0
                LDA     _fcc_img0
                CMP     gend
                SEP     #$20
                MX      %10
                LDA     _fcc_img1
                SBC     gend+2
                REP     #$20
                MX      %00
                BCS     _ptr_cmp_inplace_L19
                LDA     [_fcc_img0]
                AND     #$00FF
                TAY
                TSC
                CLC
                ADC     #after_FRAMESIZE
                TCS
                PLA
                STA     _fcc_fb
                TYA
                RTL
_ptr_cmp_inplace_L19
                LDA     #$FFFF
                TAY
                TSC
                CLC
                ADC     #after_FRAMESIZE
                TCS
                PLA
                STA     _fcc_fb
                TYA
                RTL
after_FRAMESIZE   EQU     4
after_STKGUARD    EQU     0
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
                LDA     #buf+5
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
                FGX2_FARCALL lg
                PLY
                PLY
                TAX
                CMP     #3
                BEQ     _ptr_cmp_inplace_L20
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
_ptr_cmp_inplace_L20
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
                FGX2_FARCALL lg
                PLY
                PLY
                TAX
                CMP     #10
                BEQ     _ptr_cmp_inplace_L21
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
_ptr_cmp_inplace_L21
                PHA
                SEP     #$20
                MX      %10
                PHB
                PLA
                STA     _fcc_fpr0+2
                REP     #$20
                MX      %00
                LDA     #buf+7
                STA     _fcc_fpr0
                PLA
                PEI     _fcc_fpr0+2
                PEI     _fcc_fpr0
                FGX2_FARCALL lg
                PLY
                PLY
                TAX
                CMP     #12
                BEQ     _ptr_cmp_inplace_L22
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
_ptr_cmp_inplace_L22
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
                FGX2_FARCALL gl
                PLY
                PLY
                TAX
                CMP     #3
                BEQ     _ptr_cmp_inplace_L23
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
_ptr_cmp_inplace_L23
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
                FGX2_FARCALL gl
                PLY
                PLY
                TAX
                CMP     #10
                BEQ     _ptr_cmp_inplace_L24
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
_ptr_cmp_inplace_L24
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
                FGX2_FARCALL gl
                PLY
                PLY
                TAX
                CMP     #12
                BEQ     _ptr_cmp_inplace_L25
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
_ptr_cmp_inplace_L25
                FGX2_FARCALL gg
                TAX
                CMP     #3
                BEQ     _ptr_cmp_inplace_L26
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
_ptr_cmp_inplace_L26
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
                LDA     _fcc_fpr0
                STA     gp
                LDA     _fcc_fpr0+2
                STA     gp+2
                FGX2_FARCALL gg
                TAX
                CMP     #10
                BEQ     _ptr_cmp_inplace_L27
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
_ptr_cmp_inplace_L27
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
                FGX2_FARCALL gg
                TAX
                CMP     #12
                BEQ     _ptr_cmp_inplace_L28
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
_ptr_cmp_inplace_L28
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
                FGX2_FARCALL ll
                PLY
                PLY
                PLY
                PLY
                TAX
                CMP     #3
                BEQ     _ptr_cmp_inplace_L29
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
_ptr_cmp_inplace_L29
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
                LDA     #buf+2
                STA     _fcc_fpr0
                PLA
                PEI     _fcc_fpr0+2
                PEI     _fcc_fpr0
                FGX2_FARCALL ll
                PLY
                PLY
                PLY
                PLY
                TAX
                CMP     #10
                BEQ     _ptr_cmp_inplace_L30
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
_ptr_cmp_inplace_L30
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
                LDA     #buf+3
                STA     _fcc_fpr0
                PLA
                PEI     _fcc_fpr0+2
                PEI     _fcc_fpr0
                FGX2_FARCALL ll
                PLY
                PLY
                PLY
                PLY
                TAX
                CMP     #12
                BEQ     _ptr_cmp_inplace_L31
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
_ptr_cmp_inplace_L31
                LDA     #$0009
                STA     _fcc_long_hi
                LDA     #$0003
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
                LDA     #$FF00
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
                FGX2_FARCALL lg
                PLY
                PLY
                TAX
                CMP     #3
                BEQ     _ptr_cmp_inplace_L32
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
_ptr_cmp_inplace_L32
                LDA     #$0008
                STA     _fcc_long_hi
                LDA     #$FF00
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
                LDA     #$0009
                STA     _fcc_long_hi
                LDA     #$0003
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
                FGX2_FARCALL lg
                PLY
                PLY
                TAX
                CMP     #12
                BEQ     _ptr_cmp_inplace_L33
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
_ptr_cmp_inplace_L33
                LDA     #$0009
                STA     _fcc_long_hi
                LDA     #$0003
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
                LDA     #$FF00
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
                FGX2_FARCALL gl
                PLY
                PLY
                TAX
                CMP     #12
                BEQ     _ptr_cmp_inplace_L34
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
_ptr_cmp_inplace_L34
                LDA     #$0008
                STA     _fcc_long_hi
                LDA     #$FF00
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
                LDA     #$0003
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
                FGX2_FARCALL gg
                TAX
                CMP     #3
                BEQ     _ptr_cmp_inplace_L35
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
_ptr_cmp_inplace_L35
                LDA     #$0008
                STA     _fcc_long_hi
                LDA     #$FF00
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
                LDA     #$0003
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
                FGX2_FARCALL ll
                PLY
                PLY
                PLY
                PLY
                TAX
                CMP     #12
                BEQ     _ptr_cmp_inplace_L36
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
_ptr_cmp_inplace_L36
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
                SEP     #$20
                MX      %10
                LDA     _fcc_fpr0+2
                STA     _fcc_ptr+2
                REP     #$20
                MX      %00
                LDA     _fcc_fpr0
                STA     junk+0
                TAY
                LDA     _fcc_ptr+2
                STA     junk+2
                TYA
                LDA     #127
                SEP     #$20
                MX      %10
                STA     junk+4
                REP     #$20
                MX      %00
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
                LDA     _fcc_fpr0
                STA     gq
                LDA     _fcc_fpr0+2
                STA     gq+2
                LDA     #3
                CLC
                ADC     #gq
                STA     _fcc_fpr0
                SEP     #$20
                MX      %10
                PHB
                PLA
                STA     _fcc_fpr0+2
                REP     #$20
                MX      %00
                LDA     #85
                SEP     #$20
                MX      %10
                STA     [_fcc_fpr0]
                REP     #$20
                MX      %00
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
                FGX2_FARCALL lg
                PLY
                PLY
                TAX
                CMP     #10
                BEQ     _ptr_cmp_inplace_L37
                LDA     #18
                TAY
                TSC
                CLC
                ADC     #main_FRAMESIZE
                TCS
                PLA
                STA     _fcc_fb
                TYA
                RTL
_ptr_cmp_inplace_L37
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
                PEI     _fcc_fpr0+2
                PEI     _fcc_fpr0
                FGX2_FARCALL lg
                PLY
                PLY
                TAX
                CMP     #12
                BEQ     _ptr_cmp_inplace_L38
                LDA     #19
                TAY
                TSC
                CLC
                ADC     #main_FRAMESIZE
                TCS
                PLA
                STA     _fcc_fb
                TYA
                RTL
_ptr_cmp_inplace_L38
                PHA
                SEP     #$20
                MX      %10
                PHB
                PLA
                STA     _fcc_fpr0+2
                REP     #$20
                MX      %00
                LDA     #buf+4
                STA     _fcc_fpr0
                PLA
                LDA     _fcc_fpr0
                STA     gp
                LDA     _fcc_fpr0+2
                STA     gp+2
                LDA     #3
                CLC
                ADC     #gp
                STA     _fcc_fpr0
                SEP     #$20
                MX      %10
                PHB
                PLA
                STA     _fcc_fpr0+2
                REP     #$20
                MX      %00
                LDA     #102
                SEP     #$20
                MX      %10
                STA     [_fcc_fpr0]
                REP     #$20
                MX      %00
                FGX2_FARCALL gg
                TAX
                CMP     #3
                BEQ     _ptr_cmp_inplace_L39
                LDA     #20
                TAY
                TSC
                CLC
                ADC     #main_FRAMESIZE
                TCS
                PLA
                STA     _fcc_fb
                TYA
                RTL
_ptr_cmp_inplace_L39
                PHA
                SEP     #$20
                MX      %10
                PHB
                PLA
                STA     _fcc_fpr0+2
                REP     #$20
                MX      %00
                LDA     #buf+11
                STA     _fcc_fpr0
                PLA
                LDA     _fcc_fpr0
                STA     gend
                LDA     _fcc_fpr0+2
                STA     gend+2
                LDA     #120
                PHA
                FGX2_FARCALL fill
                PLY
                TAX
                CMP     #11
                BEQ     _ptr_cmp_inplace_L40
                LDA     #21
                TAY
                TSC
                CLC
                ADC     #main_FRAMESIZE
                TCS
                PLA
                STA     _fcc_fb
                TYA
                RTL
_ptr_cmp_inplace_L40
                LDA     #10
                TAX
                LDA:    buf,X
                AND     #$00FF
                TAX
                CMP     #120
                BNE     _ptr_cmp_inplace_L42
                LDA     #11
                TAX
                LDA:    buf,X
                AND     #$00FF
                BEQ     _ptr_cmp_inplace_L41
_ptr_cmp_inplace_L42
                LDA     #22
                TAY
                TSC
                CLC
                ADC     #main_FRAMESIZE
                TCS
                PLA
                STA     _fcc_fb
                TYA
                RTL
_ptr_cmp_inplace_L41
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
                STA     gend
                LDA     _fcc_fpr0+2
                STA     gend+2
                LDA     #121
                PHA
                FGX2_FARCALL fill
                PLY
                CMP     #0
                BEQ     _ptr_cmp_inplace_L43
                LDA     #23
                TAY
                TSC
                CLC
                ADC     #main_FRAMESIZE
                TCS
                PLA
                STA     _fcc_fb
                TYA
                RTL
_ptr_cmp_inplace_L43
                PHA
                SEP     #$20
                MX      %10
                PHB
                PLA
                STA     _fcc_fpr0+2
                REP     #$20
                MX      %00
                LDA     #buf+8
                STA     _fcc_fpr0
                PLA
                LDA     _fcc_fpr0
                STA     gq
                LDA     _fcc_fpr0+2
                STA     gq+2
                FGX2_FARCALL bump
                LDA     _fcc_fpr0
                CMP     gq
                SEP     #$20
                MX      %10
                LDA     _fcc_fpr0+2
                SBC     gq+2
                REP     #$20
                MX      %00
                BCC     _ptr_cmp_inplace_L44
                LDA     #24
                TAY
                TSC
                CLC
                ADC     #main_FRAMESIZE
                TCS
                PLA
                STA     _fcc_fb
                TYA
                RTL
_ptr_cmp_inplace_L44
                PHA
                SEP     #$20
                MX      %10
                PHB
                PLA
                STA     _fcc_fpr0+2
                REP     #$20
                MX      %00
                LDA     #buf+8
                STA     _fcc_fpr0
                PLA
                LDA     _fcc_fpr0
                STA     gq
                LDA     _fcc_fpr0+2
                STA     gq+2
                SEP     #$20
                MX      %10
                LDA     gq+2
                STA     _fcc_fpr0+2
                REP     #$20
                MX      %00
                LDA     gq
                STA     _fcc_fpr0
                PEI     _fcc_fpr0+2
                PEI     _fcc_fpr0
                FGX2_FARCALL bump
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
                LDA     _fcc_fpr1
                CMP     _fcc_fpr0
                SEP     #$20
                MX      %10
                LDA     _fcc_fpr1+2
                SBC     _fcc_fpr0+2
                REP     #$20
                MX      %00
                BCC     _ptr_cmp_inplace_L45
                LDA     #25
                TAY
                TSC
                CLC
                ADC     #main_FRAMESIZE
                TCS
                PLA
                STA     _fcc_fb
                TYA
                RTL
_ptr_cmp_inplace_L45
                PHA
                SEP     #$20
                MX      %10
                PHB
                PLA
                STA     _fcc_fpr0+2
                REP     #$20
                MX      %00
                LDA     #buf+8
                STA     _fcc_fpr0
                PLA
                LDA     _fcc_fpr0
                STA     gq
                LDA     _fcc_fpr0+2
                STA     gq+2
                SEP     #$20
                MX      %10
                LDA     gq+2
                STA     _fcc_fpr0+2
                REP     #$20
                MX      %00
                LDA     gq
                STA     _fcc_fpr0
                PEI     _fcc_fpr0+2
                PEI     _fcc_fpr0
                FGX2_FARCALL drop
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
                LDA     _fcc_fpr1
                CMP     _fcc_fpr0
                SEP     #$20
                MX      %10
                LDA     _fcc_fpr1+2
                SBC     _fcc_fpr0+2
                REP     #$20
                MX      %00
                BCC     _ptr_cmp_inplace_L46
                LDA     #28
                TAY
                TSC
                CLC
                ADC     #main_FRAMESIZE
                TCS
                PLA
                STA     _fcc_fb
                TYA
                RTL
_ptr_cmp_inplace_L46
                PHA
                SEP     #$20
                MX      %10
                PHB
                PLA
                STA     _fcc_fpr0+2
                REP     #$20
                MX      %00
                LDA     #buf+11
                STA     _fcc_fpr0
                PLA
                LDA     _fcc_fpr0
                STA     gend
                LDA     _fcc_fpr0+2
                STA     gend+2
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
                FGX2_FARCALL after
                PLY
                PLY
                TAX
                CMP     #120
                BEQ     _ptr_cmp_inplace_L47
                LDA     #26
                TAY
                TSC
                CLC
                ADC     #main_FRAMESIZE
                TCS
                PLA
                STA     _fcc_fb
                TYA
                RTL
_ptr_cmp_inplace_L47
                PHA
                SEP     #$20
                MX      %10
                PHB
                PLA
                STA     _fcc_fpr0+2
                REP     #$20
                MX      %00
                LDA     #buf+12
                STA     _fcc_fpr0
                PLA
                PEI     _fcc_fpr0+2
                PEI     _fcc_fpr0
                FGX2_FARCALL after
                PLY
                PLY
                CMP     #$FFFF
                BEQ     _ptr_cmp_inplace_L48
                LDA     #27
                TAY
                TSC
                CLC
                ADC     #main_FRAMESIZE
                TCS
                PLA
                STA     _fcc_fb
                TYA
                RTL
_ptr_cmp_inplace_L48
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
                FGX2_RELOC_COUNT 37
