                FGX2_MODE 2
;---------------------------------------
; fcc 0.0 — generated from misc_c99_decls.c
;---------------------------------------

                MX      %00
                FGX2_EXPORT f1
f1            ENT
                PHA
f1_stkok
                LDA     #1
                STA     1,S   ; fccstk d=0 b=1
                LDA     #12
                CLC
                ADC     1,S   ; fccstk d=0 b=1
                PLX
                RTL
f1_FRAMESIZE   EQU     2
f1_STKGUARD    EQU     0
                FGX2_EXPORT f2
f2            ENT
                PHA
f2_stkok
                LDA     #5
                STA     1,S   ; fccstk d=0 b=1
                PLX
                RTL
f2_FRAMESIZE   EQU     2
f2_STKGUARD    EQU     0
                FGX2_EXPORT pick
pick            ENT
                PEI     _fcc_fb
                TSC
pick_stkok
                STA     _fcc_fb
                INC     _fcc_fb
                LDA     6+pick_FRAMESIZE,S   ; fccstk d=0 b=6 fs
                BEQ     _misc_c99_decls_L0
                LDA     #buf+1
                STA     _fcc_fpr0
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     _fcc_fpr0
                STA     g
                LDA     _fcc_fpr0+2
                STA     g+2
                BRA     _misc_c99_decls_L1
_misc_c99_decls_L0
                PHA
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     #buf
                STA     _fcc_fpr0
                PLA
_misc_c99_decls_L1
                TAY
                PLA
                STA     _fcc_fb
                TYA
                RTL
pick_FRAMESIZE   EQU     0
pick_STKGUARD    EQU     0
                FGX2_EXPORT sum2
sum2            ENT
                PHA
                PHA
sum2_stkok
                LDA     8+sum2_FRAMESIZE,S   ; fccstk d=0 b=8 fs
                STA     _fcc_img2
                STZ     _fcc_img1
                LDA     #0
                STA     _fcc_img0
_misc_c99_decls_L2
                LDAL    KFGX_YIELD_MIRROR
                BEQ     *+5
                JSR     _fcc_safepoint
                LDX     _fcc_img0
                LDA     _fcc_img2
                STA     _fcc_tmp_b
                TXA
                SEC
                SBC     _fcc_tmp_b
                BVC     _misc_c99_decls_L5
                EOR     #$8000
_misc_c99_decls_L5
                BPL     _misc_c99_decls_L4
                LDA     _fcc_img1
                PHA
                LDA     8+sum2_FRAMESIZE,S   ; fccstk d=2 b=6 fs
                STA     _fcc_fpr0+2
                LDA     6+sum2_FRAMESIZE,S   ; fccstk d=2 b=4 fs
                STA     _fcc_fpr0
                LDA     _fcc_img0
                STA     _fcc_tmp_b
                ASL
                CLC
                ADC     _fcc_tmp_b
                ASL
                CLC
                ADC     _fcc_fpr0
                CLC
                ADC     #4
                STA     _fcc_fpr0
                LDA     [_fcc_fpr0]
                STA     _fcc_tmp_b
                PLA
                CLC
                ADC     _fcc_tmp_b
                STA     _fcc_img1
_misc_c99_decls_L3
                INC     _fcc_img0
                BRA     _misc_c99_decls_L2
_misc_c99_decls_L4
                LDA     _fcc_img1
                PLX
                PLX
                RTL
sum2_FRAMESIZE   EQU     4
sum2_STKGUARD    EQU     0
                FGX2_EXPORT main
main            ENT
                PHA
main_stkok
                LDA     #0
                STA     1,S   ; fccstk d=0 b=1
                FGX2_FARCALL f1
                CMP     #13
                BNE     _misc_c99_decls_L6
                LDA     1,S   ; fccstk d=0 b=1
                CLC
                ADC     #8
                STA     1,S   ; fccstk d=0 b=1
_misc_c99_decls_L6
                FGX2_FARCALL f2
                CMP     #5
                BNE     _misc_c99_decls_L7
                LDA     1,S   ; fccstk d=0 b=1
                CLC
                ADC     #8
                STA     1,S   ; fccstk d=0 b=1
_misc_c99_decls_L7
                LDA     #1
                PHA
                FGX2_FARCALL pick
                PLY
                LDA     #buf+1
                STA     _fcc_fpr1
                PHB
                PHB
                PLA
                STA     _fcc_fpr1+2
                LDA     _fcc_fpr0
                CMP     _fcc_fpr1
                BNE     _misc_c99_decls_L8
                SEP     #$20
                MX      %10
                LDA     _fcc_fpr0+2
                CMP     _fcc_fpr1+2
                REP     #$20
                MX      %00
                BNE     _misc_c99_decls_L8
                LDA     #buf+1
                STA     _fcc_fpr1
                PHB
                PHB
                PLA
                STA     _fcc_fpr1+2
                LDA     g
                CMP     _fcc_fpr1
                BNE     _misc_c99_decls_L8
                SEP     #$20
                MX      %10
                LDA     g+2
                CMP     _fcc_fpr1+2
                REP     #$20
                MX      %00
                BNE     _misc_c99_decls_L8
                LDA     1,S   ; fccstk d=0 b=1
                CLC
                ADC     #8
                STA     1,S   ; fccstk d=0 b=1
_misc_c99_decls_L8
                LDA     #0
                STA     g
                TAY
                STZ     g+2
                TYA
                LDA     #0
                PHA
                FGX2_FARCALL pick
                PLY
                PHA
                PHB
                PHB
                PLA
                STA     _fcc_fpr1+2
                LDA     #buf
                STA     _fcc_fpr1
                PLA
                LDA     _fcc_fpr0
                CMP     _fcc_fpr1
                BNE     _misc_c99_decls_L9
                SEP     #$20
                MX      %10
                LDA     _fcc_fpr0+2
                CMP     _fcc_fpr1+2
                REP     #$20
                MX      %00
                BNE     _misc_c99_decls_L9
                LDA     g+2
                AND     #$00FF
                ORA     g
                BNE     _misc_c99_decls_L9
                LDA     1,S   ; fccstk d=0 b=1
                CLC
                ADC     #8
                STA     1,S   ; fccstk d=0 b=1
_misc_c99_decls_L9
                LDA     #4
                PHA
                PHA
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     #grid
                STA     _fcc_fpr0
                PLA
                PEI     _fcc_fpr0+2
                PEI     _fcc_fpr0
                FGX2_FARCALL sum2
                PLY
                PLY
                PLY
                CMP     #10
                BNE     _misc_c99_decls_L10
                LDA     1,S   ; fccstk d=0 b=1
                CLC
                ADC     #10
                STA     1,S   ; fccstk d=0 b=1
_misc_c99_decls_L10
                LDA     1,S   ; fccstk d=0 b=1
                PLX
                RTL
main_FRAMESIZE   EQU     2
main_STKGUARD    EQU     0
                FGX2_RELOC_COUNT 11
