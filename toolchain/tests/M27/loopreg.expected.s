                FGX2_MODE 2
;---------------------------------------
; fcc 0.0 — generated from loopreg.c
;---------------------------------------

                MX      %00
                FGX2_EXPORT _loopreg_helper
_loopreg_helper            ENT
                PEI     _fcc_fb
                TSC
_loopreg_helper_stkok
                STA     _fcc_fb
                INC     _fcc_fb
                LDA     6+_loopreg_helper_FRAMESIZE,S   ; fccstk d=0 b=6 fs
                INC
                TAY
                PLA
                STA     _fcc_fb
                TYA
                RTL
_loopreg_helper_FRAMESIZE   EQU     0
_loopreg_helper_STKGUARD    EQU     0
                FGX2_EXPORT _loopreg_sum_loop
_loopreg_sum_loop            ENT
                PEI     _fcc_img16
                PEI     _fcc_img17
                PHA
                PHA
_loopreg_sum_loop_stkok
                STZ     _fcc_img17
                LDA     _fcc_img17
                PHA
                FGX2_FARCALL _loopreg_helper
                PLY
                STA     _fcc_img17
                STZ     _fcc_img16
                LDA     4+_loopreg_sum_loop_FRAMESIZE,S   ; fccstk d=0 b=4 fs
                STA     _fcc_img0
_loopreg_L0
                LDAL    KFGX_YIELD_MIRROR
                BEQ     *+5
                JSR     _fcc_safepoint
                LDX     _fcc_img16
                LDA     _fcc_img0
                STA     _fcc_tmp_b
                TXA
                SEC
                SBC     _fcc_tmp_b
                BVC     _loopreg_L3
                EOR     #$8000
_loopreg_L3
                BPL     _loopreg_L2
                LDA     _fcc_img17
                CLC
                ADC     _fcc_img16
                STA     _fcc_img17
_loopreg_L1
                INC     _fcc_img16
                BRA     _loopreg_L0
_loopreg_L2
                LDA     _fcc_img0
                STA     4+_loopreg_sum_loop_FRAMESIZE,S   ; fccstk d=0 b=4 fs
                LDA     _fcc_img17
                PLX
                PLX
                PLX
                STX     _fcc_img17
                PLX
                STX     _fcc_img16
                RTL
_loopreg_sum_loop_FRAMESIZE   EQU     8
_loopreg_sum_loop_STKGUARD    EQU     0
                FGX2_EXPORT _loopreg_with_break
_loopreg_with_break            ENT
                PEI     _fcc_img16
                PEI     _fcc_img17
                PHA
                PHA
_loopreg_with_break_stkok
                STZ     _fcc_img17
                LDA     _fcc_img17
                PHA
                FGX2_FARCALL _loopreg_helper
                PLY
                STA     _fcc_img17
                STZ     _fcc_img16
                LDA     4+_loopreg_with_break_FRAMESIZE,S   ; fccstk d=0 b=4 fs
                STA     _fcc_img0
_loopreg_L4
                LDAL    KFGX_YIELD_MIRROR
                BEQ     *+5
                JSR     _fcc_safepoint
                LDA     _fcc_img16
                SEC
                SBC     _fcc_img0
                BVC     _loopreg_L7
                EOR     #$8000
_loopreg_L7
                BPL     _loopreg_L6
                LDA     _fcc_img16
                TAX
                CMP     #3
                BNE     _loopreg_L8
                BRA     _loopreg_L6
_loopreg_L8
                LDA     _fcc_img17
                CLC
                ADC     _fcc_img16
                STA     _fcc_img17
_loopreg_L5
                INC     _fcc_img16
                BRA     _loopreg_L4
_loopreg_L6
                LDA     _fcc_img0
                STA     4+_loopreg_with_break_FRAMESIZE,S   ; fccstk d=0 b=4 fs
                LDA     _fcc_img17
                PLX
                PLX
                PLX
                STX     _fcc_img17
                PLX
                STX     _fcc_img16
                RTL
_loopreg_with_break_FRAMESIZE   EQU     8
_loopreg_with_break_STKGUARD    EQU     0
                FGX2_EXPORT _loopreg_with_cont
_loopreg_with_cont            ENT
                PEI     _fcc_img16
                PEI     _fcc_img17
                PHA
                PHA
_loopreg_with_cont_stkok
                STZ     _fcc_img17
                LDA     _fcc_img17
                PHA
                FGX2_FARCALL _loopreg_helper
                PLY
                STA     _fcc_img17
                STZ     _fcc_img16
                LDA     4+_loopreg_with_cont_FRAMESIZE,S   ; fccstk d=0 b=4 fs
                STA     _fcc_img0
_loopreg_L9
                LDAL    KFGX_YIELD_MIRROR
                BEQ     *+5
                JSR     _fcc_safepoint
                LDA     _fcc_img16
                SEC
                SBC     _fcc_img0
                BVC     _loopreg_L12
                EOR     #$8000
_loopreg_L12
                BPL     _loopreg_L11
                LDA     _fcc_img16
                TAX
                CMP     #2
                BNE     _loopreg_L13
                BRA     _loopreg_L10
_loopreg_L13
                LDA     _fcc_img17
                CLC
                ADC     _fcc_img16
                STA     _fcc_img17
_loopreg_L10
                INC     _fcc_img16
                BRA     _loopreg_L9
_loopreg_L11
                LDA     _fcc_img0
                STA     4+_loopreg_with_cont_FRAMESIZE,S   ; fccstk d=0 b=4 fs
                LDA     _fcc_img17
                PLX
                PLX
                PLX
                STX     _fcc_img17
                PLX
                STX     _fcc_img16
                RTL
_loopreg_with_cont_FRAMESIZE   EQU     8
_loopreg_with_cont_STKGUARD    EQU     0
                FGX2_EXPORT _loopreg_with_goto
_loopreg_with_goto            ENT
                PEI     _fcc_img16
                PEI     _fcc_img17
                PHA
                PHA
_loopreg_with_goto_stkok
                STZ     _fcc_img17
                LDA     _fcc_img17
                PHA
                FGX2_FARCALL _loopreg_helper
                PLY
                STA     _fcc_img17
                LDA     #0
                STA     _fcc_img16
_loopreg_L14
                LDAL    KFGX_YIELD_MIRROR
                BEQ     *+5
                JSR     _fcc_safepoint
                LDA     _fcc_img16
                SEC
                SBC     4+_loopreg_with_goto_FRAMESIZE,S   ; fccstk d=0 b=4 fs
                BVC     _loopreg_L17
                EOR     #$8000
_loopreg_L17
                BPL     _loopreg_L16
                LDA     _fcc_img17
                CLC
                ADC     _fcc_img16
                STA     _fcc_img17
                LDA     _fcc_img16
                TAX
                CMP     #2
                BNE     _loopreg_L18
                BRA     _loopreg_with_goto_uL_done
_loopreg_L18
_loopreg_L15
                INC     _fcc_img16
                BRA     _loopreg_L14
_loopreg_L16
_loopreg_with_goto_uL_done
                LDA     _fcc_img17
                PLX
                PLX
                PLX
                STX     _fcc_img17
                PLX
                STX     _fcc_img16
                RTL
_loopreg_with_goto_FRAMESIZE   EQU     8
_loopreg_with_goto_STKGUARD    EQU     0
                FGX2_EXPORT main
main            ENT
                PHA
main_stkok
                LDA     #0
                PHA
                FGX2_FARCALL _loopreg_helper
                PLY
                STA     1,S   ; fccstk d=0 b=1
                PHA
                LDA     #5
                PHA
                FGX2_FARCALL _loopreg_sum_loop
                PLY
                STA     _fcc_tmp_b
                PLA
                CLC
                ADC     _fcc_tmp_b
                STA     1,S   ; fccstk d=0 b=1
                PHA
                LDA     #10
                PHA
                FGX2_FARCALL _loopreg_with_break
                PLY
                STA     _fcc_tmp_b
                PLA
                CLC
                ADC     _fcc_tmp_b
                STA     1,S   ; fccstk d=0 b=1
                PHA
                LDA     #5
                PHA
                FGX2_FARCALL _loopreg_with_cont
                PLY
                STA     _fcc_tmp_b
                PLA
                CLC
                ADC     _fcc_tmp_b
                STA     1,S   ; fccstk d=0 b=1
                PHA
                LDA     #5
                PHA
                FGX2_FARCALL _loopreg_with_goto
                PLY
                STA     _fcc_tmp_b
                PLA
                CLC
                ADC     _fcc_tmp_b
                STA     1,S   ; fccstk d=0 b=1
                AND     #255
                PLX
                RTL
main_FRAMESIZE   EQU     2
main_STKGUARD    EQU     0
                FGX2_RELOC_COUNT 16
