                FGX2_MODE 2
;---------------------------------------
; fcc 0.0 — generated from fnptrwalk.c
;---------------------------------------

                MX      %00
                FGX2_EXPORT fw_one
fw_one            ENT
                PEI     _fcc_fb
                TSC
                SEC
                SBC     #fw_one_FRAMESIZE
                DO      fw_one_STKGUARD
                BCC     fw_one_stkovf
                CMP     _fcc_stkfloor
                BCS     fw_one_stkok
fw_one_stkovf       JMP     _fcc_stkoflow
                FIN
fw_one_stkok        TCS
                STA     _fcc_fb
                INC     _fcc_fb
                DO      6+fw_one_FRAMESIZE/256
                TSC
                CLC
                ADC     #6+fw_one_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     6+fw_one_FRAMESIZE,S   ; fccstk d=0 b=6 fs
                FIN
                TAX
                INC
                TAY
                TSC
                CLC
                ADC     #fw_one_FRAMESIZE
                TCS
                PLA
                STA     _fcc_fb
                TYA
                RTL
fw_one_FRAMESIZE   EQU     0
fw_one_STKGUARD    EQU     0
                FGX2_EXPORT fw_two
fw_two            ENT
                PEI     _fcc_fb
                TSC
                SEC
                SBC     #fw_two_FRAMESIZE
                DO      fw_two_STKGUARD
                BCC     fw_two_stkovf
                CMP     _fcc_stkfloor
                BCS     fw_two_stkok
fw_two_stkovf       JMP     _fcc_stkoflow
                FIN
fw_two_stkok        TCS
                STA     _fcc_fb
                INC     _fcc_fb
                DO      6+fw_two_FRAMESIZE/256
                TSC
                CLC
                ADC     #6+fw_two_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     6+fw_two_FRAMESIZE,S   ; fccstk d=0 b=6 fs
                FIN
                TAX
                INC
                INC
                TAY
                TSC
                CLC
                ADC     #fw_two_FRAMESIZE
                TCS
                PLA
                STA     _fcc_fb
                TYA
                RTL
fw_two_FRAMESIZE   EQU     0
fw_two_STKGUARD    EQU     0
                FGX2_EXPORT fw_big
fw_big            ENT
                PEI     _fcc_fb
                TSC
                SEC
                SBC     #fw_big_FRAMESIZE
                DO      fw_big_STKGUARD
                BCC     fw_big_stkovf
                CMP     _fcc_stkfloor
                BCS     fw_big_stkok
fw_big_stkovf       JMP     _fcc_stkoflow
                FIN
fw_big_stkok        TCS
                STA     _fcc_fb
                INC     _fcc_fb
                DO      6+fw_big_FRAMESIZE/256
                TSC
                CLC
                ADC     #6+fw_big_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     6+fw_big_FRAMESIZE,S   ; fccstk d=0 b=6 fs
                FIN
                TAX
                CLC
                ADC     #39
                TAY
                TSC
                CLC
                ADC     #fw_big_FRAMESIZE
                TCS
                PLA
                STA     _fcc_fb
                TYA
                RTL
fw_big_FRAMESIZE   EQU     0
fw_big_STKGUARD    EQU     0
                FGX2_EXPORT main
main            ENT
                PEI     _fcc_fb
                PEI     _fcc_img16
                TSC
                SEC
                SBC     #main_FRAMESIZE-2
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
                LDA     #fw_tab
                STA     _fcc_fpr0
                PLA
                LDA     _fcc_fpr0+2
                STA     3,S   ; fccstk d=0 b=3
                LDA     _fcc_fpr0
                STA     1,S   ; fccstk d=0 b=1
                LDA     #0
                STA     _fcc_img16
_fnptrwalk_L0
                LDAL    KFGX_YIELD_MIRROR
                BEQ     *+5
                JSR     _fcc_safepoint
                LDA     1,S   ; fccstk d=0 b=1
                STA     _fcc_ptr
                LDA     3,S   ; fccstk d=0 b=3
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
                LDA     _fcc_fpr0+2
                AND     #$00FF
                ORA     _fcc_fpr0
                BEQ     _fnptrwalk_L1
                LDA     _fcc_img16
                PHA
                LDA     5,S   ; fccstk d=2 b=3
                STA     _fcc_ptr+2
                LDA     3,S   ; fccstk d=2 b=1
                STA     _fcc_tmp_b
                CLC
                ADC     #4
                STA     3,S   ; fccstk d=2 b=1
                LDA     _fcc_tmp_b
                STA     _fcc_ptr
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
                LDA     _fcc_fpr0
                PEI     _fcc_fpr0+2
                PEI     _fcc_fpr0
                LDA     #0
                PHA
                LDA     3,S
                STA     _fcc_fpr0
                LDA     5,S
                STA     _fcc_fpr0+2
                PHK
                PEA     _fnptrwalk_L2-1
                SEP     #$20
                MX      %10
                LDA     _fcc_fpr0+2
                PHA
                REP     #$20
                MX      %00
                LDA     _fcc_fpr0
                DEC
                PHA
                RTL
_fnptrwalk_L2
                TAY
                TSC
                CLC
                ADC     #6
                TCS
                TYA
                STA     _fcc_tmp_b
                PLA
                CLC
                ADC     _fcc_tmp_b
                STA     _fcc_img16
                BRL     _fnptrwalk_L0
_fnptrwalk_L1
                LDA     3,S   ; fccstk d=0 b=3
                STA     _fcc_fpr0+2
                LDA     1,S   ; fccstk d=0 b=1
                STA     _fcc_fpr0
                LDA     #3
                ASL
                ASL
                CLC
                ADC     #fw_tab
                STA     _fcc_fpr1
                SEP     #$20
                MX      %10
                PHB
                PLA
                STA     _fcc_fpr1+2
                REP     #$20
                MX      %00
                LDA     _fcc_fpr0
                CMP     _fcc_fpr1
                BNE     _fnptrwalk_L4
                SEP     #$20
                MX      %10
                LDA     _fcc_fpr0+2
                CMP     _fcc_fpr1+2
                REP     #$20
                MX      %00
                BEQ     _fnptrwalk_L3
_fnptrwalk_L4
                LDA     #1
                TAY
                TSC
                CLC
                ADC     #main_FRAMESIZE-2
                TCS
                BRA     main_bandx
_fnptrwalk_L3
                LDA     _fcc_img16
                TAY
                TSC
                CLC
                ADC     #main_FRAMESIZE-2
                TCS
main_bandx
                PLA
                STA     _fcc_img16
                PLA
                STA     _fcc_fb
                TYA
                RTL
main_FRAMESIZE   EQU     8
main_STKGUARD    EQU     1
                FGX2_RELOC_COUNT 5
