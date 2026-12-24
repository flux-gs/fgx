                FGX2_MODE 2
;---------------------------------------
; fcc 0.0 — generated from typedef_ary_param.c
;---------------------------------------

                MX      %00
                FGX2_EXPORT walk
walk            ENT
                PHA
walk_stkok
                LDA     #0
                STA     _fcc_img0
_typedef_ary_param_L0
                LDAL    KFGX_YIELD_MIRROR
                BEQ     *+5
                JSR     _fcc_safepoint
                LDA     6+walk_FRAMESIZE,S   ; fccstk d=0 b=6 fs
                STA     _fcc_fpr0+2
                LDA     4+walk_FRAMESIZE,S   ; fccstk d=0 b=4 fs
                STA     _fcc_fpr0
                LDA     _fcc_img0
                STA     _fcc_tmp_b
                ASL
                CLC
                ADC     _fcc_tmp_b
                ASL
                CLC
                ADC     _fcc_fpr0
                STA     _fcc_fpr0
                LDA     [_fcc_fpr0]
                PHA
                LDY     #2
                LDA     [_fcc_fpr0],Y
                STA     _fcc_fpr0+2
                PLA
                STA     _fcc_fpr0
                LDA     _fcc_fpr0+2
                AND     #$00FF
                ORA     _fcc_fpr0
                BEQ     _typedef_ary_param_L1
                INC     _fcc_img0
                BRA     _typedef_ary_param_L0
_typedef_ary_param_L1
                LDA     _fcc_img0
                PLX
                RTL
walk_FRAMESIZE   EQU     2
walk_STKGUARD    EQU     0
                FGX2_EXPORT count
count            ENT
                TSC
                SEC
                SBC     #count_FRAMESIZE
count_stkok        TCS
                STZ     _fcc_img0
                LDA     6+count_FRAMESIZE,S   ; fccstk d=0 b=6 fs
                STA     _fcc_fpr0+2
                LDA     4+count_FRAMESIZE,S   ; fccstk d=0 b=4 fs
                STA     _fcc_fpr0
                LDA     _fcc_fpr0+2
                STA     3,S   ; fccstk d=0 b=3
                LDA     _fcc_fpr0
                STA     1,S   ; fccstk d=0 b=1
_typedef_ary_param_L2
                LDAL    KFGX_YIELD_MIRROR
                BEQ     *+5
                JSR     _fcc_safepoint
                LDA     3,S   ; fccstk d=0 b=3
                STA     _fcc_fpr0+2
                LDA     1,S   ; fccstk d=0 b=1
                STA     _fcc_fpr0
                LDA     [_fcc_fpr0]
                PHA
                LDY     #2
                LDA     [_fcc_fpr0],Y
                STA     _fcc_fpr0+2
                PLA
                STA     _fcc_fpr0
                LDA     _fcc_fpr0+2
                AND     #$00FF
                ORA     _fcc_fpr0
                BEQ     _typedef_ary_param_L4
                INC     _fcc_img0
_typedef_ary_param_L3
                LDA     3,S   ; fccstk d=0 b=3
                STA     _fcc_ptr+2
                LDA     1,S   ; fccstk d=0 b=1
                CLC
                ADC     #6
                STA     1,S   ; fccstk d=0 b=1
                BRA     _typedef_ary_param_L2
_typedef_ary_param_L4
                LDA     _fcc_img0
                TAY
                TSC
                CLC
                ADC     #count_FRAMESIZE
                TCS
                TYA
                RTL
count_FRAMESIZE   EQU     6
count_STKGUARD    EQU     0
                FGX2_EXPORT first
first            ENT
                PEI     _fcc_fb
                TSC
first_stkok
                STA     _fcc_fb
                INC     _fcc_fb
                LDA     8+first_FRAMESIZE,S   ; fccstk d=0 b=8 fs
                STA     _fcc_ptr+2
                LDA     6+first_FRAMESIZE,S   ; fccstk d=0 b=6 fs
                PHA
                LDA     #0
                CLC
                ADC     1,S
                STA     _fcc_ptr
                PLA
                LDA     [_fcc_ptr]
                AND     #$00FF
                TAY
                PLA
                STA     _fcc_fb
                TYA
                RTL
first_FRAMESIZE   EQU     0
first_STKGUARD    EQU     0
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
                LDA     #table
                STA     _fcc_fpr0
                PLA
                PEI     _fcc_fpr0+2
                PEI     _fcc_fpr0
                FGX2_FARCALL walk
                PLY
                PLY
                PHA
                PHA
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     #table
                STA     _fcc_fpr0
                PLA
                PEI     _fcc_fpr0+2
                PEI     _fcc_fpr0
                FGX2_FARCALL count
                PLY
                PLY
                STA     _fcc_tmp_b
                PLA
                CLC
                ADC     _fcc_tmp_b
                PHA
                PHA
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     #tag
                STA     _fcc_fpr0
                PLA
                PEI     _fcc_fpr0+2
                PEI     _fcc_fpr0
                FGX2_FARCALL first
                PLY
                PLY
                STA     _fcc_tmp_b
                PLA
                CLC
                ADC     _fcc_tmp_b
                TAY
                PLA
                STA     _fcc_fb
                TYA
                RTL
main_FRAMESIZE   EQU     0
main_STKGUARD    EQU     0
                FGX2_RELOC_COUNT 8
