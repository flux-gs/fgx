                FGX2_MODE 3
;---------------------------------------
; fcc 0.0 — generated from for_step_global_ptr.c
;---------------------------------------

                MX      %00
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
                LDA     #1
                SEP     #$20
                MX      %10
                STA     str+0
                REP     #$20
                MX      %00
                LDA     #1
                SEP     #$20
                MX      %10
                STA     str+1
                REP     #$20
                MX      %00
                LDA     #1
                SEP     #$20
                MX      %10
                STA     str+2
                STZ     str+3
                REP     #$20
                MX      %00
                LDA     #0
                STA     _fcc_img0
                PHA
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     #str
                STA     _fcc_fpr0
                PLA
                LDA     _fcc_fpr0
                STA     Cursor
                LDA     _fcc_fpr0+2
                STA     Cursor+2
_for_step_global_ptr_L0
                LDAL    KFGX_YIELD_MIRROR
                BEQ     *+5
                JSR     _fcc_safepoint
                LDA     Cursor+2
                STA     _fcc_fpr0+2
                LDA     Cursor
                STA     _fcc_fpr0
                LDA     [_fcc_fpr0]
                AND     #$00FF
                BEQ     _for_step_global_ptr_L2
                LDA     _fcc_img0
                TAX
                CLC
                ADC     #14
                STA     _fcc_img0
_for_step_global_ptr_L1
                LDA     Cursor+2
                STA     _fcc_ptr+2
                LDA     Cursor
                CLC
                ADC     #1
                STA     Cursor
                TAY
                LDA     _fcc_ptr+2
                STA     Cursor+2
                TYA
                BRA     _for_step_global_ptr_L0
_for_step_global_ptr_L2
                LDA     _fcc_img0
                TAY
                TSC
                CLC
                ADC     #main_FRAMESIZE
                TCS
                PLA
                STA     _fcc_fb
                TYA
                RTL
main_FRAMESIZE   EQU     2
main_STKGUARD    EQU     0
                FGX2_RELOC_COUNT 2
