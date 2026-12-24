                FGX2_MODE 2
;---------------------------------------
; fcc 0.0 — generated from pre_deref_rmw.c
;---------------------------------------

                MX      %00
                FGX2_EXPORT adv
adv            ENT
                PEI     _fcc_fb
                TSC
adv_stkok
                STA     _fcc_fb
                INC     _fcc_fb
                LDA     8+adv_FRAMESIZE,S   ; fccstk d=0 b=8 fs
                STA     _fcc_fpr0+2
                LDA     6+adv_FRAMESIZE,S   ; fccstk d=0 b=6 fs
                STA     _fcc_fpr0
                LDA     [_fcc_fpr0]
                INC
                STA     [_fcc_fpr0]
                LDA     6+adv_FRAMESIZE,S   ; fccstk d=0 b=6 fs
                STA     _fcc_ptr
                LDA     8+adv_FRAMESIZE,S   ; fccstk d=0 b=8 fs
                STA     _fcc_ptr+2
                LDA     [_fcc_ptr]
                PHA
                SEP     #$20
                MX      %10
                LDY     #2
                LDA     [_fcc_ptr],Y
                STA     _fcc_ptr+2
                REP     #$20
                MX      %00
                PLA
                STA     _fcc_fpr0
                SEP     #$20
                MX      %10
                LDA     _fcc_ptr+2
                STA     _fcc_fpr0+2
                REP     #$20
                MX      %00
                LDA     [_fcc_fpr0]
                AND     #$00FF
                TAY
                PLA
                STA     _fcc_fb
                TYA
                RTL
adv_FRAMESIZE   EQU     0
adv_STKGUARD    EQU     0
                FGX2_EXPORT back
back            ENT
                PEI     _fcc_fb
                TSC
back_stkok
                STA     _fcc_fb
                INC     _fcc_fb
                LDA     8+back_FRAMESIZE,S   ; fccstk d=0 b=8 fs
                STA     _fcc_fpr0+2
                LDA     6+back_FRAMESIZE,S   ; fccstk d=0 b=6 fs
                STA     _fcc_fpr0
                LDA     [_fcc_fpr0]
                DEC
                STA     [_fcc_fpr0]
                LDA     6+back_FRAMESIZE,S   ; fccstk d=0 b=6 fs
                STA     _fcc_ptr
                LDA     8+back_FRAMESIZE,S   ; fccstk d=0 b=8 fs
                STA     _fcc_ptr+2
                LDA     [_fcc_ptr]
                PHA
                SEP     #$20
                MX      %10
                LDY     #2
                LDA     [_fcc_ptr],Y
                STA     _fcc_ptr+2
                REP     #$20
                MX      %00
                PLA
                STA     _fcc_fpr0
                SEP     #$20
                MX      %10
                LDA     _fcc_ptr+2
                STA     _fcc_fpr0+2
                REP     #$20
                MX      %00
                LDA     [_fcc_fpr0]
                AND     #$00FF
                TAY
                PLA
                STA     _fcc_fb
                TYA
                RTL
back_FRAMESIZE   EQU     0
back_STKGUARD    EQU     0
                FGX2_EXPORT main
main            ENT
                PEI     _fcc_fb
                TSC
                SEC
                SBC     #main_FRAMESIZE
main_stkok        TCS
                STA     _fcc_fb
                INC     _fcc_fb
                LDA     #5
                SEP     #$20
                MX      %10
                STA     buf+0
                REP     #$20
                MX      %00
                LDA     #10
                SEP     #$20
                MX      %10
                STA     buf+1
                REP     #$20
                MX      %00
                LDA     #15
                SEP     #$20
                MX      %10
                STA     buf+2
                REP     #$20
                MX      %00
                LDA     #20
                SEP     #$20
                MX      %10
                STA     buf+3
                REP     #$20
                MX      %00
                PHA
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     #buf
                STA     _fcc_fpr0
                PLA
                LDA     _fcc_fpr0+2
                STA     3,S   ; fccstk d=0 b=3
                LDA     _fcc_fpr0
                STA     1,S   ; fccstk d=0 b=1
                STZ     _fcc_fpr0+2
                LDA     _fcc_fb
                CLC
                ADC     #0
                PEI     _fcc_fpr0+2
                PHA
                FGX2_FARCALL adv
                PLY
                PLY
                STA     5,S   ; fccstk d=0 b=5
                STZ     _fcc_fpr0+2
                LDA     _fcc_fb
                CLC
                ADC     #0
                PEI     _fcc_fpr0+2
                PHA
                FGX2_FARCALL adv
                PLY
                PLY
                STA     7,S   ; fccstk d=0 b=7
                STZ     _fcc_fpr0+2
                LDA     _fcc_fb
                CLC
                ADC     #0
                PEI     _fcc_fpr0+2
                PHA
                FGX2_FARCALL back
                PLY
                PLY
                STA     9,S   ; fccstk d=0 b=9
                LDA     1,S   ; fccstk d=0 b=1
                STA     _fcc_ptr
                LDA     3,S   ; fccstk d=0 b=3
                STA     _fcc_ptr+2
                LDA     [_fcc_ptr]
                AND     #$00FF
                CMP     #10
                BEQ     _pre_deref_rmw_L0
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
_pre_deref_rmw_L0
                LDA     5,S   ; fccstk d=0 b=5
                CLC
                ADC     7,S   ; fccstk d=0 b=7
                CLC
                ADC     9,S   ; fccstk d=0 b=9
                CLC
                ADC     #7
                TAY
                TSC
                CLC
                ADC     #main_FRAMESIZE
                TCS
                PLA
                STA     _fcc_fb
                TYA
                RTL
main_FRAMESIZE   EQU     10
main_STKGUARD    EQU     0
                FGX2_RELOC_COUNT 7
