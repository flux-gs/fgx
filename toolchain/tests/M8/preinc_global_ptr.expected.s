                FGX2_MODE 2
;---------------------------------------
; fcc 0.0 — generated from preinc_global_ptr.c
;---------------------------------------

                MX      %00
                FGX2_EXPORT main
main            ENT
                PHA
                DO      main_STKGUARD
                BCC     main_stkovf
                CMP     _fcc_stkfloor
                BCS     main_stkok
main_stkovf       JMP     _fcc_stkoflow
                FIN
main_stkok
                SEP     #$20
                MX      %10
                STZ     str+0
                REP     #$20
                MX      %00
                LDA     #14
                SEP     #$20
                MX      %10
                STA     str+1
                REP     #$20
                MX      %00
                LDA     #28
                SEP     #$20
                MX      %10
                STA     str+2
                REP     #$20
                MX      %00
                PHA
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     #str
                STA     _fcc_fpr0
                PLA
                LDA     _fcc_fpr0
                STA     cursor
                LDA     _fcc_fpr0+2
                STA     cursor+2
                STA     _fcc_ptr+2
                LDA     cursor
                INC
                STA     cursor
                TAY
                LDA     _fcc_ptr+2
                STA     cursor+2
                TYA
                LDA     cursor+2
                STA     _fcc_fpr0+2
                LDA     cursor
                STA     _fcc_fpr0
                LDA     [_fcc_fpr0]
                AND     #$00FF
                STA     _fcc_img0
                LDA     cursor+2
                STA     _fcc_ptr+2
                LDA     cursor
                INC
                STA     cursor
                TAY
                LDA     _fcc_ptr+2
                STA     cursor+2
                TYA
                LDA     _fcc_img0
                PHA
                LDA     cursor+2
                STA     _fcc_fpr0+2
                LDA     cursor
                STA     _fcc_fpr0
                LDA     [_fcc_fpr0]
                AND     #$00FF
                STA     _fcc_tmp_b
                PLA
                CLC
                ADC     _fcc_tmp_b
                STA     _fcc_img0
                LDA     cursor+2
                STA     _fcc_ptr+2
                LDA     cursor
                DEC
                STA     cursor
                TAY
                LDA     _fcc_ptr+2
                STA     cursor+2
                TYA
                LDA     cursor+2
                STA     _fcc_ptr+2
                LDA     cursor
                DEC
                STA     cursor
                TAY
                LDA     _fcc_ptr+2
                STA     cursor+2
                TYA
                LDA     _fcc_img0
                PHA
                LDA     cursor+2
                STA     _fcc_fpr0+2
                LDA     cursor
                STA     _fcc_fpr0
                LDA     [_fcc_fpr0]
                AND     #$00FF
                STA     _fcc_tmp_b
                PLA
                CLC
                ADC     _fcc_tmp_b
                STA     _fcc_img0
                PLX
                RTL
main_FRAMESIZE   EQU     2
main_STKGUARD    EQU     0
                FGX2_RELOC_COUNT 2
