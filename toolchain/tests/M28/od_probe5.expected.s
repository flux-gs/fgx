                FGX2_MODE 2
;---------------------------------------
; fcc 0.0 — generated from od_probe5.c
;---------------------------------------

                MX      %00
                FGX2_EXPORT helper_a
helper_a            ENT
                PEI     _fcc_fb
                TSC
helper_a_stkok
                STA     _fcc_fb
                INC     _fcc_fb
                LDA     #1
                TAY
                PLA
                STA     _fcc_fb
                TYA
                RTL
helper_a_FRAMESIZE   EQU     0
helper_a_STKGUARD    EQU     0
                FGX2_EXPORT helper_b
helper_b            ENT
                PEI     _fcc_fb
                TSC
helper_b_stkok
                STA     _fcc_fb
                INC     _fcc_fb
                LDA     #2
                TAY
                PLA
                STA     _fcc_fb
                TYA
                RTL
helper_b_FRAMESIZE   EQU     0
helper_b_STKGUARD    EQU     0
                FGX2_EXPORT f0
f0            ENT
                PEI     _fcc_fb
                TSC
f0_stkok
                STA     _fcc_fb
                INC     _fcc_fb
                LDA     6+f0_FRAMESIZE,S   ; fccstk d=0 b=6 fs
                TAX
                STZ     _fcc_tmp_b
                TXA
                CLC
                ADC     _fcc_tmp_b
                TAY
                PLA
                STA     _fcc_fb
                TYA
                RTL
f0_FRAMESIZE   EQU     0
f0_STKGUARD    EQU     0
                FGX2_EXPORT f1
f1            ENT
                PEI     _fcc_fb
                TSC
f1_stkok
                STA     _fcc_fb
                INC     _fcc_fb
                LDA     6+f1_FRAMESIZE,S   ; fccstk d=0 b=6 fs
                CLC
                ADC     #10
                TAY
                PLA
                STA     _fcc_fb
                TYA
                RTL
f1_FRAMESIZE   EQU     0
f1_STKGUARD    EQU     0
                FGX2_EXPORT f2
f2            ENT
                PEI     _fcc_fb
                TSC
f2_stkok
                STA     _fcc_fb
                INC     _fcc_fb
                LDA     6+f2_FRAMESIZE,S   ; fccstk d=0 b=6 fs
                CLC
                ADC     #20
                TAY
                PLA
                STA     _fcc_fb
                TYA
                RTL
f2_FRAMESIZE   EQU     0
f2_STKGUARD    EQU     0
                FGX2_EXPORT f3
f3            ENT
                PEI     _fcc_fb
                TSC
f3_stkok
                STA     _fcc_fb
                INC     _fcc_fb
                LDA     6+f3_FRAMESIZE,S   ; fccstk d=0 b=6 fs
                CLC
                ADC     #30
                TAY
                PLA
                STA     _fcc_fb
                TYA
                RTL
f3_FRAMESIZE   EQU     0
f3_STKGUARD    EQU     0
                FGX2_EXPORT main
main            ENT
                PEI     _fcc_img16
                PEI     _fcc_img17
                TSC
                SEC
                SBC     #main_FRAMESIZE-4
                BCC     main_stkovf
                CMP     _fcc_stkfloor
                BCS     main_stkok
main_stkovf       JMP     _fcc_stkoflow
main_stkok        TCS
                STZ     _fcc_img17
                LDA     #0
                STA     _fcc_img16
_od_probe5_L0
                LDAL    KFGX_YIELD_MIRROR
                BEQ     *+5
                JSR     _fcc_safepoint
                LDA     _fcc_img16
                SEC
                SBC     #4
                BVC     _od_probe5_L3
                EOR     #$8000
_od_probe5_L3
                BPL     _od_probe5_L2
                LDA     _fcc_img16
                ASL
                ASL
                TAX
                SEP     #$20
                MX      %10
                LDA:    tbl+2,X
                STA     _fcc_fpr0+2
                STZ     _fcc_fpr0+3
                REP     #$20
                MX      %00
                LDA:    tbl,X
                STA     _fcc_fpr0
                LDA     _fcc_fpr0+2
                STA     3,S   ; fccstk d=0 b=3
                LDA     _fcc_fpr0
                STA     1,S   ; fccstk d=0 b=1
                LDA     _fcc_img17
                PHA
                LDA     _fcc_img16
                PHA
                LDA     _fcc_fpr0
                PHK
                PEA     _od_probe5_L4-1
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
_od_probe5_L4
                PLY
                STA     _fcc_tmp_b
                PLA
                CLC
                ADC     _fcc_tmp_b
                STA     _fcc_img17
_od_probe5_L1
                INC     _fcc_img16
                BRA     _od_probe5_L0
_od_probe5_L2
                LDA     _fcc_img17
                SEC
                SBC     #24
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
main_FRAMESIZE   EQU     12
main_STKGUARD    EQU     1
                FGX2_RELOC_COUNT 8
