                FGX2_MODE 2
;---------------------------------------
; fcc 0.0 — generated from addr_call_subscript.c
;---------------------------------------

                MX      %00
                FGX2_EXPORT pb
pb            ENT
                PEI     _fcc_fb
                TSC
pb_stkok
                STA     _fcc_fb
                INC     _fcc_fb
                PHA
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     #_addr_call_subscript_buf
                STA     _fcc_fpr0
                PLA
                TAY
                PLA
                STA     _fcc_fb
                TYA
                RTL
pb_FRAMESIZE   EQU     0
pb_STKGUARD    EQU     0
                FGX2_EXPORT ps
ps            ENT
                PEI     _fcc_fb
                TSC
ps_stkok
                STA     _fcc_fb
                INC     _fcc_fb
                PHA
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     #_addr_call_subscript_arr
                STA     _fcc_fpr0
                PLA
                TAY
                PLA
                STA     _fcc_fb
                TYA
                RTL
ps_FRAMESIZE   EQU     0
ps_STKGUARD    EQU     0
                FGX2_EXPORT main
main            ENT
                PEI     _fcc_img16
                PEI     _fcc_img17
                TSC
                SEC
                SBC     #main_FRAMESIZE-4
main_stkok        TCS
                FGX2_FARCALL pb
                LDA     _fcc_fpr0
                CLC
                ADC     #3
                STA     _fcc_fpr0
                LDA     _fcc_fpr0+2
                STA     3,S   ; fccstk d=0 b=3
                LDA     _fcc_fpr0
                STA     1,S   ; fccstk d=0 b=1
                FGX2_FARCALL ps
                LDA     _fcc_fpr0
                CLC
                ADC     #8
                STA     _fcc_fpr0
                LDA     _fcc_fpr0+2
                STA     _fcc_img17
                LDA     _fcc_fpr0
                STA     _fcc_img16
                FGX2_FARCALL ps
                LDA     _fcc_fpr0
                CLC
                ADC     #4
                INC
                INC
                STA     _fcc_fpr0
                LDA     _fcc_fpr0+2
                STA     11,S   ; fccstk d=0 b=11
                LDA     _fcc_fpr0
                STA     9,S   ; fccstk d=0 b=9
                LDA     3,S   ; fccstk d=0 b=3
                STA     _fcc_fpr0+2
                LDA     1,S   ; fccstk d=0 b=1
                STA     _fcc_fpr0
                LDA     #30
                SEP     #$20
                MX      %10
                STA     [_fcc_fpr0]
                REP     #$20
                MX      %00
                LDA     #7
                STA     [_fcc_img16]
                LDA     11,S   ; fccstk d=0 b=11
                STA     _fcc_fpr0+2
                LDA     9,S   ; fccstk d=0 b=9
                STA     _fcc_fpr0
                LDA     #5
                STA     [_fcc_fpr0]
                LDX     #3
                LDA:    _addr_call_subscript_buf,X
                AND     #$00FF
                PHA
                LDA     #_addr_call_subscript_arr+8
                STA     _fcc_fpr0
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     [_fcc_fpr0]
                STA     _fcc_tmp_b
                PLA
                CLC
                ADC     _fcc_tmp_b
                PHA
                LDA     #_addr_call_subscript_arr+4
                STA     _fcc_fpr0
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDY     #2
                LDA     [_fcc_fpr0],Y
                STA     _fcc_tmp_b
                PLA
                CLC
                ADC     _fcc_tmp_b
                TAY
                TSC
                CLC
                ADC     #main_FRAMESIZE-4
                TCS
                PLA
                STA     _fcc_img17
                PLA
                STA     _fcc_img16
                TYA
                RTL
main_FRAMESIZE   EQU     16
main_STKGUARD    EQU     0
                FGX2_RELOC_COUNT 7
